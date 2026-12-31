# Data rules (decision log)

What each field means and which source wins. Every rule records when it was set and why, so a later reviewer can find
it and change it on purpose. Add new rules at the end of their section with a date; never edit a rule silently —
supersede it with a dated line.

Set 2026-11-27 by Griffin after the residual-audit second check (review page `review/2026-11-20-audit-push.html`,
section 0; master fix list `audit/residual_2026-11/push_2026-11-27/fixes_041_candidates.psv`).

## Why these rules matter

No single source has every reactor fact right: PRIS misses uprates and keeps placeholder dates, EIA covers only the
US, WNA and many Wikipedia tables copy PRIS. The second check (Nov 2026) re-verified every published value against
independent sources. Resolving these cases one rule at a time is what lets this database be the complete, correct,
aggregated global reactor record. Each rule below is part of that method and can be published as methodology.

## Companies

- **R1 Renamed companies (2026-11-27).** Show the current name of the same legal entity (Exelon Generation → Constellation
  Energy Generation; Energiewerke Nord → EWN; China Guangdong Nuclear → CGN; Magnox → Nuclear Restoration Services;
  Detroit Edison → DTE Electric; SCE&G → Dominion Energy South Carolina). An outdated name is updated, but it is **not
  counted as an error** in accuracy figures: it was right when recorded. Accuracy reports list renames as "updates".
- **R2 Shut-down units (2026-11-27).** Owner and operator mean the company that owned / ran the unit **while it operated**.
  Today's licensee, usually a decommissioning company, goes in a **separate field, "Decommissioning company"**, shown with
  a one-line explanation on the reactor page. (Implementation: new column + page line; see PLAN.md.)
- **R2a Owner during a unit's life (Madi, 2026-12-19).** Where ownership changed while a unit operated, owner and operator
  are those **at final shutdown**. A decommissioning firm that bought the licensee company itself (Kewaunee, Vermont
  Yankee) is today's licensee: it goes in decommissioning_company, and owner stays the operating-era company. The page
  shows both.
- **R3 Supplier and constructor (2026-11-27).** Supplier = the reactor design authority (e.g. SNERDI for CAP1000).
  Constructor = the reactor vendor or prime contractor, as most rows already use. Where we know the civil builder, keep it
  as a note so the page can say why (e.g. "civil works: Bouygues"). Field definitions are shown to readers.
- **R4 Parent vs own subsidiary** (since Nov 13): passes as the same company. A sibling company in the same group does not.

## Capacity

- **R5 Net capacity (2026-11-27, Decide 5).** Net = PRIS Reference Unit Power, **except** where a documented uprate shows
  PRIS is stale; then EIA-860M summer net (US) or the operator/regulator figure. net_capacity_mw, reference_power_mw and
  the latest capacity_changes row change together.
- **R6 Thermal rating (2026-11-27).** The **licensed** thermal power (as US units use the NRC licence), not the nominal
  design rating. E.g. Russian VVER-1000s licensed at 104% = 3120 MWt.
- **R7 Capacity history.** Any capacity change used in history charts needs a dated capacity_changes row; a NULL gross in
  capacity_changes is not allowed (2026-11-27: hold the row until a gross is sourced, no schema change).
- **R8 Source priority for capacity** (since Mar 2026): NRC (US) > WNA > PRIS, refined by R5.

## Dates and status

- **R9 Date sources (2026-11-27).** Primary sources first (regulator, operator declaration); PRIS only when nothing
  primary exists. E.g. Qinshan II-4 commercial operation = the operator's 2012-04-08, not PRIS 2011-12-30. PRIS's revised
  Russian dates are adopted only where a primary source confirms them.
- **R10 Retirement dates on shut-down units (2026-11-27, Decide 6).** Hidden on the page (the unit shows as shut down).
- **R11 Status edge cases (2026-11-27).** Units offline awaiting a continued-operation decision (Hanbit 1-2) = Suspended
  with suspended_since. Restarting units (Palisades) = Suspended. Units in refurbishment (Pickering 5-8) = Operational, as
  Darlington was.
- **R11a Suspended since, year only (2026-12-19).** When sources give only the year a unit stopped (Zaporizhzhia 1-3,
  2022), suspended_since holds the year alone, never a guessed day.
- **R11b Construction start = first concrete (Madi, 2026-12-19).** A unit counts as under construction from a sourced
  first pour of nuclear-grade concrete, as PRIS does, even before PRIS or WNA list it (Gorakhpur 1). A ceremonial pour
  that WNA or PRIS say is not first safety-related concrete does not count (Jizzakh SMR 1).
- **R12 Expected dates that depend on an unmade decision** (Angra 3): blank until the decision.

## Generation (2026-12-19)

- **R23 Store the source's value, negative included (Madi, 2026-12-19).** PRIS negative net generation (station load
  exceeded output: Dungeness B 1-2 2019-21, Hunterston B 1 2019) is stored as reported, never clamped to 0.
- **R24 Derived PRIS values give way to reported ones (2026-12-19).** Where a PRIS yearly figure equals utilisation hours x
  PRIS net MW (an estimate, not a report), the operator association's reported on-grid (net) figure replaces it
  (China: CNEA via NNSA, Fangchenggang 1-4 2025, Fuqing 1-6 2024-25; Haiyang 1-2 2024, where PRIS held gross).

## Design and plant

- **R13 Model (2026-11-27).** The design name (IPHWR-220 / IPHWR-540, P'4), not PRIS's generic text.
- **R14 Estuary cooling (2026-11-27, Decide 7).** Label by salinity: brackish water = seawater (Surry, Brunswick).
- **R15 Coordinates** (since Mar 2026): Wikipedia GeoData is the standard.

## Confidence

- **R16 Zero-doubt bar.** A fix ships only after two independent checks (an Opus adjudicator and a fresh-context verifier
  with fetched, quoted sources). MEDIUM-confidence fixes ship when the current value is certainly wrong (e.g. Rostov 3/4
  "cooling pond" → natural-draft tower, 2026-11-27). Estimated or satellite-derived values (Xin'an) are held.
- **R17 Model recall is never a source** (since Jul 2026, CLAUDE.md rule 7).

## Sources and display (Madi, 2026-12-15; R18 signed by Griffin 2026-12-20, R19-R22 pending his sign-off)

- **R18 Every value traces to a document anyone can check** (IAEA PRIS or IAEA publications, a regulator, a government
  decision, an operator or vendor announcement, trade press or news). Where none exists the value is labelled
  **REG review**, with a note of how it was settled. Experts (Dirk, Noah) point to sources and catch errors; they are not
  a source themselves, and Nucleopedia is not cited. This replaces "Noah/Dirk attestations are gospel" (Data Change
  Protocol 8): values added on their word need a document found, or a REG review note.
- **R19 REG review values get the three-agent check** (defender, challenger, judge, as in Dec 2026 for Dirk's list).
  If the judge finds a document, the value takes that source.
- **R20 "Check with Dirk" is a to-do flag, never a source.** A value he confirms shows as REG review or with the document
  he points to.
- **R21 Display.** Values that change or carry headline numbers (status, dates, capacity, owner and operator, generation,
  expected start-up) show their source on the reactor page. Fixed design facts (vessel maker, containment, cooling, model,
  design series, constructor, architect-engineer, core specs) show no source on the page but keep a one-line record
  (document or REG review, and when). No hover-to-see-source.
- **R22 No bulk download yet.** IAEA terms allow reuse with credit (database terms say "educational and informational
  use"); WNA reserves all rights and has no database terms, and some capacity values come from WNA (R8). Download waits
  until the IAEA (PRIS programme) and WNA confirm, and until IAEA OPEX and NEI terms are checked for Dirk's fields.

## Reactors that never operated (2026-12-30; proposed, takes effect with migration 051)

- **R25 Who is listed.** `never_operated` holds units the IAEA lists as cancelled or suspended construction, or whose own
  building work a document shows. Where only site work is documented, the text says so. They stay out of every fleet total.
- **R26 Dates.** Construction start = the IAEA date, as for reactors (723 of 738 match it to the month); documented first
  concrete goes in `start_note`. Ended = the owner's or government's final decision; blank when suspended.
