# Capacity factor methodology: independent review (2026-12-17)

Every claim below rests on a source retrieved in this session (list at the end). Where no source was found, the report says so. Statements marked "(reasoning)" are my analysis, not a sourced fact.

## 1. How the main authorities define it

- **IAEA PRIS.** PRIS calls it the **load factor**: LF = EG / REG x 100 [S1, S2]. EG is net energy "measured at the unit outlet terminals" after auxiliaries are deducted [S1]. REG is the net energy the unit would supply running at reference unit power for the whole reference period [S1]. Reference unit power is defined as "the maximum (electrical) power that could be maintained continuously" [S2], and the WEDAS manual labels both EG and REG net [S2]. The **energy availability factor** is (REG - PEL - UEL - XEL) / REG [S1]: an availability measure (energy lost to outages), not output. The **unit capability factor** is (REG - PEL - UEL) / REG [S2, S7].
- **US EIA.** EIA defines capacity factor as "the ratio of the actual output to the maximum possible output" [S3]. The EPM technical notes use net generation from EIA-923 and net summer capacity from EIA-860, with available time worked out per generator [S4]. The Monthly Energy Review (through 2007) used net generation over net summer capacity times hours in the month [S5]. The Electric Power Annual says capacity factors are "a comparison of net generation with available capacity" [S6].
- **US NRC.** The glossary has a separate entry for "capacity factor (net)": net electricity generated, divided by what continuous full-power operation would produce over the same period [S8]. The generic "capacity factor" entry does not say net or gross [S9]. The NRC also defines maximum dependable capacity in both gross and net forms [S10].
- **NEI.** BLOCKED: no NEI methodology page came up in searches. NEI generally republishes EIA data, but I could not confirm that this session, so treat it as unverified.
- **WANO.** WANO's headline production indicator is the **unit capability factor** (energy available as a share of REG, counting only losses under plant management control), not a capacity factor [S11, S7]. I could not retrieve a WANO primary document; S11 (the OPG benchmarking report) and S7 (CNSC) quote the WANO definition.
- **World Nuclear Association.** WNA defines capacity factor as EG / REG using PRIS net data, and notes that the IAEA calls this the "load factor" [S12]. The denominator is output "at 100% of its net capacity" [S13], i.e. "reference unit power x 8,766 hours" [S14].
- **Europe.** Ember mixes bases: it reports net generation for monthly EU data and gross for yearly data, and it notes that its capacity sources differ (gross from GEM, net from others) [S15]. German federal status reports state capacity as "MWe (brutto)" and generation as gross [S16]. TEPCO (Japan) computes generation / (authorized capacity x calendar hours) and does not say whether that is net or gross [S17].

## 2. Is net-over-net the industry standard?

Yes. Every international and US statistical authority I could retrieve (IAEA PRIS, WNA, EIA, NRC "capacity factor (net)") divides net generation by net capacity [S1, S2, S4, S8, S12]. Gross capacity appears mainly in national and utility statistics: Germany reports in gross units [S16], and Japanese utility figures use "authorized capacity" [S17]. Those are national conventions, not the international benchmark. No source I found explicitly calls net-over-gross "an error". However, every formal definition pairs like with like (PRIS: EG and REG both net [S2]). (Reasoning) Net generation over gross capacity mixes bases and understates capacity factor by roughly the station-service share, a few percent. Option A has this bias whenever its generation data is net, as PRIS and EIA data are.

## 3. Partial years (grid connection and shutdown)

- **PRIS:** "All PRIS performance indicators are calculated from the commercial date to eliminate the influence of trial operation" [S2]. IAEA TRS-428 says the same: data "from the date of commercial operation" [S18]. The reference period is the calendar hours of each month [S2].
- **EIA:** generators that start or retire during a month are left out of that month's figure. Annual values are a time-weighted average of the monthly values [S6, S3].
- **WNA:** for reactors that start or shut down mid-year, the denominator covers only the operable part of the year. Reactors with zero generation in the year are left out [S13].

Option B's "from first grid connection" is a defensible choice, and it is close to WNA's approach. However, it differs from PRIS, which starts at commercial operation. Counting from grid connection includes the low-output commissioning months, so first-year values will come out lower than PRIS values, and lifetime figures for young reactors will be slightly lower too. Two ways to handle this: (a) switch to commercial operation, which matches PRIS and makes it easier to check numbers against PRIS; or (b) keep grid connection and say so plainly in the methodology note. My preference is (a), with a fallback to grid connection where the commercial-operation date is missing. Stopping at permanent shutdown is consistent with all three authorities.

## 4. Aggregation (lifetime and fleet)

WNA's five-year figures are total electricity supplied as a share of total possible supply [S14], i.e. a ratio of totals. That ratio is energy-weighted (the "effectively energy-weighted" label is my inference from the page). WNA's global headline figure is a weighted average, but most of its analysis uses **medians** to reduce the effect of long-shutdown outliers [S12]. EIA's annual figure is annual net generation divided by the sum of monthly maximum possible generation [S5], again a ratio of totals. The PRIS lifetime figure is built cumulatively: lifetime generation = previous lifetime generation + current year [S2]. I did not find text spelling out how PRIS weights group averages. Option B's sum-over-sum method matches EIA and WNA practice. Option A's simple average of annual values is not what these bodies publish.

## 5. Capacity changes and values above 100%

PRIS keeps reference unit power constant unless a design change affects capacity. Each change is recorded with an effective month and stored in that month's production record [S2]. So REG uses the capacity in effect in each period, and uprates and derates are reflected. Option B's "net capacity in effect that year" matches this. For years with a mid-year change, use a time-weighted capacity if the data allows. PRIS accepts monthly generation above REG as "overproduction", within a plausibility check (EG + losses < REG + 0.1 EG) [S2]. WNA says the measure "can exceed 100%" [S14]. Values slightly above 100% are therefore legitimate and should not be capped. Values far above 100% usually point to a stale reference power (no uprate recorded) or a data error, and should be flagged for review.

## 6. Recommendation

**Adopt Option B (net/net, period-specific capacity, ratio of totals).** It is the IAEA/WNA/EIA convention, so the database's numbers can be checked against PRIS and EIA. Option A mixes bases, and its simple averaging lets short or anomalous years count as much as full ones. One refinement: start the operating period at commercial operation (as PRIS does), or keep grid connection and say so.

Caveats for the methodology note:
1. "Capacity factor = net electricity supplied / (net capacity in effect x hours the reactor was in service), as in IAEA PRIS 'load factor'. Lifetime and fleet values are total generation / total possible generation. Values can exceed 100% slightly when a unit runs above its rated net power (e.g. cold cooling water)."
2. "The period starts at [commercial operation / first grid connection] and ends at permanent shutdown. Long outages inside that period count as zero output, so figures can differ from WNA's, which leaves out reactors that generated nothing in a year [S13], and from PRIS, which starts at commercial operation."

## Sources
- [S1] IAEA, Nuclear Power Reactors in the World (RDS-2/41): https://www-pub.iaea.org/MTCD/publications/PDF/RDS-2-41_web.pdf
- [S2] IAEA, PRIS-WEDAS User's Manual (CMS-23): https://www-pub.iaea.org/MTCD/Publications/PDF/CMS_23_web.pdf
- [S3] EIA FAQ "capacity factor": https://www.eia.gov/tools/faqs/faq.php?id=101&t=3
- [S4] EIA Electric Power Monthly technical notes: https://www.eia.gov/electricity/monthly/pdf/technotes.pdf
- [S5] EIA Monthly Energy Review, Section 8 notes: https://www.eia.gov/TOTALENERGY/data/monthly/pdf/sec8_n.pdf
- [S6] EIA Electric Power Annual Table 4.8.A: https://www.eia.gov/electricity/annual/html/epa_04_08_a.html
- [S7] CNSC, Unit Capability Factor: https://api.cnsc-ccsn.gc.ca/dms/digital-medias/B10.Unit-Capability-Factor.pdf/object
- [S8] NRC glossary, capacity factor (net): https://www.nrc.gov/reading-rm/basic-ref/glossary/capacity-factor-net.html
- [S9] NRC glossary, capacity factor: https://www.nrc.gov/reading-rm/basic-ref/glossary/capacity-factor.html
- [S10] NRC glossary, maximum dependable capacity (net/gross): https://www.nrc.gov/reading-rm/basic-ref/glossary/maximum-dependable-capacity-net.html ; https://www.nrc.gov/reading-rm/basic-ref/glossary/maximum-dependable-capacity-gross
- [S11] OPG 2024 Nuclear Benchmarking Report (WANO UCF definition): https://dev.opg.com/documents/2024-nuclear-benchmarking-report-pdf/
- [S12] WNA, Optimized Capacity (2014): https://www.world-nuclear.org/images/articles/optimized-capacity-2014-071215.pdf
- [S13] WNA, World Nuclear Performance Report background: https://world-nuclear.org/our-association/publications/world-nuclear-performance-report/background-information
- [S14] WNA, Operating performance data hub: https://world-nuclear.org/information-library/facts-and-figures/data-hub/operating-performance
- [S15] Ember Electricity Data Methodology: https://ember-energy.org/app/uploads/2024/05/Ember-Electricity-Data-Methodology.pdf
- [S16] BfS/BASE, Statusbericht zur Kernenergienutzung 2020: https://doris.bfs.de/jspui/bitstream/urn:nbn:de:0221-2021121430223/3/Statusbericht_zur_Kernenergienutzung_in_der_Bundesrepublik_Deutschland_2020.pdf
- [S17] TEPCO, Nuclear capacity factor: https://www.tepco.co.jp/en/corpinfo/illustrated/nuclear-power/nuclear-capacity-factor-e.html
- [S18] IAEA TRS-428: https://www-pub.iaea.org/MTCD/Publications/PDF/TRS428_web.pdf

Not retrieved (BLOCKED / not found): an NEI methodology page, a WANO primary document, ENTSO-E capacity factor definitions, and PRIS's own rule for weighting group averages. The PRIS glossary URL redirects to pris-stats.iaea.org, which serves no readable text.
