-- 045_2026_construction_starts.sql  NOT YET APPLIED. Drafted 2026-12-12 for Griffin's review. Applies after 044.
-- What: two 2026 construction starts requested by Madi (2026 in nuclear story): Gorakhpur 1 (India) and
--   Jizzakh SMR 1 (Uzbekistan, a new country). After this: 2026 construction starts 15 -> 17, under construction 80 -> 82.
-- Provenance: audit/launch_2026-12/045/045_rows.psv (source URL + what it says, per value).
-- HELD (not here), with reasons:
--   Gorakhpur 2: the 14 Aug 2026 pour was for the ECCS pit of Nuclear Building-01 (unit 1); no source reports first
--     concrete for unit 2, and NPCIL's schedule has unit 2 about six months behind unit 1. Stays in planned_reactors.
--   Jizzakh SMR 2: no source reports its first concrete; Rosatom expects both foundation slabs done by end-2026.
--   Saeul 3 grid connection: still no dated source (a load-rejection test on 11 Aug 2026 implies it was grid-connected
--     before then, but no source gives the date).
-- DECISION FOR GRIFFIN: migration 042 kept Jizzakh SMR 1 in planned_reactors ("first safety-related concrete contested;
--   not in PRIS; WNA does not count the pour"). Since then: the construction licence was issued 4 June 2026 and Rosatom
--   reports that concrete pouring for the first unit's foundation slab began on 4 June (via UzDaily/TASS); NEI reports
--   "First concrete was poured in June ... for the first unit". This file moves it to reactors on that basis. Not
--   re-checked here: WNA's current position and PRIS listing. If either still disagrees, drop statements [04]-[07].
-- Guards: every INSERT on NOT EXISTS; planned_reactors DELETE requires the new reactors row; every UPDATE on today's value.
-- Statements: 8. Backup first: nuclear_reactors.db.bak-pre045-<date>.

BEGIN TRANSACTION;

-- ===== 1. Gorakhpur 1 (India): first pour of concrete 14 Aug 2026
-- [01] Gorakhpur 1 INSERT (Under Construction, start 2026-08-14); design values as Kakrapar 3/4 (same PHWR-700 design)
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start, thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw, expected_operation, expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source, notes, created_at, updated_at)
SELECT 'Gorakhpur', '1', 'Gorakhpur_1_India', NULL, 15, 29.44139, 75.63222, 1, 64, 'PHWR-700', NULL, 21, 'NPCIL', 'NUCLEAR POWER CORPORATION OF INDIA, LTD.', 'Under Construction', '2026-08-14', 2166, 700, 630, 630, NULL, 'NO_DATE', NULL, 'CIVIL', '2026-08-14', 'https://www.psuconnect.in/psu-news/ghavp-units-1-2-first-concrete-pour-for-eccs-pit-marks-nuclear-project-milestone/63464', 'Added 2026-12 (migration 045). Gorakhpur Haryana Anu Vidyut Pariyojana (GHAVP), Fatehabad district, Haryana. First pour of concrete began on 14 August 2026 for the Emergency Core Cooling System pit of Nuclear Building-01, safety-related nuclear-grade concrete (about 450 m3). AERB consented to first pour for units 1-2 in 2020. The Indian government has counted units 1-2 as under construction since 2018; this database, like IAEA PRIS, counts from first concrete. Thermal, gross and net capacities as Kakrapar 3-4 (same PHWR-700 design). Not in IAEA PRIS as of 2026-12-12. Coordinates: Wikipedia GeoData.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 15 AND plant_name = 'Gorakhpur' AND unit_number = '1');
-- [02] Gorakhpur 1 reactor_details (cooling as Kakrapar 3-4)
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, 'Cooling tower (natural draft)' FROM reactors r WHERE r.reactor_id = 'Gorakhpur_1_India' AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);
-- [03] planned_reactors id 211 Gorakhpur 2 notes: stale 'FPC Oct 2025' -> sourced unit 1 date; unit 2 still planned
UPDATE planned_reactors SET notes = 'Unit 1 first pour of concrete on 14 August 2026 (ECCS pit, Nuclear Building-01). Unit 2 is to follow about six months after unit 1 (NPCIL schedule, WNN July 2025); no first concrete for unit 2 reported as of 2026-12-12. AERB consent for first pour of units 1-2 granted 2020.'
WHERE id = 211 AND project_name = 'Gorakhpur' AND unit_number = '2' AND notes = '6-month gap from Unit 1 (FPC Oct 2025). AERB consent granted. Source: WNN Jul 2025';

-- ===== 2. Jizzakh SMR 1 (Uzbekistan, first unit in the country): first concrete 4 Jun 2026 (see DECISION above)
-- [04] models row 'RITM-200N' (technology_id 2, PWR)
INSERT INTO models (name, technology_id) SELECT 'RITM-200N', 2 WHERE NOT EXISTS (SELECT 1 FROM models WHERE name = 'RITM-200N');
-- [05] Jizzakh SMR 1 INSERT (Under Construction, start 2026-06-04)
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start, thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw, expected_operation, expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source, notes, created_at, updated_at)
SELECT 'Jizzakh SMR', '1', 'Jizzakh_SMR_1_Uzbekistan', NULL, 43, 40.58333, 67.33333, 2, (SELECT id FROM models WHERE name = 'RITM-200N'), 'RITM-200N', NULL, 29, 'Uzatom', NULL, 'Under Construction', '2026-06-04', 190, 55, 50, 50, NULL, 'NO_DATE', NULL, 'CIVIL', '2026-06-04', 'https://wnn.world-nuclear.org/articles/ceremony-to-mark-first-concrete-for-uzbekistan-smr', 'Added 2026-12 (migration 045); moved from planned. Uzbekistan''s first nuclear power unit, part of the integrated Jizzakh plant (Farish district, Jizzakh region): two RITM-200N SMRs and two VVER-1000 units. Built by Rosatom (Atomstroyexport). The construction licence was issued on 4 June 2026, and first concrete for the unit''s foundation was poured that day at a ceremony marking the official start of construction (WNN; Daryo; Rosatom via UzDaily). The 24 March 2026 concrete works were preparatory (base beneath the reactor building) and are not counted as the start. Not in IAEA PRIS as of 2026-12-12. RITM-200N: 190 MWt, 55 MWe (WNN). Coordinates: Wikipedia GeoData (Uzbekistan Nuclear Power Plant), given only to the minute (40 35 N, 67 20 E), so approximate.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 43 AND plant_name = 'Jizzakh SMR' AND unit_number = '1');
-- [06] Jizzakh SMR 1 reactor_details (cooling not sourced)
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, NULL FROM reactors r WHERE r.reactor_id = 'Jizzakh_SMR_1_Uzbekistan' AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);
-- [07] planned_reactors id 282 Jizzakh SMR 1: DELETE (now in reactors as Jizzakh_SMR_1_Uzbekistan)
DELETE FROM planned_reactors WHERE id = 282 AND project_name = 'Jizzakh SMR' AND unit_number = '1'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Jizzakh_SMR_1_Uzbekistan');
-- [08] planned_reactors id 283 Jizzakh SMR 2 notes -> sourced status
UPDATE planned_reactors SET notes = 'Second RITM-200N unit at the integrated Jizzakh plant. Unit 1 first concrete 4 June 2026. Rosatom expects concrete for the foundation slabs of both small units to be finished by end-2026 (Likhachev via TASS/UzDaily); no first concrete for unit 2 reported as of 2026-12-12. Source: WNN, UzDaily'
WHERE id = 283 AND project_name = 'Jizzakh SMR' AND unit_number = '2' AND notes = 'Second SMR unit, 6 months after unit 1. Source: WNN';
COMMIT;
