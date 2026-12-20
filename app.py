#!/usr/bin/env python3
"""
Nuclear Reactor Database - Production App
Main entry point for deployment.
"""

import os
import sys
import sqlite3
from flask import Flask, jsonify, request, render_template, redirect, abort
from datetime import datetime
from urllib.parse import quote
from functools import wraps
from pathlib import Path

# =============================================================================
# APP CONFIGURATION
# =============================================================================

BASE_DIR = Path(__file__).parent
DB_PATH = Path(os.environ.get('DATABASE_PATH', BASE_DIR / "nuclear_reactors.db"))

app = Flask(__name__, template_folder='templates', static_folder='static')
app.config['JSON_SORT_KEYS'] = False
# Request-size cap. The largest legitimate body is a reader correction (~10 KB of clipped fields);
# nothing on the site uploads files. Larger bodies get 413 before the app reads them.
app.config['MAX_CONTENT_LENGTH'] = 64 * 1024

# The API is free (Griffin, 2026-10-16). The paid tier is kept, switched off, in case it returns:
# set PAID_TIER_ENABLED=1 and API_KEY_PAID / API_KEY_FREE as Fly secrets. Keys come only from
# the environment; the old development key was printed in the public repo and must never work again.
# If the paid tier returns, the homepage and reactor pages call paid endpoints from the browser,
# so they would need server-side data first.
PAID_TIER_ENABLED = os.environ.get('PAID_TIER_ENABLED') == '1'
VALID_API_KEYS = {k: v for k, v in (
    (os.environ.get('API_KEY_PAID'), {'tier': 'paid', 'name': 'Paid User'}),
    (os.environ.get('API_KEY_FREE'), {'tier': 'free', 'name': 'Free User'}),
) if k}

# Public address used in canonical links, link previews and the sitemap. Set SITE_URL when the
# site moves to its REG address; until then the request's own host is used.
SITE_URL = os.environ.get('SITE_URL', '').rstrip('/')

# =============================================================================
# DATABASE HELPER
# =============================================================================

def get_db():
    """Get database connection."""
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def reactor_column_sql(column):
    """'r.<column>' if the reactors table has that column, else 'NULL'.

    Lets the code ship before (or survive a rollback of) the migration that adds the column.
    Used for decommissioning_company (migration 043, data rule R2).
    """
    conn = get_db()
    cols = {row[1] for row in conn.execute("PRAGMA table_info(reactors)")}
    conn.close()
    return f"r.{column}" if column in cols else "NULL"


def query_db(sql, params=None):
    """Execute query and return results as list of dicts."""
    conn = get_db()
    cursor = conn.cursor()
    if params:
        cursor.execute(sql, params)
    else:
        cursor.execute(sql)
    results = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return results

# SQL subquery: effective gross capacity for a (reactor, year) pair.
# Uses capacity_changes table when available, falls back to reactors.gross_capacity_mw.
# Requires 'r' aliased to reactors and 'g' aliased to generation_annual.
EFFECTIVE_CAPACITY = """
    COALESCE(
        (SELECT cc.gross_capacity_mw
         FROM capacity_changes cc
         WHERE cc.reactor_id = r.id
           AND cc.effective_date <= (g.year || '-12-31')
         ORDER BY cc.effective_date DESC
         LIMIT 1),
        r.gross_capacity_mw
    )"""

# Capacity factor (Madi, 2026-12-15; replaces the gross, full-year, unweighted formula):
#   CF = net generation / (net capacity in effect that year x hours in operation that year)
#   - net capacity: latest capacity_changes net value by year end, else reference unit power (PRIS)
#   - hours: from grid connection (first year) to permanent shutdown or suspension (last year), so a
#     unit connected in November is not counted as idle for ten months
#   - averages over several reactors or years are capacity-weighted: sum(generation) / sum(potential)
# Generation in generation_annual is net (PRIS), so net capacity is the matching denominator.
EFFECTIVE_NET_CAPACITY = """
    COALESCE(
        (SELECT rpa.net_capacity_mw
         FROM reference_power_annual rpa
         WHERE rpa.reactor_id = r.id
           AND rpa.year = g.year),
        (SELECT cc.net_capacity_mw
         FROM capacity_changes cc
         WHERE cc.reactor_id = r.id
           AND cc.effective_date <= (g.year || '-12-31')
           AND cc.net_capacity_mw IS NOT NULL
         ORDER BY cc.effective_date DESC
         LIMIT 1),
        r.net_capacity_mw, r.reference_power_mw
    )"""
# When the capacity-factor clock starts (IAEA PRIS convention, Madi 2026-12-16): PRIS counts from commercial
# operation, to leave out trial operation. Generation here is annual, so a year that mixes trial and commercial
# operation cannot be split: counting starts on 1 January after commercial operation. If commercial operation began
# on the grid-connection day, or there is no commercial-operation date (units closed before it), it starts then.
CF_START_SQL = """
    (CASE WHEN r.commercial_operation IS NULL OR r.grid_connection IS NULL
               OR r.commercial_operation <= r.grid_connection
          THEN COALESCE(r.grid_connection, r.commercial_operation)
          ELSE (CAST(SUBSTR(r.commercial_operation, 1, 4) AS INTEGER) + 1) || '-01-01' END)"""
HOURS_IN_OPERATION_SQL = f"""
    ((JULIANDAY(MIN(g.year || '-12-31', COALESCE(r.permanent_shutdown, '9999-12-31')))
      - JULIANDAY(MAX(g.year || '-01-01', {CF_START_SQL}))) + 1) * 24"""
POTENTIAL_GWH_SQL = f"({EFFECTIVE_NET_CAPACITY} * {HOURS_IN_OPERATION_SQL} / 1000.0)"
# NULL when the reactor was not in operation that year (or has no net capacity), so it is left out.
IN_OPERATION_ROW_SQL = f"({HOURS_IN_OPERATION_SQL} > 0 AND {EFFECTIVE_NET_CAPACITY} > 0)"
CAPACITY_FACTOR_SQL = f"(CASE WHEN {IN_OPERATION_ROW_SQL} THEN g.electricity_gwh / {POTENTIAL_GWH_SQL} * 100 END)"
CAPACITY_FACTOR_WEIGHTED_SQL = (f"(SUM(CASE WHEN {IN_OPERATION_ROW_SQL} THEN g.electricity_gwh END) * 100.0 / "
                                f"SUM(CASE WHEN {IN_OPERATION_ROW_SQL} THEN {POTENTIAL_GWH_SQL} END))")

def get_entity_description(entity_type, entity_name):
    """Look up description from entity_descriptions table."""
    result = query_db(
        "SELECT description FROM entity_descriptions WHERE entity_type = ? AND LOWER(entity_name) = LOWER(?)",
        (entity_type, entity_name)
    )
    return result[0]['description'] if result else None

# =============================================================================
# AUTHENTICATION
# =============================================================================

def require_api_key(tier='free'):
    """Decorator to require API key authentication."""
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if not PAID_TIER_ENABLED:
                return f(*args, **kwargs)
            api_key = request.headers.get('X-API-Key') or request.args.get('api_key')

            if not api_key:
                if tier == 'free':
                    return f(*args, **kwargs)
                return jsonify({'error': 'API key required', 'code': 401}), 401

            if api_key not in VALID_API_KEYS:
                return jsonify({'error': 'Invalid API key', 'code': 401}), 401

            user = VALID_API_KEYS[api_key]
            if tier == 'paid' and user['tier'] != 'paid':
                return jsonify({'error': 'Paid subscription required', 'code': 403}), 403

            request.user = user
            return f(*args, **kwargs)
        return decorated_function
    return decorator

# =============================================================================
# FRONTEND ROUTES
# =============================================================================

def last_updated_label():
    """Footer "Last updated": month of the latest applied migration, e.g. 'October 2026'."""
    try:
        row = query_db("SELECT MAX(applied_at) AS d FROM _migrations")
        if row and row[0]['d']:
            return datetime.strptime(row[0]['d'][:10], '%Y-%m-%d').strftime('%B %Y')
    except (sqlite3.Error, ValueError):
        pass
    return 'October 2026'


@app.context_processor
def inject_last_updated():
    return {'last_updated': last_updated_label()}


# =============================================================================
# PAGE META: titles, descriptions, canonical links and link previews
# Detail pages render their data in the browser, so link-preview bots and search
# engines only see what the server puts in <head>. page_meta() looks up each page's
# subject so every page has its own title and description.
# =============================================================================

SITE_NAME = 'Global Nuclear Database'
DEFAULT_DESCRIPTION = ("Every nuclear power reactor in the world, from 1954 to today: status, capacity, "
                       "construction and grid dates, generation, designs and owners. Free, sourced, "
                       "from Radiant Energy Group.")


def site_url():
    """Public base URL, no trailing slash (SITE_URL, else this request's host over https)."""
    if SITE_URL:
        return SITE_URL
    return 'https://' + request.host if request.host and not request.host.startswith(('127.', 'localhost')) \
        else request.host_url.rstrip('/')


def _mw(v):
    return f"{v:,.0f} MW" if v else None


def page_meta():
    """(title, description) for the current page; falls back to the site defaults."""
    ep, va = request.endpoint, request.view_args or {}
    try:
        if ep == 'reactor_detail_page':
            r = query_db("""SELECT r.plant_name, r.unit_number, c.name AS country, r.status, t.code AS tech,
                                   r.net_capacity_mw, r.grid_connection, r.permanent_shutdown
                            FROM reactors r LEFT JOIN countries c ON r.country_id = c.id
                            LEFT JOIN technologies t ON r.technology_id = t.id WHERE r.id = ?""",
                         (va.get('reactor_id'),))
            if r:
                r = r[0]
                name = f"{r['plant_name']} {r['unit_number'] or ''}".strip()
                kind = f"{r['tech']} reactor" if r['tech'] else 'nuclear reactor'
                bits = [r['status'] or '']
                if r['net_capacity_mw']:
                    bits.append(f"{_mw(r['net_capacity_mw'])} net")
                if r['grid_connection']:
                    bits.append(f"on the grid since {r['grid_connection'][:4]}" if not r['permanent_shutdown']
                                else f"connected {r['grid_connection'][:4]}")
                if r['permanent_shutdown']:
                    bits.append(f"shut down {r['permanent_shutdown'][:4]}")
                return (f"{name}, {r['country']}",
                        f"{name}, a {kind} in {r['country']}. {', '.join(b for b in bits if b)}. "
                        f"Dates, capacity history and annual generation.")
        if ep == 'plant_detail_page':
            n = va.get('plant_name', '')
            r = query_db("""SELECT c.name AS country, COUNT(*) AS units,
                                   SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) AS op
                            FROM reactors r LEFT JOIN countries c ON r.country_id = c.id
                            WHERE r.plant_name = ? GROUP BY c.name""", (n,))
            if r:
                r = r[0]
                return (f"{n} nuclear plant, {r['country']}",
                        f"{n} nuclear power plant in {r['country']}: {r['units']} reactor unit(s), "
                        f"{r['op']} operating. Unit-by-unit status, capacity, dates and generation.")
        if ep == 'design_page':
            n = va.get('series', '')
            return (f"{n} reactor design",
                    f"{n} reactor design: checked specifications and every reactor built to it.")
        if ep == 'country_detail_page':
            n = va.get('country', '')
            r = query_db("""SELECT COUNT(*) AS units, SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) AS op,
                                   SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) AS uc
                            FROM reactors r JOIN countries c ON r.country_id = c.id WHERE c.name = ?""", (n,))
            if r and r[0]['units']:
                r = r[0]
                return (f"Nuclear power in {n}",
                        f"Nuclear power in {n}: {r['op']} operating reactors, {r['uc']} under construction, "
                        f"{r['units']} in total since the first. Fleet history, generation and every reactor.")
        simple = {
            'technology_detail_page': ('tech_code', "{} reactors", "All {} nuclear reactors worldwide: fleet, history, countries and generation."),
            'owner_detail_page': ('owner_name', "{}: nuclear reactors owned", "Nuclear reactors owned by {}: status, capacity and history."),
            'status_detail_page': ('status', "{} nuclear reactors", "Every nuclear reactor with status {}, worldwide."),
            'supplier_detail_page': ('supplier_name', "{}: reactors supplied", "Nuclear reactors supplied by {}: fleet, countries and history."),
            'model_detail_page': ('model_name', "{} reactor design", "The {} reactor design: specifications and every reactor built to it."),
            'planned_detail_page': ('project_name', "{}: planned nuclear plant", "{}: a planned nuclear power project. Units, vendor, capacity and timeline."),
        }
        if ep == 'lineage_detail_page':
            r = query_db("SELECT name, description FROM design_lineages WHERE slug = ?", (va.get('slug'),))
            if r:
                d = (r[0]['description'] or '').split('. ')[0].strip()
                return (f"{r[0]['name']} design lineage",
                        (d + '.') if d else f"The {r[0]['name']} family of reactor designs.")
        elif ep in simple:
            key, t, d = simple[ep]
            v = va.get(key, '')
            return (t.format(v), d.format(v))
    except (sqlite3.Error, OverflowError):     # OverflowError: an id too big for SQLite
        pass
    fixed = {
        'home': (SITE_NAME, DEFAULT_DESCRIPTION),
        'explore': ('Explore the data', "Every reactor in the Global Nuclear Database in one table, with the charts behind the front page."),
        'sources': ('Data sources and methods', "Where every figure in the Global Nuclear Database comes from, and how it is calculated."),
        'lineages_page': ('Reactor design lineages', "How the world's reactor designs descend from a few vendor families, with every series and reactor."),
        'containment_page': ('Containment types', "Reactor containment designs across the world fleet, with the reactors that use each."),
        'contributions': ('Reader contributions', "Corrections to the Global Nuclear Database suggested by readers and checked against a source."),
    }
    return fixed.get(ep, (SITE_NAME, DEFAULT_DESCRIPTION))


@app.context_processor
def inject_page_meta():
    if not request.endpoint or request.endpoint == 'static':
        return {}
    title, description = page_meta()
    base = site_url()
    return {
        'meta_title': title if title == SITE_NAME else f"{title} | {SITE_NAME}",
        'meta_og_title': title,
        'meta_description': description,
        'meta_canonical': base + request.path,
        'meta_image': base + '/static/og-card.png',
    }


@app.route('/robots.txt')
def robots_txt():
    body = (f"User-agent: *\nAllow: /\nDisallow: /api/\nDisallow: /admin/\n\n"
            f"Sitemap: {site_url()}/sitemap.xml\n")
    return app.response_class(body, mimetype='text/plain')


@app.route('/sitemap.xml')
def sitemap_xml():
    """Every public page: home, sources, lineages, and each reactor/plant/country/... page."""
    from urllib.parse import quote
    from xml.sax.saxutils import escape
    base = site_url()
    paths = ['/', '/explore', '/sources', '/lineages', '/containment', '/contributions']
    groups = [
        ('/reactor/', "SELECT id AS v FROM reactors ORDER BY id"),
        ('/plant/', "SELECT DISTINCT plant_name AS v FROM reactors WHERE plant_name IS NOT NULL ORDER BY 1"),
        ('/country/', "SELECT DISTINCT c.name AS v FROM reactors r JOIN countries c ON r.country_id = c.id ORDER BY 1"),
        ('/technology/', "SELECT DISTINCT t.code AS v FROM reactors r JOIN technologies t ON r.technology_id = t.id ORDER BY 1"),
        ('/status/', "SELECT DISTINCT status AS v FROM reactors WHERE status IS NOT NULL ORDER BY 1"),
        ('/owner/', "SELECT DISTINCT owner AS v FROM reactors WHERE owner IS NOT NULL AND owner != '' ORDER BY 1"),
        ('/supplier/', "SELECT DISTINCT s.name AS v FROM reactors r JOIN suppliers s ON r.supplier_id = s.id ORDER BY 1"),
        ('/model/', "SELECT DISTINCT design_series AS v FROM reactors WHERE design_series IS NOT NULL AND design_series != '' ORDER BY 1"),
        ('/lineage/', "SELECT slug AS v FROM design_lineages WHERE slug IS NOT NULL ORDER BY 1"),
        ('/design/', "SELECT design_series AS v FROM design_series_info UNION SELECT design_series FROM design_series_specs ORDER BY 1"),
        ('/planned/', "SELECT DISTINCT project_name AS v FROM planned_reactors WHERE project_name IS NOT NULL ORDER BY 1"),
    ]
    for prefix, sql in groups:
        paths += [prefix + quote(str(r['v']), safe='') for r in query_db(sql)]
    urls = ''.join(f"<url><loc>{escape(base + p)}</loc></url>\n" for p in paths)
    body = ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n' + urls + '</urlset>\n')
    return app.response_class(body, mimetype='application/xml')


@app.errorhandler(404)
def not_found(e):
    if request.path.startswith('/api/'):
        return jsonify({'error': 'Not found', 'code': 404}), 404
    return render_template('error.html', code=404, heading='Page not found',
                           message="We couldn't find that page. It may have moved, or the address may be mistyped."), 404


@app.errorhandler(413)
def too_large(e):
    if request.path.startswith('/api/'):
        return jsonify({'error': 'Request too large', 'code': 413}), 413
    return render_template('error.html', code=413, heading='Request too large',
                           message="That request was larger than this site accepts."), 413


@app.errorhandler(500)
def server_error(e):
    if request.path.startswith('/api/'):
        return jsonify({'error': 'Server error', 'code': 500}), 500
    return render_template('error.html', code=500, heading='Something went wrong',
                           message="The page hit an error on our side. Please try again in a minute."), 500


# Light rate limit on /api/*: a fixed one-minute window per client IP, counted in this worker's
# memory (so the real ceiling is the limit x 2 workers x 3 machines). It is a brake on scrapers,
# not a quota: a homepage load makes about 18 API calls, and a 429 shows as
# "not found" on detail pages, so keep it generous. Loopback is exempt so local checks
# (site_consistency.py, tests) never trip it. API_RATE_LIMIT_PER_MIN=0 switches it off.
API_RATE_LIMIT_PER_MIN = int(os.environ.get('API_RATE_LIMIT_PER_MIN', '600'))
_api_window = {'minute': None, 'counts': {}}

def client_key():
    """Rate-limit key: the client IP from Fly's proxy; for IPv6, its /64 (one subscriber's block)."""
    import ipaddress
    ip = request.headers.get('Fly-Client-IP') or request.remote_addr or '?'
    try:
        addr = ipaddress.ip_address(ip.strip())
    except ValueError:
        return ip
    if addr.version == 6 and not addr.is_loopback:
        return str(ipaddress.ip_network(f"{addr}/64", strict=False))
    return str(addr)

@app.before_request
def api_rate_limit():
    if API_RATE_LIMIT_PER_MIN <= 0 or not request.path.startswith('/api/'):
        return None
    ip = client_key()
    if ip in ('127.0.0.1', '::1'):
        return None
    import time
    now = time.time()
    minute = int(now // 60)
    if _api_window['minute'] != minute:          # new window: drop every old count
        _api_window['minute'], _api_window['counts'] = minute, {}
    n = _api_window['counts'].get(ip, 0) + 1
    _api_window['counts'][ip] = n
    if n > API_RATE_LIMIT_PER_MIN:
        return (jsonify({'error': 'Rate limit exceeded; try again in a minute', 'code': 429}), 429,
                {'Retry-After': str(60 - int(now) % 60)})
    return None


# Detail pages render in the browser from /api/... calls, so without this check an unknown name got
# a 200 and an empty page (soft 404). Each query mirrors the lookup its page's API uses, so a page
# 404s exactly when its data call would. scripts/site_consistency.py checks both directions.
PAGE_LOOKUPS = {
    'reactor': "SELECT 1 FROM reactors WHERE id = ? LIMIT 1",
    'plant': "SELECT 1 FROM reactors WHERE plant_name = ? LIMIT 1",
    'country': "SELECT 1 FROM reactors r JOIN countries c ON r.country_id = c.id WHERE LOWER(c.name) = LOWER(?) LIMIT 1",
    'owner': "SELECT 1 FROM reactors WHERE owner COLLATE NOCASE = ? LIMIT 1",
    'technology': "SELECT 1 FROM technologies WHERE UPPER(code) = UPPER(?) LIMIT 1",
    'status': "SELECT 1 FROM reactors WHERE status = ? LIMIT 1",
    'supplier': "SELECT 1 FROM suppliers WHERE LOWER(name) = LOWER(?) LIMIT 1",
    'model': ("SELECT 1 FROM models WHERE LOWER(name) = LOWER(?1) "
              "UNION ALL SELECT 1 FROM reactors WHERE LOWER(design_series) = LOWER(?1) LIMIT 1"),
    'lineage': "SELECT 1 FROM design_lineages WHERE slug = ? LIMIT 1",
    'planned': "SELECT 1 FROM planned_reactors WHERE project_name = ? LIMIT 1",
    'design': ("SELECT 1 FROM design_series_info WHERE design_series = ?1 "
               "UNION ALL SELECT 1 FROM design_series_specs WHERE design_series = ?1 LIMIT 1"),
}

def require_found(kind, value):
    """Branded 404 (errorhandler above) when a detail page's subject does not exist."""
    try:
        found = query_db(PAGE_LOOKUPS[kind], (value,))
    except OverflowError:          # an id too big for SQLite cannot exist
        found = None
    if not found:
        explained = explain_missing(kind, value)
        abort(explained if explained is not None else 404)


def explain_missing(kind, value):
    """A 404 that says why there is no page, for subjects the site itself links to: countries and
    designs that appear only in planned projects, and lineage series with no reactors.
    Wording is factual and neutral: REG takes no position on whether nuclear power is good or bad.
    Returns a 404 response, or None for the plain branded 404."""
    from urllib.parse import quote
    def page(heading, message, related):
        return app.make_response((render_template('error.html', code=404, eyebrow='No dedicated page',
                                                  heading=heading, message=message, related=related), 404))
    def planned_links(rows):
        return [{'url': '/planned/' + quote(r['project_name'], safe=''), 'label': r['project_name'],
                 'note': f"{r['units']} unit{'s' if r['units'] != 1 else ''} "
                         + ('listed, construction cancelled' if r['cancelled'] else 'planned')} for r in rows]
    if kind == 'country':
        rows = query_db("""SELECT p.project_name, COUNT(*) AS units, MIN(c.name) AS country,
                                  MAX(CAST(p.expected_online AS TEXT) = 'Cancelled') AS cancelled
                           FROM planned_reactors p JOIN countries c ON p.country_id = c.id
                           WHERE LOWER(c.name) = LOWER(?) GROUP BY p.project_name ORDER BY p.project_name""", (value,))
        if rows:
            name = rows[0]['country']
            return page(f"Nuclear power in {name}",
                        f"This database has no reactors in {name}: none operating, under construction or shut down, "
                        f"so there is no country page. It does track {len(rows)} planned "
                        f"project{'s' if len(rows) != 1 else ''} there.", planned_links(rows))
    if kind == 'model':
        rows = query_db("""SELECT project_name, COUNT(*) AS units,
                                  MAX(CAST(expected_online AS TEXT) = 'Cancelled') AS cancelled FROM planned_reactors
                           WHERE LOWER(model) = LOWER(?) GROUP BY project_name ORDER BY project_name""", (value,))
        if rows:
            return page(f"Planned design: {value}",
                        f"This database has no design page under the name \u201c{value}\u201d. Planned projects "
                        f"name their design as announced, which can differ from the model names of built "
                        f"reactors. These planned projects list it.",
                        planned_links(rows))
        rows = query_db("""SELECT d.design_series, l.slug, l.name FROM design_series_info d
                           LEFT JOIN design_lineages l ON d.lineage_id = l.id
                           WHERE LOWER(d.design_series) = LOWER(?)""", (value,))
        if rows:
            r = rows[0]
            related = ([{'url': '/lineage/' + quote(r['slug'], safe=''), 'label': f"{r['name']} design lineage",
                         'note': 'where this series appears'}] if r['slug'] else [])
            return page(f"{r['design_series']} design series",
                        f"No reactor of the {r['design_series']} series is in this database, "
                        f"so there is no design page for it.", related)
    return None


def lineage_counts():
    """Design-family and series counts shown as text on the homepage and /lineages.

    series = distinct reactors.design_series with at least one reactor (classified or not);
    unclassified = reactors whose design_series has no design_series_info row.
    """
    row = query_db("""
        SELECT (SELECT COUNT(DISTINCT dsi.lineage_id) FROM design_series_info dsi
                JOIN reactors r ON r.design_series = dsi.design_series) AS families,
               (SELECT COUNT(DISTINCT design_series) FROM reactors
                WHERE design_series IS NOT NULL AND design_series != '') AS series,
               (SELECT MIN(dsi.first_commercial_year) FROM design_series_info dsi
                JOIN reactors r ON r.design_series = dsi.design_series) AS first_year
    """)[0]
    row['span_years'] = datetime.now().year - row['first_year'] if row['first_year'] else None
    return row


@app.route('/')
def home():
    """Front page: map, fleet facts and what's new (data from /api/front)."""
    return render_template('home.html', updated=last_updated_day(), year=datetime.now().year)

@app.route('/explore')
def explore():
    """Table builder: choose countries, filters and variables (data from /api/explore)."""
    return render_template('explore.html', updated=last_updated_day())

@app.route('/dashboard')
def dashboard():
    """The previous homepage dashboard and table (no longer linked; kept while the new pages settle)."""
    return render_template('index.html', lineage=lineage_counts())


# =============================================================================
# FRONT PAGE AND COUNTRY FLEET DATA
# =============================================================================
# Everything the front page and country pages show comes from this one payload, built with
# the shared fleet rules above, so the map, the fact sheets and the charts agree.
# Construction-time and the map's per-reactor status use the reactor rows ('r'); the year-by-year
# counts, capacity, age and capacity factor are computed here in SQL.

GENERATION_ESTIMATE_TWH = {2026: 2850}   # REG's median estimate for 2026, as in "2026 in nuclear"
FLEET_FIELDS = ['run', 'run_gw', 'build', 'build_gw', 'susp', 'susp_gw', 'closed', 'closed_gw', 'age',
                'a0', 'a10', 'a20', 'a30', 'a40', 'a50']
_front_cache = {}


def last_updated_day():
    """'6 December 2026': date of the latest applied migration."""
    try:
        row = query_db("SELECT MAX(applied_at) AS d FROM _migrations")
        if row and row[0]['d']:
            d = datetime.strptime(row[0]['d'][:10], '%Y-%m-%d')
            return f"{d.day} {d.strftime('%B %Y')}"
    except (sqlite3.Error, ValueError):
        pass
    return last_updated_label()


def fleet_by_year(year, plant=None):
    """{country: [FLEET_FIELDS...]} plus '_world', for the end of `year` (today for this year).
    With `plant`, only that plant's reactors, under the key '_plant'."""
    p = year_params(year)
    run, cap = OPERATING_IN_YEAR_SQL, CAPACITY_AT_YEAR_END_SQL
    bands = ', '.join(f"SUM(CASE WHEN {run} AND {AGE_AT_YEAR_END_SQL} >= {lo}"
                      + (f" AND {AGE_AT_YEAR_END_SQL} < {lo + 10}" if lo < 50 else '') + " THEN 1 ELSE 0 END)"
                      for lo in (0, 10, 20, 30, 40, 50))
    sql = f"""
        SELECT {{key}},
          SUM(CASE WHEN {run} THEN 1 ELSE 0 END),
          SUM(CASE WHEN {run} THEN {cap} ELSE 0 END),
          SUM(CASE WHEN {UNDER_CONSTRUCTION_IN_YEAR_SQL} THEN 1 ELSE 0 END),
          SUM(CASE WHEN {UNDER_CONSTRUCTION_IN_YEAR_SQL} THEN {cap} ELSE 0 END),
          SUM(CASE WHEN {SUSPENDED_IN_YEAR_SQL} THEN 1 ELSE 0 END),
          SUM(CASE WHEN {SUSPENDED_IN_YEAR_SQL} THEN {cap} ELSE 0 END),
          SUM(CASE WHEN {CLOSED_BY_YEAR_SQL} THEN 1 ELSE 0 END),
          SUM(CASE WHEN {CLOSED_BY_YEAR_SQL} THEN {cap} ELSE 0 END),
          SUM(CASE WHEN {run} THEN {AGE_AT_YEAR_END_SQL} * {cap} END)
            / SUM(CASE WHEN {run} AND {AGE_AT_YEAR_END_SQL} IS NOT NULL THEN {cap} END),
          {bands}
        FROM reactors r JOIN countries c ON c.id = r.country_id
    """
    out = {}
    groups = (("c.name", " GROUP BY c.name"), ("'_world'", ""))
    if plant is not None:
        sql += " WHERE r.plant_name = :plant"
        p['plant'] = plant
        groups = (("'_plant'", ""),)
    for key, group in groups:
        conn = get_db()
        rows = conn.execute(sql.format(key=key) + group, p).fetchall()
        conn.close()
        for row in rows:
            v = list(row[1:])
            if not any(v[:8]):
                continue
            for i in (1, 3, 5, 7):
                v[i] = round((v[i] or 0) / 1000.0, 2)
            v[8] = round(v[8], 2) if v[8] is not None else None
            out[row[0]] = v
    return out


def fleet_capacity_factor():
    """Return (cf, cf_active) dicts of {country: {year: CF %}} and '_world', capacity-weighted.
    `cf` includes sourced 0-GWh idle years (IAEA PRIS convention); `cf_active` includes only
    reactor-years with electricity_gwh > 0 (units that generated)."""
    out, out_active = {}, {}
    for extra, target in (("", out), ("AND g.electricity_gwh > 0", out_active)):
        for key, group in (("c.name", "c.name, g.year"), ("'_world'", "g.year")):
            for row in query_db(f"""
                SELECT {key} AS k, g.year AS y, ROUND({CAPACITY_FACTOR_WEIGHTED_SQL}, 1) AS cf
                FROM generation_annual g JOIN reactors r ON r.id = g.reactor_id
                JOIN countries c ON c.id = r.country_id
                WHERE g.electricity_gwh IS NOT NULL {extra}
                GROUP BY {group}"""):
                if row['cf'] is not None:
                    target.setdefault(row['k'], {})[row['y']] = row['cf']
    return out, out_active


def country_generation():
    """{country: {'twh': {year: TWh}, 'share': {year: %}}} from external_series (country totals rule)."""
    names = {r['code']: r['name'] for r in query_db("SELECT name, code FROM countries")}
    names['WLD'] = '_world'
    rows = query_db("""SELECT series, country_code, year, value FROM external_series
                       WHERE series IN ('nuclear_generation_twh', 'electricity_generation_twh')""")
    tot, out = {}, {}
    for r in rows:
        if r['country_code'] in names and r['value'] is not None:
            tot.setdefault((names[r['country_code']], r['year']), {})[r['series']] = r['value']
    for (k, y), v in tot.items():
        nuc = v.get('nuclear_generation_twh')
        if nuc is None:
            continue
        o = out.setdefault(k, {'twh': {}, 'share': {}})
        o['twh'][y] = round(nuc, 1)
        if v.get('electricity_generation_twh'):
            o['share'][y] = round(nuc / v['electricity_generation_twh'] * 100, 1)
    return out


def front_events(year):
    """This year's milestones, newest first: construction starts, grid connections, commercial
    operation, permanent shutdowns and suspensions."""
    ev = []
    kinds = [('construction', 'construction_start'), ('grid', 'grid_connection'),
             ('commercial', 'commercial_operation'), ('shutdown', 'permanent_shutdown'),
             ('suspended', 'suspended_since')]
    for kind, col in kinds:
        for r in query_db(f"""SELECT r.id, r.plant_name AS plant, r.unit_number AS unit, c.name AS country,
                                     r.{col} AS date, r.net_capacity_mw AS mw
                              FROM reactors r JOIN countries c ON c.id = r.country_id
                              WHERE r.{col} >= ? AND r.{col} <= DATE('now')""", (f'{year}-01-01',)):
            r['kind'] = kind
            ev.append(r)
    ev.sort(key=lambda e: (e['date'], e['id']), reverse=True)
    return ev


def front_payload():
    if 'front' in _front_cache:
        return _front_cache['front']
    this_year = datetime.now().year
    status_code = {'Operational': 'O', 'Shutdown': 'X', 'Under Construction': 'U', 'Suspended': 'S'}
    cols = ['id', 'plant', 'unit', 'country', 'lat', 'lon', 'mw', 's', 'start', 'grid', 'shut', 'susp', 'cs',
            'tech', 'series']
    rows = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name AS country, r.latitude, r.longitude,
               r.net_capacity_mw, r.status, COALESCE(r.commercial_operation, r.grid_connection) AS start,
               r.grid_connection, r.permanent_shutdown, r.suspended_since, r.construction_start,
               t.code AS tech, r.design_series
        FROM reactors r JOIN countries c ON c.id = r.country_id
        LEFT JOIN technologies t ON t.id = r.technology_id ORDER BY r.id""")
    r_rows = [[x['id'], x['plant_name'], x['unit_number'] or '', x['country'], x['latitude'], x['longitude'],
               x['net_capacity_mw'], status_code.get(x['status'], 'X'), x['start'], x['grid_connection'],
               x['permanent_shutdown'], x['suspended_since'], x['construction_start'], x['tech'],
               x['design_series']] for x in rows]
    first = 1954
    fleet = {}
    for y in range(first, this_year + 1):
        for k, v in fleet_by_year(y).items():
            fleet.setdefault(k, {})[y] = v
    cf, cf_active = fleet_capacity_factor()
    gen = country_generation()
    perf = {}
    for k in set(cf) | set(gen):
        perf[k] = {'cf': cf.get(k, {}), 'cf_active': cf_active.get(k, {}),
                   'twh': gen.get(k, {}).get('twh', {}), 'share': gen.get(k, {}).get('share', {})}
    world = external_series('nuclear_generation_twh')
    cum_years = [y for y in world if y >= 1965]
    payload = {
        'cols': cols, 'r': r_rows, 'fields': FLEET_FIELDS, 'fleet': fleet, 'perf': perf,
        'events': front_events(this_year),
        'cum': {'from': 1965, 'to': max(cum_years), 'twh': round(sum(world[y] for y in cum_years), 2),
                'est': GENERATION_ESTIMATE_TWH.get(max(cum_years) + 1)},
        'year': this_year, 'updated': last_updated_day(),
    }
    _front_cache['front'] = payload
    return payload


EXPLORE_STATUS = {'Operational': 'Running', 'Under Construction': 'Under construction',
                  'Suspended': 'Suspended', 'Shutdown': 'Closed'}


def explore_payload():
    """One row per reactor with every variable the table builder offers. Design-series fields come
    from design_series_specs / design_series_info and are the same for every unit of a design."""
    if 'explore' in _front_cache:
        return _front_cache['explore']
    rows = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, co.name AS country, r.state_province, r.site_location,
               r.latitude, r.longitude, r.pris_id, r.status, t.code AS tech, m.name AS model, r.design_series,
               dl.name AS lineage, dsi.generation_label, dsi.predecessor, dsi.typical_capacity_mwe,
               r.containment_type, rd.cooling_type, s.name AS supplier, rd.constructor, rd.architect_engineer,
               rd.turbine_supplier, rd.pressure_vessel_manufacturer, r.decommissioning_company, r.owner, r.operator,
               r.thermal_capacity_mw, r.gross_capacity_mw, r.net_capacity_mw, r.reference_power_mw,
               r.construction_start, r.first_criticality, r.grid_connection, r.commercial_operation,
               r.suspended_since, r.permanent_shutdown, r.licensed_until, r.planned_retirement,
               r.planned_retirement_basis, r.expected_operation, r.commissioning_milestone, r.lifetime_load_factor,
               ds.fuel_type, ds.enrichment_pct, ds.average_burnup_mwd_per_t, ds.moderator, ds.coolant,
               ds.number_of_coolant_loops, ds.operating_pressure_bar, ds.inlet_temperature_c, ds.outlet_temperature_c,
               ds.core_height_m, ds.core_diameter_m, ds.number_of_fuel_assemblies, ds.fuel_assembly_type,
               ds.number_of_control_elements, ds.number_of_steam_generators, ds.number_of_turbines,
               ds.turbine_speed_rpm, ds.live_steam_pressure_bar, ds.low_pressure_sections,
               ROUND((JULIANDAY(r.grid_connection) - JULIANDAY(r.construction_start)) / 365.25, 1) AS build_years,
               CASE WHEN r.status IN ('Operational', 'Suspended') THEN ROUND({age}, 1) END AS age
        FROM reactors r JOIN countries co ON co.id = r.country_id
        LEFT JOIN technologies t ON t.id = r.technology_id LEFT JOIN models m ON m.id = r.model_id
        LEFT JOIN suppliers s ON s.id = r.supplier_id LEFT JOIN reactor_details rd ON rd.reactor_id = r.id
        LEFT JOIN design_series_info dsi ON dsi.design_series = r.design_series
        LEFT JOIN design_lineages dl ON dl.id = dsi.lineage_id
        LEFT JOIN design_series_specs ds ON ds.design_series = r.design_series
        ORDER BY co.name, r.plant_name, r.unit_number""".replace('{age}', AGE_SQL))
    perf = {x['id']: x for x in query_db(f"""
        SELECT r.id, ROUND({CAPACITY_FACTOR_WEIGHTED_SQL}, 1) AS cf_life,
               ROUND(SUM(g.electricity_gwh) / 1000.0, 1) AS twh_life
        FROM generation_annual g JOIN reactors r ON r.id = g.reactor_id GROUP BY r.id""")}
    last_year = query_db("SELECT MAX(year) AS y FROM generation_annual")[0]['y']
    last = {x['id']: x for x in query_db(f"""
        SELECT r.id, ROUND({CAPACITY_FACTOR_SQL}, 1) AS cf, ROUND(g.electricity_gwh, 0) AS gwh
        FROM generation_annual g JOIN reactors r ON r.id = g.reactor_id WHERE g.year = ?""", (last_year,))}
    chg = {x['reactor_id']: x for x in query_db("""
        SELECT reactor_id, COUNT(*) - 1 AS n,
               (SELECT c2.gross_capacity_mw FROM capacity_changes c2 WHERE c2.reactor_id = c1.reactor_id
                ORDER BY c2.effective_date LIMIT 1) AS orig
        FROM capacity_changes c1 GROUP BY reactor_id""")}
    out = []
    for r in rows:
        r['name'] = f"{r['plant_name']} {r['unit_number'] or ''}".strip()
        r['status'] = EXPLORE_STATUS.get(r['status'], r['status'])
        p, l, c = perf.get(r['id'], {}), last.get(r['id'], {}), chg.get(r['id'], {})
        r.update(cf_life=p.get('cf_life'), twh_life=p.get('twh_life'), cf_last=l.get('cf'), gwh_last=l.get('gwh'),
                 uprates=c.get('n') or None, orig_gross=c.get('orig'))
        out.append(r)
    cols = list(out[0].keys())
    payload = {'cols': cols, 'rows': [[r[k] for k in cols] for r in out], 'last_year': last_year,
               'updated': last_updated_day()}
    _front_cache['explore'] = payload
    return payload


@app.route('/api/explore')
def explore_data():
    """Data for the table builder at /explore."""
    resp = jsonify(explore_payload())
    resp.headers['Cache-Control'] = 'public, max-age=3600'
    return resp


@app.route('/api/front')
def front_data():
    """Data for the front page and country pages."""
    resp = jsonify(front_payload())
    resp.headers['Cache-Control'] = 'public, max-age=3600'
    return resp

@app.route('/sources')
def sources():
    """Data sources and methodology page."""
    return render_template('sources.html')

@app.route('/embed/map')
def embed_map():
    """Embeddable teaser map for the REG website (iframe). Public — inlines
    coordinate data server-side so no API key is exposed."""
    reactors = query_db("""
        SELECT r.plant_name, r.status, r.net_capacity_mw, r.latitude, r.longitude
        FROM reactors r
        WHERE r.latitude IS NOT NULL AND r.longitude IS NOT NULL
    """)
    rows = [[r['latitude'], r['longitude'], r['status'],
             r['net_capacity_mw'] or 0, r['plant_name']] for r in reactors]
    # Per-country hover stats, keyed by the DB country name baked into the
    # embed GeoJSON's properties.name (nuclear countries only)
    counts = query_db("""
        SELECT c.name AS country,
               SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) AS op,
               SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) AS uc
        FROM reactors r JOIN countries c ON r.country_id = c.id
        GROUP BY c.name
    """)
    country_stats = {r['country']: [r['op'], r['uc']] for r in counts}
    return render_template('embed_map.html', reactor_rows=rows,
                           country_stats=country_stats)

# =============================================================================
# READER CORRECTIONS
# Intake goes to a separate SQLite file, never to nuclear_reactors.db: the reactor DB is
# replaced from the image on every deploy (start.sh) and changes only through reviewed
# migrations. Fly runs 3 machines with one volume each, so each submission stays on the
# machine that received it (/data/submissions.db). scripts/review_submissions.py collects
# from every machine through the protected /admin/api endpoints (fly-force-instance-id).
# Accepted corrections are published from data/contributions.json in the repo, so the public
# page is the same on every machine and holds no email addresses.
# =============================================================================

SUBMISSIONS_DB_PATH = Path(os.environ.get('SUBMISSIONS_DB_PATH', BASE_DIR / 'submissions.db'))
CONTRIBUTIONS_PATH = BASE_DIR / 'data' / 'contributions.json'
SUBMIT_LIMIT, SUBMIT_WINDOW_S = 10, 3600   # per IP per machine; held in submissions.db so every
                                           # gunicorn worker on the machine shares one count

# Alert on new submissions. Off unless SUBMISSION_ALERT is set. 'log' writes one line per new
# submission to stderr, which Fly keeps in its logs (`flyctl logs | findstr submission-alert`).
# No email or name goes in the line. Other channels (email, webhook) can slot in here later.
SUBMISSION_ALERT = os.environ.get('SUBMISSION_ALERT', '').strip().lower()

def alert_new_submission(sub_id, page_url):
    if SUBMISSION_ALERT == 'log':
        print(f"[submission-alert] new correction {os.environ.get('FLY_MACHINE_ID', 'local')}:{sub_id} "
              f"page={page_url or '-'}", file=sys.stderr, flush=True)

def is_local_path(url):
    """True for a same-site path like /reactor/12. Rejects javascript:, off-site URLs, and the
    '//host', backslash and whitespace/control-character tricks browsers read as off-site."""
    return (isinstance(url, str) and url[:1] == '/' and url[1:2] != '/'
            and not any(ch == '\\' or ord(ch) <= 32 or ord(ch) == 127 for ch in url))

app.add_template_test(is_local_path, 'local_path')

def submissions_db():
    conn = sqlite3.connect(SUBMISSIONS_DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA secure_delete = ON")     # deleted/overwritten bytes are zeroed, not left in free pages
    conn.execute("""
        CREATE TABLE IF NOT EXISTS submissions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP,
            page_url TEXT, page_title TEXT,
            what TEXT NOT NULL,             -- what is wrong / missing
            proposed TEXT,                  -- the correct value
            source TEXT,                    -- where the correct value comes from
            name TEXT, email TEXT,
            credit_ok INTEGER DEFAULT 0,    -- may we publish the name?
            status TEXT DEFAULT 'new',      -- new / accepted / declined
            public_summary TEXT,            -- reviewer-written line for /contributions
            resolved_at TEXT
        )""")
    conn.execute("CREATE TABLE IF NOT EXISTS submit_log (ip TEXT NOT NULL, ts REAL NOT NULL)")
    conn.execute("CREATE INDEX IF NOT EXISTS submit_log_ip_ts ON submit_log (ip, ts)")
    return conn

def submit_allowed(conn, ip, now):
    """Count this IP's submissions in the window, across all workers; prune expired rows.
    BEGIN IMMEDIATE takes the write lock first, so two workers cannot both pass the check."""
    conn.execute("BEGIN IMMEDIATE")
    try:
        conn.execute("DELETE FROM submit_log WHERE ts < ?", (now - SUBMIT_WINDOW_S,))
        n = conn.execute("SELECT COUNT(*) FROM submit_log WHERE ip = ?", (ip,)).fetchone()[0]
        if n >= SUBMIT_LIMIT:
            conn.commit()
            return False
        conn.execute("INSERT INTO submit_log (ip, ts) VALUES (?, ?)", (ip, now))
        conn.commit()
        return True
    except Exception:
        conn.rollback()
        raise

@app.route('/api/corrections', methods=['POST'])
def submit_correction():
    import time
    data = request.get_json(silent=True) or request.form
    if not isinstance(data, dict):                # e.g. a JSON string or list
        return jsonify({'ok': False, 'error': 'Expected a form or a JSON object.'}), 400
    if data.get('website'):                       # honeypot: bots fill every field
        return jsonify({'ok': True})
    what = (data.get('what') or '').strip()
    if not what:
        return jsonify({'ok': False, 'error': 'Please describe what should change.'}), 400
    conn = submissions_db()
    try:
        return _store_submission(conn, data, what, client_key(), time.time())
    finally:
        conn.close()

def _store_submission(conn, data, what, ip, now):
    if not submit_allowed(conn, ip, now):
        return jsonify({'ok': False, 'error': 'Too many submissions — please try again later.'}), 429
    clip = lambda k, n: (data.get(k) or '').strip()[:n]
    page_url = clip('page_url', 500)
    if not is_local_path(page_url):     # the form sends location.pathname; anything else is dropped
        page_url = ''
    cur = conn.execute("""INSERT INTO submissions (page_url, page_title, what, proposed, source, name, email, credit_ok)
                    VALUES (?,?,?,?,?,?,?,?)""",
                 (page_url, clip('page_title', 300), what[:4000], clip('proposed', 2000),
                  clip('source', 2000), clip('name', 200), clip('email', 200),
                  1 if str(data.get('credit_ok')).lower() in ('1', 'true', 'on') else 0))
    conn.commit()
    alert_new_submission(cur.lastrowid, page_url)
    return jsonify({'ok': True})

def load_contributions():
    import json
    try:
        rows = json.loads(CONTRIBUTIONS_PATH.read_text(encoding='utf-8'))
    except (OSError, ValueError):
        return []
    return sorted(rows, key=lambda r: r.get('date', ''), reverse=True)

@app.route('/contributions')
def contributions():
    """Public log of accepted reader corrections (data/contributions.json)."""
    return render_template('contributions.html', rows=load_contributions())

def admin_authorized():
    """Bearer credential from the ADMIN_TOKEN Fly secret. Without the secret, admin routes 404."""
    import hmac
    expected = os.environ.get('ADMIN_TOKEN', '')
    got = request.headers.get('Authorization', '').removeprefix('Bearer ').strip()
    return bool(expected) and hmac.compare_digest(got, expected)

@app.route('/admin/api/submissions')
def admin_list_submissions():
    if not admin_authorized():
        return jsonify({'error': 'Not found', 'code': 404}), 404
    import time
    where = '' if request.args.get('status') == 'all' else "WHERE status = 'new'"
    conn = submissions_db()
    conn.execute("DELETE FROM submit_log WHERE ts < ?", (time.time() - SUBMIT_WINDOW_S,))
    conn.commit()
    rows = [dict(r) for r in conn.execute(f"SELECT * FROM submissions {where} ORDER BY id")]
    conn.close()
    return jsonify({'machine': os.environ.get('FLY_MACHINE_ID', 'local'), 'submissions': rows})

@app.route('/admin/api/submissions/<int:sub_id>', methods=['POST'])
def admin_resolve_submission(sub_id):
    if not admin_authorized():
        return jsonify({'error': 'Not found', 'code': 404}), 404
    data = request.get_json(silent=True) or {}
    status = data.get('status')
    if status not in ('accepted', 'declined', 'new'):
        return jsonify({'error': 'status must be accepted, declined or new'}), 400
    conn = submissions_db()
    n = conn.execute("""UPDATE submissions SET status = ?, public_summary = COALESCE(?, public_summary),
                        resolved_at = CASE WHEN ? = 'new' THEN NULL ELSE CURRENT_TIMESTAMP END WHERE id = ?""",
                     (status, data.get('public_summary'), status, sub_id)).rowcount
    conn.commit()
    conn.close()
    return jsonify({'machine': os.environ.get('FLY_MACHINE_ID', 'local'), 'updated': n})

@app.route('/admin/api/erase', methods=['POST'])
def admin_erase_submitter():
    """Clear the email column (and with "name": true, the name column and credit) on every row
    of this machine whose email matches. Limits: text the submitter typed into what/proposed/
    source is not touched; data/contributions.json (public credit) is separate; Fly volume
    snapshots and freed disk blocks can keep old copies until they expire or are overwritten."""
    if not admin_authorized():
        return jsonify({'error': 'Not found', 'code': 404}), 404
    data = request.get_json(silent=True)
    data = data if isinstance(data, dict) else {}
    email = str(data.get('email') or '').strip()[:200]     # stored emails are clipped to 200
    if '@' not in email:
        return jsonify({'error': 'email required'}), 400
    conn = submissions_db()
    sets = "email = NULL" + (", name = NULL, credit_ok = 0" if data.get('name') is True else "")
    n = conn.execute(f"UPDATE submissions SET {sets} WHERE LOWER(TRIM(email)) = LOWER(?)", (email,)).rowcount
    conn.commit()
    conn.close()
    return jsonify({'machine': os.environ.get('FLY_MACHINE_ID', 'local'), 'erased': n})

# =============================================================================
# FLEET-OVER-TIME RULES (shared by every history chart and headline number)
# =============================================================================

# A reactor counts as operating in year Y if it is operating at the END of Y (the IAEA
# year-end convention): it started (commercial operation, else grid connection) by then and
# had not been permanently shut down or suspended by then. Reactors that were idle for years
# and later restarted (e.g. Japan 2012-2015) count throughout, as IAEA counts them. With this rule the current-year count equals
# the number of reactors with status 'Operational'; scripts/site_consistency.py
# checks that and the other cross-chart agreements.
OPERATING_IN_YEAR_SQL = """
    COALESCE(r.commercial_operation, r.grid_connection) <= :year_end
    AND (r.permanent_shutdown IS NULL OR r.permanent_shutdown > :year_end)
    AND (r.suspended_since IS NULL OR r.suspended_since > :year_end)
"""
# Under construction at the end of Y: construction started, not yet operating, not abandoned.
UNDER_CONSTRUCTION_IN_YEAR_SQL = """
    r.construction_start <= :year_end
    AND (COALESCE(r.commercial_operation, r.grid_connection) IS NULL
         OR COALESCE(r.commercial_operation, r.grid_connection) > :year_end)
    AND (r.permanent_shutdown IS NULL OR r.permanent_shutdown > :year_end)
"""
# Net MW in effect at the end of Y: the current rating for the current year (so history
# charts end exactly on the stat cards); for past years the PRIS yearly net rating
# (reference_power_annual), else latest capacity_changes net value, else current rating.
CAPACITY_AT_YEAR_END_SQL = """
    CASE WHEN :year_end >= DATE('now') THEN r.net_capacity_mw ELSE
    COALESCE(
        (SELECT rpa.net_capacity_mw FROM reference_power_annual rpa
         WHERE rpa.reactor_id = r.id AND rpa.year = CAST(SUBSTR(:year_end, 1, 4) AS INTEGER)),
        (SELECT cc.net_capacity_mw FROM capacity_changes cc
         WHERE cc.reactor_id = r.id AND cc.effective_date <= :year_end
           AND cc.net_capacity_mw IS NOT NULL
         ORDER BY cc.effective_date DESC LIMIT 1),
        r.net_capacity_mw) END
"""
# Age is computed from first grid connection (IAEA PRIS convention), never read from the
# stored reactors.age_years column, which is not maintained (NULL for 34 newer units).
EXTERNAL_GENERATION_SOURCE = 'Ember and Energy Institute Statistical Review, via Our World in Data'


AGE_SQL = ("(CASE WHEN COALESCE(r.grid_connection, r.commercial_operation) <= DATE('now') THEN "
           "(JULIANDAY(COALESCE(r.permanent_shutdown, 'now')) - JULIANDAY(COALESCE(r.grid_connection, r.commercial_operation))) / 365.25 "
           "END)")  # NULL for reactors not yet connected, so averages skip them


# Fleet-over-time rules added for the front page and country pages (2026-12-15).
# Started: in operation at some point by the end of Y (same start as OPERATING_IN_YEAR_SQL).
STARTED_BY_YEAR_SQL = "COALESCE(r.commercial_operation, r.grid_connection) <= :year_end"
# Suspended at the end of Y: started, suspension date reached, not permanently shut down.
SUSPENDED_IN_YEAR_SQL = f"""
    {STARTED_BY_YEAR_SQL}
    AND r.suspended_since <= :year_end
    AND (r.permanent_shutdown IS NULL OR r.permanent_shutdown > :year_end OR r.status = 'Suspended')
"""
# Closed by the end of Y: permanently shut down after having operated (abandoned builds excluded).
CLOSED_BY_YEAR_SQL = f"""
    {STARTED_BY_YEAR_SQL}
    AND r.status = 'Shutdown' AND r.permanent_shutdown <= :year_end
"""
# Age at the end of Y (today for the current year), from first grid connection like AGE_SQL.
AGE_AT_YEAR_END_SQL = ("((JULIANDAY(MIN(:year_end, DATE('now'))) - "
                       "JULIANDAY(COALESCE(r.grid_connection, r.commercial_operation))) / 365.25)")
# Construction time: construction start (first concrete) to grid connection, pauses included.
CONSTRUCTION_YEARS_SQL = ("((JULIANDAY(r.grid_connection) - JULIANDAY(r.construction_start)) / 365.25)")

# Average age of a fleet is capacity-weighted (Madi, 2026-12-15): larger reactors count in
# proportion to their gross capacity, the same weighting as the fleet capacity factor.
AVG_AGE_OPERATING_SQL = (f"ROUND(SUM(CASE WHEN r.status = 'Operational' THEN {AGE_SQL} * r.net_capacity_mw END) / "
                         f"SUM(CASE WHEN r.status = 'Operational' AND {AGE_SQL} IS NOT NULL THEN r.net_capacity_mw END), 1)")


def year_params(year):
    return {'year_start': f'{year}-01-01', 'year_end': f'{year}-12-31'}


# Projection: a RANGE between two scenarios (Griffin, 2026-10-15), from today's value to
# PROJECTION_HORIZON_YEARS ahead. Neither is a forecast; the true path should fall between them.
#   Optimistic: every unit under construction enters service on schedule, and only closures driven
#     by a safety condition (planned_retirement_basis 'SAFETY_CONDITION') happen.
#     Schedule = its expected_operation year (sourced announcement, migration 032); paused units
#     (expected_status 'PAUSED') are left out; with no date, a year after a sister unit's date, else
#     construction start plus its country's median build time (construction start to grid) since 2010
#     (world median if the country has fewer than 3). Units already past that point enter next year.
#     Units building for more than PROJECTION_STALLED_YEARS without an announced date are left out.
#   Conservative: every scheduled closure happens (any sourced basis in CLOSURE_BASES_CONSERVATIVE),
#     and only units well into commissioning (commissioning_milestone in CONSERVATIVE_MILESTONES:
#     hot tests done, fuel loaded, critical or connected; hot tests added by Griffin 2026-10-15)
#     are added, at their announced year (next year if none or passed).
# A closure dated year Y removes the unit from Y's point (year-end convention); closures dated this
# year show from next year, so the current-year point always equals the stat cards.
PROJECTION_STALLED_YEARS = 12
PROJECTION_HORIZON_YEARS = 4
CONSERVATIVE_MILESTONES = ('GRID', 'CRITICALITY', 'FUEL_LOAD', 'HOT_TESTS')
CLOSURE_BASES_OPTIMISTIC = ('SAFETY_CONDITION',)
CLOSURE_BASES_CONSERVATIVE = ('SAFETY_CONDITION', 'LAW_POLICY', 'OWNER_DECISION')
PROJECTION_METHOD = ('Shaded range. Top: every reactor under construction starts on schedule and only closures '
                     'forced by safety or deterioration happen. Bottom: every scheduled closure happens and only '
                     'reactors that have finished hot testing or are further along are added. Reactors not yet under construction '
                     'are not included.')


def fleet_projection():
    """Future fleet range: years [{year, operational, capacity_gw, operational_low, capacity_gw_low}].

    operational / capacity_gw are the optimistic path (kept under the old keys); *_low the conservative path.
    """
    import statistics
    cols = {r['name'] for r in query_db("PRAGMA table_info(reactors)")}
    has_basis = 'planned_retirement_basis' in cols
    has_milestone = 'commissioning_milestone' in cols
    now = datetime.now()
    now_y = now.year + (now.timetuple().tm_yday - 1) / 365.25
    frac = lambda d: int(d[:4]) + (datetime.strptime(d[:10], '%Y-%m-%d').timetuple().tm_yday - 1) / 365.25
    built = query_db("""SELECT country_id, construction_start, grid_connection FROM reactors
                        WHERE grid_connection >= '2010-01-01' AND construction_start IS NOT NULL""")
    by_country = {}
    for r in built:
        by_country.setdefault(r['country_id'], []).append(frac(r['grid_connection']) - frac(r['construction_start']))
    world = statistics.median(v for vs in by_country.values() for v in vs)
    median = {k: statistics.median(v) for k, v in by_country.items() if len(v) >= 3}

    end_year = now.year + PROJECTION_HORIZON_YEARS
    changes = {'high': {}, 'low': {}}   # scenario -> year -> [dn, dmw]
    units = {'high': [], 'low': []}     # (year, name, +/-MW) for the review page / API readers

    def add(scn, year, name, mw):
        if year > end_year:
            return
        c = changes[scn].setdefault(year, [0, 0])
        c[0] += 1 if mw >= 0 else -1
        c[1] += mw
        units[scn].append((year, name, mw))

    stalled = []
    # A unit with no announced date follows its site's latest announced sibling by a year
    # (e.g. Hinkley Point C 2 after unit 1), rather than borrowing a median that puts it first.
    sibling = {}
    for r in query_db("""SELECT plant_name, MAX(CAST(substr(expected_operation, 1, 4) AS INTEGER)) AS y
                         FROM reactors WHERE status = 'Under Construction' AND expected_operation IS NOT NULL
                         GROUP BY plant_name"""):
        sibling[r['plant_name']] = r['y']
    milestone_col = 'commissioning_milestone' if has_milestone else 'NULL'
    for r in query_db(f"""SELECT plant_name, plant_name || ' ' || unit_number AS name, country_id, construction_start,
                                 COALESCE(expected_operation, grid_connection, commercial_operation) AS announced,
                                 expected_status, net_capacity_mw, {milestone_col} AS milestone
                          FROM reactors WHERE status = 'Under Construction'"""):
        mw = r['net_capacity_mw'] or 0
        if r['milestone'] in CONSERVATIVE_MILESTONES:
            add('low', max(int(r['announced'][:4]) if r['announced'] else 0, now.year + 1), r['name'], mw)
        if r['expected_status'] == 'PAUSED':
            stalled.append(r['name'])
            continue
        if r['announced']:
            year = max(int(r['announced'][:4]), now.year + 1)
        elif not r['construction_start']:
            stalled.append(r['name'])
            continue
        elif now_y - frac(r['construction_start']) > PROJECTION_STALLED_YEARS:
            stalled.append(r['name'])
            continue
        elif r['plant_name'] in sibling:
            year = max(sibling[r['plant_name']] + 1, now.year + 1)
        else:
            year = max(int(frac(r['construction_start']) + median.get(r['country_id'], world)), now.year + 1)
        add('high', year, r['name'], mw)

    p = year_params(now.year)
    if has_basis:
        # Closures apply only to reactors in today's operating count, dated after this year.
        for r in query_db(f"""SELECT r.plant_name || ' ' || r.unit_number AS name, r.planned_retirement AS d,
                                     r.planned_retirement_basis AS basis, {CAPACITY_AT_YEAR_END_SQL} AS mw
                              FROM reactors r WHERE {OPERATING_IN_YEAR_SQL}
                                AND r.planned_retirement IS NOT NULL AND r.planned_retirement_basis IS NOT NULL""", p):
            year = int(str(r['d'])[:4])
            if year <= now.year:
                continue
            if r['basis'] in CLOSURE_BASES_OPTIMISTIC:
                add('high', year, r['name'], -(r['mw'] or 0))
            if r['basis'] in CLOSURE_BASES_CONSERVATIVE:
                add('low', year, r['name'], -(r['mw'] or 0))

    base = query_db(f"""SELECT COUNT(*) AS n, COALESCE(SUM({CAPACITY_AT_YEAR_END_SQL}), 0) AS mw
                        FROM reactors r WHERE {OPERATING_IN_YEAR_SQL}""", p)[0]
    n_hi = n_lo = base['n']
    mw_hi = mw_lo = base['mw']
    out = [{'year': now.year, 'operational': n_hi, 'capacity_gw': round(mw_hi / 1000, 1),
            'operational_low': n_lo, 'capacity_gw_low': round(mw_lo / 1000, 1)}]
    for y in range(now.year + 1, end_year + 1):
        dn, dmw = changes['high'].get(y, (0, 0))
        n_hi, mw_hi = n_hi + dn, mw_hi + dmw
        dn, dmw = changes['low'].get(y, (0, 0))
        n_lo, mw_lo = n_lo + dn, mw_lo + dmw
        out.append({'year': y, 'operational': n_hi, 'capacity_gw': round(mw_hi / 1000, 1),
                    'operational_low': n_lo, 'capacity_gw_low': round(mw_lo / 1000, 1)})
    return {'years': out, 'method': PROJECTION_METHOD, 'has_range': has_basis and has_milestone,
            'units': {k: sorted(v) for k, v in units.items()}, 'left_out_long_delayed': stalled}


def safe_fleet_projection():
    """The projection is an extra; a bad row must never take down the history endpoints."""
    try:
        return fleet_projection()
    except Exception as e:  # noqa: BLE001
        app.logger.warning('fleet_projection failed: %s', e)
        return None


def external_series(series, country_code='WLD'):
    """Published series stored in external_series (migration 029), as {year: value}."""
    return {r['year']: r['value'] for r in query_db(
        "SELECT year, value FROM external_series WHERE series = ? AND country_code = ? ORDER BY year",
        (series, country_code))}


# =============================================================================
# FREE TIER API ENDPOINTS
# =============================================================================

@app.route('/api/stats')
@require_api_key('free')
def global_stats():
    """Global nuclear statistics (homepage stat cards)."""
    stats = query_db(f"""
        SELECT
            COUNT(*) as total_reactors,
            SUM(CASE WHEN status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            SUM(CASE WHEN status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            ROUND(SUM(CASE WHEN status = 'Operational' THEN net_capacity_mw ELSE 0 END) / 1000, 1) as operational_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age,
            COUNT(DISTINCT CASE WHEN status = 'Operational' THEN country_id END) as operating_countries,
            COUNT(DISTINCT CASE WHEN status IN ('Operational', 'Under Construction') THEN country_id END)
                as active_countries
        FROM reactors r
    """)[0]

    # Latest world generation from the published series, not a scaled-up sum of
    # generation_annual rows (incomplete for recent years).
    world_gen = external_series('nuclear_generation_twh')
    generation_info = {}
    if world_gen:
        year = max(world_gen)
        generation_info = {
            'year': year,
            'twh': round(world_gen[year], 1),
            'source': EXTERNAL_GENERATION_SOURCE,
        }

    return jsonify({
        'global_statistics': {
            'total_reactors': stats['total_reactors'],
            'operational': {
                'count': stats['operational'],
                'capacity_gw': stats['operational_gw'],
                'capacity_basis': 'net'
            },
            'under_construction': stats['under_construction'],
            'suspended': stats['suspended'],
            'permanently_shutdown': stats['shutdown'],
            'average_fleet_age_years': stats['avg_age'],
            'average_age_basis': 'years since first grid connection (commercial operation if none)',
            'operating_countries': stats['operating_countries'],
            'generation': generation_info
        },
        'data_coverage': {
            'countries': stats['active_countries'],
            'generation_years': '1954-2025',
            'last_updated': last_updated_label()
        }
    })

@app.route('/api/countries')
@require_api_key('free')
def list_countries():
    """List all countries with reactors."""
    countries = query_db("""
        SELECT
            c.name,
            c.code as iso_code,
            COUNT(CASE WHEN r.status = 'Operational' THEN 1 END) as operational,
            COUNT(CASE WHEN r.status = 'Under Construction' THEN 1 END) as under_construction,
            COUNT(CASE WHEN r.status IN ('Shutdown', 'Suspended') THEN 1 END) as former_units,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw
        FROM countries c
        LEFT JOIN reactors r ON c.id = r.country_id
        GROUP BY c.name, c.code
        HAVING operational > 0 OR under_construction > 0
        ORDER BY operational DESC
    """)
    return jsonify({'countries': countries, 'count': len(countries)})

@app.route('/api/countries/<country>/summary')
@require_api_key('free')
def country_summary(country):
    """Country summary statistics."""
    stats = query_db(f"""
        SELECT
            c.name as country,
            COUNT(*) as total_reactors,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000, 1) as capacity_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age
        FROM reactors r
        JOIN countries c ON r.country_id = c.id
        WHERE LOWER(c.name) = LOWER(?)
        GROUP BY c.name
    """, (country,))

    if not stats:
        return jsonify({'error': f'Country not found: {country}'}), 404
    return jsonify(stats[0])

@app.route('/api/countries/<country>/detail')
@require_api_key('free')
def country_detail(country):
    """Detailed country page data: fleet info, generation history, reactor list, tech mix."""
    # Country summary stats
    stats = query_db(f"""
        SELECT
            c.name as country,
            COUNT(*) as total_reactors,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Long-term Shutdown' THEN 1 ELSE 0 END) as long_term_shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age
        FROM reactors r
        JOIN countries c ON r.country_id = c.id
        WHERE LOWER(c.name) = LOWER(?)
        GROUP BY c.name
    """, (country,))

    if not stats:
        return jsonify({'error': f'Country not found: {country}'}), 404

    # Generation history: sum by year across all reactors in this country
    generation_history = query_db("""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        JOIN countries c ON r.country_id = c.id
        WHERE LOWER(c.name) = LOWER(?)
        GROUP BY g.year
        ORDER BY g.year
    """, (country,))

    # All reactors for this country
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, t.code as technology,
               r.gross_capacity_mw, r.status, r.commercial_operation,
               r.latitude, r.longitude
        FROM reactors r
        JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE LOWER(c.name) = LOWER(?)
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            r.plant_name, r.unit_number
    """, (country,))

    # Technology mix (all statuses)
    technology_mix = query_db("""
        SELECT t.code as technology, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE LOWER(c.name) = LOWER(?)
        GROUP BY t.code
        ORDER BY count DESC
    """, (country,))

    description = get_entity_description('country', country)

    return jsonify({
        'country': stats[0],
        'description': description,
        'generation_history': generation_history,
        'reactors': reactors,
        'technology_mix': technology_mix
    })

@app.route('/api/technologies')
@require_api_key('free')
def list_technologies():
    """List reactor technologies."""
    techs = query_db("""
        SELECT
            t.code,
            t.name as full_name,
            COUNT(CASE WHEN r.status = 'Operational' THEN 1 END) as operational,
            COUNT(*) as total,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000, 1) as capacity_gw
        FROM technologies t
        LEFT JOIN reactors r ON t.id = r.technology_id
        GROUP BY t.code, t.name
        ORDER BY capacity_gw DESC
    """)
    return jsonify({'technologies': techs, 'count': len(techs)})

@app.route('/api/reactors/age-distribution')
@require_api_key('free')
def age_distribution():
    """Operational reactor count by age bracket."""
    brackets = query_db(f"""
        SELECT
            CASE
                WHEN age < 10 THEN '0-9'
                WHEN age < 20 THEN '10-19'
                WHEN age < 30 THEN '20-29'
                WHEN age < 40 THEN '30-39'
                WHEN age < 50 THEN '40-49'
                ELSE '50+'
            END as bracket,
            COUNT(*) as count,
            ROUND(SUM(net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM (SELECT {AGE_SQL} AS age, r.net_capacity_mw FROM reactors r
              WHERE r.status = 'Operational')
        WHERE age IS NOT NULL
        GROUP BY bracket
        ORDER BY MIN(age)
    """)
    return jsonify({'brackets': brackets})


@app.route('/api/construction-map')
@require_api_key('free')
def construction_map():
    """Under-construction reactor sites for mapping."""
    all_uc = query_db("""
        SELECT r.plant_name, r.unit_number, c.name as country,
               t.code as technology, r.gross_capacity_mw, r.net_capacity_mw,
               r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.status = 'Under Construction'
        ORDER BY r.plant_name, r.unit_number
    """)
    reactors = [r for r in all_uc if r['latitude'] is not None and r['longitude'] is not None]
    unmapped = [f"{r['plant_name']}-{r['unit_number']}" for r in all_uc
                if r['latitude'] is None or r['longitude'] is None]

    # Group by site (plant_name)
    sites = {}
    for r in reactors:
        key = r['plant_name']
        if key not in sites:
            sites[key] = {
                'site_name': key,
                'country': r['country'],
                'latitude': r['latitude'],
                'longitude': r['longitude'],
                'reactors': [],
                'total_capacity_mw': 0
            }
        sites[key]['reactors'].append({
            'name': f"{r['plant_name']}-{r['unit_number']}",
            'technology': r['technology'],
            'capacity_mw': r['net_capacity_mw']
        })
        sites[key]['total_capacity_mw'] += r['net_capacity_mw'] or 0

    return jsonify({'sites': list(sites.values()), 'count': len(sites),
                    'units_total': len(all_uc), 'units_mapped': len(reactors),
                    'units_without_coordinates': unmapped})


@app.route('/api/reactors/count')
@require_api_key('free')
def reactor_counts():
    """Reactor counts by status."""
    counts = query_db("""
        SELECT status, COUNT(*) as count,
               ROUND(SUM(net_capacity_mw) / 1000, 1) as capacity_gw
        FROM reactors GROUP BY status ORDER BY count DESC
    """)
    return jsonify({'by_status': counts, 'total': sum(c['count'] for c in counts)})

# =============================================================================
# PAID TIER API ENDPOINTS
# =============================================================================

@app.route('/api/reactors')
@require_api_key('paid')
def list_reactors():
    """List reactors with pagination and filters."""
    page = request.args.get('page', 1, type=int)
    per_page = min(request.args.get('per_page', 50, type=int), 500)  # Increased limit to 500
    status = request.args.get('status')
    technology = request.args.get('technology')
    country = request.args.get('country')

    offset = (page - 1) * per_page

    where_clauses = []
    params = []

    if status:
        where_clauses.append("r.status = ?")
        params.append(status)
    if technology:
        where_clauses.append("t.code = ?")
        params.append(technology)
    if country:
        where_clauses.append("c.name = ?")
        params.append(country)

    where_sql = " WHERE " + " AND ".join(where_clauses) if where_clauses else ""

    count_sql = f"""
        SELECT COUNT(*) as total FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        {where_sql}
    """
    total = query_db(count_sql, params if params else None)[0]['total']

    sql = f"""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, r.gross_capacity_mw, r.net_capacity_mw, r.status,
               r.commercial_operation, r.permanent_shutdown, r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        {where_sql}
        ORDER BY c.name COLLATE NOCASE, r.plant_name, r.unit_number
        LIMIT ? OFFSET ?
    """
    params.extend([per_page, offset])
    reactors = query_db(sql, params)

    return jsonify({
        'reactors': reactors,
        'pagination': {'page': page, 'per_page': per_page, 'total': total, 'pages': (total + per_page - 1) // per_page}
    })

@app.route('/api/reactors/<int:reactor_id>')
@require_api_key('paid')
def get_reactor(reactor_id):
    """Get detailed information for a single reactor."""
    # decommissioning_company (data rule R2, migration 043): today's licensee of a shut-down unit,
    # usually a decommissioning company; owner/operator stay the operating-era companies.
    decom = reactor_column_sql('decommissioning_company')
    reactor = query_db(f"""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, t.name as technology_name,
               r.thermal_capacity_mw, r.gross_capacity_mw, r.net_capacity_mw,
               r.status, r.commercial_operation, r.permanent_shutdown,
               ROUND((CASE WHEN COALESCE(r.grid_connection, r.commercial_operation) <= DATE('now') THEN (JULIANDAY(COALESCE(r.permanent_shutdown, 'now')) - JULIANDAY(COALESCE(r.grid_connection, r.commercial_operation))) / 365.25 END), 2) as age_years,
               r.latitude, r.longitude,
               r.design_series, r.containment_type,
               m.name as model, s.name as supplier,
               r.owner, r.operator, {decom} as decommissioning_company,
               r.construction_start, r.first_criticality, r.grid_connection,
               r.expected_operation, r.expected_status, r.expected_source,
               dl.slug as lineage_slug, dl.name as lineage_name
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN models m ON r.model_id = m.id
        LEFT JOIN suppliers s ON r.supplier_id = s.id
        LEFT JOIN design_series_info dsi ON r.design_series = dsi.design_series
        LEFT JOIN design_lineages dl ON dsi.lineage_id = dl.id
        WHERE r.id = ?
    """, (reactor_id,))

    if not reactor:
        return jsonify({'error': 'Reactor not found'}), 404

    r = reactor[0]

    # Get generation history (calculate capacity factor using historical capacity)
    generation = query_db(f"""
        SELECT g.year, g.electricity_gwh,
               ROUND({CAPACITY_FACTOR_SQL}, 1) as capacity_factor,
               ROUND({EFFECTIVE_NET_CAPACITY}, 0) as effective_capacity_mw
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        WHERE g.reactor_id = ?
          AND r.net_capacity_mw > 0
        ORDER BY g.year DESC
    """, (reactor_id,))

    # Get lifetime stats (calculate avg capacity factor using historical capacity)
    lifetime_stats = query_db(f"""
        SELECT
            SUM(g.electricity_gwh) as total_gwh,
            AVG(g.electricity_gwh) as avg_annual_gwh,
            ROUND({CAPACITY_FACTOR_WEIGHTED_SQL}, 1) as avg_capacity_factor,
            MIN(g.year) as first_year,
            MAX(g.year) as last_year,
            COUNT(*) as years_operating
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        WHERE g.reactor_id = ?
          AND r.net_capacity_mw > 0
    """, (reactor_id,))[0]

    # Get yearly net rating history (IAEA PRIS Reference Unit Power by year).
    # PRIS keeps ratings for some units after our permanent_shutdown (R9 dates win), so stop at the shutdown year.
    net_capacity_history = query_db("""
        SELECT rpa.year, rpa.net_capacity_mw
        FROM reference_power_annual rpa
        JOIN reactors r ON r.id = rpa.reactor_id
        WHERE rpa.reactor_id = ?
          AND (r.permanent_shutdown IS NULL
               OR rpa.year <= CAST(SUBSTR(r.permanent_shutdown, 1, 4) AS INTEGER))
        ORDER BY rpa.year
    """, (reactor_id,))

    # Get capacity changes (uprates/derates) if any
    capacity_changes = query_db("""
        SELECT effective_date, gross_capacity_mw, net_capacity_mw,
               change_type, source, notes
        FROM capacity_changes
        WHERE reactor_id = ?
        ORDER BY effective_date
    """, (reactor_id,))

    # Get design series technical specs (table may not exist yet)
    design_specs = None
    if r.get('design_series'):
        try:
            specs = query_db("""
                SELECT * FROM design_series_specs WHERE design_series = ?
            """, (r['design_series'],))
            if specs:
                design_specs = specs[0]
        except Exception:
            pass

    # Get reactor-specific details. Supply-chain fields hold ONLY verified
    # values since migration 018 (unverified originals archived in
    # reactor_details_unverified_archive) — see constants_audit_2026-07.md.
    reactor_details = None
    try:
        details = query_db("""
            SELECT cooling_type, constructor, architect_engineer,
                   turbine_supplier, pressure_vessel_manufacturer
            FROM reactor_details WHERE reactor_id = ?
        """, (reactor_id,))
        if details:
            reactor_details = details[0]
    except Exception:
        pass

    response = {
        'reactor': r,
        'generation_history': generation,
        'lifetime_stats': {
            'total_generation_twh': round(lifetime_stats['total_gwh'] / 1000, 2) if lifetime_stats['total_gwh'] else None,
            'avg_annual_gwh': round(lifetime_stats['avg_annual_gwh'], 1) if lifetime_stats['avg_annual_gwh'] else None,
            'avg_capacity_factor': round(lifetime_stats['avg_capacity_factor'], 1) if lifetime_stats['avg_capacity_factor'] else None,
            'years_operating': lifetime_stats['years_operating'],
            'first_year': lifetime_stats['first_year'],
            'last_year': lifetime_stats['last_year']
        },
        'capacity_changes': capacity_changes,
        'net_capacity_history': net_capacity_history
    }
    if design_specs:
        response['design_specs'] = design_specs
    if reactor_details:
        response['reactor_details'] = reactor_details

    return jsonify(response)

@app.route('/reactor/<int:reactor_id>')
def reactor_detail_page(reactor_id):
    """Serve the reactor detail page."""
    require_found('reactor', reactor_id)
    r = query_db("""SELECT r.plant_name, r.unit_number, c.name AS country FROM reactors r
                    JOIN countries c ON c.id = r.country_id WHERE r.id = ?""", (reactor_id,))[0]
    return render_template('reactor_detail.html', reactor_id=reactor_id, plant_name=r['plant_name'],
                           unit=r['unit_number'] or '', country_name=r['country'], updated=last_updated_day())

@app.route('/plant/<plant_name>')
def plant_detail_page(plant_name):
    """Serve the plant detail page."""
    require_found('plant', plant_name)
    row = query_db("""SELECT c.name FROM reactors r JOIN countries c ON c.id = r.country_id
                      WHERE r.plant_name = ? LIMIT 1""", (plant_name,))
    return render_template('plant_detail.html', plant_name=plant_name,
                           country_name=row[0]['name'] if row else '', updated=last_updated_day())

@app.route('/api/plants/<plant_name>')
@require_api_key('free')
def plant_detail(plant_name):
    """Plant-level detail: all reactors at a plant, aggregate stats, combined generation."""
    # All reactors at this plant
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, t.name as technology_name,
               r.thermal_capacity_mw, r.gross_capacity_mw, r.net_capacity_mw,
               r.status, r.commercial_operation, r.permanent_shutdown,
               ROUND((CASE WHEN COALESCE(r.grid_connection, r.commercial_operation) <= DATE('now') THEN (JULIANDAY(COALESCE(r.permanent_shutdown, 'now')) - JULIANDAY(COALESCE(r.grid_connection, r.commercial_operation))) / 365.25 END), 2) as age_years,
               r.latitude, r.longitude, r.owner, r.operator,
               m.name as model, s.name as supplier, r.design_series, r.construction_start,
               r.grid_connection, r.suspended_since
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN models m ON r.model_id = m.id
        LEFT JOIN suppliers s ON r.supplier_id = s.id
        WHERE r.plant_name = ?
        ORDER BY CAST(r.unit_number AS INTEGER), r.unit_number
    """, (plant_name,))

    if not reactors:
        return jsonify({'error': f'Plant not found: {plant_name}'}), 404

    # Aggregate stats
    operational = [r for r in reactors if r['status'] == 'Operational']
    total_capacity = sum(r['net_capacity_mw'] or 0 for r in operational)

    # Per-reactor lifetime stats (generation totals per unit)
    reactor_ids = [r['id'] for r in reactors]
    placeholders = ','.join('?' * len(reactor_ids))
    unit_stats = query_db(f"""
        SELECT g.reactor_id,
               ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
               ROUND(AVG(g.electricity_gwh), 1) as avg_annual_gwh,
               ROUND({CAPACITY_FACTOR_WEIGHTED_SQL}, 1) as avg_capacity_factor,
               MIN(g.year) as first_year, MAX(g.year) as last_year,
               COUNT(*) as years_operating
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        WHERE g.reactor_id IN ({placeholders})
          AND r.net_capacity_mw > 0
        GROUP BY g.reactor_id
    """, reactor_ids)
    unit_stats_map = {s['reactor_id']: s for s in unit_stats}

    # Combined generation history (sum across all units by year)
    generation_history = query_db(f"""
        SELECT g.year,
               ROUND(SUM(g.electricity_gwh), 2) as total_gwh,
               COUNT(DISTINCT g.reactor_id) as units_reporting
        FROM generation_annual g
        WHERE g.reactor_id IN ({placeholders})
        GROUP BY g.year
        ORDER BY g.year
    """, reactor_ids)

    # Plant-level aggregate lifetime stats
    plant_total_gwh = sum(s.get('total_twh', 0) or 0 for s in unit_stats) * 1000
    plant_years = set()
    for h in generation_history:
        plant_years.add(h['year'])

    description = get_entity_description('plant', plant_name)

    # Get capacity changes for all reactors at this plant
    capacity_changes = query_db(f"""
        SELECT cc.reactor_id, r.unit_number, cc.effective_date,
               cc.gross_capacity_mw, cc.net_capacity_mw,
               cc.change_type, cc.notes
        FROM capacity_changes cc
        JOIN reactors r ON cc.reactor_id = r.id
        WHERE cc.reactor_id IN ({placeholders})
        ORDER BY r.unit_number, cc.effective_date
    """, reactor_ids)

    # Year-by-year fleet series and capacity factor, with the same rules as the front page
    series = {}
    for y in range(1954, datetime.now().year + 1):
        v = fleet_by_year(y, plant=plant_name).get('_plant')
        if v:
            series[y] = v
    cf_by_year = {r['year']: r['cf'] for r in query_db(f"""
        SELECT g.year, ROUND({CAPACITY_FACTOR_WEIGHTED_SQL}, 1) AS cf
        FROM generation_annual g JOIN reactors r ON r.id = g.reactor_id
        WHERE r.plant_name = ? AND g.electricity_gwh IS NOT NULL GROUP BY g.year""", (plant_name,))
        if r['cf'] is not None}

    return jsonify({
        'fields': FLEET_FIELDS, 'series': series, 'cf_by_year': cf_by_year,
        'plant': {
            'name': plant_name,
            'country': reactors[0]['country'],
            'total_units': len(reactors),
            'operational_units': len(operational),
            'total_capacity_mw': total_capacity,
            'latitude': reactors[0]['latitude'],
            'longitude': reactors[0]['longitude'],
        },
        'description': description,
        'reactors': [{
            **r,
            'lifetime_stats': unit_stats_map.get(r['id'], {})
        } for r in reactors],
        'generation_history': generation_history,
        'capacity_changes': capacity_changes,
        'plant_stats': {
            'total_generation_twh': round(plant_total_gwh / 1000, 2) if plant_total_gwh else None,
            'years_with_data': len(plant_years),
            'first_year': min(plant_years) if plant_years else None,
            'last_year': max(plant_years) if plant_years else None,
        }
    })

@app.route('/model/<path:model_name>')
def model_detail_page(model_name):
    """Serve the model detail page."""
    require_found('model', model_name)
    return render_template('model_detail.html', model_name=model_name)

@app.route('/api/models/<path:model_name>/detail')
@require_api_key('free')
def model_detail(model_name):
    """Detailed model page data: summary stats, generation history, reactor list, country breakdown.
    Falls back to design_series lookup if no exact model name match (for lineage tree links)."""
    # Try exact model name first
    stats = query_db(f"""
        SELECT
            m.name,
            t.code as technology_code,
            COUNT(r.id) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age
        FROM models m
        LEFT JOIN reactors r ON m.id = r.model_id
        LEFT JOIN technologies t ON m.technology_id = t.id
        WHERE LOWER(m.name) = LOWER(?)
        GROUP BY m.name, t.code
    """, (model_name,))

    # If model name matched, check if there's a broader design_series that includes
    # additional model variants (e.g., "W (2-loop)" + "W (2-loop) DRYAMB" both belong to "W 2-Loop")
    is_design_series = False
    if stats:
        ds_check = query_db("""
            SELECT r.design_series
            FROM reactors r
            JOIN models m ON r.model_id = m.id
            WHERE LOWER(m.name) = LOWER(?) AND r.design_series IS NOT NULL
            GROUP BY r.design_series
        """, (model_name,))
        if len(ds_check) == 1:
            design_series_name = ds_check[0]['design_series']
            ds_total = query_db("SELECT COUNT(*) as cnt FROM reactors WHERE LOWER(design_series) = LOWER(?)", (design_series_name,))
            if ds_total and ds_total[0]['cnt'] > stats[0]['total']:
                is_design_series = True
                model_name = design_series_name
                stats = query_db(f"""
                    SELECT
                        ? as name,
                        t.code as technology_code,
                        COUNT(*) as total,
                        SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
                        SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
                        SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
                        SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
                        ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
                        {AVG_AGE_OPERATING_SQL} as avg_age
                    FROM reactors r
                    LEFT JOIN technologies t ON r.technology_id = t.id
                    WHERE LOWER(r.design_series) = LOWER(?)
                    GROUP BY t.code
                """, (design_series_name, design_series_name))

    # If no model match, try design_series lookup (aggregates all model variants)
    if not is_design_series and not stats:
        ds_check = query_db("SELECT 1 FROM reactors WHERE LOWER(design_series) = LOWER(?) LIMIT 1", (model_name,))
        if not ds_check:
            return jsonify({'error': f'Model not found: {model_name}'}), 404
        is_design_series = True
        stats = query_db(f"""
            SELECT
                ? as name,
                t.code as technology_code,
                COUNT(*) as total,
                SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
                SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
                SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
                SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
                ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
                {AVG_AGE_OPERATING_SQL} as avg_age
            FROM reactors r
            LEFT JOIN technologies t ON r.technology_id = t.id
            WHERE LOWER(r.design_series) = LOWER(?)
            GROUP BY t.code
        """, (model_name, model_name))

    if not stats:
        return jsonify({'error': f'Model not found: {model_name}'}), 404

    # Build WHERE clause based on lookup type
    if is_design_series:
        where_clause = "LOWER(r.design_series) = LOWER(?)"
        where_param = model_name
    else:
        where_clause = "LOWER(m.name) = LOWER(?)"
        where_param = model_name

    # Generation history
    gen_join = "JOIN models m ON r.model_id = m.id" if not is_design_series else ""
    generation_history = query_db(f"""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        {gen_join}
        WHERE {where_clause}
        GROUP BY g.year
        ORDER BY g.year
    """, (where_param,))

    # All reactors
    reactors = query_db(f"""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, m.name as model,
               r.gross_capacity_mw, r.status, r.commercial_operation,
               r.permanent_shutdown, r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN models m ON r.model_id = m.id
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE {where_clause}
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """, (where_param,))

    # Country breakdown
    country_breakdown = query_db(f"""
        SELECT c.name as country, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        {"JOIN models m ON r.model_id = m.id" if not is_design_series else ""}
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE {where_clause}
        GROUP BY c.name
        ORDER BY count DESC
    """, (where_param,))

    # Lineage info — join through models for exact match, direct for design_series
    if is_design_series:
        lineage_info = query_db("""
            SELECT dl.slug as lineage_slug, dl.name as lineage_name
            FROM reactors r
            JOIN design_series_info dsi ON r.design_series = dsi.design_series
            JOIN design_lineages dl ON dsi.lineage_id = dl.id
            WHERE LOWER(r.design_series) = LOWER(?)
            LIMIT 1
        """, (model_name,))
    else:
        lineage_info = query_db("""
            SELECT dl.slug as lineage_slug, dl.name as lineage_name
            FROM reactors r
            JOIN models m ON r.model_id = m.id
            JOIN design_series_info dsi ON r.design_series = dsi.design_series
            JOIN design_lineages dl ON dsi.lineage_id = dl.id
            WHERE LOWER(m.name) = LOWER(?)
            LIMIT 1
        """, (model_name,))

    result = {
        'model': stats[0],
        'generation_history': generation_history,
        'reactors': reactors,
        'country_breakdown': country_breakdown
    }
    if lineage_info:
        result['lineage_slug'] = lineage_info[0]['lineage_slug']
        result['lineage_name'] = lineage_info[0]['lineage_name']

    # Design series
    if is_design_series:
        result['design_series'] = model_name
        # Use design_series_info description as fallback
        dsi_desc = query_db("SELECT description FROM design_series_info WHERE LOWER(design_series) = LOWER(?)", (model_name,))
        result['description'] = dsi_desc[0]['description'] if dsi_desc and dsi_desc[0]['description'] else None
        # List model variants under this series
        variants = query_db("""
            SELECT DISTINCT m.name FROM reactors r
            JOIN models m ON r.model_id = m.id
            WHERE LOWER(r.design_series) = LOWER(?)
            ORDER BY m.name
        """, (model_name,))
        result['model_variants'] = [v['name'] for v in variants]
    else:
        ds_info = query_db("""
            SELECT r.design_series
            FROM reactors r
            JOIN models m ON r.model_id = m.id
            WHERE LOWER(m.name) = LOWER(?) AND r.design_series IS NOT NULL
            LIMIT 1
        """, (model_name,))
        if ds_info:
            result['design_series'] = ds_info[0]['design_series']
        result['description'] = get_entity_description('model', model_name)

    return jsonify(result)

@app.route('/country/<country>')
def country_detail_page(country):
    """A country opens the front page with that country's panel selected (Madi, 2026-12-15:
    the panel is the country page)."""
    require_found('country', country)
    row = query_db("SELECT name FROM countries WHERE LOWER(name) = LOWER(?)", (country,))
    return render_template('home.html', updated=last_updated_day(), year=datetime.now().year,
                           country=row[0]['name'] if row else country)

@app.route('/technology/<tech_code>')
def technology_detail_page(tech_code):
    """Serve the technology detail page."""
    require_found('technology', tech_code)
    return render_template('technology_detail.html', tech_code=tech_code)

@app.route('/api/technologies/<tech_code>/detail')
@require_api_key('free')
def technology_detail(tech_code):
    """Detailed technology page data: fleet info, generation history, reactor list, country breakdown."""
    # Technology summary stats
    stats = query_db(f"""
        SELECT
            t.code,
            t.name as full_name,
            t.description,
            COUNT(r.id) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age
        FROM technologies t
        LEFT JOIN reactors r ON t.id = r.technology_id
        WHERE UPPER(t.code) = UPPER(?)
        GROUP BY t.code, t.name, t.description
    """, (tech_code,))

    if not stats:
        return jsonify({'error': f'Technology not found: {tech_code}'}), 404

    # Generation history: sum by year across all reactors with this technology
    generation_history = query_db("""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        JOIN technologies t ON r.technology_id = t.id
        WHERE UPPER(t.code) = UPPER(?)
        GROUP BY g.year
        ORDER BY g.year
    """, (tech_code,))

    # All reactors with this technology
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               r.gross_capacity_mw, r.status, r.commercial_operation,
               r.permanent_shutdown, r.latitude, r.longitude
        FROM reactors r
        JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE UPPER(t.code) = UPPER(?)
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """, (tech_code,))

    # Country breakdown: count = all statuses; operational / capacity_gw = operating units only.
    # Sorted by operating capacity (the chart is "Top 15 by Operating Capacity").
    country_breakdown = query_db("""
        SELECT c.name as country, COUNT(*) as count,
               SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
               ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw
        FROM reactors r
        JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE UPPER(t.code) = UPPER(?)
        GROUP BY c.name
        ORDER BY capacity_gw DESC, count DESC
    """, (tech_code,))

    return jsonify({
        'technology': stats[0],
        'generation_history': generation_history,
        'reactors': reactors,
        'country_breakdown': country_breakdown
    })

@app.route('/owner/<path:owner_name>')
def owner_detail_page(owner_name):
    """Serve the owner detail page."""
    require_found('owner', owner_name)
    return render_template('owner_detail.html', owner_name=owner_name)

@app.route('/api/owners/<path:owner_name>/detail')
@require_api_key('free')
def owner_detail(owner_name):
    """Detailed owner page data: summary stats, generation history, reactor list, country/technology breakdowns."""
    # Owner summary stats
    stats = query_db(f"""
        SELECT
            r.owner as name,
            COUNT(*) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            {AVG_AGE_OPERATING_SQL} as avg_age,
            COUNT(DISTINCT r.country_id) as countries
        FROM reactors r
        WHERE r.owner COLLATE NOCASE = ?
        GROUP BY r.owner
    """, (owner_name,))

    if not stats:
        return jsonify({'error': f'Owner not found: {owner_name}'}), 404

    # Generation history: sum by year across all reactors owned by this owner
    generation_history = query_db("""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        WHERE r.owner COLLATE NOCASE = ?
        GROUP BY g.year
        ORDER BY g.year
    """, (owner_name,))

    # All reactors owned by this owner
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, m.name as model_name,
               r.gross_capacity_mw, r.status, r.commercial_operation,
               r.permanent_shutdown, r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN models m ON r.model_id = m.id
        WHERE r.owner COLLATE NOCASE = ?
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """, (owner_name,))

    # Country breakdown
    country_breakdown = query_db("""
        SELECT c.name as country, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE r.owner COLLATE NOCASE = ?
        GROUP BY c.name
        ORDER BY count DESC
    """, (owner_name,))

    # Technology breakdown
    technology_breakdown = query_db("""
        SELECT t.code as technology, COUNT(*) as count
        FROM reactors r
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.owner COLLATE NOCASE = ?
        GROUP BY t.code
        ORDER BY count DESC
    """, (owner_name,))

    description = get_entity_description('owner', owner_name)

    return jsonify({
        'owner': stats[0],
        'description': description,
        'generation_history': generation_history,
        'reactors': reactors,
        'country_breakdown': country_breakdown,
        'technology_breakdown': technology_breakdown
    })

@app.route('/status/<status>')
def status_detail_page(status):
    """Serve the status detail page."""
    require_found('status', status)
    return render_template('status_detail.html', status_name=status)

@app.route('/api/statuses/<status>/detail')
@require_api_key('free')
def status_detail(status):
    """Detailed status page data: summary stats, generation history, reactor list, country/technology breakdowns."""
    # Status summary stats
    stats = query_db("""
        SELECT
            r.status,
            COUNT(*) as total_count,
            ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw,
            ROUND(AVG((CASE WHEN COALESCE(r.grid_connection, r.commercial_operation) <= DATE('now') THEN (JULIANDAY(COALESCE(r.permanent_shutdown, 'now')) - JULIANDAY(COALESCE(r.grid_connection, r.commercial_operation))) / 365.25 END)), 1) as avg_age,
            COUNT(DISTINCT r.country_id) as countries
        FROM reactors r
        WHERE r.status = ?
        GROUP BY r.status
    """, (status,))

    if not stats:
        return jsonify({'error': f'Status not found: {status}'}), 404

    # Generation history: sum by year across all reactors with this status
    generation_history = query_db("""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        WHERE r.status = ?
        GROUP BY g.year
        ORDER BY g.year
    """, (status,))

    # All reactors with this status
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, r.gross_capacity_mw, r.net_capacity_mw, r.status,
               r.commercial_operation, r.permanent_shutdown,
               r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.status = ?
        ORDER BY c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """, (status,))

    # Country breakdown
    country_breakdown = query_db("""
        SELECT c.name as country, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE r.status = ?
        GROUP BY c.name
        ORDER BY capacity_gw DESC, count DESC
    """, (status,))

    # Technology mix
    technology_mix = query_db("""
        SELECT t.code as technology, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.status = ?
        GROUP BY t.code
        ORDER BY count DESC
    """, (status,))

    description = get_entity_description('status', status)

    return jsonify({
        'status': stats[0],
        'description': description,
        'generation_history': generation_history,
        'reactors': reactors,
        'country_breakdown': country_breakdown,
        'technology_mix': technology_mix
    })

@app.route('/supplier/<supplier_name>')
def supplier_detail_page(supplier_name):
    """Serve the supplier detail page."""
    require_found('supplier', supplier_name)
    return render_template('supplier_detail.html', supplier_name=supplier_name)

@app.route('/api/suppliers/<supplier_name>/detail')
@require_api_key('free')
def supplier_detail(supplier_name):
    """Detailed supplier page data: summary, generation history, reactor list, country/technology breakdowns."""
    # Supplier summary stats
    stats = query_db(f"""
        SELECT
            s.name,
            COUNT(r.id) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            ROUND(COALESCE(SUM(r.net_capacity_mw), 0) / 1000.0, 1) as capacity_gw_all_statuses,
            {AVG_AGE_OPERATING_SQL} as avg_age
        FROM suppliers s
        LEFT JOIN reactors r ON s.id = r.supplier_id
        WHERE LOWER(s.name) = LOWER(?)
        GROUP BY s.name
    """, (supplier_name,))

    if not stats:
        return jsonify({'error': f'Supplier not found: {supplier_name}'}), 404

    # Generation history: sum by year across all reactors built by this supplier
    generation_history = query_db("""
        SELECT
            g.year,
            ROUND(SUM(g.electricity_gwh) / 1000.0, 2) as total_twh,
            COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        JOIN suppliers s ON r.supplier_id = s.id
        WHERE LOWER(s.name) = LOWER(?)
        GROUP BY g.year
        ORDER BY g.year
    """, (supplier_name,))

    # All reactors by this supplier
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, m.name as model_name,
               r.gross_capacity_mw, r.status, r.commercial_operation,
               r.permanent_shutdown, r.latitude, r.longitude
        FROM reactors r
        JOIN suppliers s ON r.supplier_id = s.id
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN models m ON r.model_id = m.id
        WHERE LOWER(s.name) = LOWER(?)
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """, (supplier_name,))

    # Country breakdown
    country_breakdown = query_db("""
        SELECT c.name as country, COUNT(*) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        JOIN suppliers s ON r.supplier_id = s.id
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE LOWER(s.name) = LOWER(?)
        GROUP BY c.name
        ORDER BY count DESC
    """, (supplier_name,))

    # Technology breakdown
    technology_breakdown = query_db("""
        SELECT t.code as technology, COUNT(*) as count
        FROM reactors r
        JOIN suppliers s ON r.supplier_id = s.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE LOWER(s.name) = LOWER(?)
        GROUP BY t.code
        ORDER BY count DESC
    """, (supplier_name,))

    description = get_entity_description('supplier', supplier_name)

    return jsonify({
        'supplier': stats[0],
        'description': description,
        'generation_history': generation_history,
        'reactors': reactors,
        'country_breakdown': country_breakdown,
        'technology_breakdown': technology_breakdown
    })

@app.route('/api/reactors/search')
@require_api_key('paid')
def search_reactors():
    """Search reactors by name."""
    query = request.args.get('q', '')
    if len(query) < 2:
        return jsonify({'error': 'Query must be at least 2 characters'}), 400

    results = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, r.gross_capacity_mw, r.net_capacity_mw, r.status,
               r.commercial_operation, r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.plant_name LIKE ?
        ORDER BY r.plant_name
    """, (f'%{query}%',))

    return jsonify({'query': query, 'results': results, 'count': len(results)})

@app.route('/api/query')
@require_api_key('paid')
def custom_query():
    """Custom analysis query."""
    technology = request.args.get('technology')
    country = request.args.get('country')
    start_year = request.args.get('start', type=int)
    end_year = request.args.get('end', type=int)

    if not all([technology, country, start_year, end_year]):
        return jsonify({'error': 'Required: technology, country, start, end'}), 400

    result = query_db("""
        SELECT
            AVG(g.electricity_gwh) as avg_annual_gwh,
            SUM(g.electricity_gwh) as total_gwh,
            COUNT(*) as data_points,
            COUNT(DISTINCT g.reactor_id) as reactor_count,
            MIN(g.year) as first_year,
            MAX(g.year) as last_year
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        JOIN technologies t ON r.technology_id = t.id
        JOIN countries c ON r.country_id = c.id
        WHERE t.code = ? AND c.name = ? AND g.year >= ? AND g.year <= ?
    """, (technology, country, start_year, end_year))

    if not result or not result[0]['avg_annual_gwh']:
        return jsonify({'error': 'No data found'}), 404

    r = result[0]
    return jsonify({
        'query': {'technology': technology, 'country': country, 'period': f'{start_year}-{end_year}'},
        'result': {
            'avg_annual_generation_gwh': round(r['avg_annual_gwh'], 2),
            'total_generation_twh': round(r['total_gwh'] / 1000, 2),
            'reactor_count': r['reactor_count'],
            'data_points': r['data_points']
        }
    })

@app.route('/api/planned')
@require_api_key('paid')
def planned_reactors():
    """Get planned reactors."""
    reactors = query_db("""
        SELECT p.project_name, p.unit_number, c.name as country,
               t.code as technology, p.model, p.gross_capacity_mw, p.net_capacity_mw,
               COALESCE(p.net_capacity_mw, p.gross_capacity_mw) as capacity_mw,
               CASE WHEN p.net_capacity_mw IS NOT NULL THEN 'net'
                    WHEN p.gross_capacity_mw IS NOT NULL THEN 'gross' END as capacity_basis,
               p.vendor, p.expected_online, p.likelihood
        FROM planned_reactors p
        LEFT JOIN countries c ON p.country_id = c.id
        LEFT JOIN technologies t ON p.technology_id = t.id
        ORDER BY p.expected_online
    """)
    return jsonify({'planned_reactors': reactors, 'count': len(reactors)})

@app.route('/planned/<project_name>')
def planned_detail_page(project_name):
    """Serve the planned plant detail page."""
    require_found('planned', project_name)
    return render_template('planned_detail.html', project_name=project_name)

@app.route('/api/planned/<project_name>')
@require_api_key('free')
def planned_detail(project_name):
    """Planned plant detail: all planned units at a project, milestones, nearby plants."""
    units = query_db("""
        SELECT p.id, p.project_name, p.unit_number, c.name as country,
               t.code as technology, p.model, p.gross_capacity_mw, p.net_capacity_mw,
               p.thermal_capacity_mw, p.vendor, p.vendor_country, p.is_export,
               p.expected_construction_start, p.expected_online,
               p.likelihood, p.likelihood_rating, p.status, p.notes,
               p.latitude, p.longitude, p.developer, p.cost_estimate, p.description,
               p.site_location
        FROM planned_reactors p
        LEFT JOIN countries c ON p.country_id = c.id
        LEFT JOIN technologies t ON p.technology_id = t.id
        WHERE p.project_name = ?
        ORDER BY CAST(p.unit_number AS INTEGER), p.unit_number
    """, (project_name,))

    if not units:
        return jsonify({'error': f'Planned plant not found: {project_name}'}), 404

    first = units[0]

    # Parse milestones from notes field (split by sentence, match keywords)
    milestones = []
    notes_text = first['notes'] or ''
    sentences = [s.strip() for s in notes_text.replace('. ', '.\n').split('\n') if s.strip()]
    milestone_keywords = [
        ('Development Consent Order', 'DCO'),
        ('Site preparation', 'Construction prep'),
        ('Final Investment Decision', 'FID'),
        ('first concrete', 'FCP'),
        ('grid connection', 'Grid connection'),
    ]
    for keyword, label in milestone_keywords:
        for sentence in sentences:
            if keyword.lower() in sentence.lower():
                milestones.append({'date': label, 'description': sentence.rstrip('.'), 'future': False})
                break

    # Add future milestones from data
    if first['expected_construction_start']:
        milestones.append({
            'date': f"~{first['expected_construction_start']}",
            'description': 'Expected construction start (first nuclear concrete)',
            'future': True
        })
    if first['expected_online']:
        online_years = sorted(set(u['expected_online'] for u in units if u['expected_online']))
        for yr in online_years:
            matching = [u for u in units if u['expected_online'] == yr]
            unit_labels = ', '.join(f"Unit {u['unit_number']}" for u in matching)
            milestones.append({
                'date': f"~{yr}",
                'description': f'{unit_labels} expected online',
                'future': True
            })

    # Find nearby existing plants (same coordinates or similar name)
    nearby = []
    if first['latitude'] and first['longitude']:
        nearby = query_db("""
            SELECT DISTINCT r.plant_name as name,
                   CASE
                       WHEN SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) > 0 THEN 'Operational'
                       WHEN SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) > 0 THEN 'Under Construction'
                       WHEN SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) > 0 THEN 'Suspended'
                       ELSE 'Shutdown'
                   END as status
            FROM reactors r
            WHERE ABS(r.latitude - ?) < 0.05 AND ABS(r.longitude - ?) < 0.05
            GROUP BY r.plant_name
            ORDER BY r.plant_name
        """, (first['latitude'], first['longitude']))

    return jsonify({
        'plant': {
            'project_name': first['project_name'],
            'country': first['country'],
            'site_location': first['site_location'],
            'technology': first['technology'],
            'latitude': first['latitude'],
            'longitude': first['longitude'],
            'developer': first['developer'],
            'cost_estimate': first['cost_estimate'],
            'description': first['description'],
            'thermal_capacity_mw': first['thermal_capacity_mw'],
            'likelihood': first['likelihood'],
            'status': first['status'],
            'expected_online': min(u['expected_online'] for u in units if u['expected_online']) if any(u['expected_online'] for u in units) else None,
        },
        'units': [{
            'unit_number': u['unit_number'],
            'model': u['model'],
            'gross_capacity_mw': u['gross_capacity_mw'],
            'net_capacity_mw': u['net_capacity_mw'],
            # Same basis as the homepage Planned tab: net if reported, else gross
            'capacity_mw': u['net_capacity_mw'] if u['net_capacity_mw'] is not None else u['gross_capacity_mw'],
            'capacity_basis': 'net' if u['net_capacity_mw'] is not None else ('gross' if u['gross_capacity_mw'] is not None else None),
            'vendor': u['vendor'],
            'vendor_country': u['vendor_country'],
            'expected_online': u['expected_online'],
            'likelihood': u['likelihood'],
            'notes': u['notes'],
        } for u in units],
        'milestones': milestones,
        'nearby_plants': nearby,
    })

@app.route('/api/stats/history')
@require_api_key('free')
def stats_history():
    """Year-by-year historical stats for dashboard stat cards.

    Uses the shared fleet-over-time rules (OPERATING_IN_YEAR_SQL etc.), so the
    current-year point matches the stat cards. Ends at the current year: no projection.
    """
    first = query_db("""SELECT MIN(CAST(substr(COALESCE(commercial_operation, grid_connection), 1, 4) AS INTEGER)) AS y
                        FROM reactors""")[0]['y']
    if not first:
        return jsonify({'years': []})
    world_gen = external_series('nuclear_generation_twh')

    years = []
    for year in range(first, datetime.now().year + 1):
        p = year_params(year)
        row = query_db(f"""
            SELECT COUNT(*) AS count,
                   ROUND(COALESCE(SUM({CAPACITY_AT_YEAR_END_SQL}), 0) / 1000.0, 1) AS capacity_gw,
                   COUNT(DISTINCT r.country_id) AS countries,
                   ROUND(SUM({AGE_AT_YEAR_END_SQL} * {CAPACITY_AT_YEAR_END_SQL})
                         / SUM({CAPACITY_AT_YEAR_END_SQL}), 1) AS avg_age
            FROM reactors r WHERE {OPERATING_IN_YEAR_SQL}
        """, p)[0]
        uc = query_db(f"SELECT COUNT(*) AS n FROM reactors r WHERE {UNDER_CONSTRUCTION_IN_YEAR_SQL}", p)[0]['n']
        years.append({
            'year': year,
            'operational': row['count'],
            'capacity_gw': row['capacity_gw'],
            'countries': row['countries'],
            'under_construction': uc,
            'generation_twh': round(world_gen[year], 1) if year in world_gen else None,
            'avg_age': row['avg_age'] or 0
        })

    return jsonify({'years': years, 'generation_source': EXTERNAL_GENERATION_SOURCE,
                    'projection': safe_fleet_projection()})


@app.route('/api/generation/decades')
@require_api_key('free')
def generation_decades():
    """Average annual world nuclear generation by decade, from the published series."""
    world_gen = external_series('nuclear_generation_twh')
    decades = [('1970s', 1970, 1979), ('1980s', 1980, 1989), ('1990s', 1990, 1999),
               ('2000s', 2000, 2009), ('2010s', 2010, 2019), ('2020s', 2020, 2029)]
    result = []
    for label, start, end in decades:
        yearly = [{'year': y, 'twh': round(world_gen[y], 1)} for y in range(start, end + 1) if y in world_gen]
        if not yearly:
            continue
        result.append({
            'decade': label,
            'avg_annual_twh': round(sum(y['twh'] for y in yearly) / len(yearly), 1),
            'years_with_data': len(yearly),
            'total_years': end - start + 1,
            'is_partial': len(yearly) < end - start + 1,
            'yearly_detail': yearly
        })
    return jsonify({'decades': result, 'source': EXTERNAL_GENERATION_SOURCE})


@app.route('/api/generation/annual')
@require_api_key('free')
def generation_annual_share():
    """Annual world nuclear generation and its share of world electricity.

    Numerator and denominator come from the same published dataset (external_series,
    migration 029), so the share is like-for-like (both gross generation).
    """
    nuclear = external_series('nuclear_generation_twh')
    total = external_series('electricity_generation_twh')
    result = [{
        'year': y,
        'nuclear_twh': round(nuclear[y], 1),
        'global_twh': round(total[y], 1),
        'share_pct': round(nuclear[y] / total[y] * 100, 1),
    } for y in sorted(nuclear) if y >= 1985 and total.get(y)]
    return jsonify({
        'annual': result,
        'source': EXTERNAL_GENERATION_SOURCE + ' (nuclear and total electricity generation).'
    })


@app.route('/api/map')
@require_api_key('paid')
def map_data():
    """Get reactor coordinates for mapping."""
    status = request.args.get('status')

    sql = """
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, r.gross_capacity_mw, r.net_capacity_mw, r.status,
               r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        WHERE r.latitude IS NOT NULL AND r.longitude IS NOT NULL
    """
    params = []
    if status:
        sql += " AND r.status = ?"
        params.append(status)

    reactors = query_db(sql, params if params else None)

    features = [{
        'type': 'Feature',
        'geometry': {'type': 'Point', 'coordinates': [r['longitude'], r['latitude']]},
        'properties': {
            'id': r['id'],
            'name': f"{r['plant_name']}-{r['unit_number']}",
            'plant_name': r['plant_name'],
            'country': r['country'],
            'technology': r['technology'],
            'capacity_mw': r['net_capacity_mw'],
            'status': r['status']
        }
    } for r in reactors]

    return jsonify({'type': 'FeatureCollection', 'features': features, 'count': len(features)})

# =============================================================================
# DATA VALIDATION
# =============================================================================

def run_validation():
    """Run data validation checks and return results as a dict."""
    results = {}

    # 1. Per-year coverage: how many reactors have data for each year
    year_coverage = query_db("""
        SELECT g.year, COUNT(DISTINCT g.reactor_id) as reactor_count
        FROM generation_annual g
        WHERE g.year >= 2015
        GROUP BY g.year
        ORDER BY g.year
    """)
    results['year_coverage'] = year_coverage

    # Total operational reactors for context
    operational_count = query_db(
        "SELECT COUNT(*) as count FROM reactors WHERE status = 'Operational'"
    )[0]['count']
    results['operational_reactors'] = operational_count

    # 2. Missing year gaps: reactors that have data before AND after a year but not for that year
    gap_reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               MIN(g.year) as first_year, MAX(g.year) as last_year,
               COUNT(g.year) as years_with_data
        FROM reactors r
        JOIN generation_annual g ON r.id = g.reactor_id
        JOIN countries c ON r.country_id = c.id
        WHERE r.status = 'Operational'
        GROUP BY r.id
        HAVING MAX(g.year) - MIN(g.year) + 1 > COUNT(g.year)
        ORDER BY (MAX(g.year) - MIN(g.year) + 1 - COUNT(g.year)) DESC
        LIMIT 50
    """)

    # For each reactor with gaps, find the specific missing years
    gaps_detail = []
    for reactor in gap_reactors:
        existing_years = query_db(
            "SELECT year FROM generation_annual WHERE reactor_id = ? ORDER BY year",
            (reactor['id'],)
        )
        existing_set = {r['year'] for r in existing_years}
        all_years = set(range(reactor['first_year'], reactor['last_year'] + 1))
        missing = sorted(all_years - existing_set)
        # Only report gaps in recent years (2015+)
        recent_missing = [y for y in missing if y >= 2015]
        if recent_missing:
            gaps_detail.append({
                'reactor_id': reactor['id'],
                'plant_name': reactor['plant_name'],
                'unit_number': reactor['unit_number'],
                'country': reactor['country'],
                'data_range': f"{reactor['first_year']}-{reactor['last_year']}",
                'missing_years': recent_missing
            })
    results['year_gaps'] = gaps_detail

    # 3. Operational reactors with no recent data (no data after 2020)
    no_recent = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               MAX(g.year) as last_data_year
        FROM reactors r
        LEFT JOIN generation_annual g ON r.id = g.reactor_id
        JOIN countries c ON r.country_id = c.id
        WHERE r.status = 'Operational'
        GROUP BY r.id
        HAVING MAX(g.year) < 2021 OR MAX(g.year) IS NULL
        ORDER BY c.name, r.plant_name
    """)
    results['no_recent_data'] = no_recent

    # 4. pris_id coverage
    pris_coverage = query_db("""
        SELECT
            COUNT(*) as total_operational,
            SUM(CASE WHEN pris_id IS NOT NULL THEN 1 ELSE 0 END) as with_pris_id
        FROM reactors
        WHERE status = 'Operational'
    """)[0]
    results['pris_coverage'] = pris_coverage

    # 5. Capacity factor anomalies (CF > 100% using historical capacity)
    cf_anomalies = query_db(f"""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               g.year, g.electricity_gwh,
               ROUND({EFFECTIVE_NET_CAPACITY}, 0) as effective_capacity_mw,
               ROUND({CAPACITY_FACTOR_SQL}, 1) as capacity_factor
        FROM generation_annual g
        JOIN reactors r ON g.reactor_id = r.id
        JOIN countries c ON r.country_id = c.id
        WHERE r.net_capacity_mw > 0
          AND {CAPACITY_FACTOR_SQL} > 105
        ORDER BY {CAPACITY_FACTOR_SQL} DESC
    """)
    results['cf_anomalies'] = cf_anomalies

    # 6. Whitespace issues in key text columns
    whitespace_issues = query_db("""
        SELECT 'models.name' as location, m.id, m.name as value
        FROM models m WHERE m.name != TRIM(m.name)
        UNION ALL
        SELECT 'reactors.plant_name', r.id, r.plant_name
        FROM reactors r WHERE r.plant_name != TRIM(r.plant_name)
        UNION ALL
        SELECT 'reactors.design_series', r.id, r.design_series
        FROM reactors r WHERE r.design_series IS NOT NULL AND r.design_series != TRIM(r.design_series)
        UNION ALL
        SELECT 'suppliers.name', s.id, s.name
        FROM suppliers s WHERE s.name != TRIM(s.name)
        UNION ALL
        SELECT 'reactors.owner', r.id, r.owner
        FROM reactors r WHERE r.owner IS NOT NULL AND r.owner != TRIM(r.owner)
    """)
    results['whitespace_issues'] = whitespace_issues

    return results


@app.route('/api/capacity/history')
@require_api_key('free')
def capacity_history():
    """Installed nuclear capacity by year, optionally filtered by country or technology."""
    country = request.args.get('country')
    technology = request.args.get('technology')

    # Build filter clauses
    joins = ""
    where_extra = ""
    if country:
        joins += " JOIN countries c ON r.country_id = c.id"
        where_extra += " AND LOWER(c.name) = LOWER(:country)"
    if technology:
        joins += " JOIN technologies t ON r.technology_id = t.id"
        where_extra += " AND UPPER(t.code) = UPPER(:technology)"

    # From the first year with an operating reactor to the current year. Years with none
    # operating (e.g. Germany after April 2023) are 0, so the last point matches the cards.
    result = []
    for year in range(1954, datetime.now().year + 1):
        params = dict(year_params(year), country=country, technology=technology)
        row = query_db(f"""
            SELECT COUNT(*) as reactor_count,
                   ROUND(SUM({CAPACITY_AT_YEAR_END_SQL}) / 1000.0, 1) as capacity_gw
            FROM reactors r
            {joins}
            WHERE {OPERATING_IN_YEAR_SQL}
              {where_extra}
        """, params)[0]
        if row['reactor_count'] > 0 or result:
            result.append({
                'year': year,
                'reactor_count': row['reactor_count'],
                'capacity_gw': row['capacity_gw'] or 0.0
            })

    out = {'history': result}
    if not country and not technology:
        out['projection'] = safe_fleet_projection()
    return jsonify(out)


@app.route('/api/data/validation')
@require_api_key('free')
def data_validation():
    """Data quality validation report."""
    results = run_validation()
    return jsonify({
        'validation_report': {
            'operational_reactors': results['operational_reactors'],
            'year_coverage': results['year_coverage'],
            'year_gaps': results['year_gaps'],
            'no_recent_data': {
                'count': len(results['no_recent_data']),
                'reactors': results['no_recent_data']
            },
            'pris_id_coverage': results['pris_coverage']
        }
    })


def print_validation_report():
    """Print a text-formatted validation report to stdout."""
    results = run_validation()

    print("=" * 70)
    print("NUCLEAR DATABASE VALIDATION REPORT")
    print("=" * 70)

    print(f"\nOperational reactors: {results['operational_reactors']}")

    # Year coverage
    print(f"\n--- Year Coverage (2015+) ---")
    print(f"{'Year':<8} {'Reactors with data':<25} {'Coverage'}")
    for row in results['year_coverage']:
        pct = round(row['reactor_count'] / results['operational_reactors'] * 100, 1)
        bar = '#' * int(pct / 2)
        print(f"{row['year']:<8} {row['reactor_count']:<25} {pct:>5.1f}%  {bar}")

    # PRIS ID coverage
    pc = results['pris_coverage']
    print(f"\n--- PRIS ID Coverage ---")
    print(f"Operational reactors with pris_id: {pc['with_pris_id']}/{pc['total_operational']}")

    # Year gaps
    print(f"\n--- Year Gaps (recent, top {len(results['year_gaps'])}) ---")
    if results['year_gaps']:
        for g in results['year_gaps'][:20]:
            name = f"{g['plant_name']}-{g['unit_number']}"
            print(f"  {name:<35} {g['country']:<15} missing: {g['missing_years']}")
        if len(results['year_gaps']) > 20:
            print(f"  ... and {len(results['year_gaps']) - 20} more")
    else:
        print("  No gaps found.")

    # No recent data
    print(f"\n--- Operational Reactors Without Recent Data (post-2020) ---")
    print(f"Count: {len(results['no_recent_data'])}")
    if results['no_recent_data']:
        for r in results['no_recent_data'][:20]:
            name = f"{r['plant_name']}-{r['unit_number']}"
            last = r['last_data_year'] or 'never'
            print(f"  {name:<35} {r['country']:<15} last data: {last}")
        if len(results['no_recent_data']) > 20:
            print(f"  ... and {len(results['no_recent_data']) - 20} more")

    # CF anomalies
    anomalies = results.get('cf_anomalies', [])
    print(f"\n--- Capacity Factor Anomalies (CF > 105%) ---")
    print(f"Count: {len(anomalies)}")
    if anomalies:
        for a in anomalies[:20]:
            name = f"{a['plant_name']}-{a['unit_number']}"
            print(f"  {name:<35} {a['country']:<15} {a['year']}  CF={a['capacity_factor']}%  ({a['effective_capacity_mw']:.0f} MW)")
        if len(anomalies) > 20:
            print(f"  ... and {len(anomalies) - 20} more")
    else:
        print("  No anomalies found.")

    print("\n" + "=" * 70)


# =============================================================================
# LINEAGE ROUTES & API
# =============================================================================

@app.route('/lineages')
def lineages_page():
    """Serve the lineage listing page."""
    return render_template('lineages.html', lineage=lineage_counts())

# Design series page (Madi, 2026-12-19): a spec sheet, no prose. Only values with a recorded check are shown
# (design_value_sources, migration 049); each carries a numbered source. Reactor-derived rows come from sourced
# reactor fields (licensed thermal R6, net R5, PRIS supplier).
DESIGN_FIELDS = [
    ('Design', [('original_designer', 'Designer', ''), ('origin_country', 'Country of origin', ''),
                ('technology_type', 'Reactor type', ''), ('generation_label', 'Generation', ''),
                ('predecessor', 'Developed from', ''), ('first_commercial_year', 'First commercial operation', ''),
                ('typical_capacity_mwe', 'Typical electrical output', 'MWe')]),
    ('Core and fuel', [('thermal_power_mwth', 'Thermal power', 'MWt'), ('moderator', 'Moderator', ''),
                ('coolant', 'Coolant', ''), ('fuel_type', 'Fuel', ''), ('enrichment_pct', 'Enrichment', '%'),
                ('fuel_assembly_type', 'Fuel assembly', ''), ('number_of_fuel_assemblies', 'Fuel assemblies', ''),
                ('number_of_control_elements', 'Control elements', ''), ('core_height_m', 'Core height', 'm'),
                ('core_diameter_m', 'Core diameter', 'm'), ('average_burnup_mwd_per_t', 'Average discharge burnup', 'MWd/t')]),
    ('Reactor coolant system', [('number_of_coolant_loops', 'Coolant loops', ''),
                ('operating_pressure_bar', 'Operating pressure', 'bar'), ('inlet_temperature_c', 'Core inlet temperature', '°C'),
                ('outlet_temperature_c', 'Core outlet temperature', '°C'), ('number_of_steam_generators', 'Steam generators', '')]),
    ('Turbine', [('number_of_turbines', 'Turbines', ''), ('turbine_speed_rpm', 'Turbine speed', 'rpm'),
                ('low_pressure_sections', 'Low-pressure sections', ''), ('live_steam_pressure_bar', 'Live steam pressure', 'bar')]),
]
LINEAGE_FIELDS = ('original_designer', 'origin_country', 'technology_type')


def _fmt(v):
    if isinstance(v, float):
        return f"{int(v):,}" if v == int(v) else f"{v:,.2f}".rstrip('0').rstrip('.')
    if isinstance(v, int):
        return f"{v:,}" if v >= 10000 else str(v)
    return str(v)


@app.route('/design/<path:series>')
def design_page(series):
    require_found('design', series)
    spec = query_db("SELECT * FROM design_series_specs WHERE design_series = ?", (series,))
    info = query_db("""SELECT i.*, l.name AS lineage, l.slug, l.original_designer, l.origin_country, l.technology_type
                       FROM design_series_info i LEFT JOIN design_lineages l ON l.id = i.lineage_id
                       WHERE i.design_series = ?""", (series,))
    vals = {}
    for row in (spec[0] if spec else None, info[0] if info else None):
        if row:
            vals.update({k: row[k] for k in row.keys() if row[k] not in (None, '')})
    lineage = vals.get('lineage')
    try:
        checked = {(r['design_series'], r['field']): r['source'] for r in query_db(
            "SELECT design_series, field, source FROM design_value_sources WHERE design_series IN (?, ?)",
            (series, lineage or ''))}
    except sqlite3.Error:
        checked = {}
    sources, groups = [], []
    for title, fields in DESIGN_FIELDS:
        rows = []
        for f, label, unit in fields:
            ck = (lineage, f) if f in LINEAGE_FIELDS else (series, f)
            if f in vals and ck in checked:
                src = checked[ck]
                if src not in sources:
                    sources.append(src)
                v = vals[f]
                link = f"/design/{quote(str(v), safe='')}" if f == 'predecessor' else None
                rows.append({'l': label, 'v': _fmt(v), 'u': unit, 'n': sources.index(src) + 1, 'link': link})
        if rows:
            groups.append({'title': title, 'rows': rows})
    units = query_db("""SELECT r.id, r.plant_name, r.unit_number, c.name AS country, r.status, r.net_capacity_mw,
                               r.thermal_capacity_mw, r.grid_connection, s.name AS supplier
                        FROM reactors r JOIN countries c ON c.id = r.country_id LEFT JOIN suppliers s ON s.id = r.supplier_id
                        WHERE r.design_series = ? ORDER BY r.grid_connection IS NULL, r.grid_connection, r.plant_name""", (series,))

    def rng(xs, unit):
        xs = sorted(x for x in xs if x)
        if not xs:
            return None
        return (f"{xs[0]:,.0f}" if xs[0] == xs[-1] else f"{xs[0]:,.0f} to {xs[-1]:,.0f}") + f" {unit}"
    fleet = [r for r in [
        ('Reactors of this design', str(len(units)) if units else None),
        ('Licensed thermal power, by unit', rng([u['thermal_capacity_mw'] for u in units], 'MWt')),
        ('Net capacity, by unit', rng([u['net_capacity_mw'] for u in units], 'MW')),
        ('Reactor supplier (PRIS)', ', '.join(sorted({u['supplier'] for u in units if u['supplier']})) or None),
    ] if r[1]]
    return render_template('design_detail.html', series=series, lineage=lineage, lineage_slug=vals.get('slug'),
                           groups=groups, sources=sources, fleet=fleet, units=units, updated=last_updated_day())


@app.route('/lineage/<slug>')
def lineage_detail_page(slug):
    """Serve the lineage detail page."""
    require_found('lineage', slug)
    return render_template('lineage_detail.html', lineage_slug=slug)

@app.route('/api/lineages')
@require_api_key('free')
def lineages_list():
    """All design lineages with reactor counts and status breakdown."""
    lineages = query_db("""
        SELECT dl.id, dl.name, dl.slug, dl.description, dl.origin_country,
               dl.original_designer, dl.technology_type,
               COUNT(r.id) as reactor_count,
               SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
               SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
               SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
               SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
               ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
               COUNT(DISTINCT dsi.id) as series_count
        FROM design_lineages dl
        JOIN design_series_info dsi ON dsi.lineage_id = dl.id
        JOIN reactors r ON r.design_series = dsi.design_series
        GROUP BY dl.id
        ORDER BY COUNT(r.id) DESC
    """)
    # Reactors whose design_series has no design_series_info row (no lineage assigned yet).
    # Listed as-is so /lineages totals equal the reactor count; no lineage is inferred.
    unclassified_reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, r.design_series, r.status, r.gross_capacity_mw, r.net_capacity_mw
        FROM reactors r
        LEFT JOIN design_series_info dsi ON r.design_series = dsi.design_series
        WHERE dsi.id IS NULL
        ORDER BY r.design_series, r.plant_name, r.unit_number
    """)
    u = unclassified_reactors
    unclassified = {
        'reactor_count': len(u),
        'operational': sum(1 for r in u if r['status'] == 'Operational'),
        'under_construction': sum(1 for r in u if r['status'] == 'Under Construction'),
        'suspended': sum(1 for r in u if r['status'] == 'Suspended'),
        'shutdown': sum(1 for r in u if r['status'] == 'Shutdown'),
        'capacity_gw': round(sum(r['net_capacity_mw'] or 0 for r in u if r['status'] == 'Operational') / 1000.0, 1),
        'series': sorted({r['design_series'] or '(no design series)' for r in u}),
        'reactors': u,
    }
    return jsonify({'lineages': lineages, 'unclassified': unclassified})

@app.route('/api/lineages/tree')
def lineage_tree():
    """The design family of one design series, as a tree: every series in its lineage with its
    predecessor and how many reactors use it (running, under construction). ?series=<design series>."""
    series = request.args.get('series', '')
    info = query_db("SELECT lineage_id FROM design_series_info WHERE design_series = ?", (series,))
    counts = f"""
        COUNT(r.id) AS units,
        SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) AS running,
        SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) AS building"""
    if not info or info[0]['lineage_id'] is None:
        rows = query_db(f"SELECT ? AS design_series, NULL AS predecessor, NULL AS generation_label, "
                        f"NULL AS typical_capacity_mwe, NULL AS first_commercial_year, {counts} "
                        f"FROM reactors r WHERE r.design_series = ?", (series, series))
        return jsonify({'lineage': None, 'current': series, 'nodes': rows})
    lid = info[0]['lineage_id']
    lineage = query_db("""SELECT name, slug, origin_country, original_designer, technology_type
                          FROM design_lineages WHERE id = ?""", (lid,))[0]
    rows = query_db(f"""
        SELECT d.design_series, d.predecessor, d.generation_label, d.typical_capacity_mwe,
               d.first_commercial_year, d.generation_order, {counts}
        FROM design_series_info d LEFT JOIN reactors r ON r.design_series = d.design_series
        WHERE d.lineage_id = ?
        GROUP BY d.design_series ORDER BY d.generation_order, d.first_commercial_year, d.design_series""", (lid,))
    return jsonify({'lineage': lineage, 'current': series, 'nodes': rows})


@app.route('/api/lineages/<slug>/detail')
@require_api_key('free')
def lineage_detail(slug):
    """Full lineage detail: info, series tree, and reactor list."""
    lineage = query_db("SELECT * FROM design_lineages WHERE slug = ?", (slug,))
    if not lineage:
        return jsonify({'error': 'Lineage not found'}), 404
    lineage = lineage[0]

    # Series in this lineage with reactor counts
    series = query_db("""
        SELECT dsi.design_series, dsi.generation_order, dsi.generation_label,
               dsi.typical_capacity_mwe, dsi.first_commercial_year, dsi.predecessor,
               dsi.description,
               COUNT(r.id) as reactor_count,
               SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
               SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
               SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
               SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended
        FROM design_series_info dsi
        LEFT JOIN reactors r ON r.design_series = dsi.design_series
        WHERE dsi.lineage_id = ?
        GROUP BY dsi.id
        ORDER BY dsi.generation_order
    """, (lineage['id'],))

    # All reactors in this lineage
    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country, r.status,
               r.gross_capacity_mw, r.commercial_operation, r.permanent_shutdown,
               r.design_series, r.latitude, r.longitude
        FROM reactors r
        JOIN design_series_info dsi ON r.design_series = dsi.design_series
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE dsi.lineage_id = ?
        ORDER BY r.design_series, c.name, r.plant_name, r.unit_number
    """, (lineage['id'],))

    # Aggregate stats
    stats = query_db("""
        SELECT
            COUNT(r.id) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw,
            COUNT(DISTINCT c.name) as countries
        FROM reactors r
        JOIN design_series_info dsi ON r.design_series = dsi.design_series
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE dsi.lineage_id = ?
    """, (lineage['id'],))[0]

    # Country breakdown
    country_breakdown = query_db("""
        SELECT c.name as country,
               COUNT(r.id) as count,
               ROUND(SUM(r.net_capacity_mw) / 1000.0, 1) as capacity_gw
        FROM reactors r
        JOIN design_series_info dsi ON r.design_series = dsi.design_series
        LEFT JOIN countries c ON r.country_id = c.id
        WHERE dsi.lineage_id = ? AND r.status = 'Operational'
        GROUP BY c.name
        ORDER BY SUM(r.net_capacity_mw) DESC
    """, (lineage['id'],))

    return jsonify({
        'lineage': lineage,
        'series': series,
        'reactors': reactors,
        'stats': stats,
        'country_breakdown': country_breakdown
    })

# =============================================================================
# CONTAINMENT TYPES
# =============================================================================

@app.route('/containment')
def containment_page():
    """Serve the containment types overview page."""
    n_types = query_db("""SELECT COUNT(DISTINCT containment_type) AS n FROM reactors
                         WHERE containment_type IS NOT NULL AND containment_type != ''""")[0]['n']
    return render_template('containment_detail.html', containment_type_count=n_types)

@app.route('/containment/<containment_type>')
def containment_detail_page(containment_type):
    """Redirect old per-type URLs to overview page with filter."""
    return redirect(f'/containment?type={containment_type}')

@app.route('/api/containment/overview')
@require_api_key('free')
def containment_overview():
    """All containment types with stats, descriptions, and reactor list."""
    types = query_db("""
        SELECT r.containment_type,
            COUNT(*) as total,
            SUM(CASE WHEN r.status = 'Operational' THEN 1 ELSE 0 END) as operational,
            SUM(CASE WHEN r.status = 'Under Construction' THEN 1 ELSE 0 END) as under_construction,
            SUM(CASE WHEN r.status = 'Shutdown' THEN 1 ELSE 0 END) as shutdown,
            SUM(CASE WHEN r.status = 'Suspended' THEN 1 ELSE 0 END) as suspended,
            ROUND(SUM(CASE WHEN r.status = 'Operational' THEN r.net_capacity_mw ELSE 0 END) / 1000.0, 1) as capacity_gw
        FROM reactors r
        WHERE r.containment_type IS NOT NULL AND r.containment_type != ''
        GROUP BY r.containment_type
        ORDER BY COUNT(*) DESC
    """)

    # Attach descriptions
    type_list = []
    for t in types:
        desc = get_entity_description('containment', t['containment_type'])
        type_list.append({
            'name': t['containment_type'],
            'description': desc,
            'total': t['total'],
            'operational': t['operational'],
            'under_construction': t['under_construction'],
            'shutdown': t['shutdown'],
            'suspended': t['suspended'],
            'capacity_gw': t['capacity_gw']
        })

    reactors = query_db("""
        SELECT r.id, r.plant_name, r.unit_number, c.name as country,
               t.code as technology, m.name as model,
               r.containment_type, r.gross_capacity_mw, r.status,
               r.commercial_operation, r.permanent_shutdown,
               r.latitude, r.longitude
        FROM reactors r
        LEFT JOIN countries c ON r.country_id = c.id
        LEFT JOIN technologies t ON r.technology_id = t.id
        LEFT JOIN models m ON r.model_id = m.id
        WHERE r.containment_type IS NOT NULL AND r.containment_type != ''
        ORDER BY
            CASE r.status
                WHEN 'Operational' THEN 1
                WHEN 'Under Construction' THEN 2
                WHEN 'Suspended' THEN 3
                WHEN 'Long-term Shutdown' THEN 4
                WHEN 'Shutdown' THEN 5
                ELSE 6
            END,
            c.name COLLATE NOCASE, r.plant_name, r.unit_number
    """)

    return jsonify({
        'types': type_list,
        'reactors': reactors
    })

# =============================================================================
# MAIN
# =============================================================================

if __name__ == '__main__':
    if '--validate' in sys.argv:
        print_validation_report()
    else:
        port = int(os.environ.get('PORT', 5001))
        debug = os.environ.get('FLASK_DEBUG', 'false').lower() == 'true'
        app.run(host='0.0.0.0', port=port, debug=debug)
