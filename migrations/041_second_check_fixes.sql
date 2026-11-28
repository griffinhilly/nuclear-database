-- 041_second_check_fixes.sql
-- Date: 2026-11-27 (APPLIED 2026-11-27 on Griffin's go, after backup nuclear_reactors.db.bak-pre040-2026-11-27)
-- Applies AFTER 040_residual_audit_fixes.sql (Mochovce 4 companion rows are guarded on 040's status + grid fix).
-- Description: fixes that passed two independent checks in the Nov 27 full second check (first-pass adjudicator +
--   fresh-context verifier), plus the Nov 20 draft rows (wp4a-wp4f) that a fresh-context verifier judged right.
-- Rule releases (2026-11-27, Griffin's data rules R1-R16 in guides/data-rules.md): renamed companies on operating
--   units (R1, counted as updates, not errors), shut-down owner/operator = the operating-era company (R2), net = PRIS
--   RUP or EIA-860M after a documented uprate (R5), licensed thermal (R6), primary dates (R9), retirement/licence
--   dates on shut-down units (R10), status edge cases (R11), Angra 3 expected date blank (R12), model = design name
--   (R13), supplier = design authority (R3). Today's licensees of shut-down units are NOT written to owner/operator:
--   they wait for the new decommissioning-company field (push_2026-11-27/rules/decommissioning_company_seed.psv).
--   Still not here: NULL gross in capacity_changes (R7), capacity changes with no sourced date for their
--   capacity_changes row, cells where the checks disagree, status changes without a milestone date, vendor fields.
-- Every UPDATE is guarded on the live value; every INSERT on NOT EXISTS; lookup rows come before their use.
-- Net capacity fixes follow house option (a): net = reference_power_mw = PRIS reference unit power.
-- Statements: 270. Built by build_041.py (local audit folder). Backup first: nuclear_reactors.db.bak-pre041-<date>

BEGIN TRANSACTION;
-- lookup row for a kept supplier fix: suppliers 'Novatome'
INSERT INTO suppliers (name) SELECT 'Novatome' WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE name = 'Novatome');
-- lookup row for a kept supplier fix: suppliers 'AEG'
INSERT INTO suppliers (name) SELECT 'AEG' WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE name = 'AEG');
-- plan:cap1000_snerdi [W023] SNERDI (new suppliers row) *: '(none)' -> '{"name": "SNERDI", "country_id": null}'
INSERT OR IGNORE INTO suppliers (name, country_id) VALUES ('SNERDI', NULL);
-- census_design:D2160 [W100] Piqua 1 model_id: "7 ('Prototype')" -> "new models row 'OCM' (technology 12)"
INSERT INTO models (name, technology_id)
SELECT 'OCM', 12 WHERE NOT EXISTS (SELECT 1 FROM models WHERE name = 'OCM');
-- census_design:D0174 [W101] CEFR 1 supplier_id: "13 ('CNNC')" -> "new suppliers row 'OKBM Afrikantov'"
INSERT INTO suppliers (name) SELECT 'OKBM Afrikantov' WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE name = 'OKBM Afrikantov');
-- census_design:D0845 [W102] Mülheim-Kärlich 1 supplier_id: "16 ('ASEA-Atom')" -> "new suppliers row 'BBR'"
INSERT INTO suppliers (name) SELECT 'BBR' WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE name = 'BBR');
-- R13 rule:R13 models row P'4 REP 1300 (new models row) *: '(none)' -> "P'4 REP 1300 / technology_id 2"
INSERT INTO models (name, technology_id) SELECT 'P''4 REP 1300', 2 WHERE NOT EXISTS (SELECT 1 FROM models WHERE name = 'P''4 REP 1300');
-- R13 rule:R13 models row P'4 REP 1300 (new models row) *: '(none)' -> "P'4 REP 1300 / technology_id 2"
INSERT INTO models (name, technology_id) SELECT 'IPHWR-540', 1 WHERE NOT EXISTS (SELECT 1 FROM models WHERE name = 'IPHWR-540');
-- plan:missing_uc [W041] Bailong 2 *: '(none)' -> '{"plant_name": "Bailong", "unit_number": "2", "reactor_id": '
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id,
    model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start,
    thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw,
    expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source,
    notes, created_at, updated_at)
SELECT 'Bailong', '2', 'Bailong_2_China', NULL, 9, 21.54528, 108.29389, 2,
    151, 'CAP1000', 'Large Dry (Double)', (SELECT id FROM suppliers WHERE name = 'SNERDI'),
    'State Power Investment Corporation', 'China Power Investment Guangxi Nuclear Power Co., Ltd.', 'Under Construction', '2026-09-27',
    3400, 1250, 1161, 1161,
    'NO_DATE', 'https://world-nuclear.org/information-library/country-profiles/countries-a-f/china-nuclear-power',
    'CIVIL', '2026-09-27', 'https://www.world-nuclear-news.org/articles/first-concrete-poured-for-bailong-2-nuclear-power-unit',
    'Added 2026-11 audit (wp4b): WNN first concrete; capacities WNA reactor page; no PRIS record as of 2026-11-20. Site coordinates, model and containment from Bailong 1.',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Bailong' AND unit_number = '2');
-- plan:missing_uc [W042] Zhaoyuan 2 *: '(none)' -> '{"plant_name": "Zhaoyuan", "unit_number": "2", "reactor_id":'
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id,
    model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start,
    thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw,
    expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source,
    notes, created_at, updated_at)
SELECT 'Zhaoyuan', '2', 'Zhaoyuan_2_China', NULL, 9, 37.4871, 120.3453, 2,
    30, 'HPR1000', 'Large Dry (Double)', NULL,
    'Shandong Zhaoyuan NPC', 'Shandong Zhaoyuan Nuclear Power Company', 'Under Construction', '2026-09-05',
    3180, 1200, 1116, 1116,
    'NO_DATE', 'https://world-nuclear.org/information-library/country-profiles/countries-a-f/china-nuclear-power',
    'CIVIL', '2026-09-05', 'https://www.world-nuclear-news.org/articles/construction-under-way-of-second-zhaoyuan-unit',
    'Added 2026-11 audit (wp4b): WNN first concrete; capacities WNA reactor page; no PRIS record as of 2026-11-20. Site coordinates, model and containment from Zhaoyuan 1.',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Zhaoyuan' AND unit_number = '2');
-- pris_compare:missing_uc [W043] Haiyang 5 *: '(none)' -> '{"plant_name": "Haiyang", "unit_number": "5", "reactor_id": '
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id,
    model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start,
    thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw,
    expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source,
    notes, created_at, updated_at)
SELECT 'Haiyang', '5', 'Haiyang_5_China', NULL, 9, 36.7083, 121.3833, 2,
    151, 'CAP1000', NULL, (SELECT id FROM suppliers WHERE name = 'SNERDI'),
    'State Power Investment Corporation', NULL, 'Under Construction', '2026-10-31',
    3400, 1253, 1161, 1161,
    'NO_DATE', 'https://world-nuclear.org/information-library/country-profiles/countries-a-f/china-nuclear-power',
    'CIVIL', '2026-10-31', 'https://world-nuclear-news.org/articles/first-concrete-poured-unit-5-haiyang-plant',
    'Added 2026-11 audit (wp4b): WNN first concrete; capacities WNA reactor page; no PRIS record as of 2026-11-20. Site coordinates and model from Haiyang 3/4.',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Haiyang' AND unit_number = '5');
-- pris_compare:missing_uc [W044] Sanao 4 *: '(none)' -> '{"plant_name": "Sanao", "unit_number": "4", "reactor_id": "S'
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id,
    model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start,
    thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw,
    expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source,
    notes, created_at, updated_at)
SELECT 'Sanao', '4', 'Sanao_4_China', NULL, 9, 27.202, 120.513, 2,
    30, 'HPR1000', 'Large Dry (Double)', NULL,
    'CGN', NULL, 'Under Construction', '2026-11-10',
    3180, 1208, 1126, 1126,
    'NO_DATE', 'https://world-nuclear.org/information-library/country-profiles/countries-a-f/china-nuclear-power',
    'CIVIL', '2026-11-10', 'https://world-nuclear-news.org/articles/fourth-hualong-one-under-construction-at-sanao-site',
    'Added 2026-11 audit (wp4b): WNN first concrete; capacities en.wikipedia San''ao NPP (gross 1208 / net 1126, low confidence; verify041 W044); no PRIS record as of 2026-11-20. Site coordinates, model and containment from Sanao 3.',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Sanao' AND unit_number = '4');
-- plan:missing_uc [W041-W044] reactor_details rows for the 4 new units (Zhaoyuan cooling from Zhaoyuan 1)
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, CASE WHEN r.plant_name = 'Zhaoyuan' THEN 'Cooling tower (natural draft)' ELSE NULL END
FROM reactors r
WHERE r.reactor_id IN ('Bailong_2_China', 'Zhaoyuan_2_China', 'Haiyang_5_China', 'Sanao_4_China')
  AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);
-- pris_only:prisrecheck:Q0626 Kursk 2 2 gross_capacity_mw: '1200.0' -> '1255' (CORRECTED_BY_CHECK)
UPDATE reactors SET gross_capacity_mw = 1255.0, updated_at = CURRENT_TIMESTAMP WHERE id = 380 AND gross_capacity_mw = 1200.0;
-- pris_only:prisrecheck:Q0627 Kursk 2 3 gross_capacity_mw: '1200.0' -> '1255' (CORRECTED_BY_CHECK)
UPDATE reactors SET gross_capacity_mw = 1255.0, updated_at = CURRENT_TIMESTAMP WHERE id = 740 AND gross_capacity_mw = 1200.0;
-- pris_only:prisrecheck:Q0635 Leningrad 2 3 gross_capacity_mw: '1150.0' -> '1199' (CORRECTED_BY_CHECK)
UPDATE reactors SET gross_capacity_mw = 1199.0, updated_at = CURRENT_TIMESTAMP WHERE id = 726 AND gross_capacity_mw = 1150.0;
-- round3:round3:T0512 Tihange 3 owner: 'Electrabel' -> 'Electrabel/Belgian State' (CORRECTED_BY_CHECK)
UPDATE reactors SET owner = 'Electrabel/Belgian State', updated_at = CURRENT_TIMESTAMP WHERE id = 18 AND owner = 'Electrabel';
-- pris_only:prisrecheck:Q2199 Angra 3 construction_start: '2010-05-30' -> '2010-06-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '2010-06-01', updated_at = CURRENT_TIMESTAMP WHERE id = 21 AND construction_start = '2010-05-30';
-- round3:round3:T0573 Arkansas Nuclear One 1 operator: 'Entergy Nuclear Operations, Inc.' -> 'Entergy Operations, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Entergy Operations, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 554 AND operator = 'Entergy Nuclear Operations, Inc.';
-- round3:round3:T0574 Arkansas Nuclear One 2 operator: 'Entergy Nuclear Operations, Inc.' -> 'Entergy Operations, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Entergy Operations, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 555 AND operator = 'Entergy Nuclear Operations, Inc.';
-- pris_only:prisrecheck:Q2203 Atucha 1 construction_start: '1968-05-31' -> '1968-06-15' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1968-06-15', updated_at = CURRENT_TIMESTAMP WHERE id = 1 AND construction_start = '1968-05-31';
-- pris_only:prisrecheck:Q1755 Atucha 2 first_criticality: '2014-05-30' -> '2014-06-03' (SECOND_CHECK_RIGHT)
UPDATE reactors SET first_criticality = '2014-06-03', updated_at = CURRENT_TIMESTAMP WHERE id = 2 AND first_criticality = '2014-05-30';
-- pris_only:prisrecheck:Q0009 Balakovo 1 thermal_capacity_mw: '3000.0' -> '3120' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3120.0, updated_at = CURRENT_TIMESTAMP WHERE id = 354 AND thermal_capacity_mw = 3000.0;
-- pris_only:prisrecheck:Q0010 Balakovo 2 thermal_capacity_mw: '3000.0' -> '3120' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3120.0, updated_at = CURRENT_TIMESTAMP WHERE id = 355 AND thermal_capacity_mw = 3000.0;
-- pris_only:prisrecheck:Q0011 Balakovo 3 thermal_capacity_mw: '3000.0' -> '3120' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3120.0, updated_at = CURRENT_TIMESTAMP WHERE id = 356 AND thermal_capacity_mw = 3000.0;
-- round3:round3:T0598 Beznau 1 operator: 'Kernkraftwerk Beznau CH-5312 Döttingen' -> 'Axpo' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Axpo', updated_at = CURRENT_TIMESTAMP WHERE id = 466 AND operator = 'Kernkraftwerk Beznau CH-5312 Döttingen';
-- round3:round3:T0599 Beznau 2 operator: 'Kernkraftwerk Beznau CH-5312 Döttingen' -> 'Axpo' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Axpo', updated_at = CURRENT_TIMESTAMP WHERE id = 467 AND operator = 'Kernkraftwerk Beznau CH-5312 Döttingen';
-- pris_only:prisrecheck:Q2226 Bonus 1 construction_start: '1960-01-01' -> '1960-08-13' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1960-08-13', updated_at = CURRENT_TIMESTAMP WHERE id = 559 AND construction_start = '1960-01-01';
-- round3:round3:T2384 Browns Ferry 1 net_capacity_mw: '1098' -> '1101' (SECOND_CHECK_RIGHT)
UPDATE capacity_changes SET net_capacity_mw = 1101.0 WHERE id = 34 AND reactor_id = 562 AND net_capacity_mw = 1098.0;
-- round3:round3:T5488 Bruce 6 net_capacity_mw (id 36, 1984-09-14 initial): '750' -> '795' (SECOND_CHECK_RIGHT)
UPDATE capacity_changes SET net_capacity_mw = 795.0 WHERE id = 36 AND reactor_id = 33 AND net_capacity_mw = 750.0;
-- round3:round3:T0087 Changjiang 3 owner: 'CNNC' -> 'China Huaneng Group' (SECOND_CHECK_RIGHT)
UPDATE reactors SET owner = 'China Huaneng Group', updated_at = CURRENT_TIMESTAMP WHERE id = 689 AND owner = 'CNNC';
-- round3:round3:T0088 Changjiang 4 owner: 'CNNC' -> 'China Huaneng Group' (SECOND_CHECK_RIGHT)
UPDATE reactors SET owner = 'China Huaneng Group', updated_at = CURRENT_TIMESTAMP WHERE id = 690 AND owner = 'CNNC';
-- pris_only:prisrecheck:Q2253 Chernobyl 1 construction_start: '1970-03-01' -> '1972-08-15' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1972-08-15', updated_at = CURRENT_TIMESTAMP WHERE id = 533 AND construction_start = '1970-03-01';
-- round3:round3:T0669 Comanche Peak 1 operator: 'Luminant Generation Company, LLC' -> 'Vistra Operations Company, LLC' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 576 AND operator = 'Luminant Generation Company, LLC';
-- round3:round3:T0670 Comanche Peak 2 operator: 'Luminant Generation Company, LLC' -> 'Vistra Operations Company, LLC' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 577 AND operator = 'Luminant Generation Company, LLC';
-- round2:round2:O0401 Crystal River 3 thermal_capacity_mw: '2568.0' -> '2609' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2609.0, updated_at = CURRENT_TIMESTAMP WHERE id = 581 AND thermal_capacity_mw = 2568.0;
-- round3:round3:T5551 Doel 1 gross_capacity_mw: '454.0' -> '412' (SECOND_CHECK_RIGHT)
UPDATE capacity_changes SET gross_capacity_mw = 412.0 WHERE id = 56 AND reactor_id = 12 AND gross_capacity_mw = 454.0;
-- round3:round3:T0691 Doel 3 operator: 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS' -> 'ENGIE ELECTRABEL' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'ENGIE ELECTRABEL', updated_at = CURRENT_TIMESTAMP WHERE id = 14 AND operator = 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS';
-- round3:round3:T0692 Doel 4 operator: 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS' -> 'ENGIE ELECTRABEL' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'ENGIE ELECTRABEL', updated_at = CURRENT_TIMESTAMP WHERE id = 15 AND operator = 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS';
-- round2:round2:O0692 Dresden 1 net_capacity_mw: '192.0' -> '197' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 197.0, updated_at = CURRENT_TIMESTAMP WHERE id = 586 AND net_capacity_mw = 192.0;
-- pris_only:prisrecheck:Q2272 Dukovany 1 construction_start: '1979-01-01' -> '1979-06-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1979-06-01', updated_at = CURRENT_TIMESTAMP WHERE id = 116 AND construction_start = '1979-01-01';
-- pris_only:prisrecheck:Q1242 Elk River 1 commercial_operation: '1964-07-01' -> '1965-06-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET commercial_operation = '1965-06-01', updated_at = CURRENT_TIMESTAMP WHERE id = 590 AND commercial_operation = '1964-07-01';
-- round2:round2:O0419 Farley (Joseph M. Farley) 1 thermal_capacity_mw: '2775.0' -> '2821' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2821.0, updated_at = CURRENT_TIMESTAMP WHERE id = 591 AND thermal_capacity_mw = 2775.0;
-- round2:round2:O0709 Farley (Joseph M. Farley) 1 net_capacity_mw: '874.0' -> '895' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 895.0, reference_power_mw = 895.0, updated_at = CURRENT_TIMESTAMP WHERE id = 591 AND net_capacity_mw = 874.0 AND reference_power_mw = 874.0;
-- round2:round2:O0420 Farley (Joseph M. Farley) 2 thermal_capacity_mw: '2775.0' -> '2821' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2821.0, updated_at = CURRENT_TIMESTAMP WHERE id = 592 AND thermal_capacity_mw = 2775.0;
-- round2:round2:O0710 Farley (Joseph M. Farley) 2 net_capacity_mw: '883.0' -> '896' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 896.0, reference_power_mw = 896.0, updated_at = CURRENT_TIMESTAMP WHERE id = 592 AND net_capacity_mw = 883.0 AND reference_power_mw = 883.0;
-- round3:round3:T0713 Fermi 2 operator: 'DETROIT EDISON CO.' -> 'DTE Electric Company' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'DTE Electric Company', updated_at = CURRENT_TIMESTAMP WHERE id = 594 AND operator = 'DETROIT EDISON CO.';
-- pris_only:prisrecheck:Q0120 Forsmark 1 thermal_capacity_mw: '3234.0' -> '3253' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3253.0, updated_at = CURRENT_TIMESTAMP WHERE id = 456 AND thermal_capacity_mw = 3234.0;
-- pris_only:prisrecheck:Q2296 GE Vallecitos 1 construction_start: '1956-01-01' -> '1956-06-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1956-06-01', updated_at = CURRENT_TIMESTAMP WHERE id = 598 AND construction_start = '1956-01-01';
-- round3:round3:T0738 Grand Gulf 1 operator: 'Entergy Nuclear Operations, Inc.' -> 'Entergy Operations, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Entergy Operations, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 600 AND operator = 'Entergy Nuclear Operations, Inc.';
-- pris_only:prisrecheck:Q2309 Hallam 1 construction_start: '1959-01-01' -> '1959-04-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1959-04-01', updated_at = CURRENT_TIMESTAMP WHERE id = 602 AND construction_start = '1959-01-01';
-- pris_only:prisrecheck:Q1929 Hallam 1 first_criticality: '1963-01-01' -> '1962-01-19' (SECOND_CHECK_RIGHT)
UPDATE reactors SET first_criticality = '1962-01-19', updated_at = CURRENT_TIMESTAMP WHERE id = 602 AND first_criticality = '1963-01-01';
-- round2:round2:O0453 Hope Creek 1 thermal_capacity_mw: '3840' -> '3902' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3902.0, updated_at = CURRENT_TIMESTAMP WHERE id = 606 AND thermal_capacity_mw = 3840.0;
-- round2:round2:O0454 Ignalina 1 thermal_capacity_mw: '4800' -> '4200' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 4200.0, updated_at = CURRENT_TIMESTAMP WHERE id = 336 AND thermal_capacity_mw = 4800.0;
-- round2:round2:O0455 Ignalina 2 thermal_capacity_mw: '4800' -> '4200' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 4200.0, updated_at = CURRENT_TIMESTAMP WHERE id = 337 AND thermal_capacity_mw = 4800.0;
-- pris_only:prisrecheck:Q2325 Jose Cabrera 1 construction_start: '1964-06-24' -> '1965-07-06' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1965-07-06', updated_at = CURRENT_TIMESTAMP WHERE id = 448 AND construction_start = '1964-06-24';
-- pris_only:prisrecheck:Q1560 Kori 4 grid_connection: '1985-12-31' -> '1985-11-15' (SECOND_CHECK_RIGHT)
UPDATE reactors SET grid_connection = '1985-11-15', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND grid_connection = '1985-12-31';
-- pris_only:prisrecheck:Q0235 Kuosheng (Second) 1 thermal_capacity_mw: '2894.0' -> '3001' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3001.0, updated_at = CURRENT_TIMESTAMP WHERE id = 474 AND thermal_capacity_mw = 2894.0;
-- nov20:recheck:R084;round2:round2:S0038 Kuosheng (Second) 2 thermal_capacity_mw: '2894.0' -> '3001' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3001.0, updated_at = CURRENT_TIMESTAMP WHERE id = 475 AND thermal_capacity_mw = 2894.0;
-- round2:round2:O0817 Lacrosse 1 net_capacity_mw: '50.0' -> '48' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 48.0, updated_at = CURRENT_TIMESTAMP WHERE id = 612 AND net_capacity_mw = 50.0;
-- pris_only:prisrecheck:Q0645 Lufeng 2 gross_capacity_mw: '1200.0' -> '1250' (SECOND_CHECK_RIGHT)
UPDATE reactors SET gross_capacity_mw = 1250.0, updated_at = CURRENT_TIMESTAMP WHERE id = 700 AND gross_capacity_mw = 1200.0;
-- pris_only:prisrecheck:Q0269 Maine Yankee 1 thermal_capacity_mw: '2630.0' -> '2700' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2700.0, updated_at = CURRENT_TIMESTAMP WHERE id = 617 AND thermal_capacity_mw = 2630.0;
-- pris_only:prisrecheck:Q0270;round2:round2:S0048 McGuire 1 thermal_capacity_mw: '3411.0' -> '3469' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3469.0, updated_at = CURRENT_TIMESTAMP WHERE id = 618 AND thermal_capacity_mw = 3411.0;
-- pris_only:prisrecheck:Q0271;round2:round2:S0049 McGuire 2 thermal_capacity_mw: '3411.0' -> '3469' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3469.0, updated_at = CURRENT_TIMESTAMP WHERE id = 619 AND thermal_capacity_mw = 3411.0;
-- pris_only:prisrecheck:Q0277 Millstone 3 thermal_capacity_mw: '3650.0' -> '3709' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 3709.0, updated_at = CURRENT_TIMESTAMP WHERE id = 622 AND thermal_capacity_mw = 3650.0;
-- pris_only:prisrecheck:Q0981 Millstone 3 net_capacity_mw: '1210.0' -> '1245' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 1245.0, reference_power_mw = 1245.0, updated_at = CURRENT_TIMESTAMP WHERE id = 622 AND net_capacity_mw = 1210.0 AND reference_power_mw = 1210.0;
-- pris_only:prisrecheck:Q0299;round2:round2:S0055 Oconee 1 thermal_capacity_mw: '2568.0' -> '2610' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2610.0, updated_at = CURRENT_TIMESTAMP WHERE id = 628 AND thermal_capacity_mw = 2568.0;
-- round2:round2:O0861 Oconee 1 net_capacity_mw: '847.0' -> '862' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 862.0, reference_power_mw = 862.0, updated_at = CURRENT_TIMESTAMP WHERE id = 628 AND net_capacity_mw = 847.0 AND reference_power_mw = 846.0;
-- pris_only:prisrecheck:Q0300;round2:round2:S0057 Oconee 2 thermal_capacity_mw: '2568.0' -> '2610' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2610.0, updated_at = CURRENT_TIMESTAMP WHERE id = 629 AND thermal_capacity_mw = 2568.0;
-- round2:round2:O0862 Oconee 2 net_capacity_mw: '848.0' -> '865' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 865.0, reference_power_mw = 865.0, updated_at = CURRENT_TIMESTAMP WHERE id = 629 AND net_capacity_mw = 848.0 AND reference_power_mw = 848.0;
-- pris_only:prisrecheck:Q0301;round2:round2:S0059 Oconee 3 thermal_capacity_mw: '2568.0' -> '2610' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 2610.0, updated_at = CURRENT_TIMESTAMP WHERE id = 630 AND thermal_capacity_mw = 2568.0;
-- round2:round2:O0863 Oconee 3 net_capacity_mw: '859.0' -> '873' (SECOND_CHECK_RIGHT)
UPDATE reactors SET net_capacity_mw = 873.0, reference_power_mw = 873.0, updated_at = CURRENT_TIMESTAMP WHERE id = 630 AND net_capacity_mw = 859.0 AND reference_power_mw = 859.0;
-- round2:round2:O0243 Paks 5 gross_capacity_mw: '1265.0' -> '1200' (SECOND_CHECK_RIGHT)
UPDATE reactors SET gross_capacity_mw = 1200.0, updated_at = CURRENT_TIMESTAMP WHERE id = 729 AND gross_capacity_mw = 1265.0;
-- pris_only:prisrecheck:Q0317 Pathfinder 1 thermal_capacity_mw: '220.0' -> '190' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 190.0, updated_at = CURRENT_TIMESTAMP WHERE id = 636 AND thermal_capacity_mw = 220.0;
-- pris_only:prisrecheck:Q2363 Pathfinder 1 construction_start: '1959-01-01' -> '1959-07-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1959-07-01', updated_at = CURRENT_TIMESTAMP WHERE id = 636 AND construction_start = '1959-01-01';
-- pris_only:prisrecheck:Q0319 Phenix 1 thermal_capacity_mw: '345.0' -> '350' (SECOND_CHECK_RIGHT)
UPDATE reactors SET thermal_capacity_mw = 350.0, updated_at = CURRENT_TIMESTAMP WHERE id = 186 AND thermal_capacity_mw = 345.0;
-- pris_only:prisrecheck:Q3493 Point Lepreau 1 operator: 'NEW BRUNSWICK ELECTRIC POWER COMMISSION' -> 'New Brunswick Power Corporation' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'New Brunswick Power Corporation', updated_at = CURRENT_TIMESTAMP WHERE id = 51 AND operator = 'NEW BRUNSWICK ELECTRIC POWER COMMISSION';
-- round3:round3:T0958 River Bend 1 operator: 'Entergy Nuclear Operations, Inc.' -> 'Entergy Operations, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Entergy Operations, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 650 AND operator = 'Entergy Nuclear Operations, Inc.';
-- round3:round3:T1332 Rooppur 1 expected_operation: '2026-12' -> '2026-11' (SECOND_CHECK_RIGHT)
UPDATE reactors SET expected_operation = '2026-11', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND expected_operation = '2026-12';
-- round3:round3:T2744 Rooppur 1 grid_connection: '' -> '2026-11-17' (SECOND_CHECK_RIGHT)
UPDATE reactors SET grid_connection = '2026-11-17', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND grid_connection IS NULL;
-- pris_only:prisrecheck:Q2375 San Onofre 1 construction_start: '1964-05-01' -> '1964-07-15' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1964-07-15', updated_at = CURRENT_TIMESTAMP WHERE id = 654 AND construction_start = '1964-05-01';
-- pris_only:prisrecheck:Q2378 Saxton 1 construction_start: '1960-01-01' -> '1960-02-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1960-02-01', updated_at = CURRENT_TIMESTAMP WHERE id = 657 AND construction_start = '1960-01-01';
-- pris_only:prisrecheck:Q2121 Smolensk 3 first_criticality: '1989-11-29' -> '1989-12-29' (SECOND_CHECK_RIGHT)
UPDATE reactors SET first_criticality = '1989-12-29', updated_at = CURRENT_TIMESTAMP WHERE id = 400 AND first_criticality = '1989-11-29';
-- round3:round3:T5837 Smolensk 3 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond' (SECOND_CHECK_RIGHT)
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 400 AND cooling_type = 'Cooling tower (natural draft)';
-- round3:round3:T1019 Summer (V C Summer) 1 operator: 'SOUTH CAROLINA ELECTRIC & GAS CO.' -> 'Dominion Energy South Carolina, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Dominion Energy South Carolina, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 667 AND operator = 'SOUTH CAROLINA ELECTRIC & GAS CO.';
-- pris_only:prisrecheck:Q2976 Super-Phenix 1 supplier_id: 'ASPALDO' -> 'Novatome' (SECOND_CHECK_RIGHT)
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'Novatome'), updated_at = CURRENT_TIMESTAMP WHERE id = 152 AND supplier_id = 18;
-- round3:round3:T5408 Tihange 1 containment_type: 'Large Dry' -> 'Large Dry (Double)' (SECOND_CHECK_RIGHT)
UPDATE reactors SET containment_type = 'Large Dry (Double)', updated_at = CURRENT_TIMESTAMP WHERE id = 16 AND containment_type = 'Large Dry';
-- round3:round3:T0522 Trillo 1 owner: 'Iberdrola/Nuclenor' -> 'Iberdrola/Naturgy/EDP/Endesa' (SECOND_CHECK_RIGHT)
UPDATE reactors SET owner = 'Iberdrola/Naturgy/EDP/Endesa', updated_at = CURRENT_TIMESTAMP WHERE id = 450 AND owner = 'Iberdrola/Nuclenor';
-- round3:round3:T1065 Waterford 3 operator: 'Entergy Nuclear Operations, Inc.' -> 'Entergy Operations, Inc.' (SECOND_CHECK_RIGHT)
UPDATE reactors SET operator = 'Entergy Operations, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 682 AND operator = 'Entergy Nuclear Operations, Inc.';
-- pris_only:prisrecheck:Q2989 Würgassen 1 supplier_id: 'KWU' -> 'AEG' (SECOND_CHECK_RIGHT)
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'AEG'), updated_at = CURRENT_TIMESTAMP WHERE id = 217 AND supplier_id = 10;
-- pris_only:prisrecheck:Q2422 Yankee NPS 1 construction_start: '1957-11-01' -> '1958-04-01' (SECOND_CHECK_RIGHT)
UPDATE reactors SET construction_start = '1958-04-01', updated_at = CURRENT_TIMESTAMP WHERE id = 686 AND construction_start = '1957-11-01';
-- census_milestones:M2024,pris:P025 [W003] Kola 1 construction_start: '1970-05-01' -> '1969-05-18'
UPDATE reactors SET construction_start = '1969-05-18' WHERE id = 371 AND construction_start = '1970-05-01';
-- census_milestones:M2075,pris:P032 [W005] Leningrad 1 1 construction_start: '1970-05-01' -> '1970-03-01'
UPDATE reactors SET construction_start = '1970-03-01' WHERE id = 381 AND construction_start = '1970-05-01';
-- pris:P010 [W009] HDR Großwelzheim 1 grid_connection: '1969-10-14' -> '1970-08-02'
UPDATE reactors SET grid_connection = '1970-08-02' WHERE id = 233 AND grid_connection = '1969-10-14';
-- pris:P013 [W010] Tarapur 4 net_capacity_mw: '490.0' -> '378.0'
UPDATE reactors SET net_capacity_mw = 378.0, reference_power_mw = 378.0
 WHERE id = 266 AND net_capacity_mw = 490.0 AND reference_power_mw = 490.0;
-- pris:P013 [W012] Tarapur 4 (new row): '(none; unit has no capacity_changes rows)' -> 'reactor_id=266; effective_date=2005-09-12; gross_capacity_mw'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 266, '2005-09-12', 540.0, 490.0, 'initial', 'IAEA PRIS (archived 2021)', 'Original rating (RUP 490, design net 502)'
 WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 266);
-- pris:P013 [W013] Tarapur 4 (new row): '(none)' -> 'reactor_id=266; effective_date=2025-01-01; gross_capacity_mw'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 266, '2025-01-01', 540.0, 378.0, 'derate', 'IAEA PRIS', 'PRIS reference unit power 490 (2024) -> 378 (2025), cause not published'
 WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 266 AND change_type = 'derate');
-- census_milestones:M2538 [W016] Lucens 1 commercial_operation: '1968-01-29' -> '1968-05-10'
UPDATE reactors SET commercial_operation = '1968-05-10' WHERE id = 470 AND commercial_operation = '1968-01-29';
-- census_milestones:M3347 [W018] Piqua 1 first_criticality: '1961-01-01' -> '1963-06-01'
UPDATE reactors SET first_criticality = '1963-06-01' WHERE id = 642 AND first_criticality = '1961-01-01';
-- census_milestones:M3446 [W019] Shippingport 1 construction_start: '1954-01-01' -> '1954-09-06'
UPDATE reactors SET construction_start = '1954-09-06' WHERE id = 661 AND construction_start = '1954-01-01';
-- census_milestones:M3447 [W020] Shippingport 1 first_criticality: '1957-01-01' -> '1957-12-02'
UPDATE reactors SET first_criticality = '1957-12-02' WHERE id = 661 AND first_criticality = '1957-01-01';
-- census_milestones:M3451 [W022] Shoreham 1 commercial_operation: '1986-08-01' -> 'NULL'
UPDATE reactors SET commercial_operation = NULL WHERE id = 662 AND commercial_operation = '1986-08-01';
-- plan:cap1000_snerdi [W024] Sanmen 3 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 697 AND pris_id = 995  AND plant_name = 'Sanmen'    AND unit_number = '3' AND supplier_id = 13;
-- plan:cap1000_snerdi [W025] Sanmen 4 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 698 AND pris_id = 996  AND plant_name = 'Sanmen'    AND unit_number = '4' AND supplier_id = 13;
-- plan:cap1000_snerdi [W026] Haiyang 3 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 695 AND pris_id = 993  AND plant_name = 'Haiyang'   AND unit_number = '3' AND supplier_id = 13;
-- plan:cap1000_snerdi [W027] Haiyang 4 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 696 AND pris_id = 994  AND plant_name = 'Haiyang'   AND unit_number = '4' AND supplier_id = 13;
-- plan:cap1000_snerdi [W028] Lianjiang 1 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 711 AND pris_id = 1123 AND plant_name = 'Lianjiang' AND unit_number = '1' AND supplier_id = 13;
-- plan:cap1000_snerdi [W029] Lianjiang 2 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 712 AND pris_id = 1124 AND plant_name = 'Lianjiang' AND unit_number = '2' AND supplier_id = 13;
-- extra:cap1000_snerdi [W032] Bailong 1 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 716 AND pris_id = 2169 AND plant_name = 'Bailong'   AND unit_number = '1' AND supplier_id = 13;
-- plan:shidaowan_supplier [W035] Shidaowan 1 supplier_id: 'CNNC' -> 'NULL'
UPDATE reactors SET supplier_id = NULL, updated_at = CURRENT_TIMESTAMP
 WHERE id = 731 AND pris_id = 2138 AND plant_name = 'Shidaowan' AND unit_number = '1' AND supplier_id = 13;
-- plan:shidaowan_supplier [W036] Shidaowan 2 supplier_id: 'CNNC' -> 'NULL'
UPDATE reactors SET supplier_id = NULL, updated_at = CURRENT_TIMESTAMP
 WHERE id = 732 AND pris_id = 2139 AND plant_name = 'Shidaowan' AND unit_number = '2' AND supplier_id = 13;
-- extra:cgn_hualong_supplier [W037] Ningde 6 supplier_id: 'CNNC' -> 'NULL'
UPDATE reactors SET supplier_id = NULL, updated_at = CURRENT_TIMESTAMP
 WHERE id = 733 AND pris_id = 2137 AND plant_name = 'Ningde'    AND unit_number = '6' AND supplier_id = 13;
-- plan:changjiang3_cod [W038] Changjiang 3 commercial_operation: 'NULL' -> '2026-09-17'
UPDATE reactors SET commercial_operation = '2026-09-17', updated_at = CURRENT_TIMESTAMP
 WHERE id = 689 AND pris_id = 941 AND plant_name = 'Changjiang' AND unit_number = '3'
   AND commercial_operation IS NULL AND grid_connection = '2026-08-01';
-- extra:changjiang3_crit [W039] Changjiang 3 first_criticality: 'NULL' -> '2026-07-10'
UPDATE reactors SET first_criticality = '2026-07-10', updated_at = CURRENT_TIMESTAMP
 WHERE id = 689 AND pris_id = 941 AND plant_name = 'Changjiang' AND unit_number = '3' AND first_criticality IS NULL;
-- extra:sanao1_cod [W040] Sanao 1 commercial_operation: 'NULL' -> '2026-04-29'
UPDATE reactors SET commercial_operation = '2026-04-29', updated_at = CURRENT_TIMESTAMP
 WHERE id = 692 AND pris_id = 1094 AND plant_name = 'Sanao' AND unit_number = '1'
   AND commercial_operation IS NULL AND grid_connection = '2026-03-12';
-- extra:operator_fill [W050] Zhaoyuan 1 operator: 'NULL' -> 'Shandong Zhaoyuan Nuclear Power Company'
UPDATE reactors SET operator = 'Shandong Zhaoyuan Nuclear Power Company', updated_at = CURRENT_TIMESTAMP
 WHERE id = 745 AND pris_id = 2171 AND plant_name = 'Zhaoyuan' AND unit_number = '1' AND operator IS NULL;
-- wp4c:kaiga-cooling [W051] Kaiga 1 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (lake)'
UPDATE reactor_details SET cooling_type = 'Once-through (lake)' WHERE reactor_id = 238 AND cooling_type = 'Cooling tower (natural draft)';
-- wp4c:kaiga-cooling [W052] Kaiga 2 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (lake)'
UPDATE reactor_details SET cooling_type = 'Once-through (lake)' WHERE reactor_id = 239 AND cooling_type = 'Cooling tower (natural draft)';
-- wp4c:kaiga-cooling [W053] Kaiga 3 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (lake)'
UPDATE reactor_details SET cooling_type = 'Once-through (lake)' WHERE reactor_id = 240 AND cooling_type = 'Cooling tower (natural draft)';
-- wp4c:catawba1-owner [W054] Catawba 1 owner: 'Duke Energy Carolinas, LLC' -> 'North Carolina Electric Membership Corporation'
UPDATE reactors SET owner = 'North Carolina Electric Membership Corporation', updated_at = CURRENT_TIMESTAMP WHERE id = 572 AND owner = 'Duke Energy Carolinas, LLC';
-- wp4c:mochovce4-crit [W057] Mochovce 4 first_criticality: '' -> '2026-08-06'
UPDATE reactors SET first_criticality = '2026-08-06', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND (first_criticality IS NULL OR first_criticality = '');
-- wp4c:mochovce4-expected [W058] Mochovce 4 expected_operation: '2026' -> '2026-10-15'
UPDATE reactors SET expected_operation = '2026-10-15', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND expected_operation = '2026';
-- wp4c:mochovce4-expected [W059] Mochovce 4 expected_status: 'ON_TRACK' -> 'CONNECTED'
UPDATE reactors SET expected_status = 'CONNECTED', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND expected_status = 'ON_TRACK';
-- wp4c:mochovce4-expected [W060] Mochovce 4 commissioning_milestone: 'CRITICALITY' -> 'GRID'
UPDATE reactors SET commissioning_milestone = 'GRID', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND commissioning_milestone = 'CRITICALITY';
-- wp4c:mochovce4-expected [W061] Mochovce 4 commissioning_milestone_date: '2026-08-06' -> '2026-10-15'
UPDATE reactors SET commissioning_milestone_date = '2026-10-15', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND commissioning_milestone_date = '2026-08-06';
-- wp4c:mochovce4-expected [W062] Mochovce 4 commissioning_source: 'https://www.ans.org/news/2026-08-12/article-8287/slovakias-n' -> 'https://world-nuclear-news.org/articles/mochovce-4-connected'
UPDATE reactors SET commissioning_source = 'https://world-nuclear-news.org/articles/mochovce-4-connected-to-the-grid', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Operational' AND grid_connection = '2026-10-15' AND commissioning_source = 'https://www.ans.org/news/2026-08-12/article-8287/slovakias-newest-reactor-achieves-criticality/';
-- wp4c:palisades-status [W065] Palisades 1 permanent_shutdown: '2022-05-20' -> 'NULL'
UPDATE reactors SET permanent_shutdown = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND permanent_shutdown = '2022-05-20';
-- wp4c:palisades-status [W066] Palisades 1 suspended_since: '' -> '2022-05-20'
UPDATE reactors SET suspended_since = '2022-05-20', updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND (suspended_since IS NULL OR suspended_since = '');
-- wp4c:palisades-notes [W067] Palisades 1 notes: 'Shut down May 2022. Restart pending early 2026 (Holtec). Fir' -> 'Shut down May 2022. Returned to operating licence status in '
UPDATE reactors SET notes = 'Shut down May 2022. Returned to operating licence status in August 2025. Fuel loading began on 30 August 2026; restart pending (Holtec).', updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND notes = 'Shut down May 2022. Restart pending early 2026 (Holtec). First US plant to return from decommissioning status.';
-- wp4c:hanbit1-notes [W068] Hanbit (Yonggwang) 1 notes: '' -> 'Stopped on 22 December 2025 when its operating licence expir'
UPDATE reactors SET notes = 'Stopped on 22 December 2025 when its operating licence expired. KHNP applied for continued operation in June 2024; the regulator (NSSC) plans to decide in the first half of 2027.', updated_at = CURRENT_TIMESTAMP WHERE id = 413 AND (notes IS NULL OR notes = '');
-- wp4c:pickering-refurb-notes [W069] Pickering 5 notes: '' -> 'Removed from service in September 2026 for refurbishment. OP'
UPDATE reactors SET notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 47 AND (notes IS NULL OR notes = '');
-- wp4c:pickering-refurb-notes [W070] Pickering 6 notes: '' -> 'Removed from service in September 2026 for refurbishment. OP'
UPDATE reactors SET notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 48 AND (notes IS NULL OR notes = '');
-- wp4c:pickering-refurb-notes [W071] Pickering 7 notes: '' -> 'Removed from service in September 2026 for refurbishment. OP'
UPDATE reactors SET notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 49 AND (notes IS NULL OR notes = '');
-- wp4c:pickering-refurb-notes [W072] Pickering 8 notes: '' -> 'Removed from service in September 2026 for refurbishment. OP'
UPDATE reactors SET notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 50 AND (notes IS NULL OR notes = '');
-- wp4c:pickering-licence [W073] Pickering 5 licensed_until: '' -> '2028'
UPDATE reactors SET licensed_until = '2028', updated_at = CURRENT_TIMESTAMP WHERE id = 47 AND (licensed_until IS NULL OR licensed_until = '');
-- wp4c:pickering-licence [W074] Pickering 6 licensed_until: '' -> '2028'
UPDATE reactors SET licensed_until = '2028', updated_at = CURRENT_TIMESTAMP WHERE id = 48 AND (licensed_until IS NULL OR licensed_until = '');
-- wp4c:pickering-licence [W075] Pickering 7 licensed_until: '' -> '2028'
UPDATE reactors SET licensed_until = '2028', updated_at = CURRENT_TIMESTAMP WHERE id = 49 AND (licensed_until IS NULL OR licensed_until = '');
-- wp4c:side-kori3-licence [W076] Kori 3 licensed_until: '' -> '2034'
UPDATE reactors SET licensed_until = '2034', updated_at = CURRENT_TIMESTAMP WHERE id = 427 AND (licensed_until IS NULL OR licensed_until = '');
-- wp4c:side-kori4-licence [W077] Kori 4 licensed_until: '' -> '2035'
UPDATE reactors SET licensed_until = '2035', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND (licensed_until IS NULL OR licensed_until = '');
-- wp4c:side-kursk2-3-owner [W078] Kursk 2 3 owner: '' -> 'Rosenergoatom'
UPDATE reactors SET owner = 'Rosenergoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 740 AND (owner IS NULL OR owner = '');
-- wp4c:side-darlington-smr-owner [W079] Darlington SMR 1 owner: '' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 741 AND (owner IS NULL OR owner = '');
-- census_future:F0056 [W091] El Dabaa 3 expected_operation: '2028' -> '2029'
UPDATE reactors SET expected_operation = '2029',
       expected_source = 'https://www.esi-africa.com/industry-sectors/generation/egypt-el-dabaa-nuclear-plant-10-key-facts-the-chernobyl-effect/',
       updated_at = CURRENT_TIMESTAMP
 WHERE id = 720 AND expected_operation = '2028';
-- owner:O1308 [W092] Nine Mile Point 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP
 WHERE id = 624 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1310 [W093] Nine Mile Point 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP
 WHERE id = 625 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1385 [W094] South Texas Project 1 owner: 'STP Nuclear Operating Co' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET owner = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP
 WHERE id = 663 AND owner = 'STP Nuclear Operating Co';
-- item_outcomes.json:S0921 [W095] South Texas Project 2 owner: 'STP Nuclear Operating Co' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET owner = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP
 WHERE id = 664 AND owner = 'STP Nuclear Operating Co';
-- census_design:D2160 [W100] Piqua 1 model_id: "7 ('Prototype')" -> "new models row 'OCM' (technology 12)"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'OCM'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 642 AND model_id = 7;
-- census_design:D0174 [W101] CEFR 1 supplier_id: "13 ('CNNC')" -> "new suppliers row 'OKBM Afrikantov'"
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'OKBM Afrikantov'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 53 AND supplier_id = 13;
-- census_design:D0845 [W102] Mülheim-Kärlich 1 supplier_id: "16 ('ASEA-Atom')" -> "new suppliers row 'BBR'"
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'BBR'), updated_at = CURRENT_TIMESTAMP
 WHERE id = 227 AND supplier_id = 16;
-- census_capacity:C2264 [W105] Sequoyah 1 net_capacity_mw: '1148.0' -> '1152'
UPDATE reactors SET net_capacity_mw = 1152.0, updated_at = CURRENT_TIMESTAMP WHERE id = 659 AND net_capacity_mw = 1148.0;
-- census_capacity:C2267 [W107] Sequoyah 2 net_capacity_mw: '1148.0' -> '1139'
UPDATE reactors SET net_capacity_mw = 1139.0, reference_power_mw = 1139.0, updated_at = CURRENT_TIMESTAMP WHERE id = 660 AND net_capacity_mw = 1148.0 AND reference_power_mw = 1148.0;
-- pris:P052 [W113] Turkey Point 4 net_capacity_mw: '802.0' -> '821'
UPDATE reactors SET net_capacity_mw = 821.0, reference_power_mw = 821.0, updated_at = CURRENT_TIMESTAMP WHERE id = 676 AND net_capacity_mw = 802.0 AND reference_power_mw = 802.0;
-- census_capacity:C1911 [W116] Arkansas Nuclear One 1 net_capacity_mw: '850.0' -> '836'
UPDATE reactors SET net_capacity_mw = 836.0, reference_power_mw = 836.0, updated_at = CURRENT_TIMESTAMP WHERE id = 554 AND net_capacity_mw = 850.0 AND reference_power_mw = 850.0;
-- census_capacity:C1971 [W119] Byron 2 net_capacity_mw: '1120.0' -> '1136'
UPDATE reactors SET net_capacity_mw = 1136.0, reference_power_mw = 1136.0, updated_at = CURRENT_TIMESTAMP WHERE id = 568 AND net_capacity_mw = 1120.0 AND reference_power_mw = 1120.0;
-- census_capacity:C1983 [W122] Calvert Cliffs 2 net_capacity_mw: '845.0' -> '855'
UPDATE reactors SET net_capacity_mw = 855.0, reference_power_mw = 855.0, updated_at = CURRENT_TIMESTAMP WHERE id = 571 AND net_capacity_mw = 845.0 AND reference_power_mw = 850.0;
-- census_capacity:C1986 [W125] Catawba 1 net_capacity_mw: '1145.0' -> '1160'
UPDATE reactors SET net_capacity_mw = 1160.0, reference_power_mw = 1160.0, updated_at = CURRENT_TIMESTAMP WHERE id = 572 AND net_capacity_mw = 1145.0 AND reference_power_mw = 1146.0;
-- census_capacity:C1989 [W128] Catawba 2 net_capacity_mw: '1145.0' -> '1150'
UPDATE reactors SET net_capacity_mw = 1150.0, reference_power_mw = 1150.0, updated_at = CURRENT_TIMESTAMP WHERE id = 573 AND net_capacity_mw = 1145.0 AND reference_power_mw = 1146.0;
-- census_capacity:C1992 [W131] Clinton 1 reference_power_mw: '1065.0' -> '1062'
UPDATE reactors SET reference_power_mw = 1062.0, updated_at = CURRENT_TIMESTAMP WHERE id = 574 AND reference_power_mw = 1065.0;
-- census_capacity:C2014 [W134] Cooper 1 net_capacity_mw: '778.0' -> '769'
UPDATE reactors SET net_capacity_mw = 769.0, reference_power_mw = 769.0, updated_at = CURRENT_TIMESTAMP WHERE id = 580 AND net_capacity_mw = 778.0 AND reference_power_mw = 778.0;
-- census_capacity:C2020 [W137] Davis Besse 1 net_capacity_mw: '906.0' -> '894'
UPDATE reactors SET net_capacity_mw = 894.0, reference_power_mw = 894.0, updated_at = CURRENT_TIMESTAMP WHERE id = 583 AND net_capacity_mw = 906.0 AND reference_power_mw = 906.0;
-- census_capacity:C2026 [W140] Diablo Canyon 2 net_capacity_mw: '1106.0' -> '1118'
UPDATE reactors SET net_capacity_mw = 1118.0, reference_power_mw = 1118.0, updated_at = CURRENT_TIMESTAMP WHERE id = 585 AND net_capacity_mw = 1106.0 AND reference_power_mw = 1106.0;
-- census_capacity:C2056 [W143] Fitzpatrick 1 net_capacity_mw: '821.0' -> '813'
UPDATE reactors SET net_capacity_mw = 813.0, reference_power_mw = 813.0, updated_at = CURRENT_TIMESTAMP WHERE id = 595 AND net_capacity_mw = 821.0 AND reference_power_mw = 821.0;
-- census_capacity:C2181 [W146] Palo Verde 2 net_capacity_mw: '1304.0' -> '1314'
UPDATE reactors SET net_capacity_mw = 1314.0, reference_power_mw = 1314.0, updated_at = CURRENT_TIMESTAMP WHERE id = 634 AND net_capacity_mw = 1304.0 AND reference_power_mw = 1304.0;
-- census_capacity:C2184 [W149] Palo Verde 3 net_capacity_mw: '1304.0' -> '1312'
UPDATE reactors SET net_capacity_mw = 1312.0, reference_power_mw = 1312.0, updated_at = CURRENT_TIMESTAMP WHERE id = 635 AND net_capacity_mw = 1304.0 AND reference_power_mw = 1304.0;
-- census_capacity:C2214 [W152] Prairie Island 1 net_capacity_mw: '530.0' -> '522'
UPDATE reactors SET net_capacity_mw = 522.0, reference_power_mw = 522.0, updated_at = CURRENT_TIMESTAMP WHERE id = 645 AND net_capacity_mw = 530.0 AND reference_power_mw = 530.0;
-- census_capacity:C2217 [W155] Prairie Island 2 net_capacity_mw: '530.0' -> '519'
UPDATE reactors SET net_capacity_mw = 519.0, reference_power_mw = 519.0, updated_at = CURRENT_TIMESTAMP WHERE id = 646 AND net_capacity_mw = 530.0 AND reference_power_mw = 530.0;
-- census_capacity:C1945 [W170] Browns Ferry 2 effective_date (id 18): '2018-09-01' -> '2019-08-01'
UPDATE capacity_changes SET effective_date = '2019-08-01' WHERE id = 18 AND reactor_id = 563 AND effective_date = '2018-09-01';
-- census_capacity:C2315 [W171] Turkey Point 3 net_capacity_mw (id 23, 1996-09-26): '724.0' -> '693'
UPDATE capacity_changes SET net_capacity_mw = 693.0 WHERE id = 23 AND reactor_id = 675 AND net_capacity_mw = 724.0;
-- item_outcomes.json:S1298 [W173] Turkey Point 4 net_capacity_mw (id 26, 1996-09-26): '724.0' -> '693'
UPDATE capacity_changes SET net_capacity_mw = 693.0 WHERE id = 26 AND reactor_id = 676 AND net_capacity_mw = 724.0;
-- pris:P052 [W174] Turkey Point 4 INSERT effective_date=2018-01-01: '(no row)' -> 'net 821; gross 879 (carried)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 676, '2018-01-01', 879.0, 821.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 802 to 821 MWe net in 2018 (year-level date). Gross carried from the 2012 EPU row.'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 676 AND effective_date = '2018-01-01');
-- census_capacity:C2264 [W175] Sequoyah 1 INSERT effective_date=2010-01-01: '(no row)' -> 'net 1152; gross 1221 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 659, '2010-01-01', 1221.0, 1152.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 1148 to 1152 MWe net in 2010 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 659 AND effective_date = '2010-01-01');
-- census_capacity:C2267 [W176] Sequoyah 2 INSERT effective_date=2018-01-01: '(no row)' -> 'net 1139; gross 1200 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 660, '2018-01-01', 1200.0, 1139.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 1125 to 1139 MWe net in 2018 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 660 AND effective_date = '2018-01-01');
-- census_capacity:C1911 [W177] Arkansas Nuclear One 1 INSERT effective_date=2013-01-01: '(no row)' -> 'net 836; gross 903 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 554, '2013-01-01', 903.0, 836.0, 'derate', 'PRIS/WNA', 'PRIS reference unit power changed from 842 to 836 MWe net in 2013 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 554 AND effective_date = '2013-01-01');
-- census_capacity:C1971 [W178] Byron 2 INSERT effective_date=2006-01-01: '(no row)' -> 'net 1136; gross 1210 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 568, '2006-01-01', 1210.0, 1136.0, 'derate', 'PRIS/WNA', 'PRIS reference unit power changed from 1162 to 1136 MWe net in 2006 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 568 AND effective_date = '2006-01-01');
-- census_capacity:C1983 [W179] Calvert Cliffs 2 INSERT effective_date=2017-01-01: '(no row)' -> 'net 855; gross 911 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 571, '2017-01-01', 911.0, 855.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 850 to 855 MWe net in 2017 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 571 AND effective_date = '2017-01-01');
-- census_capacity:C1986 [W180] Catawba 1 INSERT effective_date=2018-01-01: '(no row)' -> 'net 1160; gross 1188 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 572, '2018-01-01', 1188.0, 1160.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 1146 to 1160 MWe net in 2018 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 572 AND effective_date = '2018-01-01');
-- census_capacity:C1989 [W181] Catawba 2 INSERT effective_date=2017-01-01: '(no row)' -> 'net 1150; gross 1188 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 573, '2017-01-01', 1188.0, 1150.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 1146 to 1150 MWe net in 2017 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 573 AND effective_date = '2017-01-01');
-- census_capacity:C2014 [W182] Cooper 1 INSERT effective_date=2017-01-01: '(no row)' -> 'net 769; gross 801 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 580, '2017-01-01', 801.0, 769.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 768 to 769 MWe net in 2017 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 580 AND effective_date = '2017-01-01');
-- census_capacity:C2020 [W183] Davis Besse 1 INSERT effective_date=2010-01-01: '(no row)' -> 'net 894; gross 925 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 583, '2010-01-01', 925.0, 894.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 879 to 894 MWe net in 2010 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 583 AND effective_date = '2010-01-01');
-- census_capacity:C2026 [W184] Diablo Canyon 2 INSERT effective_date=2007-01-01: '(no row)' -> 'net 1118; gross 1197 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 585, '2007-01-01', 1197.0, 1118.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 1087 to 1118 MWe net in 2007 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 585 AND effective_date = '2007-01-01');
-- census_capacity:C2056 [W185] Fitzpatrick 1 INSERT effective_date=2012-01-01: '(no row)' -> 'net 813; gross 849 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 595, '2012-01-01', 849.0, 813.0, 'derate', 'PRIS/WNA', 'PRIS reference unit power changed from 855 to 813 MWe net in 2012 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 595 AND effective_date = '2012-01-01');
-- census_capacity:C2181 [W186] Palo Verde 2 INSERT effective_date=2006-01-01: '(no row)' -> 'net 1314; gross 1414 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 634, '2006-01-01', 1414.0, 1314.0, 'derate', 'PRIS/WNA', 'PRIS reference unit power changed from 1335 to 1314 MWe net in 2006 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 634 AND effective_date = '2006-01-01');
-- census_capacity:C2184 [W187] Palo Verde 3 INSERT effective_date=2011-01-01: '(no row)' -> 'net 1312; gross 1414 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 635, '2011-01-01', 1414.0, 1312.0, 'derate', 'PRIS/WNA', 'PRIS reference unit power changed from 1317 to 1312 MWe net in 2011 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 635 AND effective_date = '2011-01-01');
-- census_capacity:C2214 [W188] Prairie Island 1 INSERT effective_date=2012-01-01: '(no row)' -> 'net 522; gross 566 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 645, '2012-01-01', 566.0, 522.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 521 to 522 MWe net in 2012 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 645 AND effective_date = '2012-01-01');
-- census_capacity:C2217 [W189] Prairie Island 2 INSERT effective_date=2017-01-01: '(no row)' -> 'net 519; gross 560 (= reactors.gross)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 646, '2017-01-01', 560.0, 519.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 518 to 519 MWe net in 2017 (year-level date; a rating revision, not necessarily a licensed uprate).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 646 AND effective_date = '2017-01-01');
-- item_outcomes.json:S1878 [W190] Ågesta 1 net_capacity_mw: '9.0' -> '10'
UPDATE reactors SET net_capacity_mw = 10.0, updated_at = CURRENT_TIMESTAMP WHERE id = 453 AND net_capacity_mw = 9.0;
-- census_capacity:C2255 [W191] San Onofre 3 net_capacity_mw: '1070.0' -> '1080'
UPDATE reactors SET net_capacity_mw = 1080.0, reference_power_mw = 1080.0, updated_at = CURRENT_TIMESTAMP WHERE id = 656 AND net_capacity_mw = 1070.0 AND reference_power_mw = 1070.0;
-- census_capacity:C0142 [W193] Bruce 6 net_capacity_mw: '822.0' -> '817'
UPDATE reactors SET net_capacity_mw = 817.0, updated_at = CURRENT_TIMESTAMP WHERE id = 33 AND net_capacity_mw = 822.0;
-- census_capacity:C0140 [W194] Bruce 6 net_capacity_mw (id 37, 2023-09-01): '822.0' -> '817'
UPDATE capacity_changes SET net_capacity_mw = 817.0 WHERE id = 37 AND reactor_id = 33 AND net_capacity_mw = 822.0;
-- census_capacity:C0792 [W201] Grafenrheinfeld 1 gross_capacity_mw (id 100, 1982-06-17): '1345.0' -> '1299'
UPDATE capacity_changes SET gross_capacity_mw = 1299.0 WHERE id = 100 AND reactor_id = 206 AND gross_capacity_mw = 1345.0;
-- census_capacity:C0905 [W202] Stade 1 gross_capacity_mw (id 104, 1972-05-19): '672.0' -> '662'
UPDATE capacity_changes SET gross_capacity_mw = 662.0 WHERE id = 104 AND reactor_id = 216 AND gross_capacity_mw = 672.0;
-- census_capacity:C1472 [W206] Rostov 1 gross_capacity_mw (id 49, 2009-01-01): '1042.0' -> '1000'
UPDATE capacity_changes SET gross_capacity_mw = 1000.0, net_capacity_mw = 950.0, change_type = 'thermal_uprate', notes = '104% thermal power (3200 MWt) since 2009. Published electrical rating unchanged at 1000/950 until 2021.' WHERE id = 49 AND reactor_id = 394 AND gross_capacity_mw = 1042.0 AND net_capacity_mw = 989.0 AND change_type = 'uprate' AND notes = 'Operating at 104% thermal power (3200 MWt) since 2009.';
-- census_capacity:C1474 [W209] Rostov 1 INSERT effective_date=2021-01-01: '(no row)' -> 'net 989; gross 1042'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 394, '2021-01-01', 1042.0, 989.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power changed from 950 to 989 MWe net in 2021 (year-level date).'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 394 AND effective_date = '2021-01-01');
-- item_outcomes.json:S1180 [W214] Tihange 2 net_capacity_mw (id 68, 1995-01-01): '950.0' -> '930'
UPDATE capacity_changes SET net_capacity_mw = 930.0 WHERE id = 68 AND reactor_id = 17 AND net_capacity_mw = 950.0;
-- item_outcomes.json:S1180 [W215] Tihange 2 INSERT effective_date=1996-01-01: '(no row)' -> 'net 955; gross 1055 (carried)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 17, '1996-01-01', 1055.0, 955.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power 955 MWe net (1996), ramp after the 1995 core uprate.'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 17 AND effective_date = '1996-01-01');
-- item_outcomes.json:S1180 [W216] Tihange 2 INSERT effective_date=1997-01-01: '(no row)' -> 'net 960; gross 1055 (carried)'
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes)
SELECT 17, '1997-01-01', 1055.0, 960.0, 'uprate', 'PRIS/WNA', 'PRIS reference unit power 960 MWe net (1997-2001), before the 2001 steam generator replacement.'
WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 17 AND effective_date = '1997-01-01');
-- wp4f_generation.psv [W225] Asco 2 year 2023 gwh/source: '7209.27 / no source' -> '7209.270 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=156; Wayback Machine copy 2025-12-10), retrieved 2026-11-20' WHERE reactor_id = 446 AND year = 2023 AND abs(electricity_gwh - 7209.27) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W226] Bugey 4 year 2022 gwh/source: '2846.18 / no source' -> '2846.180 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=167; Wayback Machine copy 2025-12-10), retrieved 2026-11-20' WHERE reactor_id = 136 AND year = 2022 AND abs(electricity_gwh - 2846.18) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W228] Cattenom 3 year 2022 gwh/source: '2472.54 / no source' -> '2472.540 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=218; Wayback Machine copy 2025-11-07), retrieved 2026-11-20' WHERE reactor_id = 183 AND year = 2022 AND abs(electricity_gwh - 2472.54) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W229] Cattenom 4 year 2022 gwh/source: '1865.96 / no source' -> '1865.960 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=223; Wayback Machine copy 2025-12-10), retrieved 2026-11-20' WHERE reactor_id = 187 AND year = 2022 AND abs(electricity_gwh - 1865.96) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W230] Flamanville 2 year 2022 gwh/source: '1910.62 / no source' -> '1910.620 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=203; Wayback Machine copy 2026-07-18), retrieved 2026-11-20' WHERE reactor_id = 176 AND year = 2022 AND abs(electricity_gwh - 1910.62) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W231] Kakrapar 1 year 2021 gwh/source: '1655.51 / no source' -> '1655.510 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=308; Wayback Machine copy 2025-12-05), retrieved 2026-11-20' WHERE reactor_id = 242 AND year = 2021 AND abs(electricity_gwh - 1655.51) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W232] Kozloduy 5 year 2022 gwh/source: '8104.37 / no source' -> '8104.370 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=20; Wayback Machine copy 2026-03-02), retrieved 2026-11-20' WHERE reactor_id = 26 AND year = 2022 AND abs(electricity_gwh - 8104.37) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W233] Kozloduy 6 year 2022 gwh/source: '7679.72 / no source' -> '7679.720 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=21; Wayback Machine copy 2026-03-02), retrieved 2026-11-20' WHERE reactor_id = 27 AND year = 2022 AND abs(electricity_gwh - 7679.72) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W234] Neckarwestheim 2 year 2018 gwh/source: '9099.36 / no source' -> '9099.360 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=119; Wayback Machine copy 2026-07-18), retrieved 2026-11-20' WHERE reactor_id = 201 AND year = 2018 AND abs(electricity_gwh - 9099.36) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W235] Temelin 2 year 2023 gwh/source: '7736.61 / no source' -> '7736.610 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=75; Wayback Machine copy 2024-12-21), retrieved 2026-11-20' WHERE reactor_id = 121 AND year = 2023 AND abs(electricity_gwh - 7736.61) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W236] Tianwan 2 year 2022 gwh/source: '7420.49 / no source' -> '7420.490 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=839; Wayback Machine copy 2025-11-07), retrieved 2026-11-20' WHERE reactor_id = 103 AND year = 2022 AND abs(electricity_gwh - 7420.49) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W237] Tianwan 6 year 2022 gwh/source: '7538.05 / no source' -> '7538.050 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=976; Wayback Machine copy 2025-12-05), retrieved 2026-11-20' WHERE reactor_id = 107 AND year = 2022 AND abs(electricity_gwh - 7538.05) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- wp4f_generation.psv [W238] Waterford 3 year 2021 gwh/source: '9779.29 / no source' -> '9779.290 / IAEA PRIS reactor details page, Operating History'
UPDATE generation_annual SET source = 'IAEA PRIS reactor details page, Operating History (pris.iaea.org ReactorDetails.aspx?current=695; Wayback Machine copy 2026-03-02), retrieved 2026-11-20' WHERE reactor_id = 682 AND year = 2021 AND abs(electricity_gwh - 9779.29) < 0.0005 AND (source IS NULL OR trim(source) = '');
-- R1 round3:round3:T0349 Ningde 1 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 84 AND owner = 'China Guangdong Nuclear Power Group';
-- R1 round3:round3:T0350 Ningde 2 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 85 AND owner = 'China Guangdong Nuclear Power Group';
-- R1 round3:round3:T0351 Ningde 3 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 86 AND owner = 'China Guangdong Nuclear Power Group';
-- R1 round3:round3:T0352 Ningde 4 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 87 AND owner = 'China Guangdong Nuclear Power Group';
-- R1 round3:T0353 Ningde 5 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 713 AND owner = 'China Guangdong Nuclear Power Group';
-- R1 round3:T0354 Ningde 6 owner: 'China Guangdong Nuclear Power Group' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 733 AND owner = 'China Guangdong Nuclear Power Group';
-- R2 item_outcomes.json:S0033 Lacrosse 1 owner: 'EnergySolutions' -> 'DAIRYLAND POWER COOPERATIVE'
UPDATE reactors SET owner = 'DAIRYLAND POWER COOPERATIVE', updated_at = CURRENT_TIMESTAMP WHERE id = 612 AND owner = 'EnergySolutions';
-- R2 item_outcomes.json:S0902 Douglas Point 1 owner: 'Ontario Hydro' -> 'AECL'
UPDATE reactors SET owner = 'AECL', updated_at = CURRENT_TIMESTAMP WHERE id = 40 AND owner = 'Ontario Hydro';
-- R2 owner:O0104 Rolphton NPD 1 owner: 'Ontario Hydro' -> 'AECL'
UPDATE reactors SET owner = 'AECL', updated_at = CURRENT_TIMESTAMP WHERE id = 52 AND owner = 'Ontario Hydro';
-- R2 owner:O0414 G2 2 owner: 'COGEMA' -> 'CEA/EDF'
UPDATE reactors SET owner = 'CEA/EDF', updated_at = CURRENT_TIMESTAMP WHERE id = 127 AND owner = 'COGEMA';
-- R2 owner:O0416 G3 3 owner: 'COGEMA' -> 'CEA'
UPDATE reactors SET owner = 'CEA', updated_at = CURRENT_TIMESTAMP WHERE id = 128 AND owner = 'COGEMA';
-- R2 owner:O0024 Doel 1 operator: 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS' -> 'ENGIE ELECTRABEL'
UPDATE reactors SET operator = 'ENGIE ELECTRABEL', updated_at = CURRENT_TIMESTAMP WHERE id = 12 AND operator = 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS';
-- R2 owner:O0026 Doel 2 operator: 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS' -> 'ENGIE ELECTRABEL'
UPDATE reactors SET operator = 'ENGIE ELECTRABEL', updated_at = CURRENT_TIMESTAMP WHERE id = 13 AND operator = 'ENGIE ELECTRABEL + EDF BELGIUM + EDF LUMINUS';
-- R2 owner:O0506 HDR Großwelzheim 1 owner: 'AEG' -> 'HEISSDAMPFREAKTOR-BETRIEBSGESELLSCHAFT MBH.'
UPDATE reactors SET owner = 'HEISSDAMPFREAKTOR-BETRIEBSGESELLSCHAFT MBH.', updated_at = CURRENT_TIMESTAMP WHERE id = 233 AND owner = 'AEG';
-- R2 owner:O1332 Pathfinder 1 operator: 'NUCLEAR MANAGEMENT CO.' -> 'Northern States Power Co'
UPDATE reactors SET operator = 'Northern States Power Co', updated_at = CURRENT_TIMESTAMP WHERE id = 636 AND operator = 'NUCLEAR MANAGEMENT CO.';
-- R1+R2 owner:O1404 Three Mile Island 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 672 AND operator = 'Exelon Generation Co., LLC';
-- R2 owner:O1252 Fort Calhoun 1 operator: 'Exelon Generation Co., LLC' -> 'Omaha Public Power District'
UPDATE reactors SET operator = 'Omaha Public Power District', updated_at = CURRENT_TIMESTAMP WHERE id = 596 AND operator = 'Exelon Generation Co., LLC';
-- R5 round2:round2:O0642 Browns Ferry 1 net_capacity_mw,reference_power_mw (+ capacity_changes id 15 net): '1256.0' -> '1227'
UPDATE reactors SET net_capacity_mw = 1227.0, reference_power_mw = 1227.0, updated_at = CURRENT_TIMESTAMP WHERE id = 562 AND net_capacity_mw = 1256.0 AND reference_power_mw = 1256.0;
-- R5 round2:round2:O0642 Browns Ferry 1 net_capacity_mw,reference_power_mw (+ capacity_changes id 15 net): '1256.0' -> '1227'
UPDATE capacity_changes SET net_capacity_mw = 1227.0 WHERE id = 15 AND reactor_id = 562 AND net_capacity_mw = 1256.0;
-- R5 round2:round2:O0643 Browns Ferry 2 net_capacity_mw,reference_power_mw (+ capacity_changes id 18 net): '1256.0' -> '1208'
UPDATE reactors SET net_capacity_mw = 1208.0, reference_power_mw = 1208.0, updated_at = CURRENT_TIMESTAMP WHERE id = 563 AND net_capacity_mw = 1256.0 AND reference_power_mw = 1256.0;
-- R5 round2:round2:O0643 Browns Ferry 2 net_capacity_mw,reference_power_mw (+ capacity_changes id 18 net): '1256.0' -> '1208'
UPDATE capacity_changes SET net_capacity_mw = 1208.0 WHERE id = 18 AND reactor_id = 563 AND net_capacity_mw = 1256.0;
-- R5 round2:round2:O0644 Browns Ferry 3 net_capacity_mw,reference_power_mw (+ capacity_changes id 21 net): '1256.0' -> '1227'
UPDATE reactors SET net_capacity_mw = 1227.0, reference_power_mw = 1227.0, updated_at = CURRENT_TIMESTAMP WHERE id = 564 AND net_capacity_mw = 1256.0 AND reference_power_mw = 1256.0;
-- R5 round2:round2:O0644 Browns Ferry 3 net_capacity_mw,reference_power_mw (+ capacity_changes id 21 net): '1256.0' -> '1227'
UPDATE capacity_changes SET net_capacity_mw = 1227.0 WHERE id = 21 AND reactor_id = 564 AND net_capacity_mw = 1256.0;
-- R6 census_capacity:C1379 Kalinin 1 thermal_capacity_mw: '3000.0' -> '3120'
UPDATE reactors SET thermal_capacity_mw = 3120.0, updated_at = CURRENT_TIMESTAMP WHERE id = 367 AND thermal_capacity_mw = 3000.0;
-- R6 census_capacity:C1389 Kalinin 3 thermal_capacity_mw: '3200.0' -> '3120'
UPDATE reactors SET thermal_capacity_mw = 3120.0, updated_at = CURRENT_TIMESTAMP WHERE id = 369 AND thermal_capacity_mw = 3200.0;
-- R9 nov20:recheck:R240 Qinshan 2 4 commercial_operation: '2011-12-30' -> '2012-04-08'
UPDATE reactors SET commercial_operation = '2012-04-08', updated_at = CURRENT_TIMESTAMP WHERE id = 92 AND commercial_operation = '2011-12-30';
-- R10 census_future:F0004 Doel 1 planned_retirement: '2025-12-01' -> '2025-02-15'
UPDATE reactors SET planned_retirement = '2025-02-15', updated_at = CURRENT_TIMESTAMP WHERE id = 12 AND planned_retirement = '2025-12-01';
-- R10 census_future:F0005 Doel 2 planned_retirement: '2025-10-01' -> '2025-12-01'
UPDATE reactors SET planned_retirement = '2025-12-01', updated_at = CURRENT_TIMESTAMP WHERE id = 13 AND planned_retirement = '2025-10-01';
-- R10 census_future:F0006 Doel 3 planned_retirement: '2022-04-01' -> '2022-10-01'
UPDATE reactors SET planned_retirement = '2022-10-01', updated_at = CURRENT_TIMESTAMP WHERE id = 14 AND planned_retirement = '2022-04-01';
-- R10 census_future:F0008 Tihange 1 planned_retirement: '2025-07-01' -> '2025-10-01'
UPDATE reactors SET planned_retirement = '2025-10-01', updated_at = CURRENT_TIMESTAMP WHERE id = 16 AND planned_retirement = '2025-07-01';
-- R10 census_future:F0009 Tihange 2 planned_retirement: '2023-04-01' -> '2023-02-01'
UPDATE reactors SET planned_retirement = '2023-02-01', updated_at = CURRENT_TIMESTAMP WHERE id = 17 AND planned_retirement = '2023-04-01';
-- R10 census_future:F0233 Indian Point 2 licensed_until: '2033' -> '2024'
UPDATE reactors SET licensed_until = 2024, updated_at = CURRENT_TIMESTAMP WHERE id = 609 AND licensed_until = 2033;
-- R10 census_future:F0235 Indian Point 3 licensed_until: '2035' -> '2025'
UPDATE reactors SET licensed_until = 2025, updated_at = CURRENT_TIMESTAMP WHERE id = 610 AND licensed_until = 2035;
-- R10 census_future:F0253 Oyster Creek 1 licensed_until: '2039' -> '2029'
UPDATE reactors SET licensed_until = 2029, updated_at = CURRENT_TIMESTAMP WHERE id = 631 AND licensed_until = 2039;
-- R11 wp4c:hanbit1-notes+status Hanbit (Yonggwang) 1 status,suspended_since: 'Operational / NULL' -> 'Suspended / 2025-12-22'
UPDATE reactors SET status = 'Suspended', suspended_since = '2025-12-22', updated_at = CURRENT_TIMESTAMP WHERE id = 413 AND status = 'Operational' AND suspended_since IS NULL;
-- R12 census_future:F0013 Angra 3 expected_operation: '2031' -> 'NULL'
UPDATE reactors SET expected_operation = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 21 AND expected_operation = '2031';
-- R13 pris_only:Q3092 Nogent 1 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 181 AND model_id = 48;
-- R13 pris_only:Q3093 Nogent 2 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 182 AND model_id = 48;
-- R13 pris_only:Q3108 Penly 1 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 184 AND model_id = 48;
-- R13 pris_only:Q3109 Penly 2 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 189 AND model_id = 48;
-- R13 pris_only:Q3010 Cattenom 2 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 177 AND model_id = 48;
-- R13 pris_only:Q3011 Cattenom 3 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 183 AND model_id = 48;
-- R13 pris_only:Q3012 Cattenom 4 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 187 AND model_id = 48;
-- R13 companion:R13 P'4 (Cattenom 1) Cattenom 1 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 172 AND model_id = 48;
-- R13 companion:R13 P'4 (Belleville 1) Belleville 1 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 175 AND model_id = 48;
-- R13 companion:R13 P'4 (Belleville 2) Belleville 2 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 178 AND model_id = 48;
-- R13 companion:R13 P'4 (Golfech 1) Golfech 1 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 185 AND model_id = 48;
-- R13 companion:R13 P'4 (Golfech 2) Golfech 2 model_id: 'P4 REP 1300' -> "P'4 REP 1300"
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'P''4 REP 1300'), updated_at = CURRENT_TIMESTAMP WHERE id = 191 AND model_id = 48;
-- R13 nov20:recheck:R036 Tarapur 4 model_id: 'Horizontal pressure tube type' -> 'IPHWR-540'
UPDATE reactors SET model_id = (SELECT id FROM models WHERE name = 'IPHWR-540'), updated_at = CURRENT_TIMESTAMP WHERE id = 266 AND model_id = 63;
-- R3 plan:cap1000_snerdi [W030] Xudabao 1 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP WHERE id = 703 AND supplier_id = 13;
-- R3 plan:cap1000_snerdi [W031] Xudabao 2 supplier_id: 'CNNC' -> 'SNERDI'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'SNERDI'), updated_at = CURRENT_TIMESTAMP WHERE id = 704 AND supplier_id = 13;
-- round3:round3:T2744 Rooppur 1 status: 'Under Construction' -> 'Operational' (SECOND_CHECK_RIGHT)
UPDATE reactors SET status = 'Operational', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND status = 'Under Construction' AND grid_connection = '2026-11-17';
-- companion of round3:T2744 (Rooppur 1 status + grid) expected_status: 'DELAYED' -> 'CONNECTED'
UPDATE reactors SET expected_status = 'CONNECTED', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND status = 'Operational' AND grid_connection = '2026-11-17' AND expected_status = 'DELAYED';
-- companion of round3:T2744 (Rooppur 1 status + grid) commissioning_milestone: 'CRITICALITY' -> 'GRID'
UPDATE reactors SET commissioning_milestone = 'GRID', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND status = 'Operational' AND grid_connection = '2026-11-17' AND commissioning_milestone = 'CRITICALITY';
-- companion of round3:T2744 (Rooppur 1 status + grid) commissioning_milestone_date: '2026-10-11' -> '2026-11-17'
UPDATE reactors SET commissioning_milestone_date = '2026-11-17', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND status = 'Operational' AND grid_connection = '2026-11-17' AND commissioning_milestone_date = '2026-10-11';
-- companion of round3:T2744 (Rooppur 1 status + grid) commissioning_source: 'https://www.world-nuclear-news.org/articles/bangladeshs-rooppur-1-achieves-criticality' -> 'https://www.ans.org/news/2026-11-19/article-8591/bangladeshs-rooppur-begins-supplying-nuclear-electricity-to-grid/'
UPDATE reactors SET commissioning_source = 'https://www.ans.org/news/2026-11-19/article-8591/bangladeshs-rooppur-begins-supplying-nuclear-electricity-to-grid/', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND status = 'Operational' AND grid_connection = '2026-11-17' AND commissioning_source = 'https://www.world-nuclear-news.org/articles/bangladeshs-rooppur-1-achieves-criticality';
-- plan:missing_uc [W041] Bailong 2 *: '(none)' -> '{"plant_name": "Bailong", "unit_number": "2", "reactor_id": '
DELETE FROM planned_reactors WHERE id = 181 AND project_name = 'Bailong'  AND unit_number = '2'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Bailong_2_China');
-- plan:missing_uc [W042] Zhaoyuan 2 *: '(none)' -> '{"plant_name": "Zhaoyuan", "unit_number": "2", "reactor_id":'
DELETE FROM planned_reactors WHERE id = 178 AND project_name = 'Zhaoyuan' AND unit_number = '2'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Zhaoyuan_2_China');
-- pris_compare:missing_uc [W043] Haiyang 5 *: '(none)' -> '{"plant_name": "Haiyang", "unit_number": "5", "reactor_id": '
DELETE FROM planned_reactors WHERE id = 170 AND project_name = 'Haiyang'  AND unit_number = '5'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Haiyang_5_China');
-- pris_compare:missing_uc [W044] Sanao 4 *: '(none)' -> '{"plant_name": "Sanao", "unit_number": "4", "reactor_id": "S'
DELETE FROM planned_reactors WHERE id = 177 AND project_name = 'San''ao (Cangnan)' AND unit_number = '4'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Sanao_4_China');
-- extra:planned_dup [W049] Ningde 6 (planned_reactors id 184) *: 'present' -> 'DELETE'
DELETE FROM planned_reactors WHERE id = 184 AND project_name = 'Ningde'   AND unit_number = '6'
  AND EXISTS (SELECT 1 FROM reactors WHERE id = 733 AND plant_name = 'Ningde' AND unit_number = '6');
COMMIT;
