-- 043_rule_settled_fixes.sql  Applied 2026-12-06 (74 statements, 73 rows; logged in _migrations). Applies after 042.
-- Date: 2026-12-05. Built by audit/launch_2026-12/043/build_043.py. Report: audit/launch_2026-12/043/043_report.md.
-- What: the Nov 2026 second-check fixes that were confirmed but are still not live, where Griffin's data rules
--   (guides/data-rules.md, set 2026-11-27) now settle them: 4 confirmed fixes plus 2 same-plant companions,
--   and rule R2's new field reactors.decommissioning_company (today's licensee of a shut-down unit), seeded with
--   values a fresh-context verifier confirmed this session.
-- Provenance: audit/launch_2026-12/043/043_rows.psv (one line per statement: source URL, verbatim quote, retrieved
--   date, page quote check). Held fixes and why: 043_status.psv, 043_seed_status.psv.
-- Rollback: migrations/rollback/043_rollback_by_rule.sql (outside the runner's file pattern) has one block per rule (R2, R3, R9) plus the R2 schema block.
-- Guards: every UPDATE requires today's value (a statement does nothing if the row has moved). The ALTER TABLE is
--   the one statement that cannot be guarded in SQL; migrations/run.py records the file in _migrations so it runs once.
-- Statements: 74 (R2 72, R3 1, R9 1).
-- Backup first: nuclear_reactors.db.bak-pre043-<date>.

BEGIN TRANSACTION;

-- ==== R2 shut-down units: decommissioning company (new field) and the operating-era operator
-- [01] schema: add nullable column reactors.decommissioning_company (TEXT)
ALTER TABLE reactors ADD COLUMN decommissioning_company TEXT;
-- [02] Beloyarsk 1 (id 359) decommissioning_company: NULL -> 'Rosenergoatom'
UPDATE reactors SET decommissioning_company = 'Rosenergoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 359 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [03] Beloyarsk 2 (id 360) decommissioning_company: NULL -> 'Rosenergoatom'
UPDATE reactors SET decommissioning_company = 'Rosenergoatom', updated_at = CURRENT_TIMESTAMP WHERE id = 360 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [04] Berkeley 1 (id 486) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 486 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [05] Berkeley 2 (id 487) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 487 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [06] Biblis A (id 207) decommissioning_company: NULL -> 'RWE Nuclear GmbH'
UPDATE reactors SET decommissioning_company = 'RWE Nuclear GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 207 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [07] Biblis B (id 208) decommissioning_company: NULL -> 'RWE Nuclear GmbH'
UPDATE reactors SET decommissioning_company = 'RWE Nuclear GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 208 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [08] Big Rock Point 1 (id 558) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 558 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [09] Bradwell 1 (id 488) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 488 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [10] Bradwell 2 (id 489) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 489 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [11] Chapelcross 1 (id 494) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 494 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [12] Chapelcross 2 (id 495) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 495 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [13] Chapelcross 3 (id 496) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 496 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [14] Chapelcross 4 (id 497) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 497 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [15] Chernobyl 1 (id 533) decommissioning_company: NULL -> 'SSE Chornobyl NPP'
UPDATE reactors SET decommissioning_company = 'SSE Chornobyl NPP', updated_at = CURRENT_TIMESTAMP WHERE id = 533 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [16] Chernobyl 2 (id 534) decommissioning_company: NULL -> 'SSE Chornobyl NPP'
UPDATE reactors SET decommissioning_company = 'SSE Chornobyl NPP', updated_at = CURRENT_TIMESTAMP WHERE id = 534 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [17] Chernobyl 3 (id 535) decommissioning_company: NULL -> 'SSE Chornobyl NPP'
UPDATE reactors SET decommissioning_company = 'SSE Chornobyl NPP', updated_at = CURRENT_TIMESTAMP WHERE id = 535 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [18] Chernobyl 4 (id 536) decommissioning_company: NULL -> 'SSE Chornobyl NPP'
UPDATE reactors SET decommissioning_company = 'SSE Chornobyl NPP', updated_at = CURRENT_TIMESTAMP WHERE id = 536 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [19] Crystal River 3 (id 581) decommissioning_company: NULL -> 'Accelerated Decommissioning Partners Crystal River Unit 3, LLC'
UPDATE reactors SET decommissioning_company = 'Accelerated Decommissioning Partners Crystal River Unit 3, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 581 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [20] Douglas Point 1 (id 40) decommissioning_company: NULL -> 'Canadian Nuclear Laboratories'
UPDATE reactors SET decommissioning_company = 'Canadian Nuclear Laboratories', updated_at = CURRENT_TIMESTAMP WHERE id = 40 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [21] Dounreay DFR 1 (id 498) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 498 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [22] Dounreay PFR 1 (id 499) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 499 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [23] Dresden 1 (id 586) decommissioning_company: NULL -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET decommissioning_company = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 586 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [24] Dungeness A 1 (id 500) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 500 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [25] Dungeness A 2 (id 501) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 501 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [26] Fermi 1 (id 593) decommissioning_company: NULL -> 'DTE Electric Company'
UPDATE reactors SET decommissioning_company = 'DTE Electric Company', updated_at = CURRENT_TIMESTAMP WHERE id = 593 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [27] GE Vallecitos 1 (id 598) decommissioning_company: NULL -> 'NorthStar Vallecitos, LLC'
UPDATE reactors SET decommissioning_company = 'NorthStar Vallecitos, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 598 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [28] Gentilly 1 (id 41) decommissioning_company: NULL -> 'Canadian Nuclear Laboratories'
UPDATE reactors SET decommissioning_company = 'Canadian Nuclear Laboratories', updated_at = CURRENT_TIMESTAMP WHERE id = 41 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [29] Greifswald 1 (id 222) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 222 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [30] Greifswald 2 (id 223) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 223 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [31] Greifswald 3 (id 221) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 221 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [32] Greifswald 4 (id 219) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 219 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [33] Greifswald 5 (id 224) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 224 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [34] Hallam 1 (id 602) decommissioning_company: NULL -> 'U.S. Department of Energy (Office of Legacy Management)'
UPDATE reactors SET decommissioning_company = 'U.S. Department of Energy (Office of Legacy Management)', updated_at = CURRENT_TIMESTAMP WHERE id = 602 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [35] Hinkley Point B 1 (id 512) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 512 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [36] Hinkley Point B 2 (id 513) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 513 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [37] Hunterston B 1 (id 518) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 518 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [38] Hunterston B 2 (id 519) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 519 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [39] Indian Point 1 (id 608) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 608 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [40] Indian Point 2 (id 609) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 609 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [41] Indian Point 3 (id 610) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 610 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [42] Jose Cabrera 1 (id 448) decommissioning_company: NULL -> 'Enresa'
UPDATE reactors SET decommissioning_company = 'Enresa', updated_at = CURRENT_TIMESTAMP WHERE id = 448 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [43] KNK II 1 (id 218) decommissioning_company: NULL -> 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)'
UPDATE reactors SET decommissioning_company = 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)', updated_at = CURRENT_TIMESTAMP WHERE id = 218 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [44] Kewaunee 1 (id 611) decommissioning_company: NULL -> 'Kewaunee Solutions, Inc.'
UPDATE reactors SET decommissioning_company = 'Kewaunee Solutions, Inc.', updated_at = CURRENT_TIMESTAMP WHERE id = 611 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [45] Kozloduy 1 (id 22) decommissioning_company: NULL -> 'State Enterprise Radioactive Waste (SE RAW)'
UPDATE reactors SET decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)', updated_at = CURRENT_TIMESTAMP WHERE id = 22 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [46] Kozloduy 2 (id 23) decommissioning_company: NULL -> 'State Enterprise Radioactive Waste (SE RAW)'
UPDATE reactors SET decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)', updated_at = CURRENT_TIMESTAMP WHERE id = 23 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [47] Kozloduy 3 (id 24) decommissioning_company: NULL -> 'State Enterprise Radioactive Waste (SE RAW)'
UPDATE reactors SET decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)', updated_at = CURRENT_TIMESTAMP WHERE id = 24 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [48] Kozloduy 4 (id 25) decommissioning_company: NULL -> 'State Enterprise Radioactive Waste (SE RAW)'
UPDATE reactors SET decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)', updated_at = CURRENT_TIMESTAMP WHERE id = 25 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [49] Lacrosse 1 (id 612) decommissioning_company: NULL -> 'Dairyland Power Cooperative'
UPDATE reactors SET decommissioning_company = 'Dairyland Power Cooperative', updated_at = CURRENT_TIMESTAMP WHERE id = 612 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [50] MZFR 1 (id 229) decommissioning_company: NULL -> 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)'
UPDATE reactors SET decommissioning_company = 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)', updated_at = CURRENT_TIMESTAMP WHERE id = 229 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [51] Obrigheim 1 (id 215) decommissioning_company: NULL -> 'EnBW Kernkraft GmbH'
UPDATE reactors SET decommissioning_company = 'EnBW Kernkraft GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 215 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [52] Oyster Creek 1 (id 631) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 631 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [53] Peach Bottom 1 (id 637) decommissioning_company: NULL -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET decommissioning_company = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 637 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [54] Pilgrim 1 (id 641) decommissioning_company: NULL -> 'Holtec Decommissioning International, LLC'
UPDATE reactors SET decommissioning_company = 'Holtec Decommissioning International, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 641 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [55] Rheinsberg 1 (id 220) decommissioning_company: NULL -> 'EWN Entsorgungswerk für Nuklearanlagen GmbH'
UPDATE reactors SET decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH', updated_at = CURRENT_TIMESTAMP WHERE id = 220 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [56] Rolphton NPD 1 (id 52) decommissioning_company: NULL -> 'Canadian Nuclear Laboratories'
UPDATE reactors SET decommissioning_company = 'Canadian Nuclear Laboratories', updated_at = CURRENT_TIMESTAMP WHERE id = 52 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [57] Santa María de Garoña 1 (id 449) decommissioning_company: NULL -> 'Enresa'
UPDATE reactors SET decommissioning_company = 'Enresa', updated_at = CURRENT_TIMESTAMP WHERE id = 449 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [58] Sizewell A 1 (id 522) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 522 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [59] Sizewell A 2 (id 523) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 523 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [60] Three Mile Island 2 (id 673) decommissioning_company: NULL -> 'TMI-2 Solutions, LLC'
UPDATE reactors SET decommissioning_company = 'TMI-2 Solutions, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 673 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [61] Trawsfynydd 1 (id 527) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 527 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [62] Trawsfynydd 2 (id 528) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 528 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [63] Vandellos 1 (id 451) decommissioning_company: NULL -> 'Enresa'
UPDATE reactors SET decommissioning_company = 'Enresa', updated_at = CURRENT_TIMESTAMP WHERE id = 451 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [64] Vermont Yankee 1 (id 677) decommissioning_company: NULL -> 'NorthStar Nuclear Decommissioning Company, LLC'
UPDATE reactors SET decommissioning_company = 'NorthStar Nuclear Decommissioning Company, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 677 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [65] Windscale AGR 1 (id 529) decommissioning_company: NULL -> 'Sellafield Limited'
UPDATE reactors SET decommissioning_company = 'Sellafield Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 529 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [66] Winfrith 1 (id 530) decommissioning_company: NULL -> 'Nuclear Restoration Services Limited'
UPDATE reactors SET decommissioning_company = 'Nuclear Restoration Services Limited', updated_at = CURRENT_TIMESTAMP WHERE id = 530 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [67] Zion 1 (id 687) decommissioning_company: NULL -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET decommissioning_company = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 687 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [68] Zion 2 (id 688) decommissioning_company: NULL -> 'Constellation Energy Generation, LLC'
UPDATE reactors SET decommissioning_company = 'Constellation Energy Generation, LLC', updated_at = CURRENT_TIMESTAMP WHERE id = 688 AND status = 'Shutdown' AND decommissioning_company IS NULL;
-- [69] Chapelcross 1 (id 494) operator: 'MAGNOX, LTD' -> 'British Nuclear Fuels plc'
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 494 AND operator = 'MAGNOX, LTD';
-- [70] Chapelcross 2 (id 495) operator: 'MAGNOX, LTD' -> 'British Nuclear Fuels plc'
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 495 AND operator = 'MAGNOX, LTD';
-- [71] Chapelcross 3 (id 496) operator: 'MAGNOX, LTD' -> 'British Nuclear Fuels plc'
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 496 AND operator = 'MAGNOX, LTD';
-- [72] Chapelcross 4 (id 497) operator: 'MAGNOX, LTD' -> 'British Nuclear Fuels plc'
UPDATE reactors SET operator = 'British Nuclear Fuels plc', updated_at = CURRENT_TIMESTAMP WHERE id = 497 AND operator = 'MAGNOX, LTD';

-- ==== R3 supplier = reactor design authority
-- [73] Aktau 1 (id 335) supplier_id: 'MAEC-Kaz (id 26)' -> 'OKBM Afrikantov (id 37)'
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'OKBM Afrikantov'), updated_at = CURRENT_TIMESTAMP WHERE id = 335 AND supplier_id = 26;

-- ==== R9 primary date sources
-- [74] Saxton 1 (id 657) first_criticality: '1967-01-01' -> '1962-04-13'
UPDATE reactors SET first_criticality = '1962-04-13', updated_at = CURRENT_TIMESTAMP WHERE id = 657 AND first_criticality = '1967-01-01';

COMMIT;
