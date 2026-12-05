-- 042_2026_events.sql  Applied 2026-12-05 (statement by statement; all 38 hit exactly 1 row). Backup: nuclear_reactors.db.bak-pre042-20261205
-- Date: 2026-12-05. Built by audit/launch_2026-12/build_042.py from the 2026 events census
--   (audit/launch_2026-12/events_2026.md, events_2026.psv) and sources retrieved 2026-12-05.
-- Provenance: audit/launch_2026-12/042_rows.psv (one line per sourced value: url + quote + retrieved date).
-- Report: audit/launch_2026-12/042_report.md (test results, held items, census disagreements).
-- Every UPDATE is guarded on today's value; every INSERT on NOT EXISTS; lookup rows come before their use;
--   planned_reactors DELETEs require the new reactors row. A statement does nothing if the DB moved.
-- HELD (not here): Saeul 3 -> Operational (no source gives a grid-connection date); Tianwan 7 first criticality
--   (no day-level source); Kursk II-3 construction start (PRIS's revised 2025-12-24 is not confirmed by a primary
--   source and conflicts with the 29 Jan 2026 first-concrete reports; rule R9); Linglong One / Haiyang 3 expected
--   years (no retrieved source gives a new year); Linglong 1 milestone stays COLD_TESTS (hot tests under way, not
--   finished; HOT_TESTS means finished in this DB and in the projection's low path); Kemmerer 1 (no first
--   safety-related concrete yet; WNA: planned for 2027; added to planned_reactors instead) and Jizzakh SMR 1
--   (first safety-related concrete contested; not in PRIS; stays in planned_reactors) out of reactors.
-- Section 10 (Wolsong 2) is beyond the census. Section 11: team-lead watch items.
-- Statements: 38. Backup first: nuclear_reactors.db.bak-pre042-<date>

BEGIN TRANSACTION;

-- ===== 1. First criticality (census rows 2, 3, 5, 6, 7)
-- [01] Saeul 3 (id 435) first_criticality: NULL -> '2026-04-12'
UPDATE reactors SET first_criticality = '2026-04-12', updated_at = CURRENT_TIMESTAMP WHERE id = 435 AND first_criticality IS NULL;
-- [02] PFBR 1 (id 254) first_criticality: NULL -> '2026-04-06'
UPDATE reactors SET first_criticality = '2026-04-06', updated_at = CURRENT_TIMESTAMP WHERE id = 254 AND first_criticality IS NULL;
-- [03] Rooppur 1 (id 7) first_criticality: NULL -> '2026-10-11'
UPDATE reactors SET first_criticality = '2026-10-11', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND first_criticality IS NULL;
-- [04] Rajasthan 8 (id 262) first_criticality: NULL -> '2026-11-30'
UPDATE reactors SET first_criticality = '2026-11-30', updated_at = CURRENT_TIMESTAMP WHERE id = 262 AND first_criticality IS NULL;
-- [05] Sanao 2 (id 693) first_criticality: NULL -> '2026-12-02'
UPDATE reactors SET first_criticality = '2026-12-02', updated_at = CURRENT_TIMESTAMP WHERE id = 693 AND first_criticality IS NULL;

-- ===== 2. Commissioning milestone (census rows 6, 7)
-- [06] Rajasthan 8 (id 262) commissioning_milestone: 'FUEL_LOAD' -> 'CRITICALITY'
UPDATE reactors SET commissioning_milestone = 'CRITICALITY', updated_at = CURRENT_TIMESTAMP WHERE id = 262 AND commissioning_milestone = 'FUEL_LOAD';
-- [07] Rajasthan 8 (id 262) commissioning_milestone_date: '2026-09-19' -> '2026-11-30'
UPDATE reactors SET commissioning_milestone_date = '2026-11-30', updated_at = CURRENT_TIMESTAMP WHERE id = 262 AND commissioning_milestone_date = '2026-09-19';
-- [08] Rajasthan 8 (id 262) commissioning_source: 'https://world-nuclear-news.org/articles/indian-plants-celebrate-fuel-loading-milestones' -> 'https://www.world-nuclear-news.org/articles/first-criticality-for-indian-plant'
UPDATE reactors SET commissioning_source = 'https://www.world-nuclear-news.org/articles/first-criticality-for-indian-plant', updated_at = CURRENT_TIMESTAMP WHERE id = 262 AND commissioning_source = 'https://world-nuclear-news.org/articles/indian-plants-celebrate-fuel-loading-milestones';
-- [09] Sanao 2 (id 693) commissioning_milestone: 'HOT_TESTS' -> 'CRITICALITY'
UPDATE reactors SET commissioning_milestone = 'CRITICALITY', updated_at = CURRENT_TIMESTAMP WHERE id = 693 AND commissioning_milestone = 'HOT_TESTS';
-- [10] Sanao 2 (id 693) commissioning_milestone_date: '2026-04-28' -> '2026-12-02'
UPDATE reactors SET commissioning_milestone_date = '2026-12-02', updated_at = CURRENT_TIMESTAMP WHERE id = 693 AND commissioning_milestone_date = '2026-04-28';
-- [11] Sanao 2 (id 693) commissioning_source: 'https://www.world-nuclear-news.org/articles/hot-tests-completed-at-second-sanao-unit' -> 'https://www.world-nuclear-news.org/articles/second-sanao-unit-achieves-first-criticality'
UPDATE reactors SET commissioning_source = 'https://www.world-nuclear-news.org/articles/second-sanao-unit-achieves-first-criticality', updated_at = CURRENT_TIMESTAMP WHERE id = 693 AND commissioning_source = 'https://www.world-nuclear-news.org/articles/hot-tests-completed-at-second-sanao-unit';

-- ===== 3. Commercial operation (census rows 8, 9)
-- [12] Taipingling 2 (id 99) commercial_operation: NULL -> '2026-08-03'
UPDATE reactors SET commercial_operation = '2026-08-03', updated_at = CURRENT_TIMESTAMP WHERE id = 99 AND commercial_operation IS NULL AND status = 'Operational';
-- [13] Tianwan 7 (id 707) commercial_operation: NULL -> '2026-12-01'
UPDATE reactors SET commercial_operation = '2026-12-01', updated_at = CURRENT_TIMESTAMP WHERE id = 707 AND commercial_operation IS NULL AND status = 'Operational';

-- ===== 4. Offline awaiting continued operation -> Suspended (census row 10; Kori 3/4 status question; rule R11)
-- [14] Hanbit (Yonggwang) 2 (id 414) status,suspended_since: 'Operational / NULL' -> 'Suspended / 2026-09-11'
UPDATE reactors SET status = 'Suspended', suspended_since = '2026-09-11', updated_at = CURRENT_TIMESTAMP WHERE id = 414 AND status = 'Operational' AND suspended_since IS NULL;
-- [15] Kori 3 (id 427) status,suspended_since: 'Operational / NULL' -> 'Suspended / 2024-09-28'
UPDATE reactors SET status = 'Suspended', suspended_since = '2024-09-28', updated_at = CURRENT_TIMESTAMP WHERE id = 427 AND status = 'Operational' AND suspended_since IS NULL;
-- [16] Kori 4 (id 428) status,suspended_since: 'Operational / NULL' -> 'Suspended / 2025-08-06'
UPDATE reactors SET status = 'Suspended', suspended_since = '2025-08-06', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND status = 'Operational' AND suspended_since IS NULL;
-- [17] Hanbit (Yonggwang) 2 (id 414) notes: NULL -> 'Stopped on 11 September 2026 when its 40-year operating licence expired. It cannot restart until the regulator (NSSC) approves continued operation.'
UPDATE reactors SET notes = 'Stopped on 11 September 2026 when its 40-year operating licence expired. It cannot restart until the regulator (NSSC) approves continued operation.', updated_at = CURRENT_TIMESTAMP WHERE id = 414 AND notes IS NULL;
-- [18] Kori 3 (id 427) notes: NULL -> 'Stopped on 28 September 2024 when its operating licence expired. The regulator (NSSC) approved continued operation to September 2034 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.'
UPDATE reactors SET notes = 'Stopped on 28 September 2024 when its operating licence expired. The regulator (NSSC) approved continued operation to September 2034 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.', updated_at = CURRENT_TIMESTAMP WHERE id = 427 AND notes IS NULL;
-- [19] Kori 4 (id 428) notes: NULL -> 'Stopped on 6 August 2025 when its operating licence expired. The regulator (NSSC) approved continued operation to August 2035 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.'
UPDATE reactors SET notes = 'Stopped on 6 August 2025 when its operating licence expired. The regulator (NSSC) approved continued operation to August 2035 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND notes IS NULL;

-- ===== 5. Pickering 5-8 notes: planned removal, not confirmed
-- [20] Pickering 5 (id 47) notes: 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.' -> 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.'
UPDATE reactors SET notes = 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 47 AND notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.';
-- [21] Pickering 6 (id 48) notes: 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.' -> 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.'
UPDATE reactors SET notes = 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 48 AND notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.';
-- [22] Pickering 7 (id 49) notes: 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.' -> 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.'
UPDATE reactors SET notes = 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 49 AND notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.';
-- [23] Pickering 8 (id 50) notes: 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.' -> 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.'
UPDATE reactors SET notes = 'Scheduled to be removed from service by the end of September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.', updated_at = CURRENT_TIMESTAMP WHERE id = 50 AND notes = 'Removed from service in September 2026 for refurbishment. OPG expects refurbishment construction to start in early 2027 and the project to finish by the mid-2030s.';

-- ===== 6. New model row (lookup rows come before their use)
-- [24] models row 'HTR-PM600' (technology_id 5)
INSERT INTO models (name, technology_id) SELECT 'HTR-PM600', 5 WHERE NOT EXISTS (SELECT 1 FROM models WHERE name = 'HTR-PM600');

-- ===== 7. Missing under-construction units with confirmed first nuclear-island concrete (census rows 14-15)
-- [25] Xuwei 3 INSERT (Under Construction, start 2026-11-06)
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start, thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw, expected_operation, expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source, notes, created_at, updated_at)
SELECT 'Xuwei', '3', 'Xuwei_3_China', NULL, 9, 34.625076, 119.508261, 5, (SELECT id FROM models WHERE name = 'HTR-PM600'), 'HTR-PM600', NULL, NULL, 'CNNC', 'CNNC SuNeng Nuclear Power Co., Ltd.', 'Under Construction', '2026-11-06', 1500, 650, 600, 600, NULL, 'NO_DATE', 'https://www.world-nuclear-news.org/articles/construction-of-chinese-htgr-begins', 'CIVIL', '2026-11-06', 'https://www.news.cn/energy/20261110/72addac25ff04945be269ab1391cee27/c.html', 'Added 2026-12 (migration 042); moved from planned. High-temperature gas-cooled reactor (CNNC/Tsinghua brand Chilong One); first concrete for the nuclear island on 6 November 2026 (Xinhua; WNN; WNA). Capacities from the WNA reactor page (650 MWe gross, 600 MWe net, 1500 MWt); CNNC gives a rated capacity of 660 MWe (WNN). Not in IAEA PRIS as of 2026-12-05. Site coordinates, owner and operator as Xuwei 1.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Xuwei' AND unit_number = '3');
-- [26] Taishan 3 INSERT (Under Construction, start 2026-11-25)
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, supplier_id, owner, operator, status, construction_start, thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw, expected_operation, expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source, notes, created_at, updated_at)
SELECT 'Taishan', '3', 'Taishan_3_China', NULL, 9, 21.918, 112.982, 2, 30, 'HPR1000', NULL, NULL, 'CGN', 'CGN Taishan Second Nuclear Power Co., Ltd.', 'Under Construction', '2026-11-25', 3180, 1200, 1116, 1116, NULL, 'NO_DATE', 'https://www.world-nuclear-news.org/articles/construction-of-third-unit-at-taishan-begins', 'CIVIL', '2026-11-25', 'https://www.stdaily.com/web/gdxw/2026-11/25/content_619175.html', 'Added 2026-12 (migration 042); moved from planned. Hualong One (HPR1000), first concrete for the nuclear island at 10:18 on 25 November 2026 (Science and Technology Daily; WNN). Capacities from the WNA reactor page (1200 MWe gross, 1116 MWe net, 3180 MWt); CGN Power''s announcement of 26 Nov 2026 also gives 1200 MW. Not in IAEA PRIS as of 2026-12-05. Site coordinates from Taishan 1-2.', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Taishan' AND unit_number = '3');

-- ===== 8. reactor_details rows for the new units (no vendor fields; check 15)
-- [27] Xuwei 3 reactor_details (cooling None)
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, NULL FROM reactors r WHERE r.reactor_id = 'Xuwei_3_China' AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);
-- [28] Taishan 3 reactor_details (cooling Cooling tower (natural draft))
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, 'Cooling tower (natural draft)' FROM reactors r WHERE r.reactor_id = 'Taishan_3_China' AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);

-- ===== 9. planned_reactors: Taishan 3 and Xuwei 3 move to reactors; Kemmerer 1 added as planned; Jizzakh SMR 1 stays planned
-- [29] planned_reactors id 164 Taishan 3: DELETE (now in reactors as Taishan_3_China)
DELETE FROM planned_reactors WHERE id = 164 AND project_name = 'Taishan' AND unit_number = '3'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Taishan_3_China');
-- [30] planned_reactors id 175 Xuwei 3: DELETE (now in reactors as Xuwei_3_China)
DELETE FROM planned_reactors WHERE id = 175 AND project_name = 'Xuwei' AND unit_number = '3'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Xuwei_3_China');
-- [31] planned_reactors Kemmerer 1 INSERT (Planned; construction 2027, online 2031)
INSERT INTO planned_reactors (project_name, unit_number, country_id, site_location, technology_id, model, gross_capacity_mw, net_capacity_mw, vendor, vendor_country, is_export, expected_construction_start, expected_online, likelihood, likelihood_rating, status, notes, latitude, longitude, developer, thermal_capacity_mw)
SELECT 'Kemmerer', '1', 38, 'Lincoln County, Wyoming', 4, 'Natrium', 345, NULL, 'TerraPower', 'USA', 0, 2027, 2031, 'High', 1, 'Planned', 'NRC construction permit issued March 2026. TerraPower began non-nuclear plant construction in April 2026; first safety-related concrete is planned for 2027 (WNA). Commercial operation targeted for 2031 (ANS, Sep 2026). Natrium sodium-cooled fast reactor, 345 MWe gross, 840 MWt, coupled with molten-salt energy storage. Source: WNA, ANS, TerraPower', 41.70583333, -110.56055556, 'TerraPower', 840
WHERE NOT EXISTS (SELECT 1 FROM planned_reactors WHERE project_name = 'Kemmerer' AND unit_number = '1')
  AND NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 38 AND plant_name = 'Kemmerer');
-- [32] planned_reactors id 282 Jizzakh SMR 1 notes: 'FPC scheduled Mar 2026. Pit excavation started Oct 2025. First NPP for Uzbekistan. Source: WNN, Rosatom' -> 'Pit excavation started Oct 2025. The construction licence was issued on 4 June 2026, and a ceremony with a symbolic concrete pour marked the official start of construction (WNN, Daryo). WNA does not count that pour as the first safety-related concrete, and IAEA PRIS does not list the unit, so it stays planned here until first safety-related concrete is confirmed. First NPP for Uzbekistan. Source: WNN, Daryo, WNA, Rosatom'
UPDATE planned_reactors SET notes = 'Pit excavation started Oct 2025. The construction licence was issued on 4 June 2026, and a ceremony with a symbolic concrete pour marked the official start of construction (WNN, Daryo). WNA does not count that pour as the first safety-related concrete, and IAEA PRIS does not list the unit, so it stays planned here until first safety-related concrete is confirmed. First NPP for Uzbekistan. Source: WNN, Daryo, WNA, Rosatom'
WHERE id = 282 AND project_name = 'Jizzakh SMR' AND unit_number = '1' AND notes = 'FPC scheduled Mar 2026. Pit excavation started Oct 2025. First NPP for Uzbekistan. Source: WNN, Rosatom';

-- ===== 10. Wolsong 2 offline since its outage began on 1 Sep 2025; licence expired 1 Nov 2026 (rule R11; beyond the census)
-- [33] Wolsong 2 (id 440) status,suspended_since: 'Operational / NULL' -> 'Suspended / 2025-09-01'
UPDATE reactors SET status = 'Suspended', suspended_since = '2025-09-01', updated_at = CURRENT_TIMESTAMP WHERE id = 440 AND status = 'Operational' AND suspended_since IS NULL;
-- [34] Wolsong 2 (id 440) notes: NULL -> 'Shut down at 16:00 on 1 September 2025 for a planned maintenance outage, and has not produced power since: pipe supports were found installed differently from the design drawings. Its 30-year operating licence (design life) ended on 1 November 2026. KHNP applied to the regulator (NSSC) for continued operation on 29 October 2026.'
UPDATE reactors SET notes = 'Shut down at 16:00 on 1 September 2025 for a planned maintenance outage, and has not produced power since: pipe supports were found installed differently from the design drawings. Its 30-year operating licence (design life) ended on 1 November 2026. KHNP applied to the regulator (NSSC) for continued operation on 29 October 2026.', updated_at = CURRENT_TIMESTAMP WHERE id = 440 AND notes IS NULL;

-- ===== 11. Watch items (team-lead, 2026-12-05): Saeul 3 expected date, Linglong 1 status
-- [35] Saeul 3 (id 435) expected_operation: '2026-10' -> NULL (October 2026 target passed; no new date in any retrieved source)
UPDATE reactors SET expected_operation = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 435 AND expected_operation = '2026-10' AND status = 'Under Construction';
-- [36] Saeul 3 (id 435) expected_source: 'https://www.powermag.com/saeul-3s-nine-year-nuclear-odyssey-to-operation/' -> 'https://world-nuclear.org/our-association/publications/world-nuclear-outlook-report/south-korea---world-nuclear-outlook-report'
UPDATE reactors SET expected_source = 'https://world-nuclear.org/our-association/publications/world-nuclear-outlook-report/south-korea---world-nuclear-outlook-report', updated_at = CURRENT_TIMESTAMP WHERE id = 435 AND expected_source = 'https://www.powermag.com/saeul-3s-nine-year-nuclear-odyssey-to-operation/' AND status = 'Under Construction';
-- [37] Saeul 3 (id 435) notes: "Construction halted, restored following Citizen's Jury" -> "Construction halted, restored following Citizen's Jury. First criticality on 12 April 2026. Commissioning tests were halted by an automatic shutdown in August 2026 (the NSSC attributed it to operator error) and a manual shutdown in September after a turbine-side steam leak. KHNP had been aiming for commercial operation in October 2026 (WNA, 24 November 2026)."
UPDATE reactors SET notes = 'Construction halted, restored following Citizen''s Jury. First criticality on 12 April 2026. Commissioning tests were halted by an automatic shutdown in August 2026 (the NSSC attributed it to operator error) and a manual shutdown in September after a turbine-side steam leak. KHNP had been aiming for commercial operation in October 2026 (WNA, 24 November 2026).', updated_at = CURRENT_TIMESTAMP WHERE id = 435 AND notes = 'Construction halted, restored following Citizen''s Jury';
-- [38] Linglong 1 (id 691) notes: NULL -> 'Cold functional tests were completed in October 2025. Hot functional tests were under way by 14 October 2026, with the aim of loading fuel within the year (WNN).'
UPDATE reactors SET notes = 'Cold functional tests were completed in October 2025. Hot functional tests were under way by 14 October 2026, with the aim of loading fuel within the year (WNN).', updated_at = CURRENT_TIMESTAMP WHERE id = 691 AND notes IS NULL;

COMMIT;
