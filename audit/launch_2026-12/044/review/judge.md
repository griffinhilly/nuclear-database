# Judge verdict: 14 status disputes, Dirk's list vs the REG database (12 Dec 2026)

**Method.** I read both reports, the database rows, migrations 028, 029 and 042, and data rule R11 (`guides/data-rules.md`).

I checked these sources myself:
- WNA Rajasthan-1 page (loaded, from a stored copy dated 6 Dec 2026)
- WNA Palisades page (loaded)
- NRC Palisades page (loaded; truncated at 100k characters)
- WNN article on Kori 3 and 4 (loaded)
- Newsis article on Hanbit 1 (loaded)
- WNN article on Changjiang 3 (loaded)

Two pages did not load: the WNA Kori-2 page and the PRIS ReactorDetails page (both were blocked by the permission system). So I could **not** check directly how PRIS treated Kori 2 during its 2023-26 outage.

**The decisive check on PRIS practice comes from the database's own record.** Migration 029 copied every PRIS `latestSuspendedOperationsDate` from the PRIS API pull of 13 Oct 2026, which gave 20 units. Kori 3 had been offline for 2 years and Kori 4 for 14 months, yet **neither was in that list**. Hanbit 1 (offline 10 months) and Wolsong 2 (offline 13 months) were not in it either. The database still showed all of them as Operational until migration 042 (5 Dec 2026) moved them to Suspended under rule R11. So PRIS keeps Korean units whose licence has lapsed, and that are awaiting renewal, as Operational. The database departs from PRIS on purpose, through a recorded rule. Palisades works the same way: it was not in the PRIS suspended list, and WNA (which takes its data from PRIS) shows "Permanent Shutdown".

| Unit | Dirk | Database | Correct status today | Who is right | Confidence | Reason (decisive source) |
|---|---|---|---|---|---|---|
| Rooppur 1 | Bau | Operational (grid 2026-11-17) | Operational (commissioning, no commercial date) | Both defensible: definitional; the database follows PRIS | Medium | Grid connection 17 Nov 2026 at 350 of 1,200 MWe, short test runs. Under the IAEA definition a unit counts as operational from grid connection. Dirk counts from commercial operation. https://world-nuclear-news.org/articles/bangladeshs-rooppur-1-nuclear-supplies-countrys-first-nuclear-energy |
| Taipingling 2 | Bau | Operational | Operational | Database | High | Grid 4 Jul 2026, commercial operation 3 Aug 2026. https://www.chinadaily.com.cn/a/202608/03/WS6a708889a310986e2b468c06.html |
| Changjiang 3 | Bau | Operational | Operational | Database | High | WNN: "has entered commercial operation"; grid 1 Aug 2026. https://www.world-nuclear-news.org/articles/third-unit-at-changjiang-site-commissioned |
| Tianwan 7 | Bau | Operational | Operational | Database | High | Grid 8 Oct 2026, commercial operation 1 Dec 2026. https://world-nuclear-news.org/articles/seventh-unit-at-tianwan-site-commissioned |
| Rajasthan 1 | Betrieb | Suspended (since 2004-10-09) | Suspended | Database (Dirk wrong) | High against Betrieb; medium for Suspended over Shutdown | No output since 9 Oct 2004. DAE calls it "under long term shut down" (https://pib.gov.in/PressReleasePage.aspx?PRID=2153085). PRIS lists it as suspended. WNA says Permanent Shutdown but admits this "has not been formally declared". |
| Madras 1 | Betrieb | Suspended (since 2018-01-30) | Suspended | Database | High | PRIS lists it as suspended from 30 Jan 2018. The CEA daily report of 2 Jun 2026 still shows it out since 30/01/2018. DAE: "in project mode for ... refurbishment". https://npp.gov.in/public-reports/cea/daily/dgr/02-06-2026/dgr13-2026-06-02.pdf |
| Ohi 2 | Betrieb | Shutdown (2018-03-01) | Shutdown | Database | High | Kansai decided to retire the unit in Dec 2017, and the NRA has approved its decommissioning plan. https://world-nuclear-news.org/articles/kansai-opts-to-retire-older-ohi-units |
| Kashiwazaki-Kariwa 6 | Langzeitstillstand | Operational | Operational | Database | High | Restarted 21 Jan 2026; commercial operation resumed 16 Apr 2026. https://www.nucnet.org/news/japan-s-kashiwazaki-kariwa-6-resumes-commercial-operation-after-more-than-14-years-offline-4-5-2026 |
| Wolsong 2 | Betrieb | Suspended (since 2025-09-01) | Suspended | Database | Medium-high | No power for 15 months, licence ended 1 Nov 2026, restart expected around 2030. This meets even the IAEA long-term-shutdown test. PRIS (Oct 2026 pull) and WNA still show it as operating. https://supple.kr/news/cmvxjv13qxhrv13pabvien86i |
| Kori 3 | Betrieb | Suspended (since 2024-09-28) | Suspended under the REG rule | Both defensible: definitional; the database is right under its own vocabulary | Medium | WNN, 27 Oct 2026: "The units are currently not in operation"; restart in H1 2027. Dirk's Betrieb matches PRIS practice (not in the PRIS suspended list in Oct 2026). https://www.world-nuclear-news.org/articles/koreas-kori-3-and-4-get-go-ahead-to-restart |
| Kori 4 | Betrieb | Suspended (since 2025-08-06) | Suspended under the REG rule | Both defensible: definitional; the database is right under its own vocabulary | Medium | Same WNN source. Licence expired Aug 2025, extension approved to Aug 2035, not yet restarted. |
| Hanbit 1 | Betrieb | Suspended (since 2025-12-22) | Suspended under the REG rule | Both defensible: definitional; the database is right under its own vocabulary (wrong date, see below) | Medium | Stopped 9 Dec 2025 for maintenance. Licence expired 22 Dec 2025. NSSC decision due H1 2027. https://www.newsis.com/view/NISX20251224_0003454294 |
| Hanbit 2 | Betrieb | Suspended (since 2026-09-11) | Suspended under the REG rule | Both defensible: definitional | Medium-low | Licence expired and the unit halted on 11 Sep 2026, only 3 months ago. It cannot legally run, but PRIS would still show Operational. https://view.asiae.co.kr/en/article/2026091103290413255 |
| Palisades | Stillgelegt | Suspended (since 2022-05-20) | Suspended (restart in progress) | Database (a sourced departure from PRIS and WNA) | High | NRC: the certifications of permanent cessation were rescinded in Aug 2025, which "removes the prohibition on operation", and the licence runs to 24 Mar 2031. Core loaded, Mode 5 (power-eng.com, 2 Dec 2026). PRIS and WNA still say Permanent Shutdown, which contradicts the regulator. https://www.nrc.gov/info-finder/reactors/pali |

**Tally.**
- Dirk is plainly wrong on 9 units: Taipingling 2, Changjiang 3, Tianwan 7, Rajasthan 1, Madras 1, Ohi 2, KK-6, Wolsong 2 and Palisades.
- 5 are definitional: Rooppur 1, Kori 3, Kori 4, Hanbit 1 and Hanbit 2.
- Under the REG vocabulary the database's status is correct for all 14.

## Database corrections

1. **Rajasthan 1: contradictory fields.** The unit is `status='Suspended'` but also has `permanent_shutdown='2004-10-09'`. Clear `permanent_shutdown`: PRIS gives Suspended, and no one has formally declared it permanently shut. The note "Very low capacity factor" is misleading because the unit has produced nothing since 2004. Rewrite it with the source: "Out of service since 9 Oct 2004. DAE describes it as under long-term shutdown (PIB 6 Aug 2025). Not formally declared permanently shut down; WNA lists it as Permanent Shutdown."
2. **Hanbit 1: wrong stop date and wrong note.** Change `suspended_since` from 2025-12-22 to **2025-12-09**, the date it physically stopped for planned maintenance. That matches how Wolsong 2 is dated, by the start of its outage. Fix the note: "Stopped 9 Dec 2025 for planned maintenance; its operating licence expired on 22 Dec 2025 while it was offline." Source: Newsis, 26 Dec 2025. Both dates fall in 2025, so no history chart changes.
3. **Wolsong 2: `licensed_until` is NULL** even though the note says the licence ended on 1 Nov 2026. Set it to 2026, as was done for Hanbit 1 (2025) and Hanbit 2 (2026).
4. **Changjiang 3: `commercial_operation = 2026-09-17` is WNN's publication date**, not a declared date; the article gives no day. Under rule R9, find the operator's date (CNNC or Huaneng); otherwise mark it as approximate.
5. **Palisades: update and source the note.** Add the NRC URL and state that this departs from PRIS and WNA (both still say Permanent Shutdown). Update "Fuel loading began on 30 August 2026" to "core fully loaded and reactor head installed (cold shutdown, Mode 5) by early Dec 2026; no restart date" (power-eng.com, 2 Dec 2026).
6. **Korean units (Kori 3, Kori 4, Hanbit 1, Hanbit 2, Wolsong 2): add a public departure note.** Say on each page that IAEA PRIS still lists the unit as operating and that REG shows it as Suspended under rule R11 because it is not licensed to run and is producing nothing. Without that note, the "aligned to PRIS" claim reads as false for these five.
7. **Rooppur 1: state the commissioning phase.** Status Operational with no commercial date is correct under the PRIS rule. The page should still say it is in trial operation at reduced power (350 of 1,200 MWe), pending commercial operation.
8. **Madras 1: keep 2018-01-30.** The challenger's suggested 18 Jan date comes from a secondary report of what the utility said. PRIS and the CEA daily report both give 30/01/2018.

## Dirk's list corrections

- **Taipingling 2, Changjiang 3, Tianwan 7:** Bau → **Betrieb**. All three are in commercial operation (3 Aug, Sep, 1 Dec 2026).
- **Rooppur 1:** Bau → **Betrieb** under IAEA counting. If Dirk keeps "commercial operation" as his threshold, Bau is consistent, but he should note "grid-connected 17 Nov 2026, in trial operation".
- **Rajasthan 1:** Betrieb → **Langzeitstillstand**. It has been out since Oct 2004. Stillgelegt would match WNA but has no formal declaration behind it.
- **Madras 1:** Betrieb → **Langzeitstillstand**, out since 30 Jan 2018 for refurbishment.
- **Ohi 2:** Betrieb → **Stillgelegt**, retirement decided Dec 2017, effective 1 Mar 2018.
- **Kashiwazaki-Kariwa 6:** Langzeitstillstand → **Betrieb**, restarted Jan 2026 and in commercial operation since 16 Apr 2026.
- **Wolsong 2:** Betrieb → **Langzeitstillstand**: no power since 1 Sep 2025, licence expired, restart around 2030.
- **Palisades:** Stillgelegt → **Langzeitstillstand** (restart in progress). The NRC restored the operating licence in Aug 2025 and the core is loaded.
- **Kori 3, Kori 4, Hanbit 1, Hanbit 2:** Betrieb follows PRIS practice, so it is not an error. On a physical-state basis it should be Langzeitstillstand. Kori 3 and 4 have been offline since Sep 2024 and Aug 2025, restart in H1 2027. Hanbit 1 has been offline since 9 Dec 2025 and Hanbit 2 since 11 Sep 2026, with NSSC decisions due H1 2027. Dirk should pick one rule and apply it to all five.

## Recommended status rules (state publicly)

- **Grid-connected but not yet commercial = Operational (in commissioning).** Status changes at first grid connection, as in PRIS and IAEA RDS-2-40. Until a commercial-operation date exists, the page says "in commissioning / trial operation", and capacity and headline counts flag it.
- **Not licensed to run, or not producing for more than 3 months with an intent to restart = Suspended**, with `suspended_since` set to the date it physically stopped, not the date the licence expired. This covers Korean units waiting for licence renewal, refurbishments that run for years, and restarting plants such as Palisades. Where PRIS still says Operational or Permanent Shutdown, the page says so.
- **Shutdown only on a formal declaration by the owner or the regulator** (as with Ohi 2). Units idle for decades without a declaration (Rajasthan 1) stay Suspended with a note that WNA treats them as permanently shut. A rescinded declaration (Palisades) returns the unit to Suspended.
- **Where the database departs from PRIS, the reader is told.** Every such departure carries a public note naming the primary source (regulator or operator) and the rule. Pages that claim PRIS alignment link to the list of departures.

**Not verified by me:**
- How PRIS treated Kori 2 during 2023-26. The WNA Kori-2 page and the PRIS pages were blocked; the conclusion about PRIS practice rests on the database's own 13 Oct 2026 PRIS pull.
- The wording of IAEA RDS-2-40, which I took from the challenger's quote.
