-- 040_residual_audit_fixes.sql
-- Date: 2026-11-14, rebuilt 2026-11-20 (APPLIED 2026-11-27 on Griffin's go, after backup nuclear_reactors.db.bak-pre040-2026-11-27)
-- Description: corrections confirmed by the Nov 13 residual-error-rate audit (random sample of 3,000 values +
--   full censuses of owner/operator, licence/retirement/expected dates, supply chain, capacity, design, name/location
--   + Opus adjudication of every hard disagreement with a fresh PRIS pull). Each row: 2 independent checkers,
--   an Opus adjudicator with a fetched source + quote, then an Opus normalizer for house format.
--   Definition-dependent rows are NOT here; see audit/residual_2026-11/fix_held.json: every owner/operator row and
--   every planned_retirement/licensed_until/expected_operation row on a unit whose status is Shutdown (Decides 2, 6),
--   US net EIA-vs-PRIS (Decide 5), capacity_changes rows, the estuary cooling labels (Decide 7). A reactor-column is
--   held whole when any of its rows is held or its normalized verdicts disagree.
-- Owner/operator values use the spelling the live DB already has for the same company.
-- licence/retirement/expected dates keep the live row's format (YYYY / YYYY-MM / YYYY-MM-DD); coarser sources are held.
-- Vendor fields guarded by validator check 15 (constructor, architect_engineer, turbine_supplier,
--   pressure_vessel_manufacturer) are NOT here: they are model-adjudicated, so they sit in the separate draft
--   migrations/040b_vendor_fixes_model_adjudicated.sql. 040 adds no line to verification_2026-07/final_verdicts.psv.
-- Provenance (per row, source URL + verbatim quote): audit/residual_2026-11/040_rows.psv.
-- Every UPDATE is guarded on the live value at build time, so a row changed since then is left alone.
-- Rows: 143. Built by audit/residual_2026-11/build_040.py. Backup first: nuclear_reactors.db.bak-pre040-<date>

BEGIN TRANSACTION;
-- owner:O1338 Peach Bottom 3 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 639 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1340 Perry 1 operator: 'FIRST ENERGY NUCLEAR OPERATING CO.' -> 'Vistra Operations Company, LLC'
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 640 AND operator = 'FIRST ENERGY NUCLEAR OPERATING CO.';
-- item_outcomes.json:S2105 Quad Cities 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 647 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1356 Quad Cities 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 648 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1362 Robinson (H B Robinson) 2 operator: 'Progress Energy' -> 'Duke Energy Progress, LLC'
UPDATE reactors SET operator = 'Duke Energy Progress, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 651 AND operator = 'Progress Energy';
-- owner:O1400 Susquehanna 1 operator: 'PPL Susquehanna, LLC' -> 'Susquehanna Nuclear, LLC'
UPDATE reactors SET operator = 'Susquehanna Nuclear, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 670 AND operator = 'PPL Susquehanna, LLC';
-- owner:O1402 Susquehanna 2 operator: 'PPL Susquehanna, LLC' -> 'Susquehanna Nuclear, LLC'
UPDATE reactors SET operator = 'Susquehanna Nuclear, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 671 AND operator = 'PPL Susquehanna, LLC';
-- census_future:F0219 Dresden 2 licensed_until: 2029 -> '2049'
UPDATE reactors SET licensed_until = '2049', updated_at = CURRENT_TIMESTAMP WHERE id = 587 AND licensed_until = '2029';
-- census_future:F0259 Peach Bottom 2 licensed_until: 2033 -> '2053'
UPDATE reactors SET licensed_until = '2053', updated_at = CURRENT_TIMESTAMP WHERE id = 638 AND licensed_until = '2033';
-- census_future:F0260 Peach Bottom 3 licensed_until: 2034 -> '2054'
UPDATE reactors SET licensed_until = '2054', updated_at = CURRENT_TIMESTAMP WHERE id = 639 AND licensed_until = '2034';
-- census_future:F0169 Akkuyu 1 expected_operation: '2026' -> '2027'
UPDATE reactors SET expected_operation = '2027', updated_at = CURRENT_TIMESTAMP WHERE id = 480 AND expected_operation = '2026';
-- owner:O1190 Brunswick 1 operator: 'Progress Energy' -> 'Duke Energy Progress, LLC'
UPDATE reactors SET operator = 'Duke Energy Progress, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 565 AND operator = 'Progress Energy';
-- owner:O1192 Brunswick 2 operator: 'Progress Energy' -> 'Duke Energy Progress, LLC'
UPDATE reactors SET operator = 'Duke Energy Progress, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 566 AND operator = 'Progress Energy';
-- owner:O1194 Byron 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 567 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1196 Byron 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 568 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1202 Calvert Cliffs 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 570 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1204 Calvert Cliffs 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 571 AND operator = 'Exelon Generation Co., LLC';
-- item_outcomes.json:S2810 Clinton 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 574 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1222 Cooper 1 operator: 'Entergy Nuclear Operations, Inc.' -> 'Nebraska Public Power District'
UPDATE reactors SET operator = 'Nebraska Public Power District', updated_at = CURRENT_TIMESTAMP WHERE id = 580 AND operator = 'Entergy Nuclear Operations, Inc.';
-- owner:O1226 Davis Besse 1 operator: 'FIRST ENERGY NUCLEAR OPERATING CO.' -> 'Vistra Operations Company, LLC'
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 583 AND operator = 'FIRST ENERGY NUCLEAR OPERATING CO.';
-- owner:O1234 Dresden 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 587 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1236 Dresden 3 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 588 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1250 Fitzpatrick (James A. Fitzpatrick) 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 595 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1258 Ginna (R. E. Ginna) 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 599 AND operator = 'Exelon Generation Co., LLC';
-- item_outcomes.json:S2230 Harris (Shearon Harris) 1 operator: 'Progress Energy' -> 'Duke Energy Progress, LLC'
UPDATE reactors SET operator = 'Duke Energy Progress, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 603 AND operator = 'Progress Energy';
-- owner:O1284 LaSalle 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 613 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1286 LaSalle 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 614 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1290 Limerick 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 615 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1292 Limerick 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 616 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1324 Palisades 1 operator: 'Entergy Nuclear Operations, Inc.' -> 'Palisades Energy, LLC'
UPDATE reactors SET operator = 'Palisades Energy, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND operator = 'Entergy Nuclear Operations, Inc.';
-- owner:O1336 Peach Bottom 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 638 AND operator = 'Exelon Generation Co., LLC';
-- item_outcomes.json:S2123 BREST 1 owner: 'Rosenergoatom' -> 'Siberian Chemical Combine'
UPDATE reactors SET owner = 'Siberian Chemical Combine', updated_at = CURRENT_TIMESTAMP WHERE id = 727 AND owner = 'Rosenergoatom';
-- owner:O0106 Bailong 1 owner: 'CNNC' -> 'State Power Investment Corporation'
UPDATE reactors SET owner = 'State Power Investment Corporation', updated_at = CURRENT_TIMESTAMP WHERE id = 716 AND owner = 'CNNC';
-- owner:O0055 Bruce 1 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 28 AND owner = 'Bruce Power';
-- item_outcomes.json:S0180 Bruce 2 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 29 AND owner = 'Bruce Power';
-- owner:O0059 Bruce 3 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 30 AND owner = 'Bruce Power';
-- owner:O0061 Bruce 4 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 31 AND owner = 'Bruce Power';
-- owner:O0063 Bruce 5 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 32 AND owner = 'Bruce Power';
-- owner:O0065 Bruce 6 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 33 AND owner = 'Bruce Power';
-- owner:O0067 Bruce 7 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 34 AND owner = 'Bruce Power';
-- owner:O0069 Bruce 8 owner: 'Bruce Power' -> 'OPG'
UPDATE reactors SET owner = 'OPG', updated_at = CURRENT_TIMESTAMP WHERE id = 35 AND owner = 'Bruce Power';
-- item_outcomes.json:S1162 Catawba 2 owner: 'Duke Energy Carolinas, LLC' -> 'NCMPA1'
UPDATE reactors SET owner = 'NCMPA1', updated_at = CURRENT_TIMESTAMP WHERE id = 573 AND owner = 'Duke Energy Carolinas, LLC';
-- owner:O0173 Lianjiang 1 owner: 'CGN' -> 'State Power Investment Corporation'
UPDATE reactors SET owner = 'State Power Investment Corporation', updated_at = CURRENT_TIMESTAMP WHERE id = 711 AND owner = 'CGN';
-- owner:O0175 Lianjiang 2 owner: 'CGN' -> 'State Power Investment Corporation'
UPDATE reactors SET owner = 'State Power Investment Corporation', updated_at = CURRENT_TIMESTAMP WHERE id = 712 AND owner = 'CGN';
-- owner:O0191 Lufeng 5 owner: 'CNNC' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 701 AND owner = 'CNNC';
-- item_outcomes.json:S0085 Lufeng 6 owner: 'CNNC' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 702 AND owner = 'CNNC';
-- census_future:F0080 Kudankulam 4 expected_operation: '2027' -> '2028'
UPDATE reactors SET expected_operation = '2028', updated_at = CURRENT_TIMESTAMP WHERE id = 249 AND expected_operation = '2027';
-- census_future:F0052 Xudabao 4 expected_operation: '2027' -> '2028'
UPDATE reactors SET expected_operation = '2028', updated_at = CURRENT_TIMESTAMP WHERE id = 706 AND expected_operation = '2027';
-- item_outcomes.json:S0476 Dresden 3 cooling_type: 'Once-through (river)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 588 AND cooling_type = 'Once-through (river)';
-- item_outcomes.json:S0647 CFR 1 plant_name,unit_number: 'CFR | 1' -> 'Xiapu | 1'
UPDATE reactors SET plant_name = 'Xiapu', unit_number = '1', updated_at = CURRENT_TIMESTAMP WHERE id = 54 AND plant_name = 'CFR' AND unit_number = '1';
-- pris:P037 Mochovce 4 status: 'Under Construction' -> 'Operational'
UPDATE reactors SET status = 'Operational', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND status = 'Under Construction';
-- item_outcomes.json:S2392 G3 3 construction_start: '1955-03-01' -> '1956-03-01'
UPDATE reactors SET construction_start = '1956-03-01', updated_at = CURRENT_TIMESTAMP WHERE id = 128 AND construction_start = '1955-03-01';
-- pris:P001 Doel 4 commercial_operation: '1985-09-01' -> '1985-07-01'
UPDATE reactors SET commercial_operation = '1985-07-01', updated_at = CURRENT_TIMESTAMP WHERE id = 15 AND commercial_operation = '1985-09-01';
-- pris:P006 Fessenheim 2 commercial_operation: '1977-10-07' -> '1978-04-01'
UPDATE reactors SET commercial_operation = '1978-04-01', updated_at = CURRENT_TIMESTAMP WHERE id = 164 AND commercial_operation = '1977-10-07';
-- pris:P020 Bilibino 1 permanent_shutdown: '2019-01-14' -> '2018-03-23'
UPDATE reactors SET permanent_shutdown = '2018-03-23', updated_at = CURRENT_TIMESTAMP WHERE id = 363 AND permanent_shutdown = '2019-01-14';
-- owner:O1021 Oskarshamn 3 owner: 'E.On (OKG Aktiebolag)' -> 'Uniper (OKG Aktiebolag)'
UPDATE reactors SET owner = 'Uniper (OKG Aktiebolag)', updated_at = CURRENT_TIMESTAMP WHERE id = 461 AND owner = 'E.On (OKG Aktiebolag)';
-- owner:O0554 Paks 5 owner: 'MVM Paks Nuclear Power Plant Ltd' -> 'Paks II Ltd.'
UPDATE reactors SET owner = 'Paks II Ltd.', updated_at = CURRENT_TIMESTAMP WHERE id = 729 AND owner = 'MVM Paks Nuclear Power Plant Ltd';
-- owner:O1323 Palisades 1 owner: 'Palisades Energy, LLC' -> 'Holtec Palisades, LLC'
UPDATE reactors SET owner = 'Holtec Palisades, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND owner = 'Palisades Energy, LLC';
-- owner:O0209 Qinshan 2 1 owner: 'Qinshan Nuclear Power Company' -> 'Nuclear Power Plant Qinshan Joint Venture Company'
UPDATE reactors SET owner = 'Nuclear Power Plant Qinshan Joint Venture Company', updated_at = CURRENT_TIMESTAMP WHERE id = 89 AND owner = 'Qinshan Nuclear Power Company';
-- item_outcomes.json:S0568 Qinshan 2 2 owner: 'Qinshan Nuclear Power Company' -> 'Nuclear Power Plant Qinshan Joint Venture Company'
UPDATE reactors SET owner = 'Nuclear Power Plant Qinshan Joint Venture Company', updated_at = CURRENT_TIMESTAMP WHERE id = 90 AND owner = 'Qinshan Nuclear Power Company';
-- owner:O0213 Qinshan 2 3 owner: 'Qinshan Nuclear Power Company' -> 'Nuclear Power Plant Qinshan Joint Venture Company'
UPDATE reactors SET owner = 'Nuclear Power Plant Qinshan Joint Venture Company', updated_at = CURRENT_TIMESTAMP WHERE id = 91 AND owner = 'Qinshan Nuclear Power Company';
-- owner:O0215 Qinshan 2 4 owner: 'Qinshan Nuclear Power Company' -> 'Nuclear Power Plant Qinshan Joint Venture Company'
UPDATE reactors SET owner = 'Nuclear Power Plant Qinshan Joint Venture Company', updated_at = CURRENT_TIMESTAMP WHERE id = 92 AND owner = 'Qinshan Nuclear Power Company';
-- item_outcomes.json:S1592 Qinshan 3 1 owner: 'Qinshan Nuclear Power Company' -> 'Qinshan Third Nuclear Power Company'
UPDATE reactors SET owner = 'Qinshan Third Nuclear Power Company', updated_at = CURRENT_TIMESTAMP WHERE id = 93 AND owner = 'Qinshan Nuclear Power Company';
-- owner:O0219 Qinshan 3 2 owner: 'Qinshan Nuclear Power Company' -> 'Qinshan Third Nuclear Power Company'
UPDATE reactors SET owner = 'Qinshan Third Nuclear Power Company', updated_at = CURRENT_TIMESTAMP WHERE id = 94 AND owner = 'Qinshan Nuclear Power Company';
-- item_outcomes.json:S0329 Sanao 1 owner: 'CNNC' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 692 AND owner = 'CNNC';
-- owner:O0223 Sanao 2 owner: 'CNNC' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 693 AND owner = 'CNNC';
-- owner:O0225 Sanao 3 owner: 'CNNC' -> 'CGN'
UPDATE reactors SET owner = 'CGN', updated_at = CURRENT_TIMESTAMP WHERE id = 694 AND owner = 'CNNC';
-- item_outcomes.json:S2180 Shidaowan 1 owner: 'State Power Investment Corporation' -> 'China Huaneng Group'
UPDATE reactors SET owner = 'China Huaneng Group', updated_at = CURRENT_TIMESTAMP WHERE id = 731 AND owner = 'State Power Investment Corporation';
-- item_outcomes.json:S0899 Shidaowan 2 owner: 'State Power Investment Corporation' -> 'China Huaneng Group'
UPDATE reactors SET owner = 'China Huaneng Group', updated_at = CURRENT_TIMESTAMP WHERE id = 732 AND owner = 'State Power Investment Corporation';
-- owner:O1429 Wolf Creek 1 owner: 'Wolf Creek Nuclear Optg Corp' -> 'Evergy'
UPDATE reactors SET owner = 'Evergy', updated_at = CURRENT_TIMESTAMP WHERE id = 685 AND owner = 'Wolf Creek Nuclear Optg Corp';
-- owner:O0271 Xudabao 1 owner: 'State Power Investment Corporation' -> 'CNNC'
UPDATE reactors SET owner = 'CNNC', updated_at = CURRENT_TIMESTAMP WHERE id = 703 AND owner = 'State Power Investment Corporation';
-- owner:O0273 Xudabao 2 owner: 'State Power Investment Corporation' -> 'CNNC'
UPDATE reactors SET owner = 'CNNC', updated_at = CURRENT_TIMESTAMP WHERE id = 704 AND owner = 'State Power Investment Corporation';
-- owner:O1172 Beaver Valley 1 operator: 'FIRST ENERGY NUCLEAR OPERATING CO.' -> 'Vistra Operations Company, LLC'
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 556 AND operator = 'FIRST ENERGY NUCLEAR OPERATING CO.';
-- owner:O1174 Beaver Valley 2 operator: 'FIRST ENERGY NUCLEAR OPERATING CO.' -> 'Vistra Operations Company, LLC'
UPDATE reactors SET operator = 'Vistra Operations Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 557 AND operator = 'FIRST ENERGY NUCLEAR OPERATING CO.';
-- owner:O1180 Braidwood 1 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 560 AND operator = 'Exelon Generation Co., LLC';
-- owner:O1182 Braidwood 2 operator: 'Exelon Generation Co., LLC' -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 561 AND operator = 'Exelon Generation Co., LLC';
-- census_nameloc:N1079 Tomari 3 state_province: 'Hokaiddo' -> 'Hokkaido'
UPDATE reactors SET state_province = 'Hokkaido', updated_at = CURRENT_TIMESTAMP WHERE id = 332 AND state_province = 'Hokaiddo';
-- census_supply:S0854 Würgassen 1 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 217 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S1559 Almaraz 1 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 443 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S1264 Bilibino 1 cooling_type: 'Once-through (river)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 363 AND cooling_type = 'Once-through (river)';
-- census_supply:S1267 Bilibino 2 cooling_type: 'Once-through (river)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 364 AND cooling_type = 'Once-through (river)';
-- census_supply:S1270 Bilibino 3 cooling_type: 'Once-through (river)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 365 AND cooling_type = 'Once-through (river)';
-- census_supply:S1271 Bilibino 4 cooling_type: 'Once-through (river)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 366 AND cooling_type = 'Once-through (river)';
-- census_supply:S0015 Embalse 1 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (lake)'
UPDATE reactor_details SET cooling_type = 'Once-through (lake)' WHERE reactor_id = 4 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S0881 Kaiga 4 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (lake)'
UPDATE reactor_details SET cooling_type = 'Once-through (lake)' WHERE reactor_id = 241 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S2276 Khmelnytskyi 1 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 537 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S2278 Khmelnytskyi 2 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 538 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S2280 Khmelnytskyi 3 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 539 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S1420 Krško 1 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (river)'
UPDATE reactor_details SET cooling_type = 'Once-through (river)' WHERE reactor_id = 410 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S0824 Neckarwestheim 1 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling tower (mechanical draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (mechanical draft)' WHERE reactor_id = 212 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S0841 Philippsburg 2 cooling_type: 'Once-through (river)' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 205 AND cooling_type = 'Once-through (river)';
-- census_supply:S0938 Rajasthan 3 cooling_type: 'Once-through (river)' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 257 AND cooling_type = 'Once-through (river)';
-- census_supply:S0941 Rajasthan 4 cooling_type: 'Once-through (river)' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 258 AND cooling_type = 'Once-through (river)';
-- census_supply:S0952 Rajasthan 7 cooling_type: 'Once-through (river)' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 261 AND cooling_type = 'Once-through (river)';
-- census_supply:S0956 Rajasthan 8 cooling_type: 'Once-through (river)' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 262 AND cooling_type = 'Once-through (river)';
-- census_supply:S1370 Rostov 3 cooling_type: 'Cooling pond' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 396 AND cooling_type = 'Cooling pond';
-- census_supply:S1374 Rostov 4 cooling_type: 'Cooling pond' -> 'Cooling tower (natural draft)'
UPDATE reactor_details SET cooling_type = 'Cooling tower (natural draft)' WHERE reactor_id = 397 AND cooling_type = 'Cooling pond';
-- census_supply:S1377 Smolensk 1 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 398 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S1379 Smolensk 2 cooling_type: 'Cooling tower (natural draft)' -> 'Cooling pond'
UPDATE reactor_details SET cooling_type = 'Cooling pond' WHERE reactor_id = 399 AND cooling_type = 'Cooling tower (natural draft)';
-- census_supply:S0728 Super-Phenix 1 cooling_type: 'Cooling tower (natural draft)' -> 'Once-through (river)'
UPDATE reactor_details SET cooling_type = 'Once-through (river)' WHERE reactor_id = 152 AND cooling_type = 'Cooling tower (natural draft)';
-- census_nameloc:N0163 CFR 2 plant_name,unit_number: 'CFR | 2' -> 'Xiapu | 2'
UPDATE reactors SET plant_name = 'Xiapu', unit_number = '2', updated_at = CURRENT_TIMESTAMP WHERE id = 55 AND plant_name = 'CFR' AND unit_number = '2';
-- census_nameloc:N1746 Humboldt Bay 1 plant_name,unit_number: 'Humboldt Bay | 1' -> 'Humboldt Bay | 3'
UPDATE reactors SET plant_name = 'Humboldt Bay', unit_number = '3', updated_at = CURRENT_TIMESTAMP WHERE id = 607 AND plant_name = 'Humboldt Bay' AND unit_number = '1';
-- census_nameloc:N1318 Shin-Kori 3 plant_name,unit_number: 'Shin-Kori | 3' -> 'Saeul | 1'
UPDATE reactors SET plant_name = 'Saeul', unit_number = '1', updated_at = CURRENT_TIMESTAMP WHERE id = 433 AND plant_name = 'Shin-Kori' AND unit_number = '3';
-- census_nameloc:N1320 Shin-Kori 4 plant_name,unit_number: 'Shin-Kori | 4' -> 'Saeul | 2'
UPDATE reactors SET plant_name = 'Saeul', unit_number = '2', updated_at = CURRENT_TIMESTAMP WHERE id = 434 AND plant_name = 'Shin-Kori' AND unit_number = '4';
-- census_nameloc:N1322 Shin-Kori 5 plant_name,unit_number: 'Shin-Kori | 5' -> 'Saeul | 3'
UPDATE reactors SET plant_name = 'Saeul', unit_number = '3', updated_at = CURRENT_TIMESTAMP WHERE id = 435 AND plant_name = 'Shin-Kori' AND unit_number = '5';
-- census_nameloc:N1324 Shin-Kori 6 plant_name,unit_number: 'Shin-Kori | 6' -> 'Saeul | 4'
UPDATE reactors SET plant_name = 'Saeul', unit_number = '4', updated_at = CURRENT_TIMESTAMP WHERE id = 436 AND plant_name = 'Shin-Kori' AND unit_number = '6';
-- census_nameloc:N0031 BR-3 1 state_province: 'Limburg' -> 'Antwerp'
UPDATE reactors SET state_province = 'Antwerp', updated_at = CURRENT_TIMESTAMP WHERE id = 11 AND state_province = 'Limburg';
-- census_nameloc:N1560 Sizewell B 1 state_province: 'Somerset' -> 'Suffolk'
UPDATE reactors SET state_province = 'Suffolk', updated_at = CURRENT_TIMESTAMP WHERE id = 524 AND state_province = 'Somerset';
-- census_nameloc:N0656 Super-Phenix 1 state_province: 'Gard' -> 'Isere'
UPDATE reactors SET state_province = 'Isere', updated_at = CURRENT_TIMESTAMP WHERE id = 152 AND state_province = 'Gard';
-- census_nameloc:N0339 Taipingling 1 state_province: 'Guangxi' -> 'Guangdong'
UPDATE reactors SET state_province = 'Guangdong', updated_at = CURRENT_TIMESTAMP WHERE id = 98 AND state_province = 'Guangxi';
-- census_nameloc:N0342 Taipingling 2 state_province: 'Guangxi' -> 'Guangdong'
UPDATE reactors SET state_province = 'Guangdong', updated_at = CURRENT_TIMESTAMP WHERE id = 99 AND state_province = 'Guangxi';
-- census_nameloc:N0874 Tarapur 1 state_province: 'Tarapur' -> 'Maharashtra'
UPDATE reactors SET state_province = 'Maharashtra', updated_at = CURRENT_TIMESTAMP WHERE id = 263 AND state_province = 'Tarapur';
-- census_nameloc:N0877 Tarapur 2 state_province: 'Tarapur' -> 'Maharashtra'
UPDATE reactors SET state_province = 'Maharashtra', updated_at = CURRENT_TIMESTAMP WHERE id = 264 AND state_province = 'Tarapur';
-- census_nameloc:N1073 Tomari 1 state_province: 'Hokaiddo' -> 'Hokkaido'
UPDATE reactors SET state_province = 'Hokkaido', updated_at = CURRENT_TIMESTAMP WHERE id = 330 AND state_province = 'Hokaiddo';
-- census_nameloc:N1076 Tomari 2 state_province: 'Hokaiddo' -> 'Hokkaido'
UPDATE reactors SET state_province = 'Hokkaido', updated_at = CURRENT_TIMESTAMP WHERE id = 331 AND state_province = 'Hokaiddo';
-- census_design:D0200 Daya Bay 2 containment_type: 'Large Dry (Double)' -> 'Large Dry'
UPDATE reactors SET containment_type = 'Large Dry', updated_at = CURRENT_TIMESTAMP WHERE id = 59 AND containment_type = 'Large Dry (Double)';
-- census_design:D1065 Hamaoka 4 containment_type: 'Mark II' -> 'Mark I'
UPDATE reactors SET containment_type = 'Mark I', updated_at = CURRENT_TIMESTAMP WHERE id = 291 AND containment_type = 'Mark II';
-- census_design:D0272 Ling Ao 1 containment_type: 'Large Dry (Double)' -> 'Large Dry'
UPDATE reactors SET containment_type = 'Large Dry', updated_at = CURRENT_TIMESTAMP WHERE id = 80 AND containment_type = 'Large Dry (Double)';
-- census_design:D0276 Ling Ao 2 containment_type: 'Large Dry (Double)' -> 'Large Dry'
UPDATE reactors SET containment_type = 'Large Dry', updated_at = CURRENT_TIMESTAMP WHERE id = 81 AND containment_type = 'Large Dry (Double)';
-- census_capacity:C1942 Browns Ferry 1 thermal_capacity_mw: 3458.0 -> '3952'
UPDATE reactors SET thermal_capacity_mw = 3952.0, updated_at = CURRENT_TIMESTAMP WHERE id = 562 AND thermal_capacity_mw = '3458.0';
-- census_capacity:C1951 Browns Ferry 2 thermal_capacity_mw: 3458.0 -> '3952'
UPDATE reactors SET thermal_capacity_mw = 3952.0, updated_at = CURRENT_TIMESTAMP WHERE id = 563 AND thermal_capacity_mw = '3458.0';
-- census_capacity:C1960 Browns Ferry 3 thermal_capacity_mw: 3458.0 -> '3952'
UPDATE reactors SET thermal_capacity_mw = 3952.0, updated_at = CURRENT_TIMESTAMP WHERE id = 564 AND thermal_capacity_mw = '3458.0';
-- census_capacity:C0118 Bruce 1 thermal_capacity_mw: 2575.0 -> '2620'
UPDATE reactors SET thermal_capacity_mw = 2620.0, updated_at = CURRENT_TIMESTAMP WHERE id = 28 AND thermal_capacity_mw = '2575.0';
-- census_capacity:C1987 Catawba 1 thermal_capacity_mw: 3411.0 -> '3469'
UPDATE reactors SET thermal_capacity_mw = 3469.0, updated_at = CURRENT_TIMESTAMP WHERE id = 572 AND thermal_capacity_mw = '3411.0';
-- census_capacity:C1996 Columbia 1 thermal_capacity_mw: 3486.0 -> '3544'
UPDATE reactors SET thermal_capacity_mw = 3544.0, updated_at = CURRENT_TIMESTAMP WHERE id = 575 AND thermal_capacity_mw = '3486.0';
-- census_capacity:C2089 Harris (Shearon Harris) 1 thermal_capacity_mw: 2900.0 -> '2948'
UPDATE reactors SET thermal_capacity_mw = 2948.0, updated_at = CURRENT_TIMESTAMP WHERE id = 603 AND thermal_capacity_mw = '2900.0';
-- census_capacity:C2194 Peach Bottom 2 thermal_capacity_mw: 3951.0 -> '4016'
UPDATE reactors SET thermal_capacity_mw = 4016.0, updated_at = CURRENT_TIMESTAMP WHERE id = 638 AND thermal_capacity_mw = '3951.0';
-- census_capacity:C2197 Peach Bottom 3 thermal_capacity_mw: 3951.0 -> '4016'
UPDATE reactors SET thermal_capacity_mw = 4016.0, updated_at = CURRENT_TIMESTAMP WHERE id = 639 AND thermal_capacity_mw = '3951.0';
-- census_capacity:C2352 Watts Bar 2 thermal_capacity_mw: 3425.0 -> '3459'
UPDATE reactors SET thermal_capacity_mw = 3459.0, updated_at = CURRENT_TIMESTAMP WHERE id = 684 AND thermal_capacity_mw = '3425.0';
-- census_design:D0810 Greifswald 5 model_id: 13 -> 'VVER V-213'
UPDATE reactors SET model_id = 39, updated_at = CURRENT_TIMESTAMP WHERE id = 224 AND model_id = '13';
-- census_design:D0937 Kudankulam 3 model_id: 169 -> 'VVER V-412'
UPDATE reactors SET model_id = 65, updated_at = CURRENT_TIMESTAMP WHERE id = 248 AND model_id = '169';
-- census_design:D0941 Kudankulam 4 model_id: 169 -> 'VVER V-412'
UPDATE reactors SET model_id = 65, updated_at = CURRENT_TIMESTAMP WHERE id = 249 AND model_id = '169';
-- census_design:D0945 Kudankulam 5 model_id: 170 -> 'VVER V-412'
UPDATE reactors SET model_id = 65, updated_at = CURRENT_TIMESTAMP WHERE id = 724 AND model_id = '170';
-- census_design:D0949 Kudankulam 6 model_id: 170 -> 'VVER V-412'
UPDATE reactors SET model_id = 65, updated_at = CURRENT_TIMESTAMP WHERE id = 725 AND model_id = '170';
-- census_design:D0273 Ling Ao 1 model_id: 162 -> 'M310'
UPDATE reactors SET model_id = 28, updated_at = CURRENT_TIMESTAMP WHERE id = 80 AND model_id = '162';
-- census_design:D0277 Ling Ao 2 model_id: 162 -> 'M310'
UPDATE reactors SET model_id = 28, updated_at = CURRENT_TIMESTAMP WHERE id = 81 AND model_id = '162';
-- census_design:D2131 Palo Verde 1 model_id: 125 -> 'CE80 DRYAMB'
UPDATE reactors SET model_id = 146, updated_at = CURRENT_TIMESTAMP WHERE id = 633 AND model_id = '125';
-- census_design:D1265 Karachi 1 supplier_id: 27 -> 'CGE'
UPDATE reactors SET supplier_id = 12, updated_at = CURRENT_TIMESTAMP WHERE id = 346 AND supplier_id = '27';
-- census_design:D2187 Rancho Seco 1 supplier_id: 20 -> 'B&W'
UPDATE reactors SET supplier_id = 32, updated_at = CURRENT_TIMESTAMP WHERE id = 649 AND supplier_id = '20';
-- census_design:D2216 Saxton 1 supplier_id: 20 -> 'Westinghouse'
UPDATE reactors SET supplier_id = 6, updated_at = CURRENT_TIMESTAMP WHERE id = 657 AND supplier_id = '20';
-- census_design:D0196 Daya Bay 1 containment_type: 'Large Dry (Double)' -> 'Large Dry'
UPDATE reactors SET containment_type = 'Large Dry', updated_at = CURRENT_TIMESTAMP WHERE id = 58 AND containment_type = 'Large Dry (Double)';
-- census_design:D2234 Shoreham 1 model_id: 131 -> 'BWR-4 (Mark 2)'
UPDATE reactors SET model_id = 68, updated_at = CURRENT_TIMESTAMP WHERE id = 662 AND model_id = '131';
-- pris:P037+grid Mochovce 4 grid_connection: None -> '2026-10-15'
UPDATE reactors SET grid_connection = '2026-10-15', updated_at = CURRENT_TIMESTAMP WHERE id = 409 AND grid_connection IS NULL;
COMMIT;
