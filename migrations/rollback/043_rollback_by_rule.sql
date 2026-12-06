-- 043_rollback_by_rule.sql  Undo migration 043 (applied 2026-12-06) one rule at a time. Run by hand; never via run.py.
-- Date: 2026-12-05. Built by audit/launch_2026-12/043/build_043.py; tested by test_043.py (043_report.md).
-- Each block restores the pre-043 values of its rule's rows only. Every restore is guarded on the value 043 wrote,
--   so a row that has moved since is left alone (check those by hand). Each block also puts back the row's
--   pre-043 updated_at, but only once every field the rule changed on that row is back to its old value.
-- Run a block on its own (copy it between its BEGIN and COMMIT), or the whole file to undo all of 043.
-- The last block (R2-schema) drops the new column. Run it only with, or after, all of block R2. The app code
--   (043_code.patch) reads the column only if it exists, so the page keeps working without it.


-- ==== Block R2: Shut-down units: owner and operator are the companies that owned and ran the unit while it operated. Today's licensee, usually a decommissioning company, goes in a separate field, 'Decommissioning company'.
-- 71 changes.
BEGIN TRANSACTION;
-- Beloyarsk 1 (id 359) decommissioning_company: 'Rosenergoatom' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 359 AND decommissioning_company = 'Rosenergoatom';
-- Beloyarsk 2 (id 360) decommissioning_company: 'Rosenergoatom' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 360 AND decommissioning_company = 'Rosenergoatom';
-- Berkeley 1 (id 486) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 486 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Berkeley 2 (id 487) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 487 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Biblis A (id 207) decommissioning_company: 'RWE Nuclear GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 207 AND decommissioning_company = 'RWE Nuclear GmbH';
-- Biblis B (id 208) decommissioning_company: 'RWE Nuclear GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 208 AND decommissioning_company = 'RWE Nuclear GmbH';
-- Big Rock Point 1 (id 558) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 558 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Bradwell 1 (id 488) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 488 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Bradwell 2 (id 489) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 489 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Chapelcross 1 (id 494) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 494 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Chapelcross 2 (id 495) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 495 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Chapelcross 3 (id 496) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 496 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Chapelcross 4 (id 497) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 497 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Chernobyl 1 (id 533) decommissioning_company: 'SSE Chornobyl NPP' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 533 AND decommissioning_company = 'SSE Chornobyl NPP';
-- Chernobyl 2 (id 534) decommissioning_company: 'SSE Chornobyl NPP' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 534 AND decommissioning_company = 'SSE Chornobyl NPP';
-- Chernobyl 3 (id 535) decommissioning_company: 'SSE Chornobyl NPP' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 535 AND decommissioning_company = 'SSE Chornobyl NPP';
-- Chernobyl 4 (id 536) decommissioning_company: 'SSE Chornobyl NPP' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 536 AND decommissioning_company = 'SSE Chornobyl NPP';
-- Crystal River 3 (id 581) decommissioning_company: 'Accelerated Decommissioning Partners Crystal River Unit 3, L' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 581 AND decommissioning_company = 'Accelerated Decommissioning Partners Crystal River Unit 3, LLC';
-- Douglas Point 1 (id 40) decommissioning_company: 'Canadian Nuclear Laboratories' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 40 AND decommissioning_company = 'Canadian Nuclear Laboratories';
-- Dounreay DFR 1 (id 498) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 498 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Dounreay PFR 1 (id 499) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 499 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Dresden 1 (id 586) decommissioning_company: 'Constellation Energy Generation, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 586 AND decommissioning_company = 'Constellation Energy Generation, LLC';
-- Dungeness A 1 (id 500) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 500 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Dungeness A 2 (id 501) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 501 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Fermi 1 (id 593) decommissioning_company: 'DTE Electric Company' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 593 AND decommissioning_company = 'DTE Electric Company';
-- GE Vallecitos 1 (id 598) decommissioning_company: 'NorthStar Vallecitos, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 598 AND decommissioning_company = 'NorthStar Vallecitos, LLC';
-- Gentilly 1 (id 41) decommissioning_company: 'Canadian Nuclear Laboratories' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 41 AND decommissioning_company = 'Canadian Nuclear Laboratories';
-- Greifswald 1 (id 222) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 222 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Greifswald 2 (id 223) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 223 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Greifswald 3 (id 221) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 221 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Greifswald 4 (id 219) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 219 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Greifswald 5 (id 224) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 224 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Hallam 1 (id 602) decommissioning_company: 'U.S. Department of Energy (Office of Legacy Management)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 602 AND decommissioning_company = 'U.S. Department of Energy (Office of Legacy Management)';
-- Hinkley Point B 1 (id 512) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 512 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Hinkley Point B 2 (id 513) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 513 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Hunterston B 1 (id 518) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 518 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Hunterston B 2 (id 519) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 519 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Indian Point 1 (id 608) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 608 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Indian Point 2 (id 609) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 609 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Indian Point 3 (id 610) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 610 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Jose Cabrera 1 (id 448) decommissioning_company: 'Enresa' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 448 AND decommissioning_company = 'Enresa';
-- KNK II 1 (id 218) decommissioning_company: 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 218 AND decommissioning_company = 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)';
-- Kewaunee 1 (id 611) decommissioning_company: 'Kewaunee Solutions, Inc.' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 611 AND decommissioning_company = 'Kewaunee Solutions, Inc.';
-- Kozloduy 1 (id 22) decommissioning_company: 'State Enterprise Radioactive Waste (SE RAW)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 22 AND decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)';
-- Kozloduy 2 (id 23) decommissioning_company: 'State Enterprise Radioactive Waste (SE RAW)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 23 AND decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)';
-- Kozloduy 3 (id 24) decommissioning_company: 'State Enterprise Radioactive Waste (SE RAW)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 24 AND decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)';
-- Kozloduy 4 (id 25) decommissioning_company: 'State Enterprise Radioactive Waste (SE RAW)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 25 AND decommissioning_company = 'State Enterprise Radioactive Waste (SE RAW)';
-- Lacrosse 1 (id 612) decommissioning_company: 'Dairyland Power Cooperative' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 612 AND decommissioning_company = 'Dairyland Power Cooperative';
-- MZFR 1 (id 229) decommissioning_company: 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 229 AND decommissioning_company = 'Kerntechnische Entsorgung Karlsruhe GmbH (KTE)';
-- Obrigheim 1 (id 215) decommissioning_company: 'EnBW Kernkraft GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 215 AND decommissioning_company = 'EnBW Kernkraft GmbH';
-- Oyster Creek 1 (id 631) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 631 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Peach Bottom 1 (id 637) decommissioning_company: 'Constellation Energy Generation, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 637 AND decommissioning_company = 'Constellation Energy Generation, LLC';
-- Pilgrim 1 (id 641) decommissioning_company: 'Holtec Decommissioning International, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 641 AND decommissioning_company = 'Holtec Decommissioning International, LLC';
-- Rheinsberg 1 (id 220) decommissioning_company: 'EWN Entsorgungswerk für Nuklearanlagen GmbH' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 220 AND decommissioning_company = 'EWN Entsorgungswerk für Nuklearanlagen GmbH';
-- Rolphton NPD 1 (id 52) decommissioning_company: 'Canadian Nuclear Laboratories' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 52 AND decommissioning_company = 'Canadian Nuclear Laboratories';
-- Santa María de Garoña 1 (id 449) decommissioning_company: 'Enresa' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 449 AND decommissioning_company = 'Enresa';
-- Sizewell A 1 (id 522) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 522 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Sizewell A 2 (id 523) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 523 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Three Mile Island 2 (id 673) decommissioning_company: 'TMI-2 Solutions, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 673 AND decommissioning_company = 'TMI-2 Solutions, LLC';
-- Trawsfynydd 1 (id 527) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 527 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Trawsfynydd 2 (id 528) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 528 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Vandellos 1 (id 451) decommissioning_company: 'Enresa' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 451 AND decommissioning_company = 'Enresa';
-- Vermont Yankee 1 (id 677) decommissioning_company: 'NorthStar Nuclear Decommissioning Company, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 677 AND decommissioning_company = 'NorthStar Nuclear Decommissioning Company, LLC';
-- Windscale AGR 1 (id 529) decommissioning_company: 'Sellafield Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 529 AND decommissioning_company = 'Sellafield Limited';
-- Winfrith 1 (id 530) decommissioning_company: 'Nuclear Restoration Services Limited' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 530 AND decommissioning_company = 'Nuclear Restoration Services Limited';
-- Zion 1 (id 687) decommissioning_company: 'Constellation Energy Generation, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 687 AND decommissioning_company = 'Constellation Energy Generation, LLC';
-- Zion 2 (id 688) decommissioning_company: 'Constellation Energy Generation, LLC' -> NULL
UPDATE reactors SET decommissioning_company = NULL WHERE id = 688 AND decommissioning_company = 'Constellation Energy Generation, LLC';
-- Chapelcross 1 (id 494) operator: 'British Nuclear Fuels plc' -> 'MAGNOX, LTD'
UPDATE reactors SET operator = 'MAGNOX, LTD' WHERE id = 494 AND operator = 'British Nuclear Fuels plc';
-- Chapelcross 2 (id 495) operator: 'British Nuclear Fuels plc' -> 'MAGNOX, LTD'
UPDATE reactors SET operator = 'MAGNOX, LTD' WHERE id = 495 AND operator = 'British Nuclear Fuels plc';
-- Chapelcross 3 (id 496) operator: 'British Nuclear Fuels plc' -> 'MAGNOX, LTD'
UPDATE reactors SET operator = 'MAGNOX, LTD' WHERE id = 496 AND operator = 'British Nuclear Fuels plc';
-- Chapelcross 4 (id 497) operator: 'British Nuclear Fuels plc' -> 'MAGNOX, LTD'
UPDATE reactors SET operator = 'MAGNOX, LTD' WHERE id = 497 AND operator = 'British Nuclear Fuels plc';
UPDATE reactors SET updated_at = '2026-10-13 19:37:26' WHERE id = 359 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:26';
UPDATE reactors SET updated_at = '2026-10-13 19:37:26' WHERE id = 360 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:26';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 486 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 487 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 207 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 208 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-14 19:43:16' WHERE id = 558 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-14 19:43:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 488 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 489 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 494 AND decommissioning_company IS NULL AND operator = 'MAGNOX, LTD' AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 495 AND decommissioning_company IS NULL AND operator = 'MAGNOX, LTD' AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 496 AND decommissioning_company IS NULL AND operator = 'MAGNOX, LTD' AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 497 AND decommissioning_company IS NULL AND operator = 'MAGNOX, LTD' AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 533 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 534 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 535 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 536 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 581 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 40 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 498 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 499 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 586 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 500 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 501 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 593 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 598 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 41 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 222 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 223 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 221 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 219 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 224 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 602 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 512 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 513 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 518 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 519 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 608 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 609 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 610 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 448 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 218 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 611 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 22 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 23 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 24 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 25 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 612 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 229 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 215 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 631 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 637 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 641 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 220 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 52 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-11-28 05:26:16';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 449 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 522 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 523 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 673 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 527 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 528 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 451 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 677 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 529 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 530 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 687 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 688 AND decommissioning_company IS NULL AND updated_at IS NOT '2026-10-13 19:37:25';
COMMIT;

-- ==== Block R3: Supplier is the reactor design authority (the organisation that designed the reactor plant), not the plant operator or architect-engineer.
-- 1 changes.
BEGIN TRANSACTION;
-- Aktau 1 (id 335) supplier_id: 'OKBM Afrikantov (id 37)' -> 'MAEC-Kaz (id 26)'
UPDATE reactors SET supplier_id = 26 WHERE id = 335 AND supplier_id = (SELECT id FROM suppliers WHERE name = 'OKBM Afrikantov');
UPDATE reactors SET updated_at = '2026-10-13 19:37:25' WHERE id = 335 AND supplier_id = 26 AND updated_at IS NOT '2026-10-13 19:37:25';
COMMIT;

-- ==== Block R9: Dates come from primary sources first (regulator, operator, official records); PRIS only when nothing primary exists.
-- 1 changes.
BEGIN TRANSACTION;
-- Saxton 1 (id 657) first_criticality: '1962-04-13' -> '1967-01-01'
UPDATE reactors SET first_criticality = '1967-01-01' WHERE id = 657 AND first_criticality = '1962-04-13';
UPDATE reactors SET updated_at = '2026-11-28 05:26:16' WHERE id = 657 AND first_criticality = '1967-01-01' AND updated_at IS NOT '2026-11-28 05:26:16';
COMMIT;

-- ==== Block R2-schema: drop the new column (only with or after block R2)
-- Needs SQLite 3.35+. The guard table's CHECK fails (and the block stops) while any value is still set,
--   so the drop cannot discard data silently: run block R2 first.
BEGIN TRANSACTION;
CREATE TEMP TABLE _043_guard_r2_values_cleared (values_left INTEGER CHECK (values_left = 0));
INSERT INTO _043_guard_r2_values_cleared SELECT COUNT(*) FROM reactors WHERE decommissioning_company IS NOT NULL;
DROP TABLE _043_guard_r2_values_cleared;
ALTER TABLE reactors DROP COLUMN decommissioning_company;
COMMIT;
