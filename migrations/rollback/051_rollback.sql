-- Rollback of 051: restores the three planned rows and empties the new table.
BEGIN TRANSACTION;
INSERT OR IGNORE INTO planned_reactors (id, project_name, unit_number, country_id, site_location, technology_id, model, gross_capacity_mw, net_capacity_mw, vendor, vendor_country, is_export, expected_construction_start, expected_online, likelihood, likelihood_rating, status, notes, latitude, longitude, description, developer, thermal_capacity_mw, cost_estimate) VALUES
  (288, 'Lungmen (Fourth)', '1', 33, 'Gongliad', 6, 'ABWR', 1350.0, 1300.0, NULL, NULL, NULL, NULL, 'Cancelled', 'Low', NULL, 'Planned', 'Construction cancelled — never operated. ABWR project mothballed; abandoned after the 2021 referendum. Moved from reactors 2026-05 (Noah review).', 25.038611, 121.924167, NULL, NULL, NULL, NULL),
  (289, 'Lungmen (Fourth)', '2', 33, 'Gongliad', 6, 'ABWR', 1350.0, 1300.0, NULL, NULL, NULL, NULL, 'Cancelled', 'Low', NULL, 'Planned', 'Construction cancelled — never operated. ABWR project mothballed; abandoned after the 2021 referendum. Moved from reactors 2026-05 (Noah review).', 25.038611, 121.924167, NULL, NULL, NULL, NULL),
  (290, 'Baltic', '1', 25, 'Nemen', 2, 'VVER-1200', 1194.0, 1109.0, NULL, NULL, NULL, NULL, 'Cancelled', 'Low', NULL, 'Planned', 'Construction suspended 2013 / cancelled — never operated. Moved from reactors 2026-05 (Noah review).', 54.9389, 22.1611, NULL, NULL, NULL, NULL);
DELETE FROM never_operated WHERE id IS NOT NULL;
DELETE FROM _migrations WHERE filename = '051_never_operated.sql';
COMMIT;
