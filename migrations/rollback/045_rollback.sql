-- Rollback for 045_2026_construction_starts.sql. Restores the planned rows and removes the two new reactors.
BEGIN TRANSACTION;
INSERT INTO planned_reactors (id, project_name, unit_number, country_id, site_location, technology_id, model, gross_capacity_mw, net_capacity_mw, vendor, vendor_country, is_export, expected_construction_start, expected_online, likelihood, likelihood_rating, status, notes)
SELECT 282, 'Jizzakh SMR', '1', 43, NULL, 2, 'RITM-200N', 55.0, 50.0, 'Rosatom', 'Russia', 1, 2026, 2029, 'High', 1, 'Planned', 'Pit excavation started Oct 2025. The construction licence was issued on 4 June 2026, and a ceremony with a symbolic concrete pour marked the official start of construction (WNN, Daryo). WNA does not count that pour as the first safety-related concrete, and IAEA PRIS does not list the unit, so it stays planned here until first safety-related concrete is confirmed. First NPP for Uzbekistan. Source: WNN, Daryo, WNA, Rosatom'
WHERE NOT EXISTS (SELECT 1 FROM planned_reactors WHERE id = 282);
DELETE FROM reactor_details WHERE reactor_id IN (SELECT id FROM reactors WHERE reactor_id IN ('Gorakhpur_1_India','Jizzakh_SMR_1_Uzbekistan'));
DELETE FROM reactors WHERE reactor_id IN ('Gorakhpur_1_India','Jizzakh_SMR_1_Uzbekistan');
UPDATE planned_reactors SET notes = '6-month gap from Unit 1 (FPC Oct 2025). AERB consent granted. Source: WNN Jul 2025' WHERE id = 211 AND notes LIKE 'Unit 1 first pour of concrete on 14 August 2026%';
UPDATE planned_reactors SET notes = 'Second SMR unit, 6 months after unit 1. Source: WNN' WHERE id = 283 AND notes LIKE 'Second RITM-200N unit at the integrated Jizzakh plant.%';
DELETE FROM models WHERE name = 'RITM-200N' AND NOT EXISTS (SELECT 1 FROM reactors WHERE model_id = models.id);
COMMIT;
