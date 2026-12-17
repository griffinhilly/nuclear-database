# Independent audit: net-basis capacity factor, 27-reactor extract

Reviewer: independent agent, 2026-12-17. No files in /home/claude/nuclear-database were edited.

## Sources and access
- IAEA PRIS: the old pages at pris.iaea.org now redirect (302) to pris-stats.iaea.org. Values were read from the JSON API through WebFetch: `https://pris-stats.iaea.org/reactor/reactor-by-id/<pris_id>` (gross, net, design net, thermal, dates, 2025 lifetime load factor). Direct curl to both PRIS hosts was blocked by this sandbox's proxy. The Power BI annual tables were not reachable.
- PRIS year-by-year **Reference Unit Power (RUP)** history: read from the World Nuclear Association reactor pages, `https://world-nuclear.org/nuclear-reactor-database/details/<NAME>`. Each page says its operating data comes from IAEA PRIS. Several WebFetch results were served from stored copies dated Oct–Dec 2026.
- Fetches through WebFetch go through a small summarising model. Every table below was copied from those answers, and the arithmetic was redone in Python from the extract.
- Not retrieved (BLOCKED or not attempted): NRC (no US reactor is in the extract), EDF Energy, KHNP and Rosenergoatom primary pages (search returned only WNA and Wikipedia), and the PRIS definition page for "load factor".

## Headline findings
1. **Net capacity is the right basis. Holding it at today's value is not.** PRIS keeps an RUP for every year. For the large movers, today's net capacity is a *late-life derate*, so the new rule divides old high output by today's low rating. I recomputed the new formula using PRIS's year-by-year RUP, keeping the DB's generation and hours unchanged. That reproduces PRIS's own lifetime load factor within about 1 point for 9 of 10 reactors checked. **All 70+ reactor-years above 105% for the UK AGRs, Wolsong 3/4, Lingen, Chinon A2, Chapelcross and Calder Hall disappear** except one (Wolsong 3, 2005, 105.3%, which PRIS itself reports as 105.3%). Cause (b) dominates.
2. **The DB's current net values are mostly CONFIRMED against PRIS/WNA.** The errors are in the *missing history*, plus a few wrong gross values and one wrong history row (Bruce 2).
3. **Years with zero generation have no row, so the new rule leaves them out of the denominator.** This inflates the lifetime CF of any unit with a full-year outage: Sendai 1 2012-14, Takahama 3 2013-15, Shika 2 2007, Heysham A1 2008, Hunterston B2 1978-79, Kuosheng 2 2017, Hunterston B1 2019. PRIS counts those years as 0%. This is a formula/data-completeness issue, separate from capacity.
4. **Years with a very short partial-year window blow up.** Wolsong 1 1982 (1936%), Khmelnytskyi 1 1987 (205%) and Shidao Bay 1 2021 (133%) all have PRIS generation booked in a grid-connection year that has only 1–18 days counted. PRIS publishes no annual load factor for the grid-connection year of any reactor I fetched; it shows "-".
5. **Kuosheng 1-2: sourced net = 985 MWe** (PRIS and WNA, both units; Taipower lists "985 MW" without saying net or gross). The RUP history is 951 → 948 → 985.

## Q1/Q2 — per-reactor capacity check and cause of >105%

Legend: C = CONFIRMED, W = WRONG, U = UNVERIFIED. P = pris-stats `reactor-by-id/<id>`, W = WNA details page.

### UK AGRs (the main >105% cluster) — cause (b), derated late in life
| Reactor (DB id) | DB gross/net | PRIS gross/net/design net | Status | PRIS RUP history (MWe) | Source URLs |
|---|---|---|---|---|---|
| Hinkley Point B-1 (512) | 655/485 | 655/485/625 | net C (current) | 1979 400; 1980 500; 81-85 520; 86-91 560; 92-94 585; 95-2005 610; 2006 620; 2007 430; 08-10 410; 11-12 435; 2013 440; 2014 475; 15-17 480; 18-22 485 | https://pris-stats.iaea.org/reactor/reactor-by-id/244 ; https://world-nuclear.org/nuclear-reactor-database/details/HINKLEY-POINT-B-1 |
| Hinkley Point B-2 (513) | 655/480 | 655/480/625 | net C | 1977 400; 1978 480; 1979 400; 1980 475; 81-85 520; 86-91 560; 1992 583; 1993 597; 94-2006 610; 2007 430; 2008 410; 09-10 430; 11-12 435; 2013 440; 2014 470; 15-17 475; 18-22 480 | https://pris-stats.iaea.org/reactor/reactor-by-id/245 ; https://world-nuclear.org/nuclear-reactor-database/details/HINKLEY-POINT-B-2 |
| Hunterston B-1 (518) | 644/490 | 644/490/624 | net C | 1976 459; 77-81 500; 1982 515; 1983 520; 1984 550; 85-93 575; 1994 582; 95-96 585; 97-2006 595; 2007 420; 2008 410; 09-10 430; 11-13 460; 2014 475; 15-17 480; 18-21 490 | https://pris-stats.iaea.org/reactor/reactor-by-id/246 ; https://world-nuclear.org/nuclear-reactor-database/details/HUNTERSTON-B-1 |
| Hunterston B-2 (519) | 644/495 | 644/495/624 | net C | 77-81 500; 1982 515; 1983 520; 1984 550; 85-93 575; 1994 582; 95-96 585; 97-2006 595; 2007 420; 2008 410; 09-13 430; 14-17 485; 18-22 495 | https://pris-stats.iaea.org/reactor/reactor-by-id/247 ; https://world-nuclear.org/nuclear-reactor-database/details/HUNTERSTON-B-2 |
| Heysham A-1 (506) | 625/485 | 625/485/611 | net C | 1984 600; 85-87 621; 1988 485; 1989 420; 1990 510; 1991 621; 1992 550; 1993 560; 94-2005 575; 06-13 585; 14-17 580; 18-25 485 | https://pris-stats.iaea.org/reactor/reactor-by-id/256 ; https://world-nuclear.org/nuclear-reactor-database/details/HEYSHAM-A-1 |

Other evidence: WNN (11 Dec 2007) says all four HPB/HNB reactors were "operating at around 60% of generation capacity" after boiler tube cracking, with balancing work planned to reach 70%: https://www.world-nuclear-news.org/articles/life-extensions-for-troubled-british-plants. This matches the 2007 RUP drop from ~610 to ~430. An EDF Energy primary source was not retrieved.

### Wolsong (CANDU-6) — cause (b), derated from ~708 to ~570 MWe; some gross values wrong
| Reactor | DB gross/net | PRIS/WNA gross/net/design | Status | RUP history | URLs |
|---|---|---|---|---|---|
| Wolsong 3 (441) | **688**/595 | 624/595/665 | net C; **gross W → 624** | 98-05 650; 2006 682; 2007 681; 08-11 707; 2012 686; 2013 684; 14-15 665; 2016 651; 2017 648; 2018 641; 2019 630; 2020 627; 2021 607; 2022 605; 2023 601; 24-25 595 | https://pris-stats.iaea.org/reactor/reactor-by-id/400 ; https://world-nuclear.org/nuclear-reactor-database/details/WOLSONG-3 |
| Wolsong 4 (442) | **691**/569 | 589/569/669 | net C; **gross W → 589** | 99-05 650; 06-07 685; 08-11 708; 2012 694; 2013 688; 14-15 669; 2016 653; 2017 635; 2018 622; 2019 609; 2020 600; 2021 575; 2022 574; 2023 567; 24-25 569 | https://pris-stats.iaea.org/reactor/reactor-by-id/401 ; https://world-nuclear.org/nuclear-reactor-database/details/WOLSONG-4 |
| Wolsong 1 (439) | **691**/661 | 683/661/629 | net C; **gross W → 683** | 82-83 628; 84-2005 629; 06-07 578; 08-10 597; 2011 660; 12-16 657; 17-19 661 | https://pris-stats.iaea.org/reactor/reactor-by-id/407 ; https://world-nuclear.org/nuclear-reactor-database/details/WOLSONG-1 |
| Wolsong 2 (440) | 593/571 | 593/571/652 | C | 97-05 650; 2006 684; 2007 683; 08-11 710; 2012 673; 2013 655; 2014 650; 2015 652; 2016 647; 2017 632; 2018 611; 2019 606; 2020 596; 2021 582; 2022 569; 2023 576; 24-25 571 | https://pris-stats.iaea.org/reactor/reactor-by-id/408 ; https://world-nuclear.org/nuclear-reactor-database/details/WOLSONG-2 |

- Wolsong 2's 2011 flag (107.2%) comes from a DB history value of 652 (the design net). PRIS RUP for 2011 is 710, which gives 98.5% (cause b).
- Anomaly, not used: the PRIS API's "lifetime generation" for Wolsong 3/4 (271.82 / 272.39) is about twice the sum of PRIS's own annual rows (~134 TWh). Treat that API field as unreliable for CANDU units.
- KHNP primary source: BLOCKED (search returned only WNA and Wikipedia).

### Russia / Japan / US-style "real" overruns — cause (a'): output genuinely above the PRIS RUP; not a DB error
| Reactor | DB gross/net/thermal | PRIS gross/net/thermal | Status | Evidence | URLs |
|---|---|---|---|---|---|
| Balakovo 1 (354) | 1000/950/**3120** | 1000/950/3000 | net C; thermal U (DB 3120 is probably the uprated value; PRIS says 3000) | PRIS RUP is 950 in every year, and PRIS itself prints annual LF 105.4 (2013), 106.4 (2016), 105.5 (2019), 105.6 (2022), 106.6 (2025) | https://pris-stats.iaea.org/reactor/reactor-by-id/524 ; https://world-nuclear.org/nuclear-reactor-database/details/BALAKOVO-1 |
| Balakovo 4 (357) | 1000/950/3200 | 1000/950/3200 | C | PRIS LF 105.7 (2015), 105.5 (2018), 108.6 (2024) | https://pris-stats.iaea.org/reactor/reactor-by-id/527 ; https://world-nuclear.org/nuclear-reactor-database/details/BALAKOVO-4 |
| Sendai 1 (317) | 890/846 | 890/846 | C | PRIS LF 106.3 (2009), 108.0 (2017), 108.1 (2022) | https://pris-stats.iaea.org/reactor/reactor-by-id/353 ; https://world-nuclear.org/nuclear-reactor-database/details/SENDAI-1 |
| Takahama 3 (326) | 870/830 | 870/830 | C | PRIS LF 107.7 (2011), 105.2 (2019), 105.8 (2024) | https://pris-stats.iaea.org/reactor/reactor-by-id/354 ; https://world-nuclear.org/nuclear-reactor-database/details/TAKAHAMA-3 |

The DB matches PRIS exactly here. The thermal uprate at Balakovo was never reflected in RUP. Rosenergoatom confirmation of the uprate: BLOCKED (Wikipedia has no uprate text: https://en.wikipedia.org/wiki/Balakovo_Nuclear_Power_Plant). Recommendation: either accept CFs up to about 110% as real for these units, or cap the display. Do not "correct" the capacity without an operator source.

### Bruce 2 (29) — cause (b), with a stale last history row
| Field | DB | PRIS/WNA | Status |
|---|---|---|---|
| gross | **836** | 880 | **W → 880** |
| net (current) | 817 | 817 (design net 732) | C |
| capacity_changes | 1977 740; 1988 848; 2012-10-16 734 (last row) | RUP 77-84 740; 1985 781; 86-95 848; 2012-14 734; 2015 730; 16-19 760; 20-23 777; 24-25 817 | **W**: history stops at 734, and that last row overrides the correct current 817 for every year after 2012. Also the 1988 uprate row is dated late (RUP 848 starts in 1986) and has net 848 > gross 836. |

URLs: https://pris-stats.iaea.org/reactor/reactor-by-id/54 ; https://world-nuclear.org/nuclear-reactor-database/details/BRUCE-2. With the PRIS RUP history, the 2021/2023/2024 values become 99.9/102.7/100.1%, matching PRIS's printed LF.

Also: in 2012 the DB counts 8,784 hours although the unit restarted in Oct 2012. PRIS shows 2012 LF 76.6% on 1,039 GWh, so PRIS counts a partial year (cause d).

### Early/small units
| Reactor | DB gross/net | PRIS gross/net/design | Status | RUP history | URLs |
|---|---|---|---|---|---|
| Lingen (231) | 268/183 | 268/183/240 | net C (final) | 1970 183; 1971 260; 1972 267; 73-75 256; 1976 182; 1977 183 | https://pris-stats.iaea.org/reactor/reactor-by-id/133 ; https://world-nuclear.org/nuclear-reactor-database/details/LINGEN |
| Aktau BN-350 (335) | 90/52 | 90/52/135 | net C (final) | 1992 135; 1993 70; 1994 64; 1995 50; 96-98 52 | https://pris-stats.iaea.org/reactor/reactor-by-id/414 ; https://world-nuclear.org/nuclear-reactor-database/details/AKTAU |
| Armenian-1 (5) | 408/376 | 408/376/376 | C | 1987 408; 88-89 376 | https://pris-stats.iaea.org/reactor/reactor-by-id/1 ; https://world-nuclear.org/nuclear-reactor-database/details/ARMENIAN-1 |
| Windscale AGR (529) | 36/24 | 36/24/32 | net C (final) | 1972 40; 73-74 28; 75-80 24 | https://pris-stats.iaea.org/reactor/reactor-by-id/268 ; https://world-nuclear.org/nuclear-reactor-database/details/WINDSCALE-AGR |
| Chinon A-2 (130) | 230/180 | 230/180/170 | net C (final) | 70-72 230; 73-79 210; 80-84 180; 1985 195 | https://pris-stats.iaea.org/reactor/reactor-by-id/184 ; https://world-nuclear.org/nuclear-reactor-database/details/CHINON-A-2 |
| Chapelcross 3/4 (496/497) | 60/48 | 60/48/35 | C | 71-72 60; 73-75 50; 1976-96 48 (1983 49) | https://pris-stats.iaea.org/reactor/reactor-by-id/254 ; .../255 ; https://world-nuclear.org/nuclear-reactor-database/details/CHAPELCROSS-3 |
| Calder Hall 1 (490) | 60/**49** | 60/**50**/35 | **net W → 50** (minor) | 71-72 60; 73-75 49; 77-94 50; 95-96 49; 1997 50 | https://pris-stats.iaea.org/reactor/reactor-by-id/231 ; https://world-nuclear.org/nuclear-reactor-database/details/CALDER-HALL-1 |
| Shika 2 (320) | 1206/1108 | 1206/1108/1304 | net C (current) | 2005-07 1304; 2008- 1108 | https://pris-stats.iaea.org/reactor/reactor-by-id/842 ; https://world-nuclear.org/nuclear-reactor-database/details/SHIKA-2 |

The Magnox 1971-72 overruns (Calder Hall, Chapelcross) are cause (b): RUP was 60 MWe then. Cause (c) also applies: the generation rows are identical across Calder Hall 1-4, across Chapelcross 1-4, across Berkeley 1-2 and across Sizewell A 1-2. They are station totals split evenly; the WNA page for each unit shows the same per-unit figures, so this comes from PRIS. Berkeley and Sizewell A were not looked up.

### New units (no >105%, large mover only because of the gross→net switch)
| Reactor | DB gross/net | PRIS | WNA | Status | URLs |
|---|---|---|---|---|---|
| Tomari 3 (332) | 912/866 | 912/866 | 912/866 | C | https://pris-stats.iaea.org/reactor/reactor-by-id/856 ; https://world-nuclear.org/nuclear-reactor-database/details/TOMARI-3 |
| Barakah 3 (484) | 1417/1337 | 1417/1337 | 1417/1337 | C | https://pris-stats.iaea.org/reactor/reactor-by-id/1052 ; https://world-nuclear.org/nuclear-reactor-database/details/BARAKAH-3 |
| Fuqing 5 (70) | 1161/1075 | 1161/1075 | 1161/1075 (RUP 2020 1000) | C | https://pris-stats.iaea.org/reactor/reactor-by-id/937 ; https://world-nuclear.org/nuclear-reactor-database/details/FUQING-5 |
| Fangchenggang 4 (63) | 1180/1000 | 1180/1000 | **net 1105**, design net 1105, but RUP column 1000 for 2024-25 | **U/conflict** | https://pris-stats.iaea.org/reactor/reactor-by-id/946 ; https://world-nuclear.org/nuclear-reactor-database/details/FANGCHENGGANG-4 |

- Fangchenggang 4 net capacity: by the project's rule (WNA > PRIS), WNA's 1105 would win as the current figure. WNA's own RUP column says 1000, though, so ask before changing it.
- **Fangchenggang 4 generation conflict (cause c):** the DB has 6,606.14 GWh for 2025, which matches the PRIS API lifetime total (11.82 TWh). WNA shows **7,360.00 GWh**, with PRIS annual LF 84.0% on 1000 MWe (≈7,358 GWh). The DB 2025 value looks like an incomplete-year pull. UNVERIFIED which is final.

### Other partial-year / date cases in the >105% list (cause d)
| Reactor-year | DB | Source | Note |
|---|---|---|---|
| Wolsong 1, 1982 (1936%) | grid 1982-12-31, 305.3 GWh, 24 h | PRIS grid 1982-12-31; WNA shows 305.30 GWh for 1982 with no LF | The source itself books generation before the official grid date. Exclude the grid-connection year (as PRIS does), or impose a minimum-hours floor. https://world-nuclear.org/nuclear-reactor-database/details/WOLSONG-1 |
| Khmelnytskyi 1, 1987 (205%) | grid 1987-12-31, 46.8 GWh | PRIS grid 1987-12-31; WNA 1987 RUP 954, 46.80 GWh, no LF | Same pattern. https://pris-stats.iaea.org/reactor/reactor-by-id/573 ; https://world-nuclear.org/nuclear-reactor-database/details/KHMELNITSKI-1 |
| Shidao Bay 1, 2021 (133%) | net 150, grid 2021-12-14, 86.4 GWh | PRIS net 150 today, design 200, **RUP 200 for 2021-22, 150 from 2023**. WNN says first module grid-connected 20 Dec 2021 | With RUP 200, 2021 ≈ 100%. Missing history (b) plus date (d). WNA notes that PRIS 2023 covers December only and that PRIS 2024-25 values are *gross*, so check the DB rows after 2021 too. https://pris-stats.iaea.org/reactor/reactor-by-id/957 ; https://world-nuclear.org/nuclear-reactor-database/details/SHIDAO%20BAY-1 ; https://world-nuclear-news.org/Articles/Demonstration-HTR-PM-connected-to-grid |

## Q3 — lifetime CF plausibility vs PRIS published lifetime load factor
"New (PRIS RUP)" = the new formula with the DB's generation and hours, but with net capacity taken from PRIS's year-by-year RUP (recomputed by me).

| Reactor | Old (gross, simple avg) | New (DB net) | New (PRIS RUP history) | PRIS lifetime LF (2025, API) |
|---|---|---|---|---|
| Lingen | 40.8 | 69.4 | **51.6** | 51.182 |
| Aktau | 33.6 | 58.1 | **44.5** | 43.477 |
| Armenian-1 | 44.4 | 67.0 | **64.4** | 64.192 |
| Hinkley Pt B-1 | 61.4 | 83.6 | **76.7** | 76.535 |
| Hinkley Pt B-2 | 58.4 | 80.6 | **73.5** | 73.385 |
| Windscale AGR | 44.3 | 66.4 | **59.8** | 59.753 |
| Chinon A-2 | 60.7 | 80.3 | **71.0** | 70.930 |
| Hunterston B-1 | 57.8 | 76.3 | **70.4** | 68.799 (DB drops 2019) |
| Hunterston B-2 | 58.6 | 78.4 | **73.0** | 69.810 (DB drops zero years 1978-79) |
| Wolsong 4 | 81.8 | 100.7 | **88.7** | 89.897 |
| Wolsong 3 | n/a | 92.8 | **84.6** | 84.926 |
| Heysham A-1 | n/a | 73.8 | **64.3** | 67.672 (PRIS counts from 1989 commercial operation) |
| Chapelcross 3 | n/a | 87.6 | **85.5** | 85.531 |
| Calder Hall 1 | n/a | 79.4 | **76.9** | 76.909 |
| Kuosheng 1 | n/a (no net) | n/a | **83.4** | 82.140 |
| Shika 2 | 46.2 | 64.4 | 60.9 (still excludes 2007 = 0) | 49.146 (PRIS counts suspension years) |
| Tomari 3 | 61.4 | 82.6 | 82.6 | 93.793 API / WNA cumulative 14.5 (counts suspension years) |

Verdict:
- **Old numbers are too low**: gross basis, partial years counted as full years, and a simple average.
- **The new DB-net numbers are too high for every derated unit**, by 6–18 points.
- **Net basis with PRIS's per-year RUP reproduces PRIS's published lifetime load factor almost exactly.** Net basis is therefore what PRIS uses. The DB needs the RUP history, not a different formula.
- I did not retrieve a definitions page to quote. The match above is empirical evidence, not a citation.
- Units with a stable rating (Fuqing 5, Barakah 3, Fangchenggang 4, Tomari 3) are plausible under the new rule. They differ from PRIS only by convention: PRIS starts the load-factor clock at commercial operation and leaves the grid-connection year blank.

## Q4 — Kuosheng 1-2 net capacity
| Unit | DB | PRIS | WNA | Taipower | Proposed |
|---|---|---|---|---|---|
| Kuosheng 1 (474) | gross 985, net NULL, thermal **3001**, shutdown **2021-07-01** | gross 985 / net 985 / design net 948; thermal 2894; shutdown 2021-12-28 | same; RUP 1981-93 951 (1990 918), 1994 950, 1995-2005 948, 2006-21 985; WNA notes 1981-88 generation is Taipower data not reported to PRIS | "985 MW" (net or gross not stated), licence expiry Dec 2021 | **net 985** (history 951/948/985); thermal 2894; shutdown date: see note |
| Kuosheng 2 (475) | gross 985, net NULL, thermal **3001** | gross 985 / net 985 / design 948; thermal 2894; shutdown 2023-03-15 | RUP 1983-93 951 (1990 936), 1994 950, 1995-2010 948, 2011-23 985 | "985 MW", expiry Mar 2023 | **net 985** (history as left) |

URLs: https://pris-stats.iaea.org/reactor/reactor-by-id/556 ; https://pris-stats.iaea.org/reactor/reactor-by-id/557 ; https://world-nuclear.org/nuclear-reactor-database/details/KUOSHENG-1 ; https://world-nuclear.org/nuclear-reactor-database/details/Kuosheng-2 ; https://www.taipower.com.tw/EN/page.aspx?mid=4494 ; https://world-nuclear-news.org/articles/taiwanese-reactor-enters-retirement

- Net equal to gross is odd for a BWR, but it is what PRIS and WNA publish.
- Generation supports 985. With a flat 948, several years exceed 100% (2011 103.1%, 2015 103.2%). With 985 or the RUP history, none do.
- Lifetime CF on 1989-2021/23 data: unit 1 81.7% (flat 985) / 83.4% (history); unit 2 79.9% / 81.9%.
- Shutdown date for Kuosheng 1: WNN says Taipower expected to run it only "until June" 2021 (fuel pool full), and the licence expired 27 Dec 2021. The DB uses 2021-07-01; PRIS and WNA use 2021-12-28. Either is defensible for hours counting, but the DB disagrees with PRIS. Decide which convention applies.
- Thermal: DB 3001 vs PRIS/WNA 2894 → **W**.

## Q5 — other problems in the extract
1. **Missing rows for zero-output years are treated as "not in operation".** Gap years inside the operating life in the extract:
   - Hunterston B2 1978-79 (PRIS 0.00 GWh) and Hunterston B1 2019 (PRIS −78.2 GWh)
   - Hinkley B2 1978 (PRIS **1,396.5 GWh**, missing data, not a zero)
   - Heysham A1 2008 (PRIS 0.00), Shika 2 2007 (PRIS 0.00), Kuosheng 2 2017 (PRIS 0.00)
   - Sendai 1 2012-14 and Takahama 3 2013-15 (PRIS 0.00 each year)
   - Calder Hall 1 1976 (no PRIS data either)

   Each zero year that is left out raises the lifetime CF. PRIS counts these years as 0%. Bruce 2's 1996-2011 lay-up is also absent; PRIS shows 0.00 there too, so the treatment of lay-ups is a policy choice.
2. **Ignored history:** when a capacity_changes row exists, its latest value overrides the current `net_capacity_mw` even if that row is older than the current rating (Bruce 2).
3. **Early years missing from the DB** even though PRIS/WNA have them:
   - Lingen 1970 (966 GWh, nuclear share only)
   - Hinkley B2 1976 (2.5 GWh)
   - Kuosheng 1 1981-88 and Kuosheng 2 1983-88: Taipower figures that WNA shows; not PRIS-reported, so excluding them is defensible.
4. **Gross capacity wrong (W):** Wolsong 1 691→683, Wolsong 3 688→624, Wolsong 4 691→589, Bruce 2 836→880.
5. **Station-split generation** (identical per-unit rows at Calder Hall, Chapelcross, Berkeley, Sizewell A, plus Armenian, Aktau and similar early years). Per-unit CF for these is only as good as an even split.
6. **Hours rule vs PRIS:** PRIS gives no annual LF for the grid-connection year and starts the cumulative from commercial operation. The new rule counts from grid connection, so commissioning ramps lower new-unit CFs and 1-day stubs blow up. Recommendation: exclude reactor-years with fewer than about 30 days in operation, or start at commercial operation as PRIS does.
7. The new numbers are not wrong in principle. Net basis is how PRIS works, and it reproduces PRIS here. The required data fix is to load the PRIS RUP history as dated `capacity_changes` rows for at least the derated fleet: UK AGRs and Magnox, Wolsong 1-4, Lingen, Aktau, Windscale, Chinon A, Bruce, Shidao Bay, Kuosheng. The WNA pages above carry the full series.
