-- 050_rollback.sql: restores the rows 050_december_2026_events.sql changed.
BEGIN TRANSACTION;
UPDATE reactors SET status = 'Under Construction', grid_connection = NULL, expected_operation = '2027', expected_status = 'ON_TRACK', expected_source = 'https://wnn.world-nuclear.org/articles/hot-tests-completed-at-second-sanao-unit', commissioning_milestone = 'CRITICALITY', commissioning_milestone_date = '2026-12-02', commissioning_source = 'https://www.world-nuclear-news.org/articles/second-sanao-unit-achieves-first-criticality', updated_at = '2026-12-05 19:52:09' WHERE id = 693 AND status = 'Operational' AND grid_connection = '2026-12-13' AND commercial_operation IS NULL;
DELETE FROM reactor_details WHERE reactor_id = (SELECT id FROM reactors WHERE reactor_id = 'Xuwei_2_China');
DELETE FROM reactors WHERE reactor_id = 'Xuwei_2_China';
INSERT INTO planned_reactors (id, project_name, unit_number, country_id, site_location, technology_id, model, gross_capacity_mw, net_capacity_mw, vendor, vendor_country, is_export, expected_construction_start, expected_online, likelihood, likelihood_rating, status, notes, latitude, longitude, description, developer, thermal_capacity_mw, cost_estimate) VALUES (174, 'Xuwei', '2', 9, NULL, 2, 'Hualong One', 1200.0, 1150.0, 'CNNC', 'China', 0, 2027, 2032, 'High', 1, 'Planned', 'State Council approved Aug 2024. Unit 1 under construction (FPC Jan 2026). Innovative combined PWR+HTGR project with industrial heating. Source: WNN', NULL, NULL, NULL, NULL, NULL, NULL);
DELETE FROM _migrations WHERE filename = '050_december_2026_events.sql';
COMMIT;
