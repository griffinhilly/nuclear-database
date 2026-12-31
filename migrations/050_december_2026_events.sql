-- 050_december_2026_events.sql  Drafted 2026-12-30, approved and applied 2026-12-31. Applies after 049.
-- What: two December 2026 events in China.
--   Sanao 2 connected to the grid on 13 December 2026 (12:38). In trial operation; commercial operation expected 2027.
--     Sources: WNN 14 Dec 2026; Xinhua Finance 13 Dec 2026 (both trace to CGN); WNA reactor page (same date). Capacity unchanged:
--     WNA and PRIS both give 1117 net / 1210 gross / 3180 MWt.
--   Xuwei 2 first nuclear-island concrete on 27 December 2026 (R11b: first safety-related concrete, not a ceremony).
--     Sources: CNNP stock-exchange notice 2026-078; WNN 30 Dec 2026; NucNet 30 Dec 2026; CCTV 27 Dec 2026.
-- Xuwei 2 values, and what they rest on:
--   gross 1222 = rated power CNNP states for unit 2 (2026-078). WNN prints 1208 "(net)", which WNA and PRIS give as gross for unit 1.
--   net 1116 = WNA's figure for its twin, Xuwei 1. No source gives unit 2's own net. PRIS's 729 for unit 1 is NOT used: the
--     environmental report gives about 729.7 MW as output while supplying heat, not the normal net rating.
--   thermal 3190 = as Xuwei 1 (WNA, PRIS). Cooling: environmental report p. 4-14, one natural-draught seawater tower per unit.
--   No completion date for unit 2 found, so expected_status is NO_DATE. Turbine and reactor supplier: not found, left blank.
-- After this: 751 reactors; 416 operating, 81 under construction, 32 suspended, 222 shut down; 114 planned.
-- Guards: INSERT on NOT EXISTS; DELETE needs the new reactors row; UPDATE on today's values. Rollback: migrations/rollback/050_rollback.sql.

BEGIN TRANSACTION;

-- [01] Sanao 2 (id 693): Under Construction -> Operational, grid connection 2026-12-13
UPDATE reactors SET status = 'Operational', grid_connection = '2026-12-13', expected_operation = '2026-12-13', expected_status = 'CONNECTED',
  expected_source = 'https://world-nuclear-news.org/articles/second-reactor-at-chinas-sanao-connected-to-grid',
  commissioning_milestone = 'GRID', commissioning_milestone_date = '2026-12-13',
  commissioning_source = 'https://world-nuclear-news.org/articles/second-reactor-at-chinas-sanao-connected-to-grid',
  updated_at = CURRENT_TIMESTAMP
WHERE id = 693 AND plant_name = 'Sanao' AND unit_number = '2' AND status = 'Under Construction' AND grid_connection IS NULL;

-- [02] Xuwei 2: new reactors row (Under Construction)
INSERT INTO reactors (plant_name, unit_number, reactor_id, pris_id, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, owner, operator, status, construction_start, thermal_capacity_mw, gross_capacity_mw, net_capacity_mw, reference_power_mw, expected_status, expected_source, commissioning_milestone, commissioning_milestone_date, commissioning_source, notes, created_at, updated_at)
SELECT 'Xuwei', '2', 'Xuwei_2_China', NULL, country_id, latitude, longitude, technology_id, model_id, design_series, containment_type, owner, operator, 'Under Construction', '2026-12-27', 3190, 1222, 1116, 1116, 'NO_DATE',
  'https://www.world-nuclear-news.org/articles/construction-of-innovative-chinese-nuclear-project-fully-under-way', 'CIVIL', '2026-12-27',
  'https://www.world-nuclear-news.org/articles/construction-of-innovative-chinese-nuclear-project-fully-under-way',
  'Added 2026-12 (migration 050); moved from planned. First concrete for the nuclear island on 27 December 2026 (CNNP notice 2026-078; WNN; NucNet). Gross 1,222 MWe is the rated power CNNP states for this unit. Net 1,116 MWe is the World Nuclear Association figure for the twin unit Xuwei 1; no source gives a net figure for unit 2. Thermal capacity, coordinates, owner, operator, model and containment as Xuwei 1. Not in IAEA PRIS as of 2026-12-30.',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM reactors WHERE id = 744 AND plant_name = 'Xuwei' AND unit_number = '1'
  AND NOT EXISTS (SELECT 1 FROM reactors WHERE country_id = 9 AND plant_name = 'Xuwei' AND unit_number = '2');

-- [03] Xuwei 2 reactor_details: cooling
INSERT INTO reactor_details (reactor_id, cooling_type)
SELECT r.id, 'Cooling tower (natural draft)' FROM reactors r WHERE r.reactor_id = 'Xuwei_2_China'
  AND NOT EXISTS (SELECT 1 FROM reactor_details d WHERE d.reactor_id = r.id);

-- [04] planned_reactors id 174 Xuwei 2: now in reactors
DELETE FROM planned_reactors WHERE id = 174 AND project_name = 'Xuwei' AND unit_number = '2'
  AND EXISTS (SELECT 1 FROM reactors WHERE reactor_id = 'Xuwei_2_China');

COMMIT;
