-- 044_status_review_fixes.sql  NOT YET APPLIED. Drafted 2026-12-12 for Griffin's review. Applies after 043.
-- What: database fixes from the 12 Dec 2026 three-agent review (defender / challenger / judge) of the 14 units where
--   Dirk's reactor list and the database disagreed on status. The judge found the database's status right for all 14
--   under rule R11; these statements fix the smaller problems the review found (a wrong date, a contradictory shutdown
--   date, a missing licence year) and record each departure from PRIS in reactors.notes.
-- Reports: audit/launch_2026-12/044/review/ (defender.md, challenger.md, judge.md).
-- Provenance: audit/launch_2026-12/044/044_rows.psv (one line per statement: source URLs, evidence, who retrieved it).
--   Evidence was retrieved by the review agents on 2026-12-12; per protocol rule 7 a fresh-context check of the
--   decisive URLs is still due before this ships.
-- Held, not in this file: Changjiang 3 commercial_operation 2026-09-17 is WNN's publication date (R9: needs the
--   operator's date). Madras 1 suspended_since stays 2018-01-30 (PRIS and CEA agree).
-- Note: reactors.notes is not shown on the reactor page today; showing the PRIS-departure notes needs a template change.
-- Rollback: migrations/rollback/044_rollback.sql. Guards: every UPDATE requires today's value.
-- Statements: 11. Backup first: nuclear_reactors.db.bak-pre044-<date>.

BEGIN TRANSACTION;

-- [01] Rajasthan 1 (id 255) permanent_shutdown: 2004-10-09 -> NULL
UPDATE reactors SET permanent_shutdown = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 255 AND permanent_shutdown = '2004-10-09' AND status = 'Suspended';
-- [02] Rajasthan 1 (id 255) notes: PRIS lists as suspended operation. Very … -> Not operated since 9 October 2004 (gener…
UPDATE reactors SET notes = 'Not operated since 9 October 2004 (generator earth fault). India''s Department of Atomic Energy describes it as under long-term shutdown; no permanent shutdown has been formally declared. PRIS lists it as suspended operation; the World Nuclear Association lists it as permanently shut down.', updated_at = CURRENT_TIMESTAMP WHERE id = 255 AND notes = 'PRIS lists as suspended operation. Very low capacity factor.' ;
-- [03] Hanbit 1 (id 413) suspended_since: 2025-12-22 -> 2025-12-09
UPDATE reactors SET suspended_since = '2025-12-09', updated_at = CURRENT_TIMESTAMP WHERE id = 413 AND suspended_since = '2025-12-22' AND status = 'Suspended';
-- [04] Hanbit 1 (id 413) notes: Stopped on 22 December 2025 when its ope… -> Stopped on 9 December 2025 for planned m…
UPDATE reactors SET notes = 'Stopped on 9 December 2025 for planned maintenance; its operating licence expired on 22 December 2025. KHNP applied for continued operation in June 2024; the regulator (NSSC) plans to decide in the first half of 2027. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 413 AND notes = 'Stopped on 22 December 2025 when its operating licence expired. KHNP applied for continued operation in June 2024; the regulator (NSSC) plans to decide in the first half of 2027.' ;
-- [05] Hanbit 2 (id 414) notes: Stopped on 11 September 2026 when its 40… -> Stopped on 11 September 2026 when its 40…
UPDATE reactors SET notes = 'Stopped on 11 September 2026 when its 40-year operating licence expired. It cannot restart until the regulator (NSSC) approves continued operation. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 414 AND notes = 'Stopped on 11 September 2026 when its 40-year operating licence expired. It cannot restart until the regulator (NSSC) approves continued operation.' ;
-- [06] Wolsong 2 (id 440) licensed_until: NULL -> 2026
UPDATE reactors SET licensed_until = 2026, updated_at = CURRENT_TIMESTAMP WHERE id = 440 AND licensed_until IS NULL AND status = 'Suspended';
-- [07] Wolsong 2 (id 440) notes: Shut down at 16:00 on 1 September 2025 f… -> Shut down at 16:00 on 1 September 2025 f…
UPDATE reactors SET notes = 'Shut down at 16:00 on 1 September 2025 for a planned maintenance outage, and has not produced power since: pipe supports were found installed differently from the design drawings. Its 30-year operating licence (design life) ended on 1 November 2026. KHNP applied to the regulator (NSSC) for continued operation on 29 October 2026. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 440 AND notes = 'Shut down at 16:00 on 1 September 2025 for a planned maintenance outage, and has not produced power since: pipe supports were found installed differently from the design drawings. Its 30-year operating licence (design life) ended on 1 November 2026. KHNP applied to the regulator (NSSC) for continued operation on 29 October 2026.' ;
-- [08] Kori 3 (id 427) notes: Stopped on 28 September 2024 when its op… -> Stopped on 28 September 2024 when its op…
UPDATE reactors SET notes = 'Stopped on 28 September 2024 when its operating licence expired. The regulator (NSSC) approved continued operation to September 2034 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 427 AND notes = 'Stopped on 28 September 2024 when its operating licence expired. The regulator (NSSC) approved continued operation to September 2034 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.' ;
-- [09] Kori 4 (id 428) notes: Stopped on 6 August 2025 when its operat… -> Stopped on 6 August 2025 when its operat…
UPDATE reactors SET notes = 'Stopped on 6 August 2025 when its operating licence expired. The regulator (NSSC) approved continued operation to August 2035 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027. PRIS still lists the unit as operational; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND notes = 'Stopped on 6 August 2025 when its operating licence expired. The regulator (NSSC) approved continued operation to August 2035 on 27 October 2026; KHNP plans to restart the unit in the first half of 2027.' ;
-- [10] Palisades 1 (id 632) notes: Shut down May 2022. Returned to operatin… -> Permanently ceased operation on 20 May 2…
UPDATE reactors SET notes = 'Permanently ceased operation on 20 May 2022. On 25 August 2025 the owner rescinded its cessation certifications, returning the plant to its operating licence, which runs to 24 March 2031 (NRC). All 204 fuel assemblies are loaded and the reactor head is installed; the unit is in cold shutdown with no restart date announced (early December 2026). PRIS and the World Nuclear Association still list it as permanently shut down; REG shows it as suspended under its published status rules (guides/data-rules.md R11).', updated_at = CURRENT_TIMESTAMP WHERE id = 632 AND notes = 'Shut down May 2022. Returned to operating licence status in August 2025. Fuel loading began on 30 August 2026; restart pending (Holtec).' ;
-- [11] Rooppur 1 (id 7) notes: NULL -> Connected to the grid on 17 November 202…
UPDATE reactors SET notes = 'Connected to the grid on 17 November 2026 and in trial operation at 350 of 1,200 MWe; regular commercial supply is due after a 10-month trial.', updated_at = CURRENT_TIMESTAMP WHERE id = 7 AND notes IS NULL ;

COMMIT;
