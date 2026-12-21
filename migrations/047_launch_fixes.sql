-- 047_launch_fixes.sql  Built 2026-12-19 by review/047/build_047.py (local) for the launch release. Applies after 046, 044, 045.
-- What: fixes every known error found in the launch-readiness pass (Madi's standard, 2026-12-19: nothing known to be
--   wrong stays in the database). Capacity conflicts (Bruce 1-2, Quad Cities 2, Turkey Point 4), gross values that
--   matched no source (Wolsong 3-4, Bruce 1-2), Calder Hall 1 net, Kuosheng licensed thermal (R6), Zaporizhzhia 1-6 ->
--   Suspended (R11), PRIS negative net generation stored as reported, two notes corrected after the fresh-context check
--   of 044, Cape Nagloynyn coordinates, operating-era owners and operators of shut-down units (R2) with R1 renames,
--   and China 2025 generation where PRIS holds derived values (section 7, if present).
-- Checks: every value had an adjudicator and a fresh-context verifier with fetched, quoted sources (R16). Reports
--   (local, not in the public repo): review/047/research_A..E_*.md, verify_V1..V3.md, DECISIONS.md.
-- Guards: every UPDATE requires the value the DB held when the file was built; INSERTs on NOT EXISTS.
-- Rollback: migrations/rollback/047_rollback.sql.

BEGIN TRANSACTION;

-- ===== 1. Capacity (R5, R7, R8). Sources: review/047/research_A_capacity.md, verify_V1.md
-- Bruce 1 (id 28) gross_capacity_mw: 868.0 -> 880.0. PRIS 53 and WNA BRUCE-1: gross 880.
UPDATE reactors SET gross_capacity_mw = 880.0, updated_at = CURRENT_TIMESTAMP WHERE id = 28 AND gross_capacity_mw = 868.0;
-- capacity_changes: reactor 28 2024-01-01 gross 880.0 net 816.0. IAEA PRIS API reactor-by-id/53 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; WNA BRUCE-1
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes) SELECT 28, '2024-01-01', 880.0, 816.0, 'uprate', 'IAEA PRIS API reactor-by-id/53 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; WNA BRUCE-1', 'Net 811 -> 816 in PRIS yearly reference unit power from 2024; date is the PRIS year (no day published).' WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 28 AND effective_date = '2024-01-01');
-- Bruce 2 (id 29) gross_capacity_mw: 836.0 -> 880.0. PRIS 54 and WNA BRUCE-2: gross 880.
UPDATE reactors SET gross_capacity_mw = 880.0, updated_at = CURRENT_TIMESTAMP WHERE id = 29 AND gross_capacity_mw = 836.0;
-- capacity_changes: reactor 29 2024-01-01 gross 880.0 net 817.0. IAEA PRIS API reactor-by-id/54 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; WNA BRUCE-2
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes) SELECT 29, '2024-01-01', 880.0, 817.0, 'uprate', 'IAEA PRIS API reactor-by-id/54 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; WNA BRUCE-2', 'Net 777 -> 817 in PRIS yearly reference unit power from 2024; date is the PRIS year (no day published).' WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 29 AND effective_date = '2024-01-01');
-- capacity_changes: reactor 648 2012-01-01 gross 940.0 net 911.0. IAEA PRIS API reactor-by-id/621 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; EIA U.S. Nuclear Reactors and Reactor Capacity (2024 summer net 911)
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes) SELECT 648, '2012-01-01', 940.0, 911.0, 'uprate', 'IAEA PRIS API reactor-by-id/621 (grossElectricalCapacity / yearly reference unit power), retrieved 2026-12-19; EIA U.S. Nuclear Reactors and Reactor Capacity (2024 summer net 911)', 'PRIS yearly reference unit power 892 (2011) -> 911 (2012); date is the PRIS year.' WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 648 AND effective_date = '2012-01-01');
-- Turkey Point 4 (id 676) net_capacity_mw: 821.0 -> 861.0. EIA 2024 summer net 861 (R8: EIA > PRIS 821; PRIS 821 gives >105% load factor).
UPDATE reactors SET net_capacity_mw = 861.0, updated_at = CURRENT_TIMESTAMP WHERE id = 676 AND net_capacity_mw = 821.0;
-- Turkey Point 4 (id 676) reference_power_mw: 821.0 -> 861.0. R5: changes with net.
UPDATE reactors SET reference_power_mw = 861.0, updated_at = CURRENT_TIMESTAMP WHERE id = 676 AND reference_power_mw = 821.0;
-- Turkey Point 4 (id 676) gross_capacity_mw: 829.0 -> 897.0. Turkey Point UFSAR ch. 1 (NRC ML21145A270): 897 MW after LP turbine upgrade (design value for both units; MEDIUM).
UPDATE reactors SET gross_capacity_mw = 897.0, updated_at = CURRENT_TIMESTAMP WHERE id = 676 AND gross_capacity_mw = 829.0;
-- capacity_changes: reactor 676 2024-01-01 gross 897.0 net 861.0. EIA U.S. Nuclear Reactors and Reactor Capacity (eia.gov/nuclear/reactors/reactorcapacity.php), 2024 summer net 861 MW; gross 897 MW: Turkey Point UFSAR ch. 1 (NRC ML21145A270), uprated gross after LP turbine upgrade
INSERT INTO capacity_changes (reactor_id, effective_date, gross_capacity_mw, net_capacity_mw, change_type, source, notes) SELECT 676, '2024-01-01', 897.0, 861.0, 'uprate', 'EIA U.S. Nuclear Reactors and Reactor Capacity (eia.gov/nuclear/reactors/reactorcapacity.php), 2024 summer net 861 MW; gross 897 MW: Turkey Point UFSAR ch. 1 (NRC ML21145A270), uprated gross after LP turbine upgrade', 'EIA table year 2024; exact date of the step not published.' WHERE NOT EXISTS (SELECT 1 FROM capacity_changes WHERE reactor_id = 676 AND effective_date = '2024-01-01');
-- Wolsong 3 (id 441) gross_capacity_mw: 688.0 -> 624.0. PRIS 400 and WNA WOLSONG-3: gross 624 (688 matched no source).
UPDATE reactors SET gross_capacity_mw = 624.0, updated_at = CURRENT_TIMESTAMP WHERE id = 441 AND gross_capacity_mw = 688.0;
-- Wolsong 4 (id 442) gross_capacity_mw: 691.0 -> 589.0. PRIS 401 and WNA WOLSONG-4: gross 589 (691 matched no source).
UPDATE reactors SET gross_capacity_mw = 589.0, updated_at = CURRENT_TIMESTAMP WHERE id = 442 AND gross_capacity_mw = 691.0;
-- Calder Hall 1 (id 490) net_capacity_mw: 49.0 -> 50.0. PRIS 231 and WNA CALDER-HALL-1: final net 50.
UPDATE reactors SET net_capacity_mw = 50.0, updated_at = CURRENT_TIMESTAMP WHERE id = 490 AND net_capacity_mw = 49.0;
-- Calder Hall 1 (id 490) reference_power_mw: 49.0 -> 50.0. R5: changes with net.
UPDATE reactors SET reference_power_mw = 50.0, updated_at = CURRENT_TIMESTAMP WHERE id = 490 AND reference_power_mw = 49.0;
-- Kuosheng (Second) 1 (id 474) thermal_capacity_mw: 2894.0 -> 3001.0. R6 licensed thermal: Taiwan AEC approved 3001 MWt per unit in 2014 (NRD-SER-109-02); Nuclear Safety Commission list of power reactors. PRIS 2894 is the pre-uprate rating.
UPDATE reactors SET thermal_capacity_mw = 3001.0, updated_at = CURRENT_TIMESTAMP WHERE id = 474 AND thermal_capacity_mw = 2894.0;
-- Kuosheng (Second) 2 (id 475) thermal_capacity_mw: 2894.0 -> 3001.0. R6 licensed thermal: Taiwan AEC approved 3001 MWt per unit in 2014 (NRD-SER-109-02); Nuclear Safety Commission list of power reactors. PRIS 2894 is the pre-uprate rating.
UPDATE reactors SET thermal_capacity_mw = 3001.0, updated_at = CURRENT_TIMESTAMP WHERE id = 475 AND thermal_capacity_mw = 2894.0;

-- ===== 2. Zaporizhzhia 1-6 -> Suspended (R11; Madi 2026-12-19). Sources: research_B_status_dates.md, verify_V1.md
-- Zaporizhzhia 1 (id 548) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 548 AND status = 'Operational';
-- Zaporizhzhia 1 (id 548) suspended_since: None -> 2022. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera; year only: units 1-3 stopped between 25 Feb and 5 Aug 2022, no published date.
UPDATE reactors SET suspended_since = '2022', updated_at = CURRENT_TIMESTAMP WHERE id = 548 AND suspended_since IS NULL;
-- Zaporizhzhia 1 (id 548) notes: None -> Stopped generating in 2022 under Russian military occupation. Records the departure from PRIS.
UPDATE reactors SET notes = 'Stopped generating in 2022 under Russian military occupation; the exact date is not published. The plant''s last running unit stopped on 11 September 2022, and all six units have been in cold shutdown since (IAEA). Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 548 AND notes IS NULL;
-- Zaporizhzhia 2 (id 549) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 549 AND status = 'Operational';
-- Zaporizhzhia 2 (id 549) suspended_since: None -> 2022. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera; year only: units 1-3 stopped between 25 Feb and 5 Aug 2022, no published date.
UPDATE reactors SET suspended_since = '2022', updated_at = CURRENT_TIMESTAMP WHERE id = 549 AND suspended_since IS NULL;
-- Zaporizhzhia 2 (id 549) notes: None -> Stopped generating in 2022 under Russian military occupation. Records the departure from PRIS.
UPDATE reactors SET notes = 'Stopped generating in 2022 under Russian military occupation; the exact date is not published. The plant''s last running unit stopped on 11 September 2022, and all six units have been in cold shutdown since (IAEA). Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 549 AND notes IS NULL;
-- Zaporizhzhia 3 (id 550) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 550 AND status = 'Operational';
-- Zaporizhzhia 3 (id 550) suspended_since: None -> 2022. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera; year only: units 1-3 stopped between 25 Feb and 5 Aug 2022, no published date.
UPDATE reactors SET suspended_since = '2022', updated_at = CURRENT_TIMESTAMP WHERE id = 550 AND suspended_since IS NULL;
-- Zaporizhzhia 3 (id 550) notes: None -> Stopped generating in 2022 under Russian military occupation. Records the departure from PRIS.
UPDATE reactors SET notes = 'Stopped generating in 2022 under Russian military occupation; the exact date is not published. The plant''s last running unit stopped on 11 September 2022, and all six units have been in cold shutdown since (IAEA). Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 550 AND notes IS NULL;
-- Zaporizhzhia 4 (id 551) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 551 AND status = 'Operational';
-- Zaporizhzhia 4 (id 551) suspended_since: None -> 2022-08-05. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera.
UPDATE reactors SET suspended_since = '2022-08-05', updated_at = CURRENT_TIMESTAMP WHERE id = 551 AND suspended_since IS NULL;
-- Zaporizhzhia 4 (id 551) notes: None -> Disconnected from the grid on 5 August 2022, when shelling d. Records the departure from PRIS.
UPDATE reactors SET notes = 'Disconnected from the grid on 5 August 2022, when shelling damaged the plant''s power lines, and has not generated since. Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 551 AND notes IS NULL;
-- Zaporizhzhia 5 (id 552) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 552 AND status = 'Operational';
-- Zaporizhzhia 5 (id 552) suspended_since: None -> 2022-09-03. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera.
UPDATE reactors SET suspended_since = '2022-09-03', updated_at = CURRENT_TIMESTAMP WHERE id = 552 AND suspended_since IS NULL;
-- Zaporizhzhia 5 (id 552) notes: None -> Disconnected from the grid on 3 September 2022 and has not g. Records the departure from PRIS.
UPDATE reactors SET notes = 'Disconnected from the grid on 3 September 2022 and has not generated since. Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 552 AND notes IS NULL;
-- Zaporizhzhia 6 (id 553) status: Operational -> Suspended. R11.
UPDATE reactors SET status = 'Suspended', updated_at = CURRENT_TIMESTAMP WHERE id = 553 AND status = 'Operational';
-- Zaporizhzhia 6 (id 553) suspended_since: None -> 2022-09-11. IAEA Updates 88, 97, 103; Energoatom via Ukrinform/Interfax/Al Jazeera.
UPDATE reactors SET suspended_since = '2022-09-11', updated_at = CURRENT_TIMESTAMP WHERE id = 553 AND suspended_since IS NULL;
-- Zaporizhzhia 6 (id 553) notes: None -> The plant's last running unit: off the grid from 5 September. Records the departure from PRIS.
UPDATE reactors SET notes = 'The plant''s last running unit: off the grid from 5 September 2022, powering only the plant, and shut down on 11 September 2022. Ukraine''s regulator (SNRIU) has ordered the unit kept in cold shutdown, and the IAEA Director General has said the plant cannot restart while the war endangers nuclear safety. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 553 AND notes IS NULL;

-- ===== 3. Negative net generation stored as PRIS reports it (Madi 2026-12-19)
-- generation reactor 518 2019: 0.0 -> -78.203 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -78.203, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 518 AND year = 2019 AND electricity_gwh = 0.0;
-- generation reactor 502 2019: 0.0 -> -85.831 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -85.831, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 502 AND year = 2019 AND electricity_gwh = 0.0;
-- generation reactor 502 2020: 0.0 -> -92.66 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -92.66, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 502 AND year = 2020 AND electricity_gwh = 0.0;
-- generation reactor 502 2021: 0.0 -> -42.3 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -42.3, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 502 AND year = 2021 AND electricity_gwh = 0.0;
-- generation reactor 503 2019: 0.0 -> -85.831 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -85.831, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 503 AND year = 2019 AND electricity_gwh = 0.0;
-- generation reactor 503 2020: 0.0 -> -92.66 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -92.66, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 503 AND year = 2020 AND electricity_gwh = 0.0;
-- generation reactor 503 2021: 0.0 -> -42.3 GWh. PRIS value; 046 had clamped it to 0.
UPDATE generation_annual SET electricity_gwh = -42.3, source = 'IAEA PRIS Fact_ReactorAnnualProduction (pris-stats.iaea.org), pulled 2026-12-19: negative net generation (station load exceeded output)' WHERE reactor_id = 503 AND year = 2021 AND electricity_gwh = 0.0;

-- ===== 4. Notes corrected after the fresh-context check of 044
-- Hanbit (Yonggwang) 1 (id 413) notes: Stopped on 9 December 2025 for planned maintenance; its oper -> Stopped on 9 December 2025 for planned maintenance; its oper. Press reports disagree on the month (June, August, December 2024); year only.
UPDATE reactors SET notes = 'Stopped on 9 December 2025 for planned maintenance; its operating licence expired on 22 December 2025. KHNP applied for continued operation in 2024; the regulator (NSSC) plans to decide in the first half of 2027. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 413 AND notes = 'Stopped on 9 December 2025 for planned maintenance; its operating licence expired on 22 December 2025. KHNP applied for continued operation in June 2024; the regulator (NSSC) plans to decide in the first half of 2027. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).';
-- Rajasthan 1 (id 255) notes: Not operated since 9 October 2004 (generator earth fault). I -> Not operated since 9 October 2004 (generator earth fault). I. DAE Rajya Sabha answer 31 Jul 2025: 'RAPS-1 (100 MW) is under extended shutdown.'
UPDATE reactors SET notes = 'Not operated since 9 October 2004 (generator earth fault). India''s Department of Atomic Energy describes it as under extended shutdown; no permanent shutdown has been formally declared. PRIS lists it as suspended operation; the World Nuclear Association lists it as permanently shut down.', updated_at = CURRENT_TIMESTAMP WHERE id = 255 AND notes = 'Not operated since 9 October 2004 (generator earth fault). India''s Department of Atomic Energy describes it as under long-term shutdown; no permanent shutdown has been formally declared. PRIS lists it as suspended operation; the World Nuclear Association lists it as permanently shut down.';

-- ===== 5. Cape Nagloynyn 1-2 coordinates (Madi 2026-12-19: use the cape, noted)
-- Cape Nagloynyn 1 (id 736) latitude: None -> 69.08333. ru.wikipedia 'Наглёйнгын (мыс)' GeoData 69°05′N 169°20′E (the cape, to the minute).
UPDATE reactors SET latitude = 69.08333, updated_at = CURRENT_TIMESTAMP WHERE id = 736 AND latitude IS NULL;
-- Cape Nagloynyn 1 (id 736) longitude: None -> 169.33333. same.
UPDATE reactors SET longitude = 169.33333, updated_at = CURRENT_TIMESTAMP WHERE id = 736 AND longitude IS NULL;
-- Cape Nagloynyn 1 (id 736) notes: Floating NPP (FNPP-2) for Baimskaya mining operation. Barge  -> Floating NPP (FNPP-2) for Baimskaya mining operation. Barge . Says what the coordinates are.
UPDATE reactors SET notes = 'Floating NPP (FNPP-2) for Baimskaya mining operation. Barge built at Wison shipyard in China. Map position is Cape Nagloynyn itself (Wikipedia GeoData, to the minute); the berth is not yet published (WNA).', updated_at = CURRENT_TIMESTAMP WHERE id = 736 AND notes = 'Floating NPP (FNPP-2) for Baimskaya mining operation. Barge built at Wison shipyard in China.';
-- Cape Nagloynyn 2 (id 737) latitude: None -> 69.08333. ru.wikipedia 'Наглёйнгын (мыс)' GeoData 69°05′N 169°20′E (the cape, to the minute).
UPDATE reactors SET latitude = 69.08333, updated_at = CURRENT_TIMESTAMP WHERE id = 737 AND latitude IS NULL;
-- Cape Nagloynyn 2 (id 737) longitude: None -> 169.33333. same.
UPDATE reactors SET longitude = 169.33333, updated_at = CURRENT_TIMESTAMP WHERE id = 737 AND longitude IS NULL;
-- Cape Nagloynyn 2 (id 737) notes: Floating NPP (FNPP-2) for Baimskaya mining operation. Barge  -> Floating NPP (FNPP-2) for Baimskaya mining operation. Barge . Says what the coordinates are.
UPDATE reactors SET notes = 'Floating NPP (FNPP-2) for Baimskaya mining operation. Barge built at Wison shipyard in China. Map position is Cape Nagloynyn itself (Wikipedia GeoData, to the minute); the berth is not yet published (WNA).', updated_at = CURRENT_TIMESTAMP WHERE id = 737 AND notes = 'Floating NPP (FNPP-2) for Baimskaya mining operation. Barge built at Wison shipyard in China.';

-- ===== 6. Owners and operators of shut-down units (R2; R1 renames). Sources: research_D_owners.md, verify_V2.md
-- Berkeley 1 (id 486) owner: NDA -> Central Electricity Generating Board. Berkeley shut 1988-89, before Nuclear Electric (1990); NDA (2005) wrong.
UPDATE reactors SET owner = 'Central Electricity Generating Board', updated_at = CURRENT_TIMESTAMP WHERE id = 486 AND owner = 'NDA';
-- Berkeley 2 (id 487) owner: NDA -> Central Electricity Generating Board. Berkeley shut 1988-89, before Nuclear Electric (1990); NDA (2005) wrong.
UPDATE reactors SET owner = 'Central Electricity Generating Board', updated_at = CURRENT_TIMESTAMP WHERE id = 487 AND owner = 'NDA';
-- Berkeley 1 (id 486) operator: MAGNOX, LTD -> Central Electricity Generating Board. same.
UPDATE reactors SET operator = 'Central Electricity Generating Board', updated_at = CURRENT_TIMESTAMP WHERE id = 486 AND operator = 'MAGNOX, LTD';
-- Berkeley 2 (id 487) operator: MAGNOX, LTD -> Central Electricity Generating Board. same.
UPDATE reactors SET operator = 'Central Electricity Generating Board', updated_at = CURRENT_TIMESTAMP WHERE id = 487 AND operator = 'MAGNOX, LTD';
-- Bradwell 1 (id 488) owner: NDA -> Nuclear Restoration Services Limited. Bradwell shut 2002: Magnox Electric plc = Companies House 02264251, now NRS (R1).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 488 AND owner = 'NDA';
-- Bradwell 2 (id 489) owner: NDA -> Nuclear Restoration Services Limited. Bradwell shut 2002: Magnox Electric plc = Companies House 02264251, now NRS (R1).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 489 AND owner = 'NDA';
-- Bradwell 1 (id 488) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 488 AND operator = 'MAGNOX, LTD';
-- Bradwell 2 (id 489) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 489 AND operator = 'MAGNOX, LTD';
-- Dungeness A 1 (id 500) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 500 AND operator = 'MAGNOX, LTD';
-- Dungeness A 2 (id 501) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 501 AND operator = 'MAGNOX, LTD';
-- Sizewell A 1 (id 522) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 522 AND operator = 'MAGNOX, LTD';
-- Sizewell A 2 (id 523) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 523 AND operator = 'MAGNOX, LTD';
-- Oldbury 1 (id 520) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 520 AND operator = 'MAGNOX, LTD';
-- Oldbury 2 (id 521) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 521 AND operator = 'MAGNOX, LTD';
-- Wylfa 1 (id 531) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 531 AND operator = 'MAGNOX, LTD';
-- Wylfa 2 (id 532) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. Magnox Ltd renamed NRS 2024 (Companies House 02264251; R1).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 532 AND operator = 'MAGNOX, LTD';
-- Hinkley Point A 1 (id 510) owner: NDA -> Nuclear Restoration Services Limited. Hinkley Point A shut 2000: Magnox Electric (R1 -> NRS).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 510 AND owner = 'NDA';
-- Hinkley Point A 2 (id 511) owner: NDA -> Nuclear Restoration Services Limited. Hinkley Point A shut 2000: Magnox Electric (R1 -> NRS).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 511 AND owner = 'NDA';
-- Hinkley Point A 1 (id 510) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. R1.
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 510 AND operator = 'MAGNOX, LTD';
-- Hinkley Point A 2 (id 511) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. R1.
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 511 AND operator = 'MAGNOX, LTD';
-- Hinkley Point A 1 (id 510) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 510 AND decommissioning_company IS NULL;
-- Hinkley Point A 2 (id 511) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 511 AND decommissioning_company IS NULL;
-- Hunterston A 1 (id 516) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 516 AND decommissioning_company IS NULL;
-- Hunterston A 2 (id 517) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 517 AND decommissioning_company IS NULL;
-- Oldbury 1 (id 520) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 520 AND decommissioning_company IS NULL;
-- Oldbury 2 (id 521) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 521 AND decommissioning_company IS NULL;
-- Wylfa 1 (id 531) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 531 AND decommissioning_company IS NULL;
-- Wylfa 2 (id 532) decommissioning_company: None -> Nuclear Restoration Services Limited. Site managed by NRS.
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 532 AND decommissioning_company IS NULL;
-- Hunterston A 1 (id 516) owner: NDA -> South of Scotland Electricity Board. Hunterston A owned and operated by SSEB until shutdown 1989-90.
UPDATE reactors SET owner = 'South of Scotland Electricity Board', updated_at = CURRENT_TIMESTAMP WHERE id = 516 AND owner = 'NDA';
-- Hunterston A 2 (id 517) owner: NDA -> South of Scotland Electricity Board. Hunterston A owned and operated by SSEB until shutdown 1989-90.
UPDATE reactors SET owner = 'South of Scotland Electricity Board', updated_at = CURRENT_TIMESTAMP WHERE id = 517 AND owner = 'NDA';
-- Hunterston A 1 (id 516) operator: MAGNOX, LTD -> South of Scotland Electricity Board. same.
UPDATE reactors SET operator = 'South of Scotland Electricity Board', updated_at = CURRENT_TIMESTAMP WHERE id = 516 AND operator = 'MAGNOX, LTD';
-- Hunterston A 2 (id 517) operator: MAGNOX, LTD -> South of Scotland Electricity Board. same.
UPDATE reactors SET operator = 'South of Scotland Electricity Board', updated_at = CURRENT_TIMESTAMP WHERE id = 517 AND operator = 'MAGNOX, LTD';
-- Trawsfynydd 1 (id 527) owner: NDA -> Nuclear Restoration Services Limited. Trawsfynydd shut Feb 1991: Nuclear Electric plc (R1 -> NRS).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 527 AND owner = 'NDA';
-- Trawsfynydd 2 (id 528) owner: NDA -> Nuclear Restoration Services Limited. Trawsfynydd shut Feb 1991: Nuclear Electric plc (R1 -> NRS).
UPDATE reactors SET owner = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 528 AND owner = 'NDA';
-- Trawsfynydd 1 (id 527) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. same (MEDIUM).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 527 AND operator = 'MAGNOX, LTD';
-- Trawsfynydd 2 (id 528) operator: MAGNOX, LTD -> Nuclear Restoration Services Limited. same (MEDIUM).
UPDATE reactors SET operator = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 528 AND operator = 'MAGNOX, LTD';
-- Calder Hall 1 (id 490) owner: NDA -> British Nuclear Fuels plc. Calder Hall: BNFL from 1971 to closure 2003.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 490 AND owner = 'NDA';
-- Calder Hall 2 (id 491) owner: NDA -> British Nuclear Fuels plc. Calder Hall: BNFL from 1971 to closure 2003.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 491 AND owner = 'NDA';
-- Calder Hall 3 (id 492) owner: NDA -> British Nuclear Fuels plc. Calder Hall: BNFL from 1971 to closure 2003.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 492 AND owner = 'NDA';
-- Calder Hall 4 (id 493) owner: NDA -> British Nuclear Fuels plc. Calder Hall: BNFL from 1971 to closure 2003.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 493 AND owner = 'NDA';
-- Calder Hall 1 (id 490) operator: Sellafield Limited -> British Nuclear Fuels plc. Sellafield Ltd took over after closure.
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 490 AND operator = 'Sellafield Limited';
-- Calder Hall 2 (id 491) operator: Sellafield Limited -> British Nuclear Fuels plc. Sellafield Ltd took over after closure.
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 491 AND operator = 'Sellafield Limited';
-- Calder Hall 3 (id 492) operator: Sellafield Limited -> British Nuclear Fuels plc. Sellafield Ltd took over after closure.
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 492 AND operator = 'Sellafield Limited';
-- Calder Hall 4 (id 493) operator: Sellafield Limited -> British Nuclear Fuels plc. Sellafield Ltd took over after closure.
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 493 AND operator = 'Sellafield Limited';
-- Calder Hall 1 (id 490) decommissioning_company: None -> Sellafield Limited. Today's site licensee.
UPDATE reactors SET decommissioning_company = 'Sellafield Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 490 AND decommissioning_company IS NULL;
-- Calder Hall 2 (id 491) decommissioning_company: None -> Sellafield Limited. Today's site licensee.
UPDATE reactors SET decommissioning_company = 'Sellafield Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 491 AND decommissioning_company IS NULL;
-- Calder Hall 3 (id 492) decommissioning_company: None -> Sellafield Limited. Today's site licensee.
UPDATE reactors SET decommissioning_company = 'Sellafield Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 492 AND decommissioning_company IS NULL;
-- Calder Hall 4 (id 493) decommissioning_company: None -> Sellafield Limited. Today's site licensee.
UPDATE reactors SET decommissioning_company = 'Sellafield Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 493 AND decommissioning_company IS NULL;
-- Chapelcross 1 (id 494) owner: NDA -> British Nuclear Fuels plc. Chapelcross ran under BNFL until 2004.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 494 AND owner = 'NDA';
-- Chapelcross 2 (id 495) owner: NDA -> British Nuclear Fuels plc. Chapelcross ran under BNFL until 2004.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 495 AND owner = 'NDA';
-- Chapelcross 3 (id 496) owner: NDA -> British Nuclear Fuels plc. Chapelcross ran under BNFL until 2004.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 496 AND owner = 'NDA';
-- Chapelcross 4 (id 497) owner: NDA -> British Nuclear Fuels plc. Chapelcross ran under BNFL until 2004.
UPDATE reactors SET owner = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 497 AND owner = 'NDA';
-- Caorso 1 (id 269) operator: Societa Gestione Impanti Nucleari S.p.a. -> ENEL. Italian units stopped by 1990, Sogin founded 1999.
UPDATE reactors SET operator = 'ENEL', updated_at = CURRENT_TIMESTAMP WHERE id = 269 AND operator = 'Societa Gestione Impanti Nucleari S.p.a.';
-- Enrico Fermi 1 (id 270) operator: Societa Gestione Impanti Nucleari S.p.a. -> ENEL. Italian units stopped by 1990, Sogin founded 1999.
UPDATE reactors SET operator = 'ENEL', updated_at = CURRENT_TIMESTAMP WHERE id = 270 AND operator = 'Societa Gestione Impanti Nucleari S.p.a.';
-- Garigliano 1 (id 271) operator: Societa Gestione Impanti Nucleari S.p.a. -> ENEL. Italian units stopped by 1990, Sogin founded 1999.
UPDATE reactors SET operator = 'ENEL', updated_at = CURRENT_TIMESTAMP WHERE id = 271 AND operator = 'Societa Gestione Impanti Nucleari S.p.a.';
-- Latina 1 (id 272) operator: Societa Gestione Impanti Nucleari S.p.a. -> ENEL. Italian units stopped by 1990, Sogin founded 1999.
UPDATE reactors SET operator = 'ENEL', updated_at = CURRENT_TIMESTAMP WHERE id = 272 AND operator = 'Societa Gestione Impanti Nucleari S.p.a.';
-- Caorso 1 (id 269) decommissioning_company: None -> Sogin. Ownership passed to Sogin for dismantling.
UPDATE reactors SET decommissioning_company = 'Sogin', updated_at = CURRENT_TIMESTAMP WHERE id = 269 AND decommissioning_company IS NULL;
-- Enrico Fermi 1 (id 270) decommissioning_company: None -> Sogin. Ownership passed to Sogin for dismantling.
UPDATE reactors SET decommissioning_company = 'Sogin', updated_at = CURRENT_TIMESTAMP WHERE id = 270 AND decommissioning_company IS NULL;
-- Garigliano 1 (id 271) decommissioning_company: None -> Sogin. Ownership passed to Sogin for dismantling.
UPDATE reactors SET decommissioning_company = 'Sogin', updated_at = CURRENT_TIMESTAMP WHERE id = 271 AND decommissioning_company IS NULL;
-- Latina 1 (id 272) decommissioning_company: None -> Sogin. Ownership passed to Sogin for dismantling.
UPDATE reactors SET decommissioning_company = 'Sogin', updated_at = CURRENT_TIMESTAMP WHERE id = 272 AND decommissioning_company IS NULL;
-- Greifswald 4 (id 219) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 219 AND owner = 'Energiewerke Nord';
-- Rheinsberg 1 (id 220) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 220 AND owner = 'Energiewerke Nord';
-- Greifswald 3 (id 221) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 221 AND owner = 'Energiewerke Nord';
-- Greifswald 1 (id 222) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 222 AND owner = 'Energiewerke Nord';
-- Greifswald 2 (id 223) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 223 AND owner = 'Energiewerke Nord';
-- Greifswald 5 (id 224) owner: Energiewerke Nord -> EWN Entsorgungswerk für Nuklearanlagen GmbH. Energiewerke Nord renamed 2017 (R1; Madi 2026-12-19).
UPDATE reactors SET owner = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 224 AND owner = 'Energiewerke Nord';
-- Greifswald 4 (id 219) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 219 AND operator = 'ENERGIEWERKE Nord GmbH';
-- Rheinsberg 1 (id 220) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 220 AND operator = 'ENERGIEWERKE Nord GmbH';
-- Greifswald 3 (id 221) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 221 AND operator = 'ENERGIEWERKE Nord GmbH';
-- Greifswald 1 (id 222) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 222 AND operator = 'ENERGIEWERKE Nord GmbH';
-- Greifswald 2 (id 223) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 223 AND operator = 'ENERGIEWERKE Nord GmbH';
-- Greifswald 5 (id 224) operator: ENERGIEWERKE Nord GmbH -> EWN Entsorgungswerk für Nuklearanlagen GmbH. same.
UPDATE reactors SET operator = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 224 AND operator = 'ENERGIEWERKE Nord GmbH';
-- AVR Jülich 1 (id 225) decommissioning_company: None -> Jülicher Entsorgungsgesellschaft für Nuklearanlagen mbH (JEN. JEN handles AVR dismantling.
UPDATE reactors SET decommissioning_company = 'Jülicher Entsorgungsgesellschaft für Nuklearanlagen mbH (JEN)', updated_at = CURRENT_TIMESTAMP WHERE id = 225 AND decommissioning_company IS NULL;
-- Ågesta 1 (id 453) operator: AB SVAFO -> Vattenfall AB. Ågesta built and run by Vattenfall (MEDIUM); AB SVAFO is post-operation.
UPDATE reactors SET operator = 'Vattenfall AB', updated_at = CURRENT_TIMESTAMP WHERE id = 453 AND operator = 'AB SVAFO';
-- Ågesta 1 (id 453) decommissioning_company: None -> Vattenfall AB. SSM: 'Vattenfall AB, tillståndshavare för Ågestaverket'.
UPDATE reactors SET decommissioning_company = 'Vattenfall AB', updated_at = CURRENT_TIMESTAMP WHERE id = 453 AND decommissioning_company IS NULL;
-- Chooz-A 1 (id 132) decommissioning_company: None -> EDF. EDF runs Chooz A dismantling.
UPDATE reactors SET decommissioning_company = 'EDF', updated_at = CURRENT_TIMESTAMP WHERE id = 132 AND decommissioning_company IS NULL;
-- Beloyarsk 1 (id 359) owner: Minsredmash -> Ministry of Energy and Electrification of the USSR. Beloyarsk 1 shut 1981-83; Rosenergoatom formed 1992.
UPDATE reactors SET owner = 'Ministry of Energy and Electrification of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 359 AND owner = 'Minsredmash';
-- Beloyarsk 1 (id 359) operator: Joint Stock Company 'Concern Rosenergoatom' -> Ministry of Energy and Electrification of the USSR. same.
UPDATE reactors SET operator = 'Ministry of Energy and Electrification of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 359 AND operator = 'Joint Stock Company ''Concern Rosenergoatom''';
-- Novovoronezh 1 1 (id 387) owner: Minsredmash -> Ministry of Atomic Energy of the USSR. Novovoronezh 1-1 shut 1988-02-16; ministry 1986-89.
UPDATE reactors SET owner = 'Ministry of Atomic Energy of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 387 AND owner = 'Minsredmash';
-- Novovoronezh 1 1 (id 387) operator: Joint Stock Company 'Concern Rosenergoatom' -> Ministry of Atomic Energy of the USSR. same.
UPDATE reactors SET operator = 'Ministry of Atomic Energy of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 387 AND operator = 'Joint Stock Company ''Concern Rosenergoatom''';
-- Novovoronezh 1 2 (id 388) owner: Minsredmash -> Ministry of Atomic Energy and Industry of the USSR. Novovoronezh 1-2 shut 1990-08-29; MAEP from 1989.
UPDATE reactors SET owner = 'Ministry of Atomic Energy and Industry of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 388 AND owner = 'Minsredmash';
-- Novovoronezh 1 2 (id 388) operator: Joint Stock Company 'Concern Rosenergoatom' -> Ministry of Atomic Energy and Industry of the USSR. same.
UPDATE reactors SET operator = 'Ministry of Atomic Energy and Industry of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 388 AND operator = 'Joint Stock Company ''Concern Rosenergoatom''';
-- Novovoronezh 1 1 (id 387) decommissioning_company: None -> Rosenergoatom. Rosenergoatom branch created 2013 on units 1-2 (ria.ru).
UPDATE reactors SET decommissioning_company = 'Rosenergoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 387 AND decommissioning_company IS NULL;
-- Novovoronezh 1 2 (id 388) decommissioning_company: None -> Rosenergoatom. Rosenergoatom branch created 2013 on units 1-2 (ria.ru).
UPDATE reactors SET decommissioning_company = 'Rosenergoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 388 AND decommissioning_company IS NULL;
-- Chernobyl 4 (id 536) owner: Energoatom -> Ministry of Energy and Electrification of the USSR. Chernobyl 4 destroyed 1986.
UPDATE reactors SET owner = 'Ministry of Energy and Electrification of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 536 AND owner = 'Energoatom';
-- Chernobyl 4 (id 536) operator: MINTOPENERGO OF UKRAINE - MINISTRY OF FUEL AND ENERGY OF UKR -> Ministry of Energy and Electrification of the USSR. same.
UPDATE reactors SET operator = 'Ministry of Energy and Electrification of the USSR', updated_at = CURRENT_TIMESTAMP WHERE id = 536 AND operator = 'MINTOPENERGO OF UKRAINE - MINISTRY OF FUEL AND ENERGY OF UKRAINE';
-- Chernobyl 3 (id 535) operator: MINTOPENERGO OF UKRAINE - MINISTRY OF FUEL AND ENERGY OF UKR -> Energoatom. same.
UPDATE reactors SET operator = 'Energoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 535 AND operator = 'MINTOPENERGO OF UKRAINE - MINISTRY OF FUEL AND ENERGY OF UKRAINE';
-- Ignalina 1 (id 336) decommissioning_company: None -> State Enterprise Ignalina Nuclear Power Plant. Decommissioning is INPP's main activity.
UPDATE reactors SET decommissioning_company = 'State Enterprise Ignalina Nuclear Power Plant', updated_at = CURRENT_TIMESTAMP WHERE id = 336 AND decommissioning_company IS NULL;
-- Ignalina 2 (id 337) decommissioning_company: None -> State Enterprise Ignalina Nuclear Power Plant. Decommissioning is INPP's main activity.
UPDATE reactors SET decommissioning_company = 'State Enterprise Ignalina Nuclear Power Plant', updated_at = CURRENT_TIMESTAMP WHERE id = 337 AND decommissioning_company IS NULL;
-- Aktau 1 (id 335) owner: MAEC-Kaz -> RSE Mangyshlak Atomic Energy Complex (MAEC). Aktau shut 1999; MAEC bankrupt 2003, sold to Kazatomprom (not a rename).
UPDATE reactors SET owner = 'RSE Mangyshlak Atomic Energy Complex (MAEC)', updated_at = CURRENT_TIMESTAMP WHERE id = 335 AND owner = 'MAEC-Kaz';
-- Aktau 1 (id 335) operator: Limited liability partnership «Mangistau atomic energy compl -> RSE Mangyshlak Atomic Energy Complex (MAEC). same.
UPDATE reactors SET operator = 'RSE Mangyshlak Atomic Energy Complex (MAEC)', updated_at = CURRENT_TIMESTAMP WHERE id = 335 AND operator = 'Limited liability partnership «Mangistau atomic energy complex-Kazatomprom»';
-- Aktau 1 (id 335) decommissioning_company: None -> LLP MAEC-Kazatomprom. Re-registered into MAEC-Kazatomprom 2003 (KASE).
UPDATE reactors SET decommissioning_company = 'LLP MAEC-Kazatomprom', updated_at = CURRENT_TIMESTAMP WHERE id = 335 AND decommissioning_company IS NULL;
-- Bohunice 1 (id 401) decommissioning_company: None -> JAVYS. WNA Slovakia: 'Javys, owns Bohunice A1 and V1.'
UPDATE reactors SET decommissioning_company = 'JAVYS', updated_at = CURRENT_TIMESTAMP WHERE id = 401 AND decommissioning_company IS NULL;
-- Bohunice 2 (id 402) decommissioning_company: None -> JAVYS. WNA Slovakia: 'Javys, owns Bohunice A1 and V1.'
UPDATE reactors SET decommissioning_company = 'JAVYS', updated_at = CURRENT_TIMESTAMP WHERE id = 402 AND decommissioning_company IS NULL;
-- Bohunice A 1 (id 405) decommissioning_company: None -> JAVYS. WNA Slovakia: 'Javys, owns Bohunice A1 and V1.'
UPDATE reactors SET decommissioning_company = 'JAVYS', updated_at = CURRENT_TIMESTAMP WHERE id = 405 AND decommissioning_company IS NULL;
-- Crystal River 3 (id 581) owner: Accelerated Decommissioning Partners (NorthStar/Orano) -> Duke Energy Florida, LLC. NRC: Duke remains the licensed owner of CR3.
UPDATE reactors SET owner = 'Duke Energy Florida, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 581 AND owner = 'Accelerated Decommissioning Partners (NorthStar/Orano)';
-- Crystal River 3 (id 581) operator: Progress Energy -> Duke Energy Florida, LLC. Florida Power Corp -> Progress Energy Florida -> Duke Energy Florida (R1).
UPDATE reactors SET operator = 'Duke Energy Florida, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 581 AND operator = 'Progress Energy';
-- Dresden 1 (id 586) owner: Constellation Energy Generation, LLC -> Commonwealth Edison Company. Dresden 1 shut 1978, owned by ComEd.
UPDATE reactors SET owner = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 586 AND owner = 'Constellation Energy Generation, LLC';
-- Dresden 1 (id 586) operator: Exelon Generation Co., LLC -> Commonwealth Edison Company. same.
UPDATE reactors SET operator = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 586 AND operator = 'Exelon Generation Co., LLC';
-- Indian Point 1 (id 608) owner: Holtec Decommissioning International -> Consolidated Edison. Built and owned by Con Edison; Entergy bought it 2001.
UPDATE reactors SET owner = 'Consolidated Edison', updated_at = CURRENT_TIMESTAMP WHERE id = 608 AND owner = 'Holtec Decommissioning International';
-- Indian Point 1 (id 608) operator: Entergy Nuclear Operations, Inc. -> Consolidated Edison. Entergy (2001) certainly wrong for a 1974 shutdown (MEDIUM).
UPDATE reactors SET operator = 'Consolidated Edison', updated_at = CURRENT_TIMESTAMP WHERE id = 608 AND operator = 'Entergy Nuclear Operations, Inc.';
-- Indian Point 2 (id 609) owner: Holtec Decommissioning International -> Entergy. Holtec bought the plant from Entergy after shutdown.
UPDATE reactors SET owner = 'Entergy', updated_at = CURRENT_TIMESTAMP WHERE id = 609 AND owner = 'Holtec Decommissioning International';
-- Indian Point 3 (id 610) owner: Holtec Decommissioning International -> Entergy. Holtec bought the plant from Entergy after shutdown.
UPDATE reactors SET owner = 'Entergy', updated_at = CURRENT_TIMESTAMP WHERE id = 610 AND owner = 'Holtec Decommissioning International';
-- Kewaunee 1 (id 611) owner: EnergySolutions -> Dominion Energy. Dominion Energy Kewaunee was the licensee at shutdown (R2; Madi 2026-12-19).
UPDATE reactors SET owner = 'Dominion Energy', updated_at = CURRENT_TIMESTAMP WHERE id = 611 AND owner = 'EnergySolutions';
-- Millstone 1 (id 620) owner: Dominion Energy Nuclear Connecticut -> Eversource Energy. Northeast Utilities owned Millstone 1 until 2001; renamed Eversource (R1).
UPDATE reactors SET owner = 'Eversource Energy', updated_at = CURRENT_TIMESTAMP WHERE id = 620 AND owner = 'Dominion Energy Nuclear Connecticut';
-- Millstone 1 (id 620) operator: Dominion Energy -> Northeast Nuclear Energy Company. NU's operating company at the time.
UPDATE reactors SET operator = 'Northeast Nuclear Energy Company', updated_at = CURRENT_TIMESTAMP WHERE id = 620 AND operator = 'Dominion Energy';
-- Oyster Creek 1 (id 631) owner: Holtec Decommissioning International -> Constellation Energy Generation, LLC. Exelon at closure 2018; renamed Constellation (R1).
UPDATE reactors SET owner = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 631 AND owner = 'Holtec Decommissioning International';
-- Oyster Creek 1 (id 631) operator: Exelon Generation Co., LLC -> Constellation Energy Generation, LLC. R1 rename (DOE Order 4621-A).
UPDATE reactors SET operator = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 631 AND operator = 'Exelon Generation Co., LLC';
-- Peach Bottom 1 (id 637) owner: Constellation Energy Generation, LLC -> PECO Energy Company. Philadelphia Electric (now PECO) ran Peach Bottom 1.
UPDATE reactors SET owner = 'PECO Energy Company', updated_at = CURRENT_TIMESTAMP WHERE id = 637 AND owner = 'Constellation Energy Generation, LLC';
-- Peach Bottom 1 (id 637) operator: Exelon Generation Co., LLC -> PECO Energy Company. same.
UPDATE reactors SET operator = 'PECO Energy Company', updated_at = CURRENT_TIMESTAMP WHERE id = 637 AND operator = 'Exelon Generation Co., LLC';
-- Pilgrim 1 (id 641) owner: Holtec Decommissioning International -> Entergy. Entergy sold Pilgrim to Holtec in 2019, after shutdown.
UPDATE reactors SET owner = 'Entergy', updated_at = CURRENT_TIMESTAMP WHERE id = 641 AND owner = 'Holtec Decommissioning International';
-- Shoreham 1 (id 662) operator: Long Island Power Authority -> Long Island Lighting Company (LILCO). Shoreham's operator; LIPA bought it in 1992 to close it.
UPDATE reactors SET operator = 'Long Island Lighting Company (LILCO)', updated_at = CURRENT_TIMESTAMP WHERE id = 662 AND operator = 'Long Island Power Authority';
-- Shoreham 1 (id 662) decommissioning_company: None -> Long Island Power Authority. LIPA closed and dismantled it.
UPDATE reactors SET decommissioning_company = 'Long Island Power Authority', updated_at = CURRENT_TIMESTAMP WHERE id = 662 AND decommissioning_company IS NULL;
-- Three Mile Island 2 (id 673) owner: TMI-2 Solutions (EnergySolutions) -> General Public Utilities. TMI-2 built and owned by GPU companies.
UPDATE reactors SET owner = 'General Public Utilities', updated_at = CURRENT_TIMESTAMP WHERE id = 673 AND owner = 'TMI-2 Solutions (EnergySolutions)';
-- Three Mile Island 2 (id 673) operator: GENERAL PUBLIC UTILITIES (owned by FirstEnergy Corp.) -> Metropolitan Edison Company (Met-Ed). Met-Ed operated TMI-2.
UPDATE reactors SET operator = 'Metropolitan Edison Company (Met-Ed)', updated_at = CURRENT_TIMESTAMP WHERE id = 673 AND operator = 'GENERAL PUBLIC UTILITIES (owned by FirstEnergy Corp.)';
-- Vermont Yankee 1 (id 677) owner: NorthStar Vermont Yankee, LLC -> Entergy. Entergy owned Vermont Yankee at shutdown 2014 (R2; Madi 2026-12-19).
UPDATE reactors SET owner = 'Entergy', updated_at = CURRENT_TIMESTAMP WHERE id = 677 AND owner = 'NorthStar Vermont Yankee, LLC';
-- Zion 1 (id 687) owner: ZionSolutions (EnergySolutions) -> Commonwealth Edison Company. ComEd ran Zion until 1998.
UPDATE reactors SET owner = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 687 AND owner = 'ZionSolutions (EnergySolutions)';
-- Zion 2 (id 688) owner: ZionSolutions (EnergySolutions) -> Commonwealth Edison Company. ComEd ran Zion until 1998.
UPDATE reactors SET owner = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 688 AND owner = 'ZionSolutions (EnergySolutions)';
-- Zion 1 (id 687) operator: Exelon Generation Co., LLC -> Commonwealth Edison Company. same.
UPDATE reactors SET operator = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 687 AND operator = 'Exelon Generation Co., LLC';
-- Zion 2 (id 688) operator: Exelon Generation Co., LLC -> Commonwealth Edison Company. same.
UPDATE reactors SET operator = 'Commonwealth Edison Company', updated_at = CURRENT_TIMESTAMP WHERE id = 688 AND operator = 'Exelon Generation Co., LLC';
-- Fermi 1 (id 593) operator: DETROIT EDISON CO. -> DTE Electric Company. Detroit Edison renamed DTE Electric (R1).
UPDATE reactors SET operator = 'DTE Electric Company', updated_at = CURRENT_TIMESTAMP WHERE id = 593 AND operator = 'DETROIT EDISON CO.';
-- Big Rock Point 1 (id 558) operator: CONSUMERS POWER CO. -> Consumers Energy. Consumers Power renamed Consumers Energy (R1).
UPDATE reactors SET operator = 'Consumers Energy', updated_at = CURRENT_TIMESTAMP WHERE id = 558 AND operator = 'CONSUMERS POWER CO.';
-- Hallam 1 (id 602) owner: Consumers Public Power District -> U.S. Atomic Energy Commission. Hallam was AEC-owned.
UPDATE reactors SET owner = 'U.S. Atomic Energy Commission', updated_at = CURRENT_TIMESTAMP WHERE id = 602 AND owner = 'Consumers Public Power District';
-- Hallam 1 (id 602) operator: Atomic Energy Commission and Nebraska Public Power District -> Consumers Public Power District. Operated by Consumers Public Power District.
UPDATE reactors SET operator = 'Consumers Public Power District', updated_at = CURRENT_TIMESTAMP WHERE id = 602 AND operator = 'Atomic Energy Commission and Nebraska Public Power District';
-- Shippingport 1 (id 661) owner: Duquesne Light Company -> U.S. Atomic Energy Commission and Duquesne Light Company. GAO: jointly owned by AEC and Duquesne Light.
UPDATE reactors SET owner = 'U.S. Atomic Energy Commission and Duquesne Light Company', updated_at = CURRENT_TIMESTAMP WHERE id = 661 AND owner = 'Duquesne Light Company';
-- Shippingport 1 (id 661) operator: Department of Energy and Duquesne Light Co. -> Duquesne Light Company. Duquesne Light operated Shippingport.
UPDATE reactors SET operator = 'Duquesne Light Company', updated_at = CURRENT_TIMESTAMP WHERE id = 661 AND operator = 'Department of Energy and Duquesne Light Co.';

-- ===== 6b. Known-wrong owner/operator values with no sourced replacement yet: blanked (Madi's standard, 2026-12-19)
-- Beloyarsk 2 (id 360) operator: Joint Stock Company 'Concern Rosenergoatom' -> None. Rosenergoatom was formed 1992; Beloyarsk 2 shut 1989-90. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET operator = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 360 AND operator = 'Joint Stock Company ''Concern Rosenergoatom''';
-- APS1 Obninsk 1 (id 353) owner: Minsredmash -> None. Minsredmash ceased to exist by 1991; Obninsk shut 2002. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET owner = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 353 AND owner = 'Minsredmash';
-- APS1 Obninsk 1 (id 353) operator: MINISTRY OF MEDIUM MACHINE BUILDING OF THE USSR (MINSREDMASH -> None. same. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET operator = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 353 AND operator = 'MINISTRY OF MEDIUM MACHINE BUILDING OF THE USSR (MINSREDMASH)';
-- Armenian 1 (id 5) owner: ANPPCJSC -> None. Armenian NPP CJSC is post-Soviet; unit 1 shut 1989. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET owner = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 5 AND owner = 'ANPPCJSC';
-- Armenian 1 (id 5) operator: Closed Joint Stock Company Armenian NPP -> None. same. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET operator = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 5 AND operator = 'Closed Joint Stock Company Armenian NPP';
-- Bohunice A 1 (id 405) owner: JVS -> None. JAVYS formed 2006; Bohunice A1 shut 1977. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET owner = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 405 AND owner = 'JVS';
-- Bohunice A 1 (id 405) operator: JADROVA A VYRADOVACIA SPOLOCNOST /NUCLEAR AND DECOMMISSIONIN -> None. same. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET operator = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 405 AND operator = 'JADROVA A VYRADOVACIA SPOLOCNOST /NUCLEAR AND DECOMMISSIONING COMPANY, plc./';
-- Chernobyl 2 (id 534) owner: Energoatom -> None. Energoatom formed 1996; Chernobyl 2 shut 1991. Operating-era company not yet sourced (least-confident list).
UPDATE reactors SET owner = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 534 AND owner = 'Energoatom';

-- ===== 7. China: PRIS rows that equal CNEA utilisation hours x PRIS net MW (derived, not reported) -> CNEA on-grid net. Sources: research_E_china_2025.md, verify_V3.md
-- generation reactor 60 2025: 7915.915 -> 8016.0 GWh. Fangchenggang 1: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8016.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 60 AND year = 2025 AND electricity_gwh = 7915.915;
-- generation reactor 61 2025: 7592.94 -> 7745.0 GWh. Fangchenggang 2: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7745.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 61 AND year = 2025 AND electricity_gwh = 7592.94;
-- generation reactor 62 2025: 6955.888 -> 7745.0 GWh. Fangchenggang 3: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7745.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 62 AND year = 2025 AND electricity_gwh = 6955.888;
-- generation reactor 63 2025: 6606.14 -> 7360.0 GWh. Fangchenggang 4: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7360.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 63 AND year = 2025 AND electricity_gwh = 6606.14;
-- generation reactor 66 2025: 7975.545 -> 8169.0 GWh. Fuqing 1: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8169.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 66 AND year = 2025 AND electricity_gwh = 7975.545;
-- generation reactor 67 2025: 8503.208 -> 8713.0 GWh. Fuqing 2: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8713.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 67 AND year = 2025 AND electricity_gwh = 8503.208;
-- generation reactor 68 2025: 8297.025 -> 8507.0 GWh. Fuqing 3: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8507.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 68 AND year = 2025 AND electricity_gwh = 8297.025;
-- generation reactor 69 2025: 8703.144 -> 8926.0 GWh. Fuqing 4: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8926.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 69 AND year = 2025 AND electricity_gwh = 8703.144;
-- generation reactor 70 2025: 9203.82 -> 9326.0 GWh. Fuqing 5: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 9326.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 70 AND year = 2025 AND electricity_gwh = 9203.82;
-- generation reactor 71 2025: 7680.372 -> 7783.0 GWh. Fuqing 6: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7783.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2025年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202602/t20260206_1143783.html, retrieved 2026-12-19' WHERE reactor_id = 71 AND year = 2025 AND electricity_gwh = 7680.372;
-- generation reactor 66 2024: 7454.849 -> 7626.0 GWh. Fuqing 1: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7626.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 66 AND year = 2024 AND electricity_gwh = 7454.849;
-- generation reactor 67 2024: 7657.119 -> 7825.0 GWh. Fuqing 2: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7825.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 67 AND year = 2024 AND electricity_gwh = 7657.119;
-- generation reactor 68 2024: 7784.662 -> 7972.0 GWh. Fuqing 3: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 7972.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 68 AND year = 2024 AND electricity_gwh = 7784.662;
-- generation reactor 69 2024: 2899.144 -> 2974.0 GWh. Fuqing 4: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 2974.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 69 AND year = 2024 AND electricity_gwh = 2899.144;
-- generation reactor 70 2024: 8303.431 -> 8405.0 GWh. Fuqing 5: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8405.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 70 AND year = 2024 AND electricity_gwh = 8303.431;
-- generation reactor 71 2024: 8413.856 -> 8509.0 GWh. Fuqing 6: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8509.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 71 AND year = 2024 AND electricity_gwh = 8413.856;
-- generation reactor 72 2024: 9796.119 -> 9127.0 GWh. Haiyang 1: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 9127.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 72 AND year = 2024 AND electricity_gwh = 9796.119;
-- generation reactor 73 2024: 9313.265 -> 8687.0 GWh. Haiyang 2: CNEA on-grid (PRIS value was hours x net MW, or gross for Haiyang 2024).
UPDATE generation_annual SET electricity_gwh = 8687.0, source = 'China Nuclear Energy Association, 全国核电运行情况（2024年1-12月）, table 2 上网电量 (on-grid, net), via NNSA https://nnsa.mee.gov.cn/ywdt/hyzx/202502/t20250206_1101794.html, retrieved 2026-12-19' WHERE reactor_id = 73 AND year = 2024 AND electricity_gwh = 9313.265;

COMMIT;
