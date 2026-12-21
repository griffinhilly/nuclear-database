-- 049_design_values.sql  Built 2026-12-20 by review/049/build_049.py (local). Applies after 048.
-- What: the design-value fact check (1,585 values), as decided in Griffin's final brief of 2026-12-20: corrected and removed
--   values, reactors refiled to the design they were built to, first commercial years, and typical output by one rule.
-- Typical output (option A): range of PRIS original design net output (designNetElectricalCapacity, pull 2026-12-20) across a
--   series' units, leaving out units under construction unless the series has only those. Every value is net.
--   Stated exceptions: CFR-600 shows the published design (IAEA ARIS, 1,500 MWth / 600 MWe), because 642 MWe beside 1,500 MWth
--   would not add up. HPR1000 leaves out Sanao 1: PRIS gives it design net 1208 but reference 1117, and its twin Sanao 2 1117.
--   Empty where the only document gives gross output: CAP1400, CNP-1000.
-- First year: earliest PRIS commercial operation among a series' units. PLWBR is 1977, not Shippingport's 1958: the series
--   describes the breeder core, which first ran in 1977 (Bettis 1987). BN-600 is 1981 (IAEA RDS-2/45; R9).
-- Ranges in numeric columns are stored as text on purpose; the pages show them as written.
-- Guards: every UPDATE requires the value the DB held when the file was built. Rollback: migrations/rollback/049_rollback.sql.

BEGIN TRANSACTION;

-- ===== 1. Values
-- ABWR typical_capacity_mwe: 1315-1380 -> 1304-1325. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1304-1325' WHERE design_series = 'ABWR' AND typical_capacity_mwe = '1315-1380';
-- ACP100 typical_capacity_mwe: 100-125 -> 100. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '100' WHERE design_series = 'ACP100' AND typical_capacity_mwe = '100-125';
-- ACPR-1000 enrichment_pct: 3.7-4.5 -> None. No ACPR-1000 document gives enrichment. PRIS Yangjiang-6 block (4.45) copies the Yangjiang-1 CPR-1000 block; Yangjiang-5 and Hongyanhe-5/6 blank; Tianwan-5/6 (3.2) are CNP-1000 in PRIS/RDS-2. NULL under either Tianwan placement.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'ACPR-1000' AND enrichment_pct = '3.7-4.5';
-- ACPR-1000 core_height_m: 4.27 -> None. packet D3: varies
UPDATE design_series_specs SET core_height_m = NULL WHERE design_series = 'ACPR-1000' AND core_height_m = 4.27;
-- ACPR-1000 fuel_assembly_type: 17x17 -> None. No fetched document states the ACPR-1000 lattice; 17x17 is stated only for CPR-1000 (NEI 2014).
UPDATE design_series_specs SET fuel_assembly_type = NULL WHERE design_series = 'ACPR-1000' AND fuel_assembly_type = '17x17';
-- ACPR-1000 typical_capacity_mwe: 1050-1100 -> 1000-1061. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000-1061' WHERE design_series = 'ACPR-1000' AND typical_capacity_mwe = '1050-1100';
-- ACPR-1000 first_commercial_year: 2014 -> 2018. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 2018 WHERE design_series = 'ACPR-1000' AND first_commercial_year = 2014;
-- AGR operating_pressure_bar: 41.0 -> 41.4-43. IAEA, Operating Experience with Nuclear Power Stations in Member States, 2025 ed., unit Design Characteristics pages, https://www-pub.iaea.org/MTCD/Publications/PDF/p15944-OPEX_2025_web.pdf (HARTLEPOOL A-1 4.14 MPa; HEYSHAM B-1, TORNESS-1 4.3 MPa)
UPDATE design_series_specs SET operating_pressure_bar = '41.4-43' WHERE design_series = 'AGR' AND operating_pressure_bar = 41.0;
-- AGR enrichment_pct: 2.5-3.5 -> 2.5-3.78. T. McKeen, Advanced Gas Cooled Reactors, EOLSS Vol. II, sec. 1.3, Table 3 and Table 4 (data from Nonbol, Riso 1996), https://eolss.net/sample-chapters/c08/E3-06-02-05.pdf ("about 2.5% U-235"); J. Ryan et al. (Sellafield Ltd/Jacobs), Burnup Credit Criticality Safety Case for AGR Spent Fuel Storage, 21 Sep 2023, slides 9, 20, 28, 
UPDATE design_series_specs SET enrichment_pct = '2.5-3.78' WHERE design_series = 'AGR' AND enrichment_pct = '2.5-3.5';
-- AGR core_diameter_m: 9.5 -> 9.1-9.5. T. McKeen, Advanced Gas Cooled Reactors, EOLSS Vol. II, sec. 1.3, Table 3 and Table 4 (data from Nonbol, Riso 1996), https://eolss.net/sample-chapters/c08/E3-06-02-05.pdf Table 4 (9.1 Hinkley B/Hunterston B; 9.5 Dungeness B, Heysham II/Torness); IAEA, Operating Experience with Nuclear Power Stations in Member States, 2025 ed., u
UPDATE design_series_specs SET core_diameter_m = '9.1-9.5' WHERE design_series = 'AGR' AND core_diameter_m = 9.5;
-- AGR outlet_temperature_c: 648.0 -> 635-650. IAEA, Operating Experience with Nuclear Power Stations in Member States, 2025 ed., unit Design Characteristics pages, https://www-pub.iaea.org/MTCD/Publications/PDF/p15944-OPEX_2025_web.pdf (HEYSHAM B-1, TORNESS-1 635; HARTLEPOOL A-1 650)
UPDATE design_series_specs SET outlet_temperature_c = '635-650' WHERE design_series = 'AGR' AND outlet_temperature_c = 648.0;
-- AGR inlet_temperature_c: 292.0 -> None. Sources give different measuring points: Hinkley Point B mean channel inlet 319 C (CEGB); Heysham II/Torness reactor inlet gas about 300 C (NNC). No source gives 292.
UPDATE design_series_specs SET inlet_temperature_c = NULL WHERE design_series = 'AGR' AND inlet_temperature_c = 292.0;
-- AGR fuel_assembly_type: 36-element stringer -> 36-pin fuel element; 7-8 elements per fuel stringer. J. Ryan et al. (Sellafield Ltd/Jacobs), Burnup Credit Criticality Safety Case for AGR Spent Fuel Storage, 21 Sep 2023, slides 9, 20, 28, https://docs.google.com/presentation/d/1TeqawOQKsHisTWbs0LOnc2zUiFuJavfg/htmlpresent (slide 28 "36 pins per element"; slide 20 "AGR fuel stringers (7/8 elements)")
UPDATE design_series_specs SET fuel_assembly_type = '36-pin fuel element; 7-8 elements per fuel stringer' WHERE design_series = 'AGR' AND fuel_assembly_type = '36-element stringer';
-- AGR typical_capacity_mwe: 580-680 -> 32-645. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '32-645' WHERE design_series = 'AGR' AND typical_capacity_mwe = '580-680';
-- AGR first_commercial_year: 1976 -> 1963. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1963 WHERE design_series = 'AGR' AND first_commercial_year = 1976;
-- AM-1 fuel_type: UO2 -> Uranium-molybdenum alloy grits in magnesium matrix. L. Kotchetkov (IPPE), Obninsk number one, NEI, 13 Jul 2004, https://www.neimagazine.com/analysis/obninsk-number-one/
UPDATE design_series_specs SET fuel_type = 'Uranium-molybdenum alloy grits in magnesium matrix' WHERE design_series = 'AM-1' AND fuel_type = 'UO2';
-- AMB-100 thermal_power_mwth: 285.0 -> 286. IAEA RDS-2 No.45, Nuclear Power Reactors in the World, 2025 ed. (data to 31 Dec 2024), Table 14/16, https://www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf (BELOYARSK-1 286 MWt)
UPDATE design_series_specs SET thermal_power_mwth = 286 WHERE design_series = 'AMB-100' AND thermal_power_mwth = 285.0;
-- AMB-100 fuel_type: UO2 -> U-Mo alloy with Mg filler (boiling channels); UO2 dispersed in matrix alloy (superheat channels). E. Saltanov and I. Pioro, World Experience in Nuclear Steam Reheat, IntechOpen 2011 (DOI 10.5772/17874), sec. 3.5-3.6 and Table 3, https://www.intechopen.com/chapters/17965
UPDATE design_series_specs SET fuel_type = 'U-Mo alloy with Mg filler (boiling channels); UO2 dispersed in matrix alloy (superheat channels)' WHERE design_series = 'AMB-100' AND fuel_type = 'UO2';
-- AMB-100 typical_capacity_mwe: 100 -> 102. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '102' WHERE design_series = 'AMB-100' AND typical_capacity_mwe = '100';
-- AMB-200 fuel_type: UO2 -> U-Mo alloy with Mg filler (boiling channels); UO2 dispersed in matrix alloy (superheat channels). E. Saltanov and I. Pioro, World Experience in Nuclear Steam Reheat, IntechOpen 2011 (DOI 10.5772/17874), sec. 3.5-3.6 and Table 3, https://www.intechopen.com/chapters/17965
UPDATE design_series_specs SET fuel_type = 'U-Mo alloy with Mg filler (boiling channels); UO2 dispersed in matrix alloy (superheat channels)' WHERE design_series = 'AMB-200' AND fuel_type = 'UO2';
-- AMB-200 typical_capacity_mwe: 200 -> 146. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '146' WHERE design_series = 'AMB-200' AND typical_capacity_mwe = '200';
-- AMB-200 first_commercial_year: 1967 -> 1969. IAEA RDS-2 No.45, Nuclear Power Reactors in the World, 2025 ed. (data to 31 Dec 2024), Table 14/16, https://www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf (BELOYARSK-2 grid 1967-12, comm. 1969-12)
UPDATE design_series_info SET first_commercial_year = 1969 WHERE design_series = 'AMB-200' AND first_commercial_year = 1967;
-- AP1000 typical_capacity_mwe: 1100-1200 -> 1117-1157. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1117-1157' WHERE design_series = 'AP1000' AND typical_capacity_mwe = '1100-1200';
-- AP1000 predecessor: W 4-Loop -> AP600. IAEA-TECDOC-1391, Status of advanced light water reactor designs 2004, https://www-pub.iaea.org/MTCD/publications/PDF/te_1391_web.pdf sec. 4.10.9 ("a logical extension of the AP600 design")
UPDATE design_series_info SET predecessor = 'AP600' WHERE design_series = 'AP1000' AND predecessor = 'W 4-Loop';
-- APR1400 enrichment_pct: 4.5-5.0 -> 4.0-4.5. KHNP APR1400 DCD Tier 2 Ch.4 Rev.2, Fig. 4.3-3, https://www.nrc.gov/docs/ML1807/ML18079A442.pdf; Khalefih and Kim, KNS May 2023, http://www.kns.org/files/pre_paper/49/23S-605-Husam.pdf
UPDATE design_series_specs SET enrichment_pct = '4.0-4.5' WHERE design_series = 'APR1400' AND enrichment_pct = '4.5-5.0';
-- APR1400 average_burnup_mwd_per_t: 55000.0 -> None. No source gives 55000. PRIS unit values conflict (Saeul-1 53073; Barakah-1 28914 = DCD first-core average); DCD gives only the 60,000 rod-average limit.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'APR1400' AND average_burnup_mwd_per_t = 55000.0;
-- APR1400 turbine_speed_rpm: 1800 -> 1500-1800. IAEA, Operating Experience with Nuclear Power Stations in Member States, 2025 ed., unit Design Characteristics pages, https://www-pub.iaea.org/MTCD/Publications/PDF/p15944-OPEX_2025_web.pdf (SAEUL-1 1800; BARAKAH-1 1500)
UPDATE design_series_specs SET turbine_speed_rpm = '1500-1800' WHERE design_series = 'APR1400' AND turbine_speed_rpm = 1800;
-- APR1400 live_steam_pressure_bar: 66.3 -> 66.3-67.6. IAEA, Operating Experience with Nuclear Power Stations in Member States, 2025 ed., unit Design Characteristics pages, https://www-pub.iaea.org/MTCD/Publications/PDF/p15944-OPEX_2025_web.pdf (HP cylinder inlet: BARAKAH-1 6.629 MPa; SAEUL-1 6.764 MPa)
UPDATE design_series_specs SET live_steam_pressure_bar = '66.3-67.6' WHERE design_series = 'APR1400' AND live_steam_pressure_bar = 66.3;
-- APR1400 typical_capacity_mwe: 1340-1400 -> 1310-1340. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1310-1340' WHERE design_series = 'APR1400' AND typical_capacity_mwe = '1340-1400';
-- ATR operating_pressure_bar: 68.0 -> 67. JAEA ATOMICA 03-02-02-04, Table 1 Fugen main specifications (from PNC, Fugen technical achievements, Aug 1991), https://atomica.jaea.go.jp/data/pdf/ATOMICA_03-02-02-04.pdf.zip (reactor coolant system: steam drum 284 C, 68 kg/cm2)
UPDATE design_series_specs SET operating_pressure_bar = 67 WHERE design_series = 'ATR' AND operating_pressure_bar = 68.0;
-- ATR enrichment_pct: 2.0 -> 1.4-2.0. JAEA ATOMICA 03-02-02-04, Table 1 Fugen main specifications (from PNC, Fugen technical achievements, Aug 1991), https://atomica.jaea.go.jp/data/pdf/ATOMICA_03-02-02-04.pdf.zip (UO2 enrichment 1.5, 1.9%; MOX fissile content 1.4, 2.0%)
UPDATE design_series_specs SET enrichment_pct = '1.4-2.0' WHERE design_series = 'ATR' AND enrichment_pct = '2.0';
-- ATR turbine_speed_rpm: 1800 -> 3600. JAEA ATOMICA 03-02-02-04, Table 1 Fugen main specifications (from PNC, Fugen technical achievements, Aug 1991), https://atomica.jaea.go.jp/data/pdf/ATOMICA_03-02-02-04.pdf.zip (turbine 3,600 rpm; generator 60 Hz)
UPDATE design_series_specs SET turbine_speed_rpm = 3600 WHERE design_series = 'ATR' AND turbine_speed_rpm = 1800;
-- ATR typical_capacity_mwe: 165 -> 148. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '148' WHERE design_series = 'ATR' AND typical_capacity_mwe = '165';
-- AVR fuel_type: TRISO UO2/ThO2 pebbles -> Coated-particle fuel (U or U/Th, carbide or oxide; BISO and TRISO) in 60 mm graphite pebbles. Kueppers et al., Der Versuchsreaktor AVR - Abschlussbericht der AVR-Expertengruppe, FZ Juelich, 1 Apr 2014, sec. 3.2.1-3.2.3 and 5.2 sec. 3.2.3; Wikipedia AVR reactor citing Moormann Juel-4275 (BISO 1974-78, TRISO 1983-88)
UPDATE design_series_specs SET fuel_type = 'Coated-particle fuel (U or U/Th, carbide or oxide; BISO and TRISO) in 60 mm graphite pebbles' WHERE design_series = 'AVR' AND fuel_type = 'TRISO UO2/ThO2 pebbles';
-- AVR number_of_coolant_loops: 2 -> None. No document states a loop count. GRICP describes one vessel with 2 blowers and 1 steam generator.
UPDATE design_series_specs SET number_of_coolant_loops = NULL WHERE design_series = 'AVR' AND number_of_coolant_loops = 2;
-- AVR operating_pressure_bar: 11.0 -> 10.8. Kueppers et al., Der Versuchsreaktor AVR - Abschlussbericht der AVR-Expertengruppe, FZ Juelich, 1 Apr 2014, sec. 3.2.1-3.2.3 and 5.2 sec. 3.2.2 ("unter einem Druck von 10,8 bar")
UPDATE design_series_specs SET operating_pressure_bar = 10.8 WHERE design_series = 'AVR' AND operating_pressure_bar = 11.0;
-- AVR enrichment_pct: 93 -> 10-93. Kueppers et al., Der Versuchsreaktor AVR - Abschlussbericht der AVR-Expertengruppe, FZ Juelich, 1 Apr 2014, sec. 3.2.1-3.2.3 and 5.2 sec. 3.2.3 ("zwischen 10 % und 93 %")
UPDATE design_series_specs SET enrichment_pct = '10-93' WHERE design_series = 'AVR' AND enrichment_pct = '93';
-- AVR core_height_m: 2.8 -> None. Documents conflict: FZJ 2014 gives 2.8 m (about 100,000 pebbles); GRICP 1978 gives 2.5 m (about 89,000). Rule 2 does not break the tie.
UPDATE design_series_specs SET core_height_m = NULL WHERE design_series = 'AVR' AND core_height_m = 2.8;
-- AVR outlet_temperature_c: 950.0 -> 850. Kueppers et al., Der Versuchsreaktor AVR - Abschlussbericht der AVR-Expertengruppe, FZ Juelich, 1 Apr 2014, sec. 3.2.1-3.2.3 and 5.2 sec. 5.2 ("urspruenglich fuer eine mittlere Gasaustrittstemperatur von 850 C ausgelegt")
UPDATE design_series_specs SET outlet_temperature_c = 850 WHERE design_series = 'AVR' AND outlet_temperature_c = 950.0;
-- AVR number_of_steam_generators: 2 -> 1. GRICP COO-4057-8, Construction and Operating Experience of Selected European Gas-Cooled Reactors (GE for US DOE), Sep 1978, sec. 2.1-2.2, https://www.osti.gov/servlets/purl/6269747 sec. 2.1 ("The steam generator consists of four parallel once-through systems"); Kueppers et al., Der Versuchsreaktor AVR - Abschlussbericht der AVR-
UPDATE design_series_specs SET number_of_steam_generators = 1 WHERE design_series = 'AVR' AND number_of_steam_generators = 2;
-- AVR turbine_speed_rpm: 3000 -> None. no document settles it
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'AVR' AND turbine_speed_rpm = 3000;
-- AVR typical_capacity_mwe: 15 -> 13. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '13' WHERE design_series = 'AVR' AND typical_capacity_mwe = '15';
-- AVR first_commercial_year: 1967 -> 1969. IAEA RDS-2 No.45, Nuclear Power Reactors in the World, 2025 ed. (data to 31 Dec 2024), Table 14/16, https://www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf (DE-4 AVR JUELICH grid 1967-12, comm. 1969-5)
UPDATE design_series_info SET first_commercial_year = 1969 WHERE design_series = 'AVR' AND first_commercial_year = 1967;
-- Agesta thermal_power_mwth: 68.0 -> 65. Johnsson, Carlsson and Menon, The Agesta Reactor: Experience of 30 Years of Safestore, WM'04 paper WM-4302, 2004, https://archivedproceedings.econference.io/wmsym/2004/pdfs/4302.pdf ("65 MW thermal in total (later increased to 80 MW)")
UPDATE design_series_specs SET thermal_power_mwth = 65 WHERE design_series = 'Agesta' AND thermal_power_mwth = 68.0;
-- Agesta enrichment_pct: Natural -> None. The only source conflicts with itself: "allowed the use of natural uranium" vs "18 t slightly enriched fuel" (WM-4302).
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'Agesta' AND enrichment_pct = 'Natural';
-- Agesta typical_capacity_mwe: 10 -> 9. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '9' WHERE design_series = 'Agesta' AND typical_capacity_mwe = '10';
-- B&W 2-Loop fuel_type: UO2 -> None. no document settles it
UPDATE design_series_specs SET fuel_type = NULL WHERE design_series = 'B&W 2-Loop' AND fuel_type = 'UO2';
-- B&W 2-Loop typical_capacity_mwe: 1220 -> 1219. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1219' WHERE design_series = 'B&W 2-Loop' AND typical_capacity_mwe = '1220';
-- B&W 2-Loop first_commercial_year: 1986 -> 1987. IAEA RDS-2 No.45, Nuclear Power Reactors in the World, 2025 ed. (data to 31 Dec 2024), Table 14/16, https://www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf (DE-22 MUELHEIM-KAERLICH grid 1986-3, comm. 1987-8)
UPDATE design_series_info SET first_commercial_year = 1987 WHERE design_series = 'B&W 2-Loop' AND first_commercial_year = 1986;
-- B&W 2-Loop predecessor: B&W Lowered-Loop -> None. no document settles it
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'B&W 2-Loop' AND predecessor = 'B&W Lowered-Loop';
-- B&W Lowered-Loop thermal_power_mwth: 2568.0 -> 2568-2772. US NRC HRTD B&W Crosstraining Manual Ch.20 Table 20-1, ML11221A353; NRC Revised Supplement 2 to the SER, Rancho Seco 1, ML19317G804 sec. 1
UPDATE design_series_specs SET thermal_power_mwth = '2568-2772' WHERE design_series = 'B&W Lowered-Loop' AND thermal_power_mwth = 2568.0;
-- B&W Lowered-Loop typical_capacity_mwe: 800-900 -> 819-918. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '819-918' WHERE design_series = 'B&W Lowered-Loop' AND typical_capacity_mwe = '800-900';
-- B&W Lowered-Loop first_commercial_year: 1974 -> 1973. NRC Information Digest NUREG-1350 App. A, ML23047A384 (Oconee 1 comm. op 07/15/1973); IAEA RDS-2 No.45, Nuclear Power Reactors in the World, 2025 ed. (data to 31 Dec 2024), Table 14/16, https://www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf
UPDATE design_series_info SET first_commercial_year = 1973 WHERE design_series = 'B&W Lowered-Loop' AND first_commercial_year = 1974;
-- B&W Raised-Loop typical_capacity_mwe: 900 -> 906. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '906' WHERE design_series = 'B&W Raised-Loop' AND typical_capacity_mwe = '900';
-- B&W Raised-Loop predecessor: B&W Lowered-Loop -> None. Rests on the first checker's quote from NRC ML11221A353 sec. 20.4.3; the adjudicator could not re-fetch it (download blocked in this run). Re-fetch and KEEP if the quote holds.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'B&W Raised-Loop' AND predecessor = 'B&W Lowered-Loop';
-- BLWR-250 moderator: Light water -> Heavy water. IAEA TRS-407, Heavy Water Reactors: Status and Projected Development (2002) sec. 3.2.4.1, https://www-pub.iaea.org/MTCD/Publications/PDF/TRS407_scr/D407_scr1.pdf
UPDATE design_series_specs SET moderator = 'Heavy water' WHERE design_series = 'BLWR-250' AND moderator = 'Light water';
-- BLWR-250 number_of_turbines: 1 -> None. no document settles it
UPDATE design_series_specs SET number_of_turbines = NULL WHERE design_series = 'BLWR-250' AND number_of_turbines = 1;
-- BLWR-250 typical_capacity_mwe: 150-200 -> 250. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '250' WHERE design_series = 'BLWR-250' AND typical_capacity_mwe = '150-200';
-- BN-20 thermal_power_mwth: 20.0 -> 65. IAEA-TECDOC-1531, Fast Reactor Database 2006 Update, Table 1.5, https://www-pub.iaea.org/MTCD/publications/PDF/te_1531_web.pdf; ICTP CEFR core specification slides
UPDATE design_series_specs SET thermal_power_mwth = 65 WHERE design_series = 'BN-20' AND thermal_power_mwth = 20.0;
-- BN-20 fuel_type: UO2/PuO2 -> UO2 (64.4% U-235). IAEA-TECDOC-1531 Tables 2.1 and 2.9; NEI Magazine, A new breed for China, 6 Sep 2017
UPDATE design_series_specs SET fuel_type = 'UO2 (64.4% U-235)' WHERE design_series = 'BN-20' AND fuel_type = 'UO2/PuO2';
-- BN-350 thermal_power_mwth: 750.0 -> None. IAEA sources conflict: TECDOC-1531 Table 1.5 nominal full power 750 MWth; PRIS thermalPower 1000 (refetched 2026-12-20). TECDOC history: operated at 650-750 MWth from 1975. Rule 2 does not break the tie.
UPDATE design_series_specs SET thermal_power_mwth = NULL WHERE design_series = 'BN-350' AND thermal_power_mwth = 750.0;
-- BN-350 outlet_temperature_c: 500.0 -> 430. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA 2006) Table 6.6 primary hot leg, https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf
UPDATE design_series_specs SET outlet_temperature_c = 430 WHERE design_series = 'BN-350' AND outlet_temperature_c = 500.0;
-- BN-350 inlet_temperature_c: 288.0 -> 280. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA 2006) Table 6.6 primary cold leg, https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf
UPDATE design_series_specs SET inlet_temperature_c = 280 WHERE design_series = 'BN-350' AND inlet_temperature_c = 288.0;
-- BN-350 number_of_turbines: 1 -> 4. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA 2006) Table 7.5 Turbine generators, https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf
UPDATE design_series_specs SET number_of_turbines = 4 WHERE design_series = 'BN-350' AND number_of_turbines = 1;
-- BN-350 typical_capacity_mwe: 350 -> 135. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '135' WHERE design_series = 'BN-350' AND typical_capacity_mwe = '350';
-- BN-350 predecessor: BN-20 -> BR-5. Ashurko (IPPE), IAEA FR09 Kyoto 2009, INV-08 slide 5 ('based on BR-5 experience'); Pakhomov (IPPE) GIF webinar 19 Dec 2018 slide 8
UPDATE design_series_info SET predecessor = 'BR-5' WHERE design_series = 'BN-350' AND predecessor = 'BN-20';
-- BN-600 live_steam_pressure_bar: 130.0 -> 132. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA 2006) Table 1.8 Steam conditions at turbine inlet, full power: 13.2 MPa, https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf (refetched)
UPDATE design_series_specs SET live_steam_pressure_bar = 132 WHERE design_series = 'BN-600' AND live_steam_pressure_bar = 130.0;
-- BN-600 typical_capacity_mwe: 600 -> 560. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '560' WHERE design_series = 'BN-600' AND typical_capacity_mwe = '600';
-- BN-600 first_commercial_year: 1980 -> 1981. brief sec. 5: IAEA RDS-2/45 Table 14; IAEA OPEX 2025 (1 Nov 1981)
UPDATE design_series_info SET first_commercial_year = 1981 WHERE design_series = 'BN-600' AND first_commercial_year = 1980;
-- BN-800 typical_capacity_mwe: 800-885 -> 820. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '820' WHERE design_series = 'BN-800' AND typical_capacity_mwe = '800-885';
-- BR-3 thermal_power_mwth: 40.0 -> 41. IAEA PRIS reactor id 8 BR-3 thermalPower 41 (refetched 2026-12-20); W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf ('design power of 41 mw (thermal)')
UPDATE design_series_specs SET thermal_power_mwth = 41 WHERE design_series = 'BR-3' AND thermal_power_mwth = 40.0;
-- BR-3 operating_pressure_bar: 144.0 -> 138. W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf (pressurizer holds 2000 psia); OSTI 4315712 (1958 abstract, 2000 psia)
UPDATE design_series_specs SET operating_pressure_bar = 138 WHERE design_series = 'BR-3' AND operating_pressure_bar = 144.0;
-- BR-3 enrichment_pct: 3.5-4.4 -> 3.7-4.4. W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf (inner 16 assemblies 3.7%, outer 16 assemblies 4.4%); Gueben & Potemans 1963
UPDATE design_series_specs SET enrichment_pct = '3.7-4.4' WHERE design_series = 'BR-3' AND enrichment_pct = '3.5-4.4';
-- BR-3 number_of_fuel_assemblies: 73 -> 32. W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf ('32 replaceable fuel assemblies')
UPDATE design_series_specs SET number_of_fuel_assemblies = 32 WHERE design_series = 'BR-3' AND number_of_fuel_assemblies = 73;
-- BR-3 outlet_temperature_c: 299.0 -> 268. W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf (coolant leaves at 515 F)
UPDATE design_series_specs SET outlet_temperature_c = 268 WHERE design_series = 'BR-3' AND outlet_temperature_c = 299.0;
-- BR-3 inlet_temperature_c: 264.0 -> 255. W.F. Davis, 'The BR-3 Reactor', Westinghouse Engineer Nov 1960 pp.162-165, https://www.worldradiohistory.com/Archive-Company-Publications/Westinghouse-Engineer/60s/Westinghouse-Engineer-1960-11.pdf (coolant enters at 491 F)
UPDATE design_series_specs SET inlet_temperature_c = 255 WHERE design_series = 'BR-3' AND inlet_temperature_c = 264.0;
-- BR-3 average_burnup_mwd_per_t: 30000.0 -> None. No fetched document gives a design average burnup.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'BR-3' AND average_burnup_mwd_per_t = 30000.0;
-- BR-3 turbine_speed_rpm: 1500 -> None. No fetched document gives turbine speed.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'BR-3' AND turbine_speed_rpm = 1500;
-- BR-3 typical_capacity_mwe: 10 -> 11. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '11' WHERE design_series = 'BR-3' AND typical_capacity_mwe = '10';
-- BREST-OD-300 inlet_temperature_c: 340.0 -> 420. IAEA SMR Catalogue 2024 BREST-OD-300 p.207 (core inlet/outlet 420/535 C); Orlov & Gabaraev, Nuclear Energy and Technology 9(1) 2023
UPDATE design_series_specs SET inlet_temperature_c = 420 WHERE design_series = 'BREST-OD-300' AND inlet_temperature_c = 340.0;
-- BREST-OD-300 typical_capacity_mwe: 300 -> 281. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '281' WHERE design_series = 'BREST-OD-300' AND typical_capacity_mwe = '300';
-- BWR/1 typical_capacity_mwe: 50-200 -> 10-237. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '10-237' WHERE design_series = 'BWR/1' AND typical_capacity_mwe = '50-200';
-- BWR/2 typical_capacity_mwe: 500-650 -> 341-650. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '341-650' WHERE design_series = 'BWR/2' AND typical_capacity_mwe = '500-650';
-- BWR/3 typical_capacity_mwe: 500-850 -> 439-794. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '439-794' WHERE design_series = 'BWR/3' AND typical_capacity_mwe = '500-850';
-- BWR/3 first_commercial_year: 1971 -> 1970. IAEA PRIS DRESDEN-2 commercialDate 1970-06-09 (refetched 2026-12-20)
UPDATE design_series_info SET first_commercial_year = 1970 WHERE design_series = 'BWR/3' AND first_commercial_year = 1971;
-- BWR/4 typical_capacity_mwe: 750-1100 -> 306-1093. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '306-1093' WHERE design_series = 'BWR/4' AND typical_capacity_mwe = '750-1100';
-- BWR/5 typical_capacity_mwe: 800-1100 -> 505-1100. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '505-1100' WHERE design_series = 'BWR/5' AND typical_capacity_mwe = '800-1100';
-- BWR/6 typical_capacity_mwe: 1100-1400 -> 939-1250. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '939-1250' WHERE design_series = 'BWR/6' AND typical_capacity_mwe = '1100-1400';
-- BWR/6 first_commercial_year: 1985 -> 1981. IAEA PRIS KUOSHENG-1 (id 556) commercialDate 1981-12-28 (refetched 2026-12-20)
UPDATE design_series_info SET first_commercial_year = 1981 WHERE design_series = 'BWR/6' AND first_commercial_year = 1985;
-- BWR/69 thermal_power_mwth: 2575.0 -> 2292-3690. packet D2
UPDATE design_series_specs SET thermal_power_mwth = '2292-3690' WHERE design_series = 'BWR/69' AND thermal_power_mwth = 2575.0;
-- BWR/69 number_of_fuel_assemblies: 592 -> None. Not one series value: Brunsbuettel 532, Philippsburg 1 592 (nuklearesicherheit.de, refetched). Kruemmel and Isar 1 counts not found, so no range can be shown.
UPDATE design_series_specs SET number_of_fuel_assemblies = NULL WHERE design_series = 'BWR/69' AND number_of_fuel_assemblies = 592;
-- BWR/69 typical_capacity_mwe: 640-1260 -> 770-1260. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '770-1260' WHERE design_series = 'BWR/69' AND typical_capacity_mwe = '640-1260';
-- BWR/69 first_commercial_year: 1975 -> 1977. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1977 WHERE design_series = 'BWR/69' AND first_commercial_year = 1975;
-- BWR/72 typical_capacity_mwe: 1240-1310 -> 1244-1249. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1244-1249' WHERE design_series = 'BWR/72' AND typical_capacity_mwe = '1240-1310';
-- BWR/75 typical_capacity_mwe: 1050-1070 -> 1050. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1050' WHERE design_series = 'BWR/75' AND typical_capacity_mwe = '1050-1070';
-- BWR/G1 typical_capacity_mwe: 440-460 -> 440-760. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '440-760' WHERE design_series = 'BWR/G1' AND typical_capacity_mwe = '440-460';
-- BWR/G2 typical_capacity_mwe: 570-615 -> 570-580. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '570-580' WHERE design_series = 'BWR/G2' AND typical_capacity_mwe = '570-615';
-- BWR/G2 predecessor: BWR/G1 -> None. Rule 9: SSM 2016:36 gives the ASEA-ATOM design sequence but names no basis design for the O2/B1/B2 triplets.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'BWR/G2' AND predecessor = 'BWR/G1';
-- BWR/G3 typical_capacity_mwe: 710 -> 660-900. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '660-900' WHERE design_series = 'BWR/G3' AND typical_capacity_mwe = '710';
-- BWR/G3 predecessor: BWR/G2 -> None. Rule 9: SSM 2016:36 says the Kaellarstandarden was developed for much higher power than earlier designs, but names no single basis design.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'BWR/G3' AND predecessor = 'BWR/G2';
-- CANDU operating_pressure_bar: 100.0 -> None. Neither check found a Gen I (NPD, Douglas Point, KANUPP, RAPP) heat-transport pressure; 10.0 MPa is CANDU 6, Pickering is 8.83 MPa(a).
UPDATE design_series_specs SET operating_pressure_bar = NULL WHERE design_series = 'CANDU' AND operating_pressure_bar = 100.0;
-- CANDU average_burnup_mwd_per_t: 7500.0 -> None. TRS-407 7.5 MWd/kgHE is the generic modern CANDU figure; no document gives NPD/Douglas Point/KANUPP/RAPP burnup (TRS-407 gives 6.3 for Indian 220 MWe).
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'CANDU' AND average_burnup_mwd_per_t = 7500.0;
-- CANDU typical_capacity_mwe: 200-250 -> 17-207. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '17-207' WHERE design_series = 'CANDU' AND typical_capacity_mwe = '200-250';
-- CANDU first_commercial_year: 1968 -> 1962. IAEA PRIS JSON API, https://pris-stats.iaea.org/reactor/reactors-by-code/CA
UPDATE design_series_info SET first_commercial_year = 1962 WHERE design_series = 'CANDU' AND first_commercial_year = 1968;
-- CANDU 500 thermal_power_mwth: 1750.0 -> 1744. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf; IAEA PRIS JSON API, https://pris-stats.iaea.org/reactor/reactors-by-code/CA
UPDATE design_series_specs SET thermal_power_mwth = 1744 WHERE design_series = 'CANDU 500' AND thermal_power_mwth = 1750.0;
-- CANDU 500 operating_pressure_bar: 100.0 -> 88.3. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET operating_pressure_bar = 88.3 WHERE design_series = 'CANDU 500' AND operating_pressure_bar = 100.0;
-- CANDU 500 core_diameter_m: 5.94 -> None. 5.94 m is the CANDU core length, not a Pickering diameter; 8.08 m (26.5 ft) is the calandria outer diameter, not the core. No core diameter found.
UPDATE design_series_specs SET core_diameter_m = NULL WHERE design_series = 'CANDU 500' AND core_diameter_m = 5.94;
-- CANDU 500 number_of_fuel_assemblies: 380 -> 380-390. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = '380-390' WHERE design_series = 'CANDU 500' AND number_of_fuel_assemblies = 380;
-- CANDU 500 outlet_temperature_c: 305.0 -> 293. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET outlet_temperature_c = 293 WHERE design_series = 'CANDU 500' AND outlet_temperature_c = 305.0;
-- CANDU 500 inlet_temperature_c: 265.0 -> 249. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET inlet_temperature_c = 249 WHERE design_series = 'CANDU 500' AND inlet_temperature_c = 265.0;
-- CANDU 500 number_of_steam_generators: 4 -> 12. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET number_of_steam_generators = 12 WHERE design_series = 'CANDU 500' AND number_of_steam_generators = 4;
-- CANDU 500 fuel_assembly_type: 37-element bundle -> 28-element bundle. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET fuel_assembly_type = '28-element bundle' WHERE design_series = 'CANDU 500' AND fuel_assembly_type = '37-element bundle';
-- CANDU 500 average_burnup_mwd_per_t: 7500.0 -> 8000-8600. NWMO TR-2019-04, Update to Fuel Burnups and Power Ratings (T. Lampman, Kinectrics), Apr 2021, Table 4 (median discharge burnup, MWh/kgU), https://www.nwmo.ca/-/media/Reports-MASTER/Technical-reports/NWMO-TR-2019-04-Update-to-Fuel-Burnups-and-Power-Ratings-2021-04.ashx
UPDATE design_series_specs SET average_burnup_mwd_per_t = '8000-8600' WHERE design_series = 'CANDU 500' AND average_burnup_mwd_per_t = 7500.0;
-- CANDU 500 live_steam_pressure_bar: 47.0 -> 40.9. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = 40.9 WHERE design_series = 'CANDU 500' AND live_steam_pressure_bar = 47.0;
-- CANDU 500 typical_capacity_mwe: 500-540 -> 508-516. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '508-516' WHERE design_series = 'CANDU 500' AND typical_capacity_mwe = '500-540';
-- CANDU 6 typical_capacity_mwe: 600-700 -> 608-677. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '608-677' WHERE design_series = 'CANDU 6' AND typical_capacity_mwe = '600-700';
-- CANDU 750 thermal_power_mwth: 2650.0 -> 2832. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET thermal_power_mwth = 2832 WHERE design_series = 'CANDU 750' AND thermal_power_mwth = 2650.0;
-- CANDU 750 number_of_coolant_loops: 2 -> 1. AECL CANDU 6 Technical Summary (2005) p.15; IAEA TRS-407 Table LXI p.640
UPDATE design_series_specs SET number_of_coolant_loops = 1 WHERE design_series = 'CANDU 750' AND number_of_coolant_loops = 2;
-- CANDU 750 operating_pressure_bar: 100.0 -> 91.8-93.0. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET operating_pressure_bar = '91.8-93.0' WHERE design_series = 'CANDU 750' AND operating_pressure_bar = 100.0;
-- CANDU 750 outlet_temperature_c: 310.0 -> 304-306. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET outlet_temperature_c = '304-306' WHERE design_series = 'CANDU 750' AND outlet_temperature_c = 310.0;
-- CANDU 750 inlet_temperature_c: 266.0 -> 251-268. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET inlet_temperature_c = '251-268' WHERE design_series = 'CANDU 750' AND inlet_temperature_c = 266.0;
-- CANDU 750 number_of_steam_generators: 4 -> 8. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET number_of_steam_generators = 8 WHERE design_series = 'CANDU 750' AND number_of_steam_generators = 4;
-- CANDU 750 average_burnup_mwd_per_t: 7500.0 -> 7800-8300. NWMO TR-2019-04, Update to Fuel Burnups and Power Ratings (T. Lampman, Kinectrics), Apr 2021, Table 4 (median discharge burnup, MWh/kgU), https://www.nwmo.ca/-/media/Reports-MASTER/Technical-reports/NWMO-TR-2019-04-Update-to-Fuel-Burnups-and-Power-Ratings-2021-04.ashx; IAEA TRS-407 D407_scr2.pdf (8.3 MWd/kgHE for natural U fuel 
UPDATE design_series_specs SET average_burnup_mwd_per_t = '7800-8300' WHERE design_series = 'CANDU 750' AND average_burnup_mwd_per_t = 7500.0;
-- CANDU 750 live_steam_pressure_bar: 47.0 -> 45.5-47.4. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = '45.5-47.4' WHERE design_series = 'CANDU 750' AND live_steam_pressure_bar = 47.0;
-- CANDU 750 typical_capacity_mwe: 750-850 -> 732-822. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '732-822' WHERE design_series = 'CANDU 750' AND typical_capacity_mwe = '750-850';
-- CANDU 750 predecessor: CANDU 500 -> None. TRS-407 gives only the build order (Pickering A, then Bruce A); no document says Bruce was developed from Pickering.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'CANDU 750' AND predecessor = 'CANDU 500';
-- CANDU 850 outlet_temperature_c: 312.0 -> 310. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET outlet_temperature_c = 310 WHERE design_series = 'CANDU 850' AND outlet_temperature_c = 312.0;
-- CANDU 850 inlet_temperature_c: 266.0 -> 267. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET inlet_temperature_c = 267 WHERE design_series = 'CANDU 850' AND inlet_temperature_c = 266.0;
-- CANDU 850 number_of_steam_generators: 8 -> 4. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET number_of_steam_generators = 4 WHERE design_series = 'CANDU 850' AND number_of_steam_generators = 8;
-- CANDU 850 average_burnup_mwd_per_t: 7500.0 -> 8400. NWMO TR-2019-04, Update to Fuel Burnups and Power Ratings (T. Lampman, Kinectrics), Apr 2021, Table 4 (median discharge burnup, MWh/kgU), https://www.nwmo.ca/-/media/Reports-MASTER/Technical-reports/NWMO-TR-2019-04-Update-to-Fuel-Burnups-and-Power-Ratings-2021-04.ashx
UPDATE design_series_specs SET average_burnup_mwd_per_t = 8400 WHERE design_series = 'CANDU 850' AND average_burnup_mwd_per_t = 7500.0;
-- CANDU 850 live_steam_pressure_bar: 47.0 -> 50.7. Bruce Power, Bruce A Safety Report Part 1, NK21-SR-01320-00001 Rev 003, 15 Jun 2006, Table 1-1 pp.19-21, https://iaac-aeic.gc.ca/050/documents_staticpost/cearref_25738/135-01.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = 50.7 WHERE design_series = 'CANDU 850' AND live_steam_pressure_bar = 47.0;
-- CANDU 850 typical_capacity_mwe: 850-900 -> 881. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '881' WHERE design_series = 'CANDU 850' AND typical_capacity_mwe = '850-900';
-- CAP1000 typical_capacity_mwe: 1000-1100 -> 1000-1250. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000-1250' WHERE design_series = 'CAP1000' AND typical_capacity_mwe = '1000-1100';
-- CAP1000 first_commercial_year: 2018 -> None. No CAP1000 unit in commercial operation (PRIS, Dec 2026; all under construction). 2018 is Sanmen 1, an AP1000.
UPDATE design_series_info SET first_commercial_year = NULL WHERE design_series = 'CAP1000' AND first_commercial_year = 2018;
-- CAP1400 enrichment_pct: 4.5-5.0 -> 4.95. Lin Tian (SNERDI), CAP1400 Design & Construction, slides 2013-06-27, General plant data, https://www.opanalytics.ca/zefra/pdf/CAP1400.pdf
UPDATE design_series_specs SET enrichment_pct = '4.95' WHERE design_series = 'CAP1400' AND enrichment_pct = '4.5-5.0';
-- CAP1400 average_burnup_mwd_per_t: 52000.0 -> 53102. Lin Tian (SNERDI), CAP1400 Design & Construction, slides 2013-06-27, General plant data, https://www.opanalytics.ca/zefra/pdf/CAP1400.pdf
UPDATE design_series_specs SET average_burnup_mwd_per_t = 53102 WHERE design_series = 'CAP1400' AND average_burnup_mwd_per_t = 52000.0;
-- CAP1400 typical_capacity_mwe: 1400-1500 -> None. document gives gross only (call A)
UPDATE design_series_info SET typical_capacity_mwe = NULL WHERE design_series = 'CAP1400' AND typical_capacity_mwe = '1400-1500';
-- CAP1400 predecessor: CAP1000 -> AP1000. Lin Tian (SNERDI), CAP1400 Design & Construction, slides 2013-06-27, General plant data, https://www.opanalytics.ca/zefra/pdf/CAP1400.pdf
UPDATE design_series_info SET predecessor = 'AP1000' WHERE design_series = 'CAP1400' AND predecessor = 'CAP1000';
-- CAREM enrichment_pct: 3.4 -> 3.1. IAEA, Advances in Small Modular Reactor Technology Developments, 2022 ed., CAREM section pp.10-11, https://aris.iaea.org/Publications/SMR_Booklet_2022.pdf
UPDATE design_series_specs SET enrichment_pct = '3.1' WHERE design_series = 'CAREM' AND enrichment_pct = '3.4';
-- CAREM typical_capacity_mwe: 25-30 -> 25. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '25' WHERE design_series = 'CAREM' AND typical_capacity_mwe = '25-30';
-- CE Pre-System 80 number_of_fuel_assemblies: 217 -> 133-217. USNRC HRTD, CE Technology Cross Training R325C Ch.15 Plant Differences, Rev 10/08, ML11251A048, https://www.nrc.gov/docs/ML1125/ML11251A048.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = '133-217' WHERE design_series = 'CE Pre-System 80' AND number_of_fuel_assemblies = 217;
-- CE Pre-System 80 typical_capacity_mwe: 500-1300 -> 478-1104. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '478-1104' WHERE design_series = 'CE Pre-System 80' AND typical_capacity_mwe = '500-1300';
-- CE Pre-System 80 first_commercial_year: 1973 -> 1971. NUREG-1350 Vol.30, NRC Information Digest 2018-2019, Appendix A (Palisades row, Comm. Op. 12/31/1971), ML18226A114, https://www.nrc.gov/docs/ML1822/ML18226A114.pdf
UPDATE design_series_info SET first_commercial_year = 1971 WHERE design_series = 'CE Pre-System 80' AND first_commercial_year = 1973;
-- CE System 80 thermal_power_mwth: 3817.0 -> 3800. packet D5.2: NUREG-0852
UPDATE design_series_specs SET thermal_power_mwth = 3800 WHERE design_series = 'CE System 80' AND thermal_power_mwth = 3817.0;
-- CE System 80 typical_capacity_mwe: 1300 -> 1221-1304. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1221-1304' WHERE design_series = 'CE System 80' AND typical_capacity_mwe = '1300';
-- CE System 80 predecessor: CE Pre-System 80 -> None. "CE Pre-System 80" is the DB's own label; NUREG-0852 links only one subsystem (CPCs) to ANO-2.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'CE System 80' AND predecessor = 'CE Pre-System 80';
-- CFR-600 inlet_temperature_c: 395.0 -> 380. IAEA ARIS design sheet CFR-600 (CIAE), archived 2017-11-13, https://web.archive.org/web/20171113003652/https://aris.iaea.org/PDF/CFR-600.pdf
UPDATE design_series_specs SET inlet_temperature_c = 380 WHERE design_series = 'CFR-600' AND inlet_temperature_c = 395.0;
-- CFR-600 number_of_steam_generators: 4 -> 16. Hongyi Yang (CIAE), Current Status of China Fast Reactor Development, IAEA FR22 keynote, 19 Apr 2022, slide p.14-15, https://conferences.iaea.org/event/218/contributions/21667/attachments/13003/20072/China_KeyNote.pdf
UPDATE design_series_specs SET number_of_steam_generators = 16 WHERE design_series = 'CFR-600' AND number_of_steam_generators = 4;
-- CFR-600 number_of_turbines: 1 -> None. no document settles it
UPDATE design_series_specs SET number_of_turbines = NULL WHERE design_series = 'CFR-600' AND number_of_turbines = 1;
-- CFR-600 turbine_speed_rpm: 3000 -> None. no document settles it
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'CFR-600' AND turbine_speed_rpm = 3000;
-- CFR-600 predecessor: BN-800 -> CEFR. IAEA ARIS design sheet CFR-600 (CIAE), archived 2017-11-13, https://web.archive.org/web/20171113003652/https://aris.iaea.org/PDF/CFR-600.pdf; Hongyi Yang (CIAE), Current Status of China Fast Reactor Development, IAEA FR22 keynote, 19 Apr 2022, slide p.14-15, https://conferences.iaea.org/event/218/contributions/21667/attachments/
UPDATE design_series_info SET predecessor = 'CEFR' WHERE design_series = 'CFR-600' AND predecessor = 'BN-800';
-- CNP-1000 thermal_power_mwth: 2905.0 -> 2895. brief sec. 6: IAEA-TECDOC-1391 sec. 4.19.8
UPDATE design_series_specs SET thermal_power_mwth = 2895 WHERE design_series = 'CNP-1000' AND thermal_power_mwth = 2905.0;
-- CNP-1000 number_of_fuel_assemblies: 157 -> 177. packet D3: IAEA-TECDOC-1391 sec. 4.19
UPDATE design_series_specs SET number_of_fuel_assemblies = 177 WHERE design_series = 'CNP-1000' AND number_of_fuel_assemblies = 157;
-- CNP-1000 fuel_assembly_type: 17x17 -> None. no document settles it
UPDATE design_series_specs SET fuel_assembly_type = NULL WHERE design_series = 'CNP-1000' AND fuel_assembly_type = '17x17';
-- CNP-1000 typical_capacity_mwe: 1000 -> None. document gives gross only (call A)
UPDATE design_series_info SET typical_capacity_mwe = NULL WHERE design_series = 'CNP-1000' AND typical_capacity_mwe = '1000';
-- CNP-1000 first_commercial_year: 2010 -> None. packet D3: no units
UPDATE design_series_info SET first_commercial_year = NULL WHERE design_series = 'CNP-1000' AND first_commercial_year = 2010;
-- CNP-1000 predecessor: CNP-600 -> CNP-300. WNA, Nuclear Power in China (updated 14 Dec 2026), CNP-1000/CNP-600/CNP-300 section, https://world-nuclear.org/information-library/country-profiles/countries-a-f/china-nuclear-power
UPDATE design_series_info SET predecessor = 'CNP-300' WHERE design_series = 'CNP-1000' AND predecessor = 'CNP-600';
-- CNP-300 thermal_power_mwth: 999.0 -> 966-999. IAEA PRIS JSON API, https://pris-stats.iaea.org/reactor/reactors-by-code/CN, PK
UPDATE design_series_specs SET thermal_power_mwth = '966-999' WHERE design_series = 'CNP-300' AND thermal_power_mwth = 999.0;
-- CNP-300 typical_capacity_mwe: 300-325 -> 289-315. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '289-315' WHERE design_series = 'CNP-300' AND typical_capacity_mwe = '300-325';
-- CNP-300 first_commercial_year: 1991 -> 1994. IAEA PRIS JSON API, https://pris-stats.iaea.org/reactor/reactors-by-code/CN
UPDATE design_series_info SET first_commercial_year = 1994 WHERE design_series = 'CNP-300' AND first_commercial_year = 1991;
-- CNP-600 typical_capacity_mwe: 600-650 -> 601-610. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '601-610' WHERE design_series = 'CNP-600' AND typical_capacity_mwe = '600-650';
-- CP0 enrichment_pct: 3.1-3.7 -> None. No document shows 3.1-3.7 or a full CP0 range. IRSN ch.28: CP0 now on CYCLADES, 4.2% U-235 (since 2000); early-core values not found.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'CP0' AND enrichment_pct = '3.1-3.7';
-- CP0 first_commercial_year: 1977 -> 1978. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1978 WHERE design_series = 'CP0' AND first_commercial_year = 1977;
-- CP1 enrichment_pct: 3.1-3.7 -> None. 3.1 lower bound not found. IRSN ch.28: CPY units now use 3.7% U-235 (GARANCE and Parite MOX UO2); IRSN 2013 gives 3-4.5% across all French PWRs.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'CP1' AND enrichment_pct = '3.1-3.7';
-- CP1 typical_capacity_mwe: 880-915 -> 890-921. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '890-921' WHERE design_series = 'CP1' AND typical_capacity_mwe = '880-915';
-- CP2 enrichment_pct: 3.1-4.0 -> None. Neither 3.1 nor 4.0 found. IRSN ch.28: CPY units now use 3.7% U-235; IRSN 2013 gives 3-4.5% across all French PWRs.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'CP2' AND enrichment_pct = '3.1-4.0';
-- CP2 number_of_control_elements: 57 -> 57-61. IRSN, Les accidents de fusion du coeur, ch.2 (2013), sec. 2.1 and Tableau 2.1, https://www.irsn.fr/sites/default/files/documents/larecherche/publications-documentation/collection-ouvrages-irsn/6_LAG_chap02.pdf; ASN, 4e reexamen periodique 900 MWe, rapport d'instruction CODEP-DCN-2021-007968, Mar 2021, sec. 2.6.1 and p.139, https
UPDATE design_series_specs SET number_of_control_elements = '57-61' WHERE design_series = 'CP2' AND number_of_control_elements = 57;
-- CP2 typical_capacity_mwe: 870-920 -> 870-915. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '870-915' WHERE design_series = 'CP2' AND typical_capacity_mwe = '870-920';
-- CP2 first_commercial_year: 1981 -> 1983. IAEA PRIS JSON API, https://pris-stats.iaea.org/reactor/reactors-by-code/FR
UPDATE design_series_info SET first_commercial_year = 1983 WHERE design_series = 'CP2' AND first_commercial_year = 1981;
-- CP2 predecessor: CP1 -> CP0. packet D5.1: ASN 2021, IRSN
UPDATE design_series_info SET predecessor = 'CP0' WHERE design_series = 'CP2' AND predecessor = 'CP1';
-- CPR-1000 outlet_temperature_c: 325.0 -> None. No CPR-1000 document found by either check. 327 C (Daya Bay, M310 parent) is a lead only; second checker agrees.
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'CPR-1000' AND outlet_temperature_c = 325.0;
-- CPR-1000 typical_capacity_mwe: 1000-1080 -> 1000-1061. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000-1061' WHERE design_series = 'CPR-1000' AND typical_capacity_mwe = '1000-1080';
-- CPR-1000 predecessor: CNP-1000 -> M310. UK HPR1000 GDA Preliminary Safety Report Chapter 2 General Plant Description Rev 000 (CGN/GNS), sec 2.3, https://ukhpr1000.co.uk/GDA-DOCS/Preliminary-Safety-Report-Chapter-2-General-Plant-Description.pdf; WNA Nuclear Power in China (fetched 2026-12-19)
UPDATE design_series_info SET predecessor = 'M310' WHERE design_series = 'CPR-1000' AND predecessor = 'CNP-1000';
-- CPR-1000+ typical_capacity_mwe: 1080 -> 1000. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000' WHERE design_series = 'CPR-1000+' AND typical_capacity_mwe = '1080';
-- CPR-1000+ first_commercial_year: 2014 -> 2016. UK HPR1000 GDA Preliminary Safety Report Ch.2 Rev 000, table T-2.3-1, https://ukhpr1000.co.uk/GDA-DOCS/Preliminary-Safety-Report-Chapter-2-General-Plant-Description.pdf; IAEA PRIS JSON API reactors-by-code/CN fetched 2026-12-19
UPDATE design_series_info SET first_commercial_year = 2016 WHERE design_series = 'CPR-1000+' AND first_commercial_year = 2014;
-- DFR typical_capacity_mwe: 15 -> 14. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '14' WHERE design_series = 'DFR' AND typical_capacity_mwe = '15';
-- EGP-6 operating_pressure_bar: 65.0 -> 64. Mitenkov and Kusmartsev (OKBM), Nuclear heat applications in Russia, IAEA proceedings (INIS XA9848827) Table III Bilibino NCPP data https://www.osti.gov/etdeweb/servlets/purl/307046
UPDATE design_series_specs SET operating_pressure_bar = 64 WHERE design_series = 'EGP-6' AND operating_pressure_bar = 65.0;
-- EGP-6 enrichment_pct: 3.0 -> 3.0-3.3. Rosatom history portal (biblioatom.ru) EGP-6 reactor history page https://www.biblioatom.ru/core-systems/nuclear-reactors/egp-6/
UPDATE design_series_specs SET enrichment_pct = '3.0-3.3' WHERE design_series = 'EGP-6' AND enrichment_pct = '3.0';
-- EGP-6 core_diameter_m: 4.6 -> 4.1. Rosatom history portal (biblioatom.ru) EGP-6 reactor history page https://www.biblioatom.ru/core-systems/nuclear-reactors/egp-6/
UPDATE design_series_specs SET core_diameter_m = 4.1 WHERE design_series = 'EGP-6' AND core_diameter_m = 4.6;
-- EGP-6 outlet_temperature_c: 284.0 -> 275. Mitenkov and Kusmartsev (OKBM), Nuclear heat applications in Russia, IAEA proceedings (INIS XA9848827) Table III Bilibino NCPP data https://www.osti.gov/etdeweb/servlets/purl/307046
UPDATE design_series_specs SET outlet_temperature_c = 275 WHERE design_series = 'EGP-6' AND outlet_temperature_c = 284.0;
-- EGP-6 turbine_speed_rpm: 3000 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'EGP-6' AND turbine_speed_rpm = 3000;
-- EGP-6 low_pressure_sections: 2 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'EGP-6' AND low_pressure_sections = 2;
-- EGP-6 live_steam_pressure_bar: 65.0 -> 63.5. Mukhamadeev R.I. (SSC RF-IPPE), Bilibinskaya AES presentation slide 5 http://nsrus.ru/files/ks131022/Muhamadeev.pdf; Rosatom biblioatom EGP-6 page gives 6.37 MPa
UPDATE design_series_specs SET live_steam_pressure_bar = 63.5 WHERE design_series = 'EGP-6' AND live_steam_pressure_bar = 65.0;
-- EGP-6 typical_capacity_mwe: 11-12 -> 11. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '11' WHERE design_series = 'EGP-6' AND typical_capacity_mwe = '11-12';
-- EGP-6 predecessor: AMB-200 -> AMB-100 and AM-1. Rosatom history portal (biblioatom.ru) Bilibino NPP page https://www.biblioatom.ru/core-systems/nuclear-power-plants/bilibinskaya-aes/ and EGP-6 page
UPDATE design_series_info SET predecessor = 'AMB-100 and AM-1' WHERE design_series = 'EGP-6' AND predecessor = 'AMB-200';
-- EL-4 enrichment_pct: Natural (non-enriched) -> 1.4. CEA-R 2690 Caracteristiques et problemes de construction d'EL 4 (1964) p.4 https://www.osti.gov/etdeweb/servlets/purl/20668384; EDF Brennilis deconstruction press kit 2020 p.3
UPDATE design_series_specs SET enrichment_pct = '1.4' WHERE design_series = 'EL-4' AND enrichment_pct = 'Natural (non-enriched)';
-- EL-4 turbine_speed_rpm: 3000 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'EL-4' AND turbine_speed_rpm = 3000;
-- EL-4 first_commercial_year: 1967 -> 1968. IAEA PRIS reactor record EL-4 (MONTS D'ARREE) (pris-stats.iaea.org JSON API, fetched 2026-12-19)
UPDATE design_series_info SET first_commercial_year = 1968 WHERE design_series = 'EL-4' AND first_commercial_year = 1967;
-- EPR thermal_power_mwth: 4590.0 -> 4300-4590. U.S. EPR FSAR Tier 2 Rev 5 sec 4.1 (NRC ML13220A676); IAEA ARIS ALWCR booklet Sept 2020 p12; IAEA PRIS JSON API (CN, FI, FR) fetched 2026-12-19
UPDATE design_series_specs SET thermal_power_mwth = '4300-4590' WHERE design_series = 'EPR' AND thermal_power_mwth = 4590.0;
-- EPR enrichment_pct: 4.0-5.0 -> up to 5.0. UK EPR PCSR Sub-chapter 4.1 Issue 04 Table 1 items 60-64; NRC U.S. EPR SER Ch.4 (ML090710214) Sec 4.1
UPDATE design_series_specs SET enrichment_pct = 'up to 5.0' WHERE design_series = 'EPR' AND enrichment_pct = '4.0-5.0';
-- EPR typical_capacity_mwe: 1600-1750 -> 1600-1660. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1600-1660' WHERE design_series = 'EPR' AND typical_capacity_mwe = '1600-1750';
-- EPR predecessor: N4 -> N4 and Konvoi. IAEA ARIS "Advanced Large Water Cooled Reactors" booklet, Sept 2020, p12, https://aris.iaea.org/Publications/20-02619E_ALWCR_ARIS_Booklet_WEB.pdf
UPDATE design_series_info SET predecessor = 'N4 and Konvoi' WHERE design_series = 'EPR' AND predecessor = 'N4';
-- Fort St. Vrain outlet_temperature_c: 785.0 -> 775. GA-A16637 General Atomic sec 3.1.1.2 p.3-4, https://www.osti.gov/servlets/purl/5109106; Brey HTR-2014 design table, https://nucleus.iaea.org/sites/htgr-kb/HTR2014/Plenary/11.%20H.%20Larry%20Brey.pdf
UPDATE design_series_specs SET outlet_temperature_c = 775 WHERE design_series = 'Fort St. Vrain' AND outlet_temperature_c = 785.0;
-- Fort St. Vrain average_burnup_mwd_per_t: 100000.0 -> None. No design average found; actual discharged averages 42000 and 16000 MWd/MTHM (DOE/SNF/REP-060).
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'Fort St. Vrain' AND average_burnup_mwd_per_t = 100000.0;
-- Fort St. Vrain low_pressure_sections: 2 -> None. Turbine has two casings in total (GA-A16637); LP count not stated.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'Fort St. Vrain' AND low_pressure_sections = 2;
-- HPR1000 thermal_power_mwth: 3050.0 -> 3050-3190. WNA Nuclear Power in China (fetched 2026-12-19); UK HPR1000 GDA PSR Ch.2 Rev 000 T-2.4-1; IAEA PRIS JSON API (CN, PK) fetched 2026-12-19
UPDATE design_series_specs SET thermal_power_mwth = '3050-3190' WHERE design_series = 'HPR1000' AND thermal_power_mwth = 3050.0;
-- HPR1000 typical_capacity_mwe: 1150-1200 -> 1000-1126. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000-1126' WHERE design_series = 'HPR1000' AND typical_capacity_mwe = '1150-1200';
-- HPR1000 predecessor: ACPR-1000 -> ACP1000 and ACPR1000. IAEA ARIS "Advanced Large Water Cooled Reactors" booklet, Sept 2020, p14, https://aris.iaea.org/Publications/20-02619E_ALWCR_ARIS_Booklet_WEB.pdf
UPDATE design_series_info SET predecessor = 'ACP1000 and ACPR1000' WHERE design_series = 'HPR1000' AND predecessor = 'ACPR-1000';
-- HTR-PM turbine_speed_rpm: 3000 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'HTR-PM' AND turbine_speed_rpm = 3000;
-- HTR-PM low_pressure_sections: 2 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'HTR-PM' AND low_pressure_sections = 2;
-- HTR-PM typical_capacity_mwe: 210 -> 200. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '200' WHERE design_series = 'HTR-PM' AND typical_capacity_mwe = '210';
-- HTR-PM first_commercial_year: 2021 -> 2023. IAEA RDS-2/45 Nuclear Power Reactors in the World 2025 ed. Table 14; WNN 6 Dec 2023 China's demonstration HTR-PM enters commercial operation
UPDATE design_series_info SET first_commercial_year = 2023 WHERE design_series = 'HTR-PM' AND first_commercial_year = 2021;
-- HTR-PM predecessor: AVR -> HTR-10. Zhang et al. Engineering 2016 Sec 2 (https://www.engineering.org.cn/engi/EN/10.1016/J.ENG.2016.01.020)
UPDATE design_series_info SET predecessor = 'HTR-10' WHERE design_series = 'HTR-PM' AND predecessor = 'AVR';
-- HWGCR turbine_speed_rpm: 3000 -> None. No fetched document gives the value (both checks).
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'HWGCR' AND turbine_speed_rpm = 3000;
-- HWGCR typical_capacity_mwe: 200-250 -> 6-100. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '6-100' WHERE design_series = 'HWGCR' AND typical_capacity_mwe = '200-250';
-- HWGCR first_commercial_year: 1967 -> 1973. IAEA PRIS reactor records LUCENS and NIEDERAICHBACH (pris-stats.iaea.org JSON API, fetched 2026-12-19); BASE Statusbericht 2024 Table I.3
UPDATE design_series_info SET first_commercial_year = 1973 WHERE design_series = 'HWGCR' AND first_commercial_year = 1967;
-- IPHWR number_of_coolant_loops: 2 -> 1. IAEA Technical Reports Series No. 407 Heavy Water Reactors: Status and Projected Development (IAEA 2002), Appendix Table LXV Indian pressure tube pressurized power reactors, Primary heat transport; also Table II Evolution of PHWR technology in India; www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf and D407_scr1.p
UPDATE design_series_specs SET number_of_coolant_loops = 1 WHERE design_series = 'IPHWR' AND number_of_coolant_loops = 2;
-- IPHWR operating_pressure_bar: 85.0 -> 85.3. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), Table-2 item 9 Primary Coolant System; aris.iaea.org/PDF/IPHWR-220.pdf (archived); cross-check IAEA TRS 407 (2002) Table LXV
UPDATE design_series_specs SET operating_pressure_bar = 85.3 WHERE design_series = 'IPHWR' AND operating_pressure_bar = 85.0;
-- IPHWR core_diameter_m: 6.4 -> 4.51. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), Technical data - Reactor core and section 2.2; aris.iaea.org/PDF/IPHWR-220.pdf (archived)
UPDATE design_series_specs SET core_diameter_m = 4.51 WHERE design_series = 'IPHWR' AND core_diameter_m = 6.4;
-- IPHWR number_of_fuel_assemblies: 306 -> 3672. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), Technical data - Reactor core and Fuel channel; aris.iaea.org/PDF/IPHWR-220.pdf (archived)
UPDATE design_series_specs SET number_of_fuel_assemblies = 3672 WHERE design_series = 'IPHWR' AND number_of_fuel_assemblies = 306;
-- IPHWR average_burnup_mwd_per_t: 6700.0 -> 6300. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), section on fuel cycle; aris.iaea.org/PDF/IPHWR-220.pdf (archived)
UPDATE design_series_specs SET average_burnup_mwd_per_t = 6300 WHERE design_series = 'IPHWR' AND average_burnup_mwd_per_t = 6700.0;
-- IPHWR turbine_speed_rpm: 1500 -> 3000. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), Technical data - Turbine; aris.iaea.org/PDF/IPHWR-220.pdf (archived)
UPDATE design_series_specs SET turbine_speed_rpm = 3000 WHERE design_series = 'IPHWR' AND turbine_speed_rpm = 1500;
-- IPHWR low_pressure_sections: 2 -> 1. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), section 6.3 and Technical data - Turbine; aris.iaea.org/PDF/IPHWR-220.pdf (archived)
UPDATE design_series_specs SET low_pressure_sections = 1 WHERE design_series = 'IPHWR' AND low_pressure_sections = 2;
-- IPHWR live_steam_pressure_bar: 43.0 -> 40.3. IAEA ARIS Status report 74 IPHWR-220 (NPCIL 2011), Technical data - Nuclear steam supply system and Turbine; aris.iaea.org/PDF/IPHWR-220.pdf (archived); IAEA TRS 407 Table LXV
UPDATE design_series_specs SET live_steam_pressure_bar = 40.3 WHERE design_series = 'IPHWR' AND live_steam_pressure_bar = 43.0;
-- IPHWR typical_capacity_mwe: 200-220 -> 202. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '202' WHERE design_series = 'IPHWR' AND typical_capacity_mwe = '200-220';
-- IPHWR first_commercial_year: 1972 -> 1984. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1984 WHERE design_series = 'IPHWR' AND first_commercial_year = 1972;
-- KLT-40S enrichment_pct: 14.1 -> 18.6. IAEA ARIS SMR Book 2020 KLT-40S entry p.110 (designer-provided content from JSC Afrikantov OKBM) https://aris.iaea.org/Publications/SMR_Book_2020.pdf
UPDATE design_series_specs SET enrichment_pct = '18.6' WHERE design_series = 'KLT-40S' AND enrichment_pct = '14.1';
-- KLT-40S typical_capacity_mwe: 35 -> 30. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '30' WHERE design_series = 'KLT-40S' AND typical_capacity_mwe = '35';
-- KNK outlet_temperature_c: 520.0 -> 525. IAEA-TECDOC-1531 "Fast Reactor Database 2006 Update" IAEA Dec 2006 Table 6.6 Coolant temperature (https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf)
UPDATE design_series_specs SET outlet_temperature_c = 525 WHERE design_series = 'KNK' AND outlet_temperature_c = 520.0;
-- KNK typical_capacity_mwe: 20 -> 18. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '18' WHERE design_series = 'KNK' AND typical_capacity_mwe = '20';
-- KNK first_commercial_year: 1978 -> 1979. IAEA PRIS record id 135 KNK II (grid 1978-04-09 is not commercial operation)
UPDATE design_series_info SET first_commercial_year = 1979 WHERE design_series = 'KNK' AND first_commercial_year = 1978;
-- KS 150 operating_pressure_bar: 54.0 -> 57. IAEA TRS-407 Heavy Water Reactors: Status and Projected Development (2002), https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr1.pdf, sec 3.4.2.4
UPDATE design_series_specs SET operating_pressure_bar = 57 WHERE design_series = 'KS 150' AND operating_pressure_bar = 54.0;
-- KS 150 outlet_temperature_c: 426.0 -> 425. IAEA TRS-407 Heavy Water Reactors: Status and Projected Development (2002), https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr1.pdf, sec 3.4.2.4
UPDATE design_series_specs SET outlet_temperature_c = 425 WHERE design_series = 'KS 150' AND outlet_temperature_c = 426.0;
-- KS 150 typical_capacity_mwe: 150 -> 110. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '110' WHERE design_series = 'KS 150' AND typical_capacity_mwe = '150';
-- KWU PHWR operating_pressure_bar: 115.0 -> 113-115. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET operating_pressure_bar = '113-115' WHERE design_series = 'KWU PHWR' AND operating_pressure_bar = 115.0;
-- KWU PHWR enrichment_pct: 0.85 -> Natural (0.71). IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf; IAEA TRS-407 Heavy Water Reactors: Status and Projected Development (2002), https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr1.pdf sec 3.3.7
UPDATE design_series_specs SET enrichment_pct = 'Natural (0.71)' WHERE design_series = 'KWU PHWR' AND enrichment_pct = '0.85';
-- KWU PHWR number_of_fuel_assemblies: 253 -> 252-451. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = '252-451' WHERE design_series = 'KWU PHWR' AND number_of_fuel_assemblies = 253;
-- KWU PHWR outlet_temperature_c: 300.0 -> 299-312. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET outlet_temperature_c = '299-312' WHERE design_series = 'KWU PHWR' AND outlet_temperature_c = 300.0;
-- KWU PHWR inlet_temperature_c: 265.0 -> 265-280. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET inlet_temperature_c = '265-280' WHERE design_series = 'KWU PHWR' AND inlet_temperature_c = 265.0;
-- KWU PHWR average_burnup_mwd_per_t: 6000.0 -> 5700-7500. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET average_burnup_mwd_per_t = '5700-7500' WHERE design_series = 'KWU PHWR' AND average_burnup_mwd_per_t = 6000.0;
-- KWU PHWR turbine_speed_rpm: 1500 -> None. Atucha 1 = 3000 rpm (both checks, CNEA). Atucha 2 value rests only on an undated student slide deck that could not be re-fetched (Slideshare bot check; not bypassed). TRS-407 gives only 50 c/s for both.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'KWU PHWR' AND turbine_speed_rpm = 1500;
-- KWU PHWR low_pressure_sections: 3 -> None. Atucha 1 = 3 LP (both checks). Atucha 2 = 2 rests only on the same unconfirmable student deck.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'KWU PHWR' AND low_pressure_sections = 3;
-- KWU PHWR live_steam_pressure_bar: 47.0 -> 41.5-55.9. IAEA TRS-407 (2002) Appendix Table LXVIII, https://www-pub.iaea.org/MTCD/publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = '41.5-55.9' WHERE design_series = 'KWU PHWR' AND live_steam_pressure_bar = 47.0;
-- KWU PHWR typical_capacity_mwe: 200 -> 319-692. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '319-692' WHERE design_series = 'KWU PHWR' AND typical_capacity_mwe = '200';
-- KWU PHWR first_commercial_year: 1972 -> 1974. IAEA RDS-2/45 (data to 31 Dec 2024), Table 14; www-pub.iaea.org/MTCD/Publications/PDF/RDS-2-45_web.pdf; NA-SA Atucha 1 page na-sa.com.ar/en/centrales-nucleares/atucha-1; IAEA TRS 407 (2002) section 3.3.10.2
UPDATE design_series_info SET first_commercial_year = 1974 WHERE design_series = 'KWU PHWR' AND first_commercial_year = 1972;
-- Konvoi typical_capacity_mwe: 1269-1320 -> 1225-1285. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1225-1285' WHERE design_series = 'Konvoi' AND typical_capacity_mwe = '1269-1320';
-- LMFBR fuel_type: MOX (UO2/PuO2) -> Uranium metal alloy, U-10wt% Mo (highly enriched U). IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA Dec 2006), https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf, table 1.10 Drive fuel charge
UPDATE design_series_specs SET fuel_type = 'Uranium metal alloy, U-10wt% Mo (highly enriched U)' WHERE design_series = 'LMFBR' AND fuel_type = 'MOX (UO2/PuO2)';
-- M310 typical_capacity_mwe: 900-1000 -> 930-950. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '930-950' WHERE design_series = 'M310' AND typical_capacity_mwe = '900-1000';
-- M310 first_commercial_year: 1993 -> 1994. IAEA PRIS JSON API pris-stats.iaea.org/reactor/63 (Daya Bay-1) commercialDate 1994-02-01
UPDATE design_series_info SET first_commercial_year = 1994 WHERE design_series = 'M310' AND first_commercial_year = 1993;
-- M310 predecessor: CP2 -> CP1. S. Lau (CGNPC), CPR1000 Design, Safety Performance and Operability, IAEA workshop 5 Jul 2011, https://www.iaea.org/NuclearPower/Downloads/Technology/meetings/2011-Jul-4-8-ANRT-WS/1_CHINA_CPR1000_CGNPC_S.Lau.pdf; IAEA PRIS (Gravelines 5-6 model CP1)
UPDATE design_series_info SET predecessor = 'CP1' WHERE design_series = 'M310' AND predecessor = 'CP2';
-- M310+ typical_capacity_mwe: 1000-1090 -> 1000. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1000' WHERE design_series = 'M310+' AND typical_capacity_mwe = '1000-1090';
-- MHI 2-Loop turbine_speed_rpm: 1800 -> 1500-1800. AEC 2003 Tomari 3 application summary p.11 https://www.aec.go.jp/kaigi/teirei/2003/siryo19/1-2_haifu.pdf (50 Hz, 1,500 rpm); METI/ANRE energy education p.48-51 https://energy-kyoiku.meti.go.jp/assets/114/m_energy_p48-51.pdf (西日本は60Hz); Hitachi Review 1970-02 https://www.hitachihyoron.com/jp/pdf/1970/02/1970_02_02.pdf (原子力用タービン発電
UPDATE design_series_specs SET turbine_speed_rpm = '1500-1800' WHERE design_series = 'MHI 2-Loop' AND turbine_speed_rpm = 1800;
-- MHI 2-Loop typical_capacity_mwe: 500-560 -> 470-550. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '470-550' WHERE design_series = 'MHI 2-Loop' AND typical_capacity_mwe = '500-560';
-- MHI 2-Loop first_commercial_year: 1974 -> 1972. IAEA PRIS (MIHAMA-2 commercialDate 1972-07-25); Fukui Pref. annual report no5.pdf www.pref.fukui.lg.jp/doc/atom/nennpou_d/fil/no5.pdf
UPDATE design_series_info SET first_commercial_year = 1972 WHERE design_series = 'MHI 2-Loop' AND first_commercial_year = 1974;
-- MHI 3-Loop turbine_speed_rpm: 1800 -> 1500-1800. Kagoshima Pref. 資料3-1 Sendai 1-2 (Jan 2022) https://www.pref.kagoshima.jp/aj02/documents/96101_20220119193825-1.pdf (回転数 １８００回転／分); AEC 2003 Tomari 3 summary https://www.aec.go.jp/kaigi/teirei/2003/siryo19/1-2_haifu.pdf (回転数 １，５００ｒｐｍ, 50Hz)
UPDATE design_series_specs SET turbine_speed_rpm = '1500-1800' WHERE design_series = 'MHI 3-Loop' AND turbine_speed_rpm = 1800;
-- MHI 3-Loop typical_capacity_mwe: 780-890 -> 780-866. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '780-866' WHERE design_series = 'MHI 3-Loop' AND typical_capacity_mwe = '780-890';
-- MHI 3-Loop first_commercial_year: 1976 -> 1974. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1974 WHERE design_series = 'MHI 3-Loop' AND first_commercial_year = 1976;
-- MHI 3-Loop predecessor: MHI 2-Loop -> None. No fetched document names MHI 2-Loop as the basis of the 3-loop design (MHI na154 shows only a size family; MHI flags Takahama 1 as Westinghouse-supplied).
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'MHI 3-Loop' AND predecessor = 'MHI 2-Loop';
-- MHI 4-Loop typical_capacity_mwe: 1100-1180 -> 1115-1127. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1115-1127' WHERE design_series = 'MHI 4-Loop' AND typical_capacity_mwe = '1100-1180';
-- MHI 4-Loop first_commercial_year: 1991 -> 1987. IAEA PRIS (TSURUGA-2 commercialDate 1987-02-17); Fukui Pref. annual report no5.pdf
UPDATE design_series_info SET first_commercial_year = 1987 WHERE design_series = 'MHI 4-Loop' AND first_commercial_year = 1991;
-- MHI 4-Loop predecessor: MHI 3-Loop -> None. No fetched document names MHI 3-Loop as the basis of the 4-loop design.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'MHI 4-Loop' AND predecessor = 'MHI 3-Loop';
-- Magnox outlet_temperature_c: 400.0 -> 336-414. NKS-2 Description of the Magnox Type of Gas Cooled Reactor, Jensen & Nonbol, Riso/NKS Nov 1998, INIS 30052480 (web.archive.org copy of inis.iaea.org/collection/NCLCollectionStore/_Public/30/052/30052480.pdf), Tables 2.1 and 7.1-7.9
UPDATE design_series_specs SET outlet_temperature_c = '336-414' WHERE design_series = 'Magnox' AND outlet_temperature_c = 400.0;
-- Magnox turbine_speed_rpm: 3000 -> 1500-3000. NKS-2 Description of the Magnox Type of Gas Cooled Reactor, Jensen & Nonbol, Riso/NKS Nov 1998, INIS 30052480 (web.archive.org copy of inis.iaea.org/collection/NCLCollectionStore/_Public/30/052/30052480.pdf), Table 2.1 (Calder Hall) and Table 7.4 continued (Dungeness)
UPDATE design_series_specs SET turbine_speed_rpm = '1500-3000' WHERE design_series = 'Magnox' AND turbine_speed_rpm = 3000;
-- Magnox low_pressure_sections: 2 -> None. No fetched document gives a Magnox LP cylinder count; turbine sets differ by station.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'Magnox' AND low_pressure_sections = 2;
-- Magnox typical_capacity_mwe: 50-590 -> 35-550. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '35-550' WHERE design_series = 'Magnox' AND typical_capacity_mwe = '50-590';
-- Monju low_pressure_sections: 2 -> None. No fetched document gives Monju LP casing count.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'Monju' AND low_pressure_sections = 2;
-- Monju typical_capacity_mwe: 280 -> 246. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '246' WHERE design_series = 'Monju' AND typical_capacity_mwe = '280';
-- Monju first_commercial_year: 1994 -> None. Monju never entered commercial operation (first criticality 1994, grid 1995-08-29, stopped Dec 1995 in pre-operational testing). ADJUDICATE rule 8.
UPDATE design_series_info SET first_commercial_year = NULL WHERE design_series = 'Monju' AND first_commercial_year = 1994;
-- N4 core_diameter_m: 3.47 -> None. No fetched document gives 3.47. Only en.wikipedia (3.48, citing Coppolani 2004, not fetched); IRSN Tableau 2.1 gives no diameter. 0.01 m gap may be definitional.
UPDATE design_series_specs SET core_diameter_m = NULL WHERE design_series = 'N4' AND core_diameter_m = 3.47;
-- N4 live_steam_pressure_bar: 71.0 -> 73. IRSN 2013, Les accidents de fusion du coeur des reacteurs nucleaires de puissance, ch.2, https://www.irsn.fr/sites/default/files/documents/larecherche/publications-documentation/collection-ouvrages-irsn/6_LAG_chap02.pdf, Tableau 2.4 and p.26
UPDATE design_series_specs SET live_steam_pressure_bar = 73 WHERE design_series = 'N4' AND live_steam_pressure_bar = 71.0;
-- N4 typical_capacity_mwe: 1450 -> 1450-1455. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1450-1455' WHERE design_series = 'N4' AND typical_capacity_mwe = '1450';
-- N4 first_commercial_year: 1997 -> 2000. IAEA PRIS reactor/220 (Chooz B-1) commercialDate 2000-05-15
UPDATE design_series_info SET first_commercial_year = 2000 WHERE design_series = 'N4' AND first_commercial_year = 1997;
-- OCR typical_capacity_mwe: 12 -> 11. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '11' WHERE design_series = 'OCR' AND typical_capacity_mwe = '12';
-- OPR-1000 typical_capacity_mwe: 950-1050 -> 950-998. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '950-998' WHERE design_series = 'OPR-1000' AND typical_capacity_mwe = '950-1050';
-- P4 enrichment_pct: 3.1-4.0 -> 3.1. brief sec. 6: original P4 fuel management
UPDATE design_series_specs SET enrichment_pct = '3.1' WHERE design_series = 'P4' AND enrichment_pct = '3.1-4.0';
-- P4 inlet_temperature_c: 292.0 -> 293. IRSN 2013, Les accidents de fusion du coeur des reacteurs nucleaires de puissance, ch.2, https://www.irsn.fr/sites/default/files/documents/larecherche/publications-documentation/collection-ouvrages-irsn/6_LAG_chap02.pdf, Tableau 2.3
UPDATE design_series_specs SET inlet_temperature_c = 293 WHERE design_series = 'P4' AND inlet_temperature_c = 292.0;
-- P4 typical_capacity_mwe: 1300-1330 -> 1300-1335. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1300-1335' WHERE design_series = 'P4' AND typical_capacity_mwe = '1300-1330';
-- P4 predecessor: CP2 -> None. No fetched document names CP2 (or CPY) as the basis. UARGA says the 900 MW generation "a conduit a" 4-loop projects; fr.wikipedia names South Texas as the US reference plant. Second checker suggested "CPY (CP1/CP2)", but no document names CPY as the basis (CP0 is also 900 MWe).
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'P4' AND predecessor = 'CP2';
-- PFBR average_burnup_mwd_per_t: 100000.0 -> 77000. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA Dec 2006), https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf, table 3.8 Burnup
UPDATE design_series_specs SET average_burnup_mwd_per_t = 77000 WHERE design_series = 'PFBR' AND average_burnup_mwd_per_t = 100000.0;
-- PFBR typical_capacity_mwe: 500 -> 470. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '470' WHERE design_series = 'PFBR' AND typical_capacity_mwe = '500';
-- PFR inlet_temperature_c: 400.0 -> 399. IAEA-TECDOC-1531 Fast Reactor Database 2006 Update (IAEA Dec 2006), https://www-pub.iaea.org/MTCD/Publications/PDF/te_1531_web.pdf, table 6.6
UPDATE design_series_specs SET inlet_temperature_c = 399 WHERE design_series = 'PFR' AND inlet_temperature_c = 400.0;
-- PFR low_pressure_sections: 2 -> None. No fetched document gives PFR LP casing count.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'PFR' AND low_pressure_sections = 2;
-- PFR typical_capacity_mwe: 250 -> 234. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '234' WHERE design_series = 'PFR' AND typical_capacity_mwe = '250';
-- PHWR operating_pressure_bar: 100.0 -> 84.5. Bromley B.P. (AECL Chalk River), Advanced HWRs Supplement 2: Alternative Concepts and Early HWR Prototypes, FJOH Summer School Aug 2010, slides 29-30 (MZFR), http://www.nuceng.ca/canteach-vba/library/20110204.pdf
UPDATE design_series_specs SET operating_pressure_bar = 84.5 WHERE design_series = 'PHWR' AND operating_pressure_bar = 100.0;
-- PHWR average_burnup_mwd_per_t: 7000.0 -> 5000. Bromley B.P. (AECL Chalk River), Advanced HWRs Supplement 2: Alternative Concepts and Early HWR Prototypes, FJOH Summer School Aug 2010, slides 29-30 (MZFR), http://www.nuceng.ca/canteach-vba/library/20110204.pdf; Ritz H., Fuel management and fuel behaviour in the MZFR, Atomkernenerg. Kerntech. 46 Suppl. (1985), https://www.osti
UPDATE design_series_specs SET average_burnup_mwd_per_t = 5000 WHERE design_series = 'PHWR' AND average_burnup_mwd_per_t = 7000.0;
-- PHWR turbine_speed_rpm: 1500 -> None. No fetched MZFR document gives turbine speed.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'PHWR' AND turbine_speed_rpm = 1500;
-- PHWR low_pressure_sections: 3 -> None. No fetched MZFR document gives an LP cylinder count.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'PHWR' AND low_pressure_sections = 3;
-- PHWR live_steam_pressure_bar: 45.0 -> 31.1. Bromley B.P. (AECL Chalk River), Advanced HWRs Supplement 2: Alternative Concepts and Early HWR Prototypes, FJOH Summer School Aug 2010, slides 29-30 (MZFR), http://www.nuceng.ca/canteach-vba/library/20110204.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = 31.1 WHERE design_series = 'PHWR' AND live_steam_pressure_bar = 45.0;
-- PHWR typical_capacity_mwe: 200-220 -> 50. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '50' WHERE design_series = 'PHWR' AND typical_capacity_mwe = '200-220';
-- PHWR-700 number_of_fuel_assemblies: 392 -> 4704. IAEA ARIS Status report 105, IPHWR-700 (2011), Appendix, https://web.archive.org/web/20230417041219/https://aris.iaea.org/PDF/IPHWR-700.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = 4704 WHERE design_series = 'PHWR-700' AND number_of_fuel_assemblies = 392;
-- PHWR-700 typical_capacity_mwe: 700 -> 630. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '630' WHERE design_series = 'PHWR-700' AND typical_capacity_mwe = '700';
-- PHWR-700 first_commercial_year: 2024 -> 2023. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 2023 WHERE design_series = 'PHWR-700' AND first_commercial_year = 2024;
-- PLWBR thermal_power_mwth: 236.0 -> 236.6. Olson et al., Fuel Summary Report: Shippingport Light Water Breeder Reactor, INEEL/EXT-98-00799 Rev. 2 (Sept 2002), OSTI 910649, https://inldigitallibrary.inl.gov/sites/sti/sti/2664750.pdf
UPDATE design_series_specs SET thermal_power_mwth = 236.6 WHERE design_series = 'PLWBR' AND thermal_power_mwth = 236.0;
-- PLWBR first_commercial_year: 1957 -> 1977. brief sec. 5: breeder core first ran 1977 (Bettis 1987, OSTI 6957197); stated exception
UPDATE design_series_info SET first_commercial_year = 1977 WHERE design_series = 'PLWBR' AND first_commercial_year = 1957;
-- Peach Bottom HTGR fuel_type: TRISO UC2/ThC2 -> (Th,U)C2 coated particles in graphite: pyrocarbon-only coating (core 1), BISO (core 2); not TRISO. Demkowicz, Liu, Hunn, Coated particle fuel: historical perspectives and current progress, J. Nucl. Mater. 515 (2019) 434-450, Sec 2 (OSTI 1494898) https://www.osti.gov/servlets/purl/1494898; INL/EXT-10-19329 Table 1 p.6
UPDATE design_series_specs SET fuel_type = '(Th,U)C2 coated particles in graphite: pyrocarbon-only coating (core 1), BISO (core 2); not TRISO' WHERE design_series = 'Peach Bottom HTGR' AND fuel_type = 'TRISO UC2/ThC2';
-- Peach Bottom HTGR turbine_speed_rpm: 3600 -> None. Neither checker found a source.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'Peach Bottom HTGR' AND turbine_speed_rpm = 3600;
-- Phenix inlet_temperature_c: 400.0 -> 395. IAEA-TECDOC-1531 (2006) Sec 6.6 Coolant temperature
UPDATE design_series_specs SET inlet_temperature_c = 395 WHERE design_series = 'Phenix' AND inlet_temperature_c = 400.0;
-- Phenix fuel_assembly_type: Hexagonal -> None. TECDOC-1531 gives only a 124 mm width across flats; no fetched text says hexagonal for Phénix (HAL-CEA source behind bot check, not bypassed).
UPDATE design_series_specs SET fuel_assembly_type = NULL WHERE design_series = 'Phenix' AND fuel_assembly_type = 'Hexagonal';
-- Phenix low_pressure_sections: 2 -> None. Neither checker found a source.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'Phenix' AND low_pressure_sections = 2;
-- Phenix typical_capacity_mwe: 250 -> 233. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '233' WHERE design_series = 'Phenix' AND typical_capacity_mwe = '250';
-- Phenix first_commercial_year: 1973 -> 1974. ARCEA Article N°3 (2012) Les étapes de la construction; WNA Reactor Database Phenix (PRIS data) https://world-nuclear.org/nuclear-reactor-database/details/Phenix
UPDATE design_series_info SET first_commercial_year = 1974 WHERE design_series = 'Phenix' AND first_commercial_year = 1973;
-- Pre-Konvoi typical_capacity_mwe: 1275-1310 -> 1225-1307. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1225-1307' WHERE design_series = 'Pre-Konvoi' AND typical_capacity_mwe = '1275-1310';
-- Pre-Konvoi first_commercial_year: 1985 -> 1982. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1982 WHERE design_series = 'Pre-Konvoi' AND first_commercial_year = 1985;
-- Pre-Konvoi predecessor: Siemens 4-Loop -> None. The DB label "Siemens 4-Loop" is circular: that series holds the German pre-Konvoi units themselves. CNS Second German Report (2001) orders KWU design generations but does not name a basis design.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'Pre-Konvoi' AND predecessor = 'Siemens 4-Loop';
-- RBMK typical_capacity_mwe: 1000 -> 925. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '925' WHERE design_series = 'RBMK' AND typical_capacity_mwe = '1000';
-- RBMK-1000 enrichment_pct: 2.0-2.4 -> 1.8-2.6. IAEA-TECDOC-997 Water channel reactor fuels and fuel channels (IAEA 1998) https://www-pub.iaea.org/MTCD/publications/PDF/te_997_prn.pdf Aden et al. p.35
UPDATE design_series_specs SET enrichment_pct = '1.8-2.6' WHERE design_series = 'RBMK-1000' AND enrichment_pct = '2.0-2.4';
-- RBMK-1000 number_of_fuel_assemblies: 1661 -> 1661-1693. Malko, The Chernobyl Reactor: Design Features (KURRI-KR-79, 2002) Table 1 https://www.rri.kyoto-u.ac.jp/NSRG/reports/kr79/kr79pdf/Malko1.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = '1661-1693' WHERE design_series = 'RBMK-1000' AND number_of_fuel_assemblies = 1661;
-- RBMK-1000 number_of_control_elements: 211 -> 179-211. IAEA INSAG-7 (1992) Annex I https://www-pub.iaea.org/MTCD/publications/PDF/Pub913e_web.pdf; Malko 2002 Table 1
UPDATE design_series_specs SET number_of_control_elements = '179-211' WHERE design_series = 'RBMK-1000' AND number_of_control_elements = 211;
-- RBMK-1000 average_burnup_mwd_per_t: 22000.0 -> 20000. Malko 2002 Table 1 https://www.rri.kyoto-u.ac.jp/NSRG/reports/kr79/kr79pdf/Malko1.pdf; IAEA-TECDOC-997 Water channel reactor fuels and fuel channels (IAEA 1998) https://www-pub.iaea.org/MTCD/publications/PDF/te_997_prn.pdf Summary
UPDATE design_series_specs SET average_burnup_mwd_per_t = 20000 WHERE design_series = 'RBMK-1000' AND average_burnup_mwd_per_t = 22000.0;
-- RBMK-1000 low_pressure_sections: 2 -> 4. Wikipedia K-500-65/3000 steam turbine (cites Kharkiv Polytechnic Institute 2007 for designation and reactors.narod.ru for cylinder layout); Design section; https://en.wikipedia.org/wiki/K-500-65/3000_steam_turbine
UPDATE design_series_specs SET low_pressure_sections = 4 WHERE design_series = 'RBMK-1000' AND low_pressure_sections = 2;
-- RBMK-1000 typical_capacity_mwe: 925-1000 -> 925. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '925' WHERE design_series = 'RBMK-1000' AND typical_capacity_mwe = '925-1000';
-- RBMK-1000 first_commercial_year: 1973 -> 1974. World Nuclear Association reactor database LENINGRAD-1 (operating details IAEA PRIS); https://world-nuclear.org/nuclear-reactor-database/details/LENINGRAD-1
UPDATE design_series_info SET first_commercial_year = 1974 WHERE design_series = 'RBMK-1000' AND first_commercial_year = 1973;
-- RBMK-1500 enrichment_pct: 2.0-2.4 -> 2.0-2.8. Uspuras and Kaliatka, Lithuanian Energy Institute, InTech 2012 ch.3 sec.2 https://cdn.intechopen.com/pdfs/33367/InTech-Deterministic_analysis_of_beyond_design_basis_accidents_in_rbmk_reactors.pdf
UPDATE design_series_specs SET enrichment_pct = '2.0-2.8' WHERE design_series = 'RBMK-1500' AND enrichment_pct = '2.0-2.4';
-- RBMK-1500 number_of_control_elements: 235 -> 211. Ignalina NPP operator site (iae.lt) technical data, Wayback copy Reactor control and protection system http://web.archive.org/web/20250812123137/https://www.iae.lt/en/about-us/technical-data/reactor-control-and-protection-system/162
UPDATE design_series_specs SET number_of_control_elements = 211 WHERE design_series = 'RBMK-1500' AND number_of_control_elements = 235;
-- RBMK-1500 outlet_temperature_c: 284.0 -> None. Neither checker found a source.
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'RBMK-1500' AND outlet_temperature_c = 284.0;
-- RBMK-1500 average_burnup_mwd_per_t: 22000.0 -> 22500. IAEA-TECDOC-997 Water channel reactor fuels and fuel channels (IAEA 1998) https://www-pub.iaea.org/MTCD/publications/PDF/te_997_prn.pdf Bibilashvili et al. Table 1 Conditions of RBMK-1000 and RBMK-1500 fuel rod operation
UPDATE design_series_specs SET average_burnup_mwd_per_t = 22500 WHERE design_series = 'RBMK-1500' AND average_burnup_mwd_per_t = 22000.0;
-- RBMK-1500 low_pressure_sections: 2 -> 4. Ignalina NPP operator site (iae.lt) technical data, Wayback copy Turbogenerators (technical-data/159)
UPDATE design_series_specs SET low_pressure_sections = 4 WHERE design_series = 'RBMK-1500' AND low_pressure_sections = 2;
-- RBMK-1500 typical_capacity_mwe: 1185-1380 -> 1500. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1500' WHERE design_series = 'RBMK-1500' AND typical_capacity_mwe = '1185-1380';
-- RBMK-1500 first_commercial_year: 1983 -> 1985. World Nuclear Association reactor database IGNALINA-1 (operating details IAEA PRIS); https://world-nuclear.org/nuclear-reactor-database/details/IGNALINA-1
UPDATE design_series_info SET first_commercial_year = 1985 WHERE design_series = 'RBMK-1500' AND first_commercial_year = 1983;
-- SGHWR thermal_power_mwth: 318.0 -> 308.2. IAEA TRS-407 Heavy Water Reactors: Status and Projected Development (IAEA 2002) Appendix Table LXVII p.668 https://www-pub.iaea.org/MTCD/Publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET thermal_power_mwth = 308.2 WHERE design_series = 'SGHWR' AND thermal_power_mwth = 318.0;
-- SGHWR number_of_fuel_assemblies: 104 -> 103. IAEA TRS-407 Heavy Water Reactors: Status and Projected Development (IAEA 2002) Appendix Table LXVII p.668 https://www-pub.iaea.org/MTCD/Publications/PDF/TRS407_scr/D407_scr3.pdf
UPDATE design_series_specs SET number_of_fuel_assemblies = 103 WHERE design_series = 'SGHWR' AND number_of_fuel_assemblies = 104;
-- SGHWR turbine_speed_rpm: 3000 -> None. Neither checker found a source.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'SGHWR' AND turbine_speed_rpm = 3000;
-- SGR fuel_type: Metallic uranium-molybdenum alloy (first core); uranium carbide (later core) — not oxide -> Metallic uranium-10 wt% molybdenum alloy. USAEC TID-8518(6) Status Report on Sodium Graphite Reactors (1959) Hallam section https://www.osti.gov/servlets/purl/4155357 p.46
UPDATE design_series_specs SET fuel_type = 'Metallic uranium-10 wt% molybdenum alloy' WHERE design_series = 'SGR' AND fuel_type = 'Metallic uranium-molybdenum alloy (first core); uranium carbide (later core) — not oxide';
-- SGR typical_capacity_mwe: 5 -> 75. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '75' WHERE design_series = 'SGR' AND typical_capacity_mwe = '5';
-- SGR first_commercial_year: 1958 -> 1963. WNA Reactor Database HALLAM (PRIS data) https://world-nuclear.org/nuclear-reactor-database/details/HALLAM
UPDATE design_series_info SET first_commercial_year = 1963 WHERE design_series = 'SGR' AND first_commercial_year = 1958;
-- SNUPPS thermal_power_mwth: 3425.0 -> None. packet D3
UPDATE design_series_specs SET thermal_power_mwth = NULL WHERE design_series = 'SNUPPS' AND thermal_power_mwth = 3425.0;
-- SNUPPS fuel_type: UO2 -> None. No fetched document states UO2 (NRC documents blocked).
UPDATE design_series_specs SET fuel_type = NULL WHERE design_series = 'SNUPPS' AND fuel_type = 'UO2';
-- SNUPPS fuel_assembly_type: 17x17 -> None. No fetched document states 17x17.
UPDATE design_series_specs SET fuel_assembly_type = NULL WHERE design_series = 'SNUPPS' AND fuel_assembly_type = '17x17';
-- SNUPPS turbine_speed_rpm: 3000 -> None. packet D3: 1800 US, 3000 UK
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'SNUPPS' AND turbine_speed_rpm = 3000;
-- SNUPPS typical_capacity_mwe: 1150 -> 1170-1188. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1170-1188' WHERE design_series = 'SNUPPS' AND typical_capacity_mwe = '1150';
-- Saxton typical_capacity_mwe: 4 -> 3. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '3' WHERE design_series = 'Saxton' AND typical_capacity_mwe = '4';
-- Saxton first_commercial_year: 1967 -> None. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = NULL WHERE design_series = 'Saxton' AND first_commercial_year = 1967;
-- Siemens 2-Loop core_diameter_m: 2.44 -> None. Neither checker found a source.
UPDATE design_series_specs SET core_diameter_m = NULL WHERE design_series = 'Siemens 2-Loop' AND core_diameter_m = 2.44;
-- Siemens 2-Loop typical_capacity_mwe: 340 -> 283-495. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '283-495' WHERE design_series = 'Siemens 2-Loop' AND typical_capacity_mwe = '340';
-- Siemens 3-Loop typical_capacity_mwe: 785-840 -> 805-990. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '805-990' WHERE design_series = 'Siemens 3-Loop' AND typical_capacity_mwe = '785-840';
-- Siemens 3-Loop predecessor: Siemens 2-Loop -> None. Neither checker found a source.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'Siemens 3-Loop' AND predecessor = 'Siemens 2-Loop';
-- Siemens 4-Loop thermal_power_mwth: 3765.0 -> 1900-3900. packet D2
UPDATE design_series_specs SET thermal_power_mwth = '1900-3900' WHERE design_series = 'Siemens 4-Loop' AND thermal_power_mwth = 3765.0;
-- Siemens 4-Loop typical_capacity_mwe: 1146-1326 -> 630-1230. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '630-1230' WHERE design_series = 'Siemens 4-Loop' AND typical_capacity_mwe = '1146-1326';
-- Siemens 4-Loop first_commercial_year: 1975 -> 1972. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1972 WHERE design_series = 'Siemens 4-Loop' AND first_commercial_year = 1975;
-- Siemens 4-Loop predecessor: Siemens 3-Loop -> None. Not Siemens 3-Loop (4-loop Stade 1972 and Biblis A 1975 predate 3-loop NW-1, 1976). No document names the basis design.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'Siemens 4-Loop' AND predecessor = 'Siemens 3-Loop';
-- Super-Phenix core_diameter_m: 3.66 -> 3.7. IAEA-TECDOC-1531 (2006) Sec 2.3; GIF webinar Phénix and Superphénix feedback experience (J. Guidez CEA Nov 2017) slide 48 https://gif.jaea.go.jp/webinar/Series15/gifiv_webinar_phenix_superphenix_final_guidez.pdf
UPDATE design_series_specs SET core_diameter_m = 3.7 WHERE design_series = 'Super-Phenix' AND core_diameter_m = 3.66;
-- Super-Phenix number_of_turbines: 1 -> 2. IAEA-TECDOC-1531 (2006) Sec 7.5 Turbine generators; GIF webinar (J. Guidez CEA 2017) slide 35
UPDATE design_series_specs SET number_of_turbines = 2 WHERE design_series = 'Super-Phenix' AND number_of_turbines = 1;
-- Super-Phenix low_pressure_sections: 3 -> None. Neither checker found a source.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'Super-Phenix' AND low_pressure_sections = 3;
-- THTR-300 fuel_type: TRISO UO2/ThO2 pebbles -> (Th,U)O2 BISO coated particles in graphite pebbles; not TRISO. Demkowicz et al. J. Nucl. Mater. 515 (2019) Sec 2 (OSTI 1494898); INL/EXT-10-19329 Table 1 p.6
UPDATE design_series_specs SET fuel_type = '(Th,U)O2 BISO coated particles in graphite pebbles; not TRISO' WHERE design_series = 'THTR-300' AND fuel_type = 'TRISO UO2/ThO2 pebbles';
-- THTR-300 turbine_speed_rpm: 3000 -> None. Neither checker found a source.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'THTR-300' AND turbine_speed_rpm = 3000;
-- UNGG outlet_temperature_c: 400.0 -> None. VARIES 360-470 across units, but only the Chinon column of the fr.wikipedia table cites a document (Leduc and Roux, CEA 1960); the 470 upper end (St-Laurent A2) is uncited, so ADJUDICATE rule 7 gives NULL.
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'UNGG' AND outlet_temperature_c = 400.0;
-- UNGG low_pressure_sections: 2 -> None. Neither checker found a source.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'UNGG' AND low_pressure_sections = 2;
-- UNGG typical_capacity_mwe: 40-540 -> 36-540. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '36-540' WHERE design_series = 'UNGG' AND typical_capacity_mwe = '40-540';
-- UNGG first_commercial_year: 1956 -> 1959. WNA Reactor Database G-2 (MARCOULE) (IAEA PRIS data); GAENA/ARCEA Fiche BBB 01 (2024)
UPDATE design_series_info SET first_commercial_year = 1959 WHERE design_series = 'UNGG' AND first_commercial_year = 1956;
-- VVER-1000/187 turbine_speed_rpm: 3000 -> None. Neither checker found a source.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'VVER-1000/187' AND turbine_speed_rpm = 3000;
-- VVER-1000/187 typical_capacity_mwe: 950-1000 -> 950. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '950' WHERE design_series = 'VVER-1000/187' AND typical_capacity_mwe = '950-1000';
-- VVER-1000/187 first_commercial_year: 1972 -> 1981. WNA reactor database Novovoronezh-5; MDEP TR-VVERWG-06 (March 2019) Sec. 1.1 p.3 and Table 1.1
UPDATE design_series_info SET first_commercial_year = 1981 WHERE design_series = 'VVER-1000/187' AND first_commercial_year = 1972;
-- VVER-1000/187 predecessor: VVER-440/213 -> None. Both unverifiable for V-213. MDEP TR-VVERWG-06 (2019) supports "VVER-440 (Gen II)" generally.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-1000/187' AND predecessor = 'VVER-440/213';
-- VVER-1000/302 number_of_control_elements: 61 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET number_of_control_elements = NULL WHERE design_series = 'VVER-1000/302' AND number_of_control_elements = 61;
-- VVER-1000/302 turbine_speed_rpm: 3000 -> 1500. ru.wikipedia 'Южно-Украинская АЭС' (K-1000-60/1500, TVV-1000-4 1500 об/мин) + Rusanov, Subotin et al., Archives of Thermodynamics 45(4):141-152 (2024), sec.3 (fetched 2026-12-20); https://journals.pan.pl/Content/133412
UPDATE design_series_specs SET turbine_speed_rpm = 1500 WHERE design_series = 'VVER-1000/302' AND turbine_speed_rpm = 3000;
-- VVER-1000/302 live_steam_pressure_bar: 60.0 -> None. No V-302 document. 60 is not a documented value (live steam taken at turbine inlet, the convention of the DB's VVER-440 and VVER-1200 rows (migration 019)).
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1000/302' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/302 typical_capacity_mwe: 950-1000 -> 950. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '950' WHERE design_series = 'VVER-1000/302' AND typical_capacity_mwe = '950-1000';
-- VVER-1000/302 first_commercial_year: 1980 -> 1983. World Nuclear Association Reactor Database, South Ukraine 1 page (fetched 2026-12-19); https://world-nuclear.org/nuclear-reactor-database/details/SOUTH-UKRAINE-1
UPDATE design_series_info SET first_commercial_year = 1983 WHERE design_series = 'VVER-1000/302' AND first_commercial_year = 1980;
-- VVER-1000/320 enrichment_pct: 3.3-4.4 -> max 4.4. brief sec. 6: same report p.20
UPDATE design_series_specs SET enrichment_pct = 'max 4.4' WHERE design_series = 'VVER-1000/320' AND enrichment_pct = '3.3-4.4';
-- VVER-1000/320 outlet_temperature_c: 320.0 -> 321. brief sec. 6: OECD-NEA MDEP TR-VVERWG-06 App. 1 p.22
UPDATE design_series_specs SET outlet_temperature_c = 321 WHERE design_series = 'VVER-1000/320' AND outlet_temperature_c = 320.0;
-- VVER-1000/320 turbine_speed_rpm: 1500 -> 1500 or 3000. final review
UPDATE design_series_specs SET turbine_speed_rpm = '1500 or 3000' WHERE design_series = 'VVER-1000/320' AND turbine_speed_rpm = 1500;
-- VVER-1000/320 low_pressure_sections: 3 -> 3 or 4. final review
UPDATE design_series_specs SET low_pressure_sections = '3 or 4' WHERE design_series = 'VVER-1000/320' AND low_pressure_sections = 3;
-- VVER-1000/320 live_steam_pressure_bar: 60.0 -> 59. IAEA ARIS Status report 93 VVER-1000 (V-466B), s.6.1 and Technical data (fetched 2026-12-20 via web.archive.org/web/20211001142633/https://aris.iaea.org/PDF/VVER-1000(V-466B).pdf) ('HP turbine inlet pressure 5.88 MPa(a)' for K-1000-60/3000) + ru.wikipedia 'Балаковская АЭС' ('Пар с давлением 5,9 МПа' at the K-1000-60/1500-2)
UPDATE design_series_specs SET live_steam_pressure_bar = 59 WHERE design_series = 'VVER-1000/320' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/320 typical_capacity_mwe: 950-1000 -> 912-953. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '912-953' WHERE design_series = 'VVER-1000/320' AND typical_capacity_mwe = '950-1000';
-- VVER-1000/320 first_commercial_year: 1984 -> 1985. World Nuclear Association Reactor Database, Zaporizhzhia 1 page (fetched 2026-12-19); https://world-nuclear.org/nuclear-reactor-database/details/ZAPORIZHZHIA-1 + OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), Table 1.1 p.3; https://www.oecd-nea.o
UPDATE design_series_info SET first_commercial_year = 1985 WHERE design_series = 'VVER-1000/320' AND first_commercial_year = 1984;
-- VVER-1000/320 predecessor: VVER-1000/302 -> VVER-1000/187. OECD-NEA MDEP TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019) sec.1.1 p.3; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf
UPDATE design_series_info SET predecessor = 'VVER-1000/187' WHERE design_series = 'VVER-1000/320' AND predecessor = 'VVER-1000/302';
-- VVER-1000/338 enrichment_pct: 3.3-4.4 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1000/338' AND enrichment_pct = '3.3-4.4';
-- VVER-1000/338 core_height_m: 3.53 -> None. Only V-392/V-466B documents give 3.53; no V-338 document (second checker conceded).
UPDATE design_series_specs SET core_height_m = NULL WHERE design_series = 'VVER-1000/338' AND core_height_m = 3.53;
-- VVER-1000/338 number_of_control_elements: 61 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET number_of_control_elements = NULL WHERE design_series = 'VVER-1000/338' AND number_of_control_elements = 61;
-- VVER-1000/338 outlet_temperature_c: 320.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'VVER-1000/338' AND outlet_temperature_c = 320.0;
-- VVER-1000/338 average_burnup_mwd_per_t: 42000.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'VVER-1000/338' AND average_burnup_mwd_per_t = 42000.0;
-- VVER-1000/338 turbine_speed_rpm: 3000 -> 1500. Russian Wikipedia 'Калининская АЭС' (fetched 2026-12-19), citing Rosenergoatom 'Отчет по экологической безопасности за 2016 год' [ref 4]; https://ru.wikipedia.org/wiki/Калининская_АЭС + Ukrenergomashyny (Turboatom) news item 8014 on South-Ukraine NPP unit 2 turbine; https://ukrenergymachines.com/en/press/news/8014 + Rusanov, Sub
UPDATE design_series_specs SET turbine_speed_rpm = 1500 WHERE design_series = 'VVER-1000/338' AND turbine_speed_rpm = 3000;
-- VVER-1000/338 low_pressure_sections: 4 -> 3. Rusanov, Subotin et al., Archives of Thermodynamics 45(4):141-152 (2024), sec.3 (fetched 2026-12-20); https://journals.pan.pl/Content/133412 ('К-1000-60/1500-1 ... with HPC, IPC and three LPCs') + Ukrenergomashyny news 8014 (South-Ukraine 2 has a 'K-1000-60/1500-1'); https://ukrenergymachines.com/en/press/news/8014
UPDATE design_series_specs SET low_pressure_sections = 3 WHERE design_series = 'VVER-1000/338' AND low_pressure_sections = 4;
-- VVER-1000/338 live_steam_pressure_bar: 60.0 -> None. No V-338 turbine-inlet document (live steam taken at turbine inlet, the convention of the DB's VVER-440 and VVER-1200 rows (migration 019)).
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1000/338' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/338 typical_capacity_mwe: 950-1000 -> 950. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '950' WHERE design_series = 'VVER-1000/338' AND typical_capacity_mwe = '950-1000';
-- VVER-1000/338 predecessor: VVER-1000/302 -> VVER-1000/187. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), sec.1.1 p.3; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf
UPDATE design_series_info SET predecessor = 'VVER-1000/187' WHERE design_series = 'VVER-1000/338' AND predecessor = 'VVER-1000/302';
-- VVER-1000/412 enrichment_pct: 3.6-4.4 -> max 5.0. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 KK NPP Units 1&2 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.20 + IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' (2004), 
UPDATE design_series_specs SET enrichment_pct = 'max 5.0' WHERE design_series = 'VVER-1000/412' AND enrichment_pct = '3.6-4.4';
-- VVER-1000/412 number_of_control_elements: 61 -> 121. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), sec.2.1 p.6 + App.1 p.20; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf + IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' (2004), sec.4.13.2
UPDATE design_series_specs SET number_of_control_elements = 121 WHERE design_series = 'VVER-1000/412' AND number_of_control_elements = 61;
-- VVER-1000/412 inlet_temperature_c: 290.0 -> 289. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 (WWER-1000/V-392) table: 'Coolant inlet temperature, at RPV inlet 289'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET inlet_temperature_c = 289 WHERE design_series = 'VVER-1000/412' AND inlet_temperature_c = 290.0;
-- VVER-1000/412 average_burnup_mwd_per_t: 45000.0 -> 43000. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 table: 'Average discharge burnup of fuel 43 000 MWd/t'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET average_burnup_mwd_per_t = 43000 WHERE design_series = 'VVER-1000/412' AND average_burnup_mwd_per_t = 45000.0;
-- VVER-1000/412 low_pressure_sections: 4 -> 3. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 KK NPP Units 1&2 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.27 + IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' (2004), 
UPDATE design_series_specs SET low_pressure_sections = 3 WHERE design_series = 'VVER-1000/412' AND low_pressure_sections = 4;
-- VVER-1000/412 typical_capacity_mwe: 1000-1050 -> 917. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '917' WHERE design_series = 'VVER-1000/412' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/412 first_commercial_year: 2001 -> 2014. World Nuclear Association Reactor Database, Kudankulam 1 page (fetched 2026-12-19); https://world-nuclear.org/nuclear-reactor-database/details/KUDANKULAM-1 + OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), Table 1.1 p.3; https://www.oecd-nea.org/m
UPDATE design_series_info SET first_commercial_year = 2014 WHERE design_series = 'VVER-1000/412' AND first_commercial_year = 2001;
-- VVER-1000/412M typical_capacity_mwe: 1000-1050 -> 917. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '917' WHERE design_series = 'VVER-1000/412M' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/412M predecessor: VVER-1000/412 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-1000/412M' AND predecessor = 'VVER-1000/412';
-- VVER-1000/412T typical_capacity_mwe: 1000-1050 -> 917. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '917' WHERE design_series = 'VVER-1000/412T' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/412T predecessor: VVER-1000/412 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-1000/412T' AND predecessor = 'VVER-1000/412';
-- VVER-1000/428 enrichment_pct: 3.6-4.4 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1000/428' AND enrichment_pct = '3.6-4.4';
-- VVER-1000/428 number_of_control_elements: 61 -> 121. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' (2004), sec.4.14 WWER-1000/V-466 (AES-91/99 basis, V-428), Tables 4.14-I/II pp.360-363; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf + OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-10
UPDATE design_series_specs SET number_of_control_elements = 121 WHERE design_series = 'VVER-1000/428' AND number_of_control_elements = 61;
-- VVER-1000/428 outlet_temperature_c: 320.0 -> 321. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' (2004), sec.4.14 WWER-1000/V-466 (AES-91/99 basis, V-428), Tables 4.14-I/II pp.360-363; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf + OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-10
UPDATE design_series_specs SET outlet_temperature_c = 321 WHERE design_series = 'VVER-1000/428' AND outlet_temperature_c = 320.0;
-- VVER-1000/428 inlet_temperature_c: 289.0 -> None. Only source is TECDOC-1391 V-466 table (291), a later design developed from V-428; MDEP gives no Tianwan inlet value.
UPDATE design_series_specs SET inlet_temperature_c = NULL WHERE design_series = 'VVER-1000/428' AND inlet_temperature_c = 289.0;
-- VVER-1000/428 average_burnup_mwd_per_t: 45000.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'VVER-1000/428' AND average_burnup_mwd_per_t = 45000.0;
-- VVER-1000/428 turbine_speed_rpm: 3000 -> None. No document states the Tianwan 1-2 turbine speed; first checker inferred 3000.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'VVER-1000/428' AND turbine_speed_rpm = 3000;
-- VVER-1000/428 low_pressure_sections: 4 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'VVER-1000/428' AND low_pressure_sections = 4;
-- VVER-1000/428 live_steam_pressure_bar: 60.0 -> None. No Tianwan 1-2 turbine-inlet document (live steam taken at turbine inlet, the convention of the DB's VVER-440 and VVER-1200 rows (migration 019)).
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1000/428' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/428 typical_capacity_mwe: 1000-1050 -> 990. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '990' WHERE design_series = 'VVER-1000/428' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/428M thermal_power_mwth: 3000.0 -> 3012. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 Tianwan NPP Units 3&4 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.20 + World Nuclear Association Reactor Database, Tianwan 3 page (fetched 2026-1
UPDATE design_series_specs SET thermal_power_mwth = 3012 WHERE design_series = 'VVER-1000/428M' AND thermal_power_mwth = 3000.0;
-- VVER-1000/428M enrichment_pct: 3.6-4.4 -> max 4.1. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 Tianwan NPP Units 3&4 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.20
UPDATE design_series_specs SET enrichment_pct = 'max 4.1' WHERE design_series = 'VVER-1000/428M' AND enrichment_pct = '3.6-4.4';
-- VVER-1000/428M number_of_control_elements: 61 -> 121. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 Tianwan NPP Units 3&4 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.20 + sec.2.1 p.6
UPDATE design_series_specs SET number_of_control_elements = 121 WHERE design_series = 'VVER-1000/428M' AND number_of_control_elements = 61;
-- VVER-1000/428M outlet_temperature_c: 320.0 -> 321. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 Tianwan NPP Units 3&4 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.22
UPDATE design_series_specs SET outlet_temperature_c = 321 WHERE design_series = 'VVER-1000/428M' AND outlet_temperature_c = 320.0;
-- VVER-1000/428M inlet_temperature_c: 289.0 -> None. Only source is the V-466 table (291), not a Tianwan 3-4 document.
UPDATE design_series_specs SET inlet_temperature_c = NULL WHERE design_series = 'VVER-1000/428M' AND inlet_temperature_c = 289.0;
-- VVER-1000/428M average_burnup_mwd_per_t: 45000.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'VVER-1000/428M' AND average_burnup_mwd_per_t = 45000.0;
-- VVER-1000/428M turbine_speed_rpm: 3000 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'VVER-1000/428M' AND turbine_speed_rpm = 3000;
-- VVER-1000/428M low_pressure_sections: 4 -> 3. OECD-NEA MDEP VVERWG TR-VVERWG-06 'Preliminary Analyses & Comparison of Design differences between VVER-1000 Reactors' (Mar 2019), App.1 Tianwan NPP Units 3&4 column; https://www.oecd-nea.org/mdep/documents/TR06VVER-1000_comparison_report_FINAL.pdf p.27
UPDATE design_series_specs SET low_pressure_sections = 3 WHERE design_series = 'VVER-1000/428M' AND low_pressure_sections = 4;
-- VVER-1000/428M live_steam_pressure_bar: 60.0 -> None. MDEP leaves Tianwan 3&4 steam pressure blank; turbine is a Harbin TC6F-54 with no fetched inlet data.
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1000/428M' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/428M typical_capacity_mwe: 1000-1050 -> 1060. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1060' WHERE design_series = 'VVER-1000/428M' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/446 enrichment_pct: 3.6-4.4 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1000/446' AND enrichment_pct = '3.6-4.4';
-- VVER-1000/446 core_height_m: 3.53 -> None. No Bushehr document; the V-392 base-design link alone does not settle it (second checker conceded).
UPDATE design_series_specs SET core_height_m = NULL WHERE design_series = 'VVER-1000/446' AND core_height_m = 3.53;
-- VVER-1000/446 number_of_control_elements: 61 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET number_of_control_elements = NULL WHERE design_series = 'VVER-1000/446' AND number_of_control_elements = 61;
-- VVER-1000/446 outlet_temperature_c: 320.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'VVER-1000/446' AND outlet_temperature_c = 320.0;
-- VVER-1000/446 average_burnup_mwd_per_t: 45000.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET average_burnup_mwd_per_t = NULL WHERE design_series = 'VVER-1000/446' AND average_burnup_mwd_per_t = 45000.0;
-- VVER-1000/446 number_of_turbines: 1 -> None. Only source is an uncited Wikipedia infobox (RULES item 2).
UPDATE design_series_specs SET number_of_turbines = NULL WHERE design_series = 'VVER-1000/446' AND number_of_turbines = 1;
-- VVER-1000/446 turbine_speed_rpm: 3000 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'VVER-1000/446' AND turbine_speed_rpm = 3000;
-- VVER-1000/446 low_pressure_sections: 4 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET low_pressure_sections = NULL WHERE design_series = 'VVER-1000/446' AND low_pressure_sections = 4;
-- VVER-1000/446 live_steam_pressure_bar: 60.0 -> None. No Bushehr turbine document.
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1000/446' AND live_steam_pressure_bar = 60.0;
-- VVER-1000/446 typical_capacity_mwe: 1000-1050 -> 915. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '915' WHERE design_series = 'VVER-1000/446' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/446 predecessor: VVER-1000/320 -> None. brief sec. 6 / call B: sources conflict
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-1000/446' AND predecessor = 'VVER-1000/320';
-- VVER-1000/528 typical_capacity_mwe: 1000-1050 -> 974. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '974' WHERE design_series = 'VVER-1000/528' AND typical_capacity_mwe = '1000-1050';
-- VVER-1000/528 predecessor: VVER-1000/446 -> VVER-1000/466B (AES-92). WNA 'Nuclear Power in Russia', table of Russian PWR designs (fetched 2026-12-20); https://world-nuclear.org/information-library/country-profiles/countries-o-s/russia-nuclear-power
UPDATE design_series_info SET predecessor = 'VVER-1000/466B (AES-92)' WHERE design_series = 'VVER-1000/528' AND predecessor = 'VVER-1000/446';
-- VVER-1200 enrichment_pct: 4.0-5.0 -> None. Both UNVERIFIABLE for the 4.0 lower bound. ARIS 107 gives '5% (4.95±0.05) maximum enrichment' if a 'max 5.0' value is wanted later.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1200' AND enrichment_pct = '4.0-5.0';
-- VVER-1200 core_height_m: 3.73 -> 3.75. IAEA ARIS Status report 107 VVER-1200 (V-392M), Technical data (fetched 2026-12-20 via web.archive.org/web/20220302011046/https://aris.iaea.org/PDF/VVER-1200(V-392M).pdf) ('Active core height 3.75 m') + IAEA ARIS Status report 108 VVER-1200 (V-491)
UPDATE design_series_specs SET core_height_m = 3.75 WHERE design_series = 'VVER-1200' AND core_height_m = 3.73;
-- VVER-1200 typical_capacity_mwe: 1114-1200 -> 1082-1200. no PRIS figure; net from document
UPDATE design_series_info SET typical_capacity_mwe = '1082-1200' WHERE design_series = 'VVER-1200' AND typical_capacity_mwe = '1114-1200';
-- VVER-1200 predecessor: VVER-1000/412 -> VVER-1000/412 or VVER-1000/428 (by variant). WNA 'Nuclear Power in Russia', table of Russian PWR designs (fetched 2026-12-20); https://world-nuclear.org/information-library/country-profiles/countries-o-s/russia-nuclear-power
UPDATE design_series_info SET predecessor = 'VVER-1000/412 or VVER-1000/428 (by variant)' WHERE design_series = 'VVER-1200' AND predecessor = 'VVER-1000/412';
-- VVER-1200/392B thermal_power_mwth: 3200.0 -> 3000. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 WWER-1000/V-392 table: 'Reactor thermal output 3000 MWt'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET thermal_power_mwth = 3000 WHERE design_series = 'VVER-1200/392B' AND thermal_power_mwth = 3200.0;
-- VVER-1200/392B operating_pressure_bar: 162.0 -> 157. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 table: 'Reactor operating pressure 15.7 MPa'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET operating_pressure_bar = 157 WHERE design_series = 'VVER-1200/392B' AND operating_pressure_bar = 162.0;
-- VVER-1200/392B enrichment_pct: 4.0-5.0 -> max 4.0-4.4. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13: 'initial enrichment that does not exceed 4-4.4 weight %'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET enrichment_pct = 'max 4.0-4.4' WHERE design_series = 'VVER-1200/392B' AND enrichment_pct = '4.0-5.0';
-- VVER-1200/392B core_height_m: 3.73 -> 3.53. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13: 'active length is 3.53 m'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET core_height_m = 3.53 WHERE design_series = 'VVER-1200/392B' AND core_height_m = 3.73;
-- VVER-1200/392B outlet_temperature_c: 329.0 -> 321. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13: 'primary coolant temperature at the reactor outlet is 321'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET outlet_temperature_c = 321 WHERE design_series = 'VVER-1200/392B' AND outlet_temperature_c = 329.0;
-- VVER-1200/392B inlet_temperature_c: 298.0 -> 289. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 table: 'Coolant inlet temperature, at RPV inlet 289'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET inlet_temperature_c = 289 WHERE design_series = 'VVER-1200/392B' AND inlet_temperature_c = 298.0;
-- VVER-1200/392B turbine_speed_rpm: 3000 -> None. Both checks UNVERIFIABLE. Series label is wrong (V-392B is a never-built WWER-1000).
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'VVER-1200/392B' AND turbine_speed_rpm = 3000;
-- VVER-1200/392B low_pressure_sections: 4 -> 3. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 table: 'Number of turbine sections per unit (e.g. HP/LP/LP) 1/3'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET low_pressure_sections = 3 WHERE design_series = 'VVER-1200/392B' AND low_pressure_sections = 4;
-- VVER-1200/392B live_steam_pressure_bar: 68.0 -> 60. IAEA-TECDOC-1391 'Status of advanced light water reactor designs 2004' sec.4.13 table: 'HP inlet pressure/temperature 6,0/274,3 MPa/oC'; https://www-pub.iaea.org/MTCD/Publications/PDF/te_1391_web.pdf
UPDATE design_series_specs SET live_steam_pressure_bar = 60 WHERE design_series = 'VVER-1200/392B' AND live_steam_pressure_bar = 68.0;
-- VVER-1200/392B typical_capacity_mwe: 1114 -> 1000. no PRIS figure; net from document
UPDATE design_series_info SET typical_capacity_mwe = '1000' WHERE design_series = 'VVER-1200/392B' AND typical_capacity_mwe = '1114';
-- VVER-1200/392B first_commercial_year: 2017 -> None. Never built (REP-0441; WNA Khmelnitski 3 has no commercial date). 2017 is Novovoronezh 2-1 (V-392M). Series label is wrong: V-392B is a never-built Gen II WWER-1000 (AES-92 adapted to a V-320 plant, REP-0441 p.10). Value given is the V-392 parent design. Relabel or remove the series.
UPDATE design_series_info SET first_commercial_year = NULL WHERE design_series = 'VVER-1200/392B' AND first_commercial_year = 2017;
-- VVER-1200/392B predecessor: VVER-1000/412 -> VVER-1000/392 (AES-92). Umweltbundesamt REP-0441 'NPP Khmelnitsky Units 3,4 - Expert Statement' (Wien 2013) p.10: 'Design V-392B (based on V-392) is described as the adaption of the conceptual design AES-92 to the power unit 5 of the Balakovskaya NPP'; https://www.umweltbundesamt.at/fileadmin/site/publikationen/REP0441.pdf
UPDATE design_series_info SET predecessor = 'VVER-1000/392 (AES-92)' WHERE design_series = 'VVER-1200/392B' AND predecessor = 'VVER-1000/412';
-- VVER-1200/392M enrichment_pct: 4.0-5.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1200/392M' AND enrichment_pct = '4.0-5.0';
-- VVER-1200/392M core_height_m: 3.73 -> 3.75. IAEA ARIS Status report 107 VVER-1200 (V-392M), Technical data (fetched 2026-12-20 via web.archive.org/web/20220302011046/https://aris.iaea.org/PDF/VVER-1200(V-392M).pdf) ('Active core height 3.75 m')
UPDATE design_series_specs SET core_height_m = 3.75 WHERE design_series = 'VVER-1200/392M' AND core_height_m = 3.73;
-- VVER-1200/392M typical_capacity_mwe: 1200 -> 1114. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1114' WHERE design_series = 'VVER-1200/392M' AND typical_capacity_mwe = '1200';
-- VVER-1200/392M predecessor: VVER-1200/392B -> VVER-1000/412. WNA 'Nuclear Power in Russia', table of Russian PWR designs (fetched 2026-12-20); https://world-nuclear.org/information-library/country-profiles/countries-o-s/russia-nuclear-power
UPDATE design_series_info SET predecessor = 'VVER-1000/412' WHERE design_series = 'VVER-1200/392M' AND predecessor = 'VVER-1200/392B';
-- VVER-1200/491 enrichment_pct: 4.0-5.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1200/491' AND enrichment_pct = '4.0-5.0';
-- VVER-1200/491 core_height_m: 3.73 -> 3.75. IAEA ARIS Status report 108 VVER-1200 (V-491) ('Active core height 3.75 m') + IAEA ARIS Status report 107 VVER-1200 (V-392M), Technical data (fetched 2026-12-20 via web.archive.org/web/20220302011046/https://aris.iaea.org/PDF/VVER-1200(V-392M).pdf)
UPDATE design_series_specs SET core_height_m = 3.75 WHERE design_series = 'VVER-1200/491' AND core_height_m = 3.73;
-- VVER-1200/491 typical_capacity_mwe: 1170-1200 -> 1106-1110. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1106-1110' WHERE design_series = 'VVER-1200/491' AND typical_capacity_mwe = '1170-1200';
-- VVER-1200/491 predecessor: VVER-1000/412 -> VVER-1000/428. WNA 'Nuclear Power in Russia', table of Russian PWR designs (fetched 2026-12-20); https://world-nuclear.org/information-library/country-profiles/countries-o-s/russia-nuclear-power
UPDATE design_series_info SET predecessor = 'VVER-1000/428' WHERE design_series = 'VVER-1200/491' AND predecessor = 'VVER-1000/412';
-- VVER-1200/491S typical_capacity_mwe: 1170-1200 -> 1200. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1200' WHERE design_series = 'VVER-1200/491S' AND typical_capacity_mwe = '1170-1200';
-- VVER-1200/491T typical_capacity_mwe: 1170-1200 -> 1171. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1171' WHERE design_series = 'VVER-1200/491T' AND typical_capacity_mwe = '1170-1200';
-- VVER-1200/509 enrichment_pct: 4.0-5.0 -> None. Both checks UNVERIFIABLE.
UPDATE design_series_specs SET enrichment_pct = NULL WHERE design_series = 'VVER-1200/509' AND enrichment_pct = '4.0-5.0';
-- VVER-1200/509 core_height_m: 3.73 -> 3.75. IAEA ARIS Status report 107 VVER-1200 (V-392M), Technical data (fetched 2026-12-20 via web.archive.org/web/20220302011046/https://aris.iaea.org/PDF/VVER-1200(V-392M).pdf) ('Active core height 3.75 m'; WNA: V-509 'based on Novovoronezh V-392M')
UPDATE design_series_specs SET core_height_m = 3.75 WHERE design_series = 'VVER-1200/509' AND core_height_m = 3.73;
-- VVER-1200/509 live_steam_pressure_bar: 68.0 -> None. 68 bar is the LMZ K-1200 inlet; Akkuyu uses an Arabelle turbine with no fetched inlet data.
UPDATE design_series_specs SET live_steam_pressure_bar = NULL WHERE design_series = 'VVER-1200/509' AND live_steam_pressure_bar = 68.0;
-- VVER-1200/509 typical_capacity_mwe: 1200 -> 1114. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1114' WHERE design_series = 'VVER-1200/509' AND typical_capacity_mwe = '1200';
-- VVER-1200/509 predecessor: VVER-1200/491 -> None. WNA contradicts itself: table 'V-509 Akkuyu version, based on Novovoronezh V-392M' vs text 'V-509 and V-513 reactors are variants of V-510'. Shown V-491 is supported by neither.
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-1200/509' AND predecessor = 'VVER-1200/491';
-- VVER-1200/510 typical_capacity_mwe: 1175-1255 -> 1200. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1200' WHERE design_series = 'VVER-1200/510' AND typical_capacity_mwe = '1175-1255';
-- VVER-1200/510 predecessor: VVER-1200/491 -> VVER-1200/392M. WNA Nuclear Power in Russia, world-nuclear.org/information-library/country-profiles/countries-o-s/russia-nuclear-power (refetched 2026-12-20), section VVER-1300, VVER-TOI
UPDATE design_series_info SET predecessor = 'VVER-1200/392M' WHERE design_series = 'VVER-1200/510' AND predecessor = 'VVER-1200/491';
-- VVER-1200/523 typical_capacity_mwe: 1200 -> 1080. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1080' WHERE design_series = 'VVER-1200/523' AND typical_capacity_mwe = '1200';
-- VVER-1200/523 predecessor: VVER-1200/491 -> VVER-1200/392M. WNA Nuclear Power in Bangladesh and Nuclear Power in Russia (world-nuclear.org)
UPDATE design_series_info SET predecessor = 'VVER-1200/392M' WHERE design_series = 'VVER-1200/523' AND predecessor = 'VVER-1200/491';
-- VVER-1200/527 typical_capacity_mwe: 1200 -> 1185. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1185' WHERE design_series = 'VVER-1200/527' AND typical_capacity_mwe = '1200';
-- VVER-1200/529 typical_capacity_mwe: 1200 -> 1100. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '1100' WHERE design_series = 'VVER-1200/529' AND typical_capacity_mwe = '1200';
-- VVER-1200/529 predecessor: VVER-1200/509 -> VVER-1200/491. WNA Nuclear Power in Egypt (world-nuclear.org/information-library/country-profiles/countries-a-f/egypt)
UPDATE design_series_info SET predecessor = 'VVER-1200/491' WHERE design_series = 'VVER-1200/529' AND predecessor = 'VVER-1200/509';
-- VVER-210 operating_pressure_bar: 100.0 -> 98.1. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), rows 43/68
UPDATE design_series_specs SET operating_pressure_bar = 98.1 WHERE design_series = 'VVER-210' AND operating_pressure_bar = 100.0;
-- VVER-210 enrichment_pct: 2.0-3.0 -> 1.3-2.0. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), p.1 row 1 and rows 21/31
UPDATE design_series_specs SET enrichment_pct = '1.3-2.0' WHERE design_series = 'VVER-210' AND enrichment_pct = '2.0-3.0';
-- VVER-210 average_burnup_mwd_per_t: 13000.0 -> 12000. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 25
UPDATE design_series_specs SET average_burnup_mwd_per_t = 12000 WHERE design_series = 'VVER-210' AND average_burnup_mwd_per_t = 13000.0;
-- VVER-210 typical_capacity_mwe: 210 -> 197. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '197' WHERE design_series = 'VVER-210' AND typical_capacity_mwe = '210';
-- VVER-365 thermal_power_mwth: 1325.0 -> 1320. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 3; IAEA PRIS reactor list JSON, pris-stats.iaea.org/reactor/reactors-by-code/RU NOVOVORONEZH-2 (refetched 2026-12-20)
UPDATE design_series_specs SET thermal_power_mwth = 1320 WHERE design_series = 'VVER-365' AND thermal_power_mwth = 1325.0;
-- VVER-365 operating_pressure_bar: 105.0 -> 103. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 43
UPDATE design_series_specs SET operating_pressure_bar = 103 WHERE design_series = 'VVER-365' AND operating_pressure_bar = 105.0;
-- VVER-365 average_burnup_mwd_per_t: 28000.0 -> 26000. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 25
UPDATE design_series_specs SET average_burnup_mwd_per_t = 26000 WHERE design_series = 'VVER-365' AND average_burnup_mwd_per_t = 28000.0;
-- VVER-365 typical_capacity_mwe: 365 -> 336. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '336' WHERE design_series = 'VVER-365' AND typical_capacity_mwe = '365';
-- VVER-365 first_commercial_year: 1969 -> 1970. IAEA PRIS reactors-by-code/RU NOVOVORONEZH-2 (pris-stats.iaea.org)
UPDATE design_series_info SET first_commercial_year = 1970 WHERE design_series = 'VVER-365' AND first_commercial_year = 1969;
-- VVER-365 predecessor: VVER-210 -> None. Semenov calls VVER-365 intermediate between the 1st generation (VVER-210, VVER-70) and the 2nd (VVER-440); WNA design list gives sequence only. No document names VVER-210 as its basis (ADJUDICATE rule 9).
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'VVER-365' AND predecessor = 'VVER-210';
-- VVER-440/179 outlet_temperature_c: 297.0 -> 302. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 42 cols 5-6
UPDATE design_series_specs SET outlet_temperature_c = 302 WHERE design_series = 'VVER-440/179' AND outlet_temperature_c = 297.0;
-- VVER-440/179 inlet_temperature_c: 266.0 -> 268. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 42 cols 5-6
UPDATE design_series_specs SET inlet_temperature_c = 268 WHERE design_series = 'VVER-440/179' AND inlet_temperature_c = 266.0;
-- VVER-440/179 typical_capacity_mwe: 440 -> 385. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '385' WHERE design_series = 'VVER-440/179' AND typical_capacity_mwe = '440';
-- VVER-440/179 first_commercial_year: 1971 -> 1972. IAEA PRIS JSON API reactors-by-code/RU (pris-stats.iaea.org) fetched 2026-12-20
UPDATE design_series_info SET first_commercial_year = 1972 WHERE design_series = 'VVER-440/179' AND first_commercial_year = 1971;
-- VVER-440/213 typical_capacity_mwe: 440 -> 361-440. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '361-440' WHERE design_series = 'VVER-440/213' AND typical_capacity_mwe = '440';
-- VVER-440/213 first_commercial_year: 1980 -> 1977. IAEA PRIS reactor list JSON, pris-stats.iaea.org/reactor/reactors-by-code/FI LOVIISA-1 (refetched 2026-12-20)
UPDATE design_series_info SET first_commercial_year = 1977 WHERE design_series = 'VVER-440/213' AND first_commercial_year = 1980;
-- VVER-440/230 outlet_temperature_c: 297.0 -> 302. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 42 col 8
UPDATE design_series_specs SET outlet_temperature_c = 302 WHERE design_series = 'VVER-440/230' AND outlet_temperature_c = 297.0;
-- VVER-440/230 inlet_temperature_c: 266.0 -> 268. V.V. Semenov, Osnovnye fiziko-tekhnicheskie kharakteristiki reaktornykh ustanovok VVER, Kurchatov Institute preprint IAE-3104 (1979), Table 1; IAEA INIS 11514338 (web.archive.org copy), row 42 col 8
UPDATE design_series_specs SET inlet_temperature_c = 268 WHERE design_series = 'VVER-440/230' AND inlet_temperature_c = 266.0;
-- VVER-440/230 typical_capacity_mwe: 440 -> 408-440. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '408-440' WHERE design_series = 'VVER-440/230' AND typical_capacity_mwe = '440';
-- VVER-440/270 operating_pressure_bar: 123.0 -> None. No fetched document gives V-270 pressure. Semenov covers V-179 and V-230 (125 kgf/cm2 = 122.6 bar), not Armenia; inferring from the V-230 parent is not a source.
UPDATE design_series_specs SET operating_pressure_bar = NULL WHERE design_series = 'VVER-440/270' AND operating_pressure_bar = 123.0;
-- VVER-440/270 outlet_temperature_c: 297.0 -> None. Neither checker found a document: no V-270 value found
UPDATE design_series_specs SET outlet_temperature_c = NULL WHERE design_series = 'VVER-440/270' AND outlet_temperature_c = 297.0;
-- VVER-440/270 inlet_temperature_c: 266.0 -> None. Neither checker found a document: no V-270 value found
UPDATE design_series_specs SET inlet_temperature_c = NULL WHERE design_series = 'VVER-440/270' AND inlet_temperature_c = 266.0;
-- VVER-440/270 typical_capacity_mwe: 440 -> 375-376. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '375-376' WHERE design_series = 'VVER-440/270' AND typical_capacity_mwe = '440';
-- VVER-440/270 first_commercial_year: 1980 -> 1977. IAEA PRIS reactor list JSON, pris-stats.iaea.org/reactor/reactors-by-code/AM ARMENIAN-1 (refetched 2026-12-20)
UPDATE design_series_info SET first_commercial_year = 1977 WHERE design_series = 'VVER-440/270' AND first_commercial_year = 1980;
-- W 1-Loop turbine_speed_rpm: 1500 -> None. No fetched document gives the Zorita turbine speed.
UPDATE design_series_specs SET turbine_speed_rpm = NULL WHERE design_series = 'W 1-Loop' AND turbine_speed_rpm = 1500;
-- W 1-Loop typical_capacity_mwe: 50-160 -> 153. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '153' WHERE design_series = 'W 1-Loop' AND typical_capacity_mwe = '50-160';
-- W 1-Loop first_commercial_year: 1961 -> 1969. IAEA PRIS reactor list JSON (pris-stats.iaea.org/reactor/reactors-by-code/ES) fetched 2026-12-20
UPDATE design_series_info SET first_commercial_year = 1969 WHERE design_series = 'W 1-Loop' AND first_commercial_year = 1961;
-- W 2-Loop fuel_assembly_type: 14x14 -> 14x14 (early units) or 16x16 (Model 212). Prairie Island USAR Sec. 3 Rev 27 p.3.1-2 (nrc.gov/docs/ML0712/ML071290656.pdf); The Westinghouse Pressurized Water Reactor Nuclear Power Plant, Westinghouse Electric Corp. Water Reactor Divisions, 1984, Table 1-1; slideshare.net/slideshow/the-westinghouse-pressurized-water-reactor-nuclear-power-plant/44795720
UPDATE design_series_specs SET fuel_assembly_type = '14x14 (early units) or 16x16 (Model 212)' WHERE design_series = 'W 2-Loop' AND fuel_assembly_type = '14x14';
-- W 2-Loop typical_capacity_mwe: 500-650 -> 320-632. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '320-632' WHERE design_series = 'W 2-Loop' AND typical_capacity_mwe = '500-650';
-- W 2-Loop first_commercial_year: 1968 -> 1969. IAEA PRIS reactor list JSON (pris-stats.iaea.org/reactor/reactors-by-code/CH) fetched 2026-12-20
UPDATE design_series_info SET first_commercial_year = 1969 WHERE design_series = 'W 2-Loop' AND first_commercial_year = 1968;
-- W 2-Loop predecessor: W 1-Loop -> None. Neither checker found a document: none found
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'W 2-Loop' AND predecessor = 'W 1-Loop';
-- W 3-Loop typical_capacity_mwe: 800-1000 -> 436-1020. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '436-1020' WHERE design_series = 'W 3-Loop' AND typical_capacity_mwe = '800-1000';
-- W 3-Loop first_commercial_year: 1972 -> 1968. NRC decommissioning page San Onofre Unit 1 (UNT web archive copy, eot2008/20090117204510, of nrc.gov/info-finder/decommissioning/power-reactor/san-onofre-unit-1.html); IAEA PRIS reactor list JSON, pris-stats.iaea.org/reactor/reactors-by-code/US SAN ONOFRE-1
UPDATE design_series_info SET first_commercial_year = 1968 WHERE design_series = 'W 3-Loop' AND first_commercial_year = 1972;
-- W 3-Loop predecessor: W 2-Loop -> None. Neither checker found a document: none found
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'W 3-Loop' AND predecessor = 'W 2-Loop';
-- W 4-Loop typical_capacity_mwe: 1000-1250 -> 175-1250. option A: PRIS designNetElectricalCapacity across units (pull 2026-12-20)
UPDATE design_series_info SET typical_capacity_mwe = '175-1250' WHERE design_series = 'W 4-Loop' AND typical_capacity_mwe = '1000-1250';
-- W 4-Loop first_commercial_year: 1973 -> 1961. earliest PRIS commercial operation among units as filed
UPDATE design_series_info SET first_commercial_year = 1961 WHERE design_series = 'W 4-Loop' AND first_commercial_year = 1973;
-- W 4-Loop predecessor: W 3-Loop -> None. No document names a predecessor. W 3-Loop cannot be one: 4-loop Yankee Rowe (1961) and Trino (1965) predate the first 3-loop unit (San Onofre 1, 1968).
UPDATE design_series_info SET predecessor = NULL WHERE design_series = 'W 4-Loop' AND predecessor = 'W 3-Loop';
-- Chinese PWR original_designer: CNNC/CGN -> CNNC/CGN/SPIC. Wikipedia CAP1400 and Hualong One (fetched 2026-12-19); WNA country profile China
UPDATE design_lineages SET original_designer = 'CNNC/CGN/SPIC' WHERE name = 'Chinese PWR' AND original_designer = 'CNNC/CGN';
-- Small Modular Reactor technology_type: Various -> PWR. Wikipedia CNNC (ACP100), CAREM, KLT-40 (fetched 2026-12-19); PRIS typeCode PWR for KLT-40S and ACP100
UPDATE design_lineages SET technology_type = 'PWR' WHERE name = 'Small Modular Reactor' AND technology_type = 'Various';
-- UK Gas-Cooled original_designer: Various (GEC, BNFL, NPC) -> Various (UKAEA, TNPG, APC, GEC, English Electric, NPC, NNC). IAEA PRIS reactor list JSON GB (reactor suppliers); WNA Nuclear Power in the United Kingdom, appendix Nuclear Development in the UK
UPDATE design_lineages SET original_designer = 'Various (UKAEA, TNPG, APC, GEC, English Electric, NPC, NNC)' WHERE name = 'UK Gas-Cooled' AND original_designer = 'Various (GEC, BNFL, NPC)';
-- PHWR description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'PHWR' AND description = 'Generic PHWR designation for early Indian units. Same as IPHWR family.';
-- KWU PHWR description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'KWU PHWR' AND description = 'Rajasthan 1/2 — originally CANDU design with KWU involvement. First Indian PHWRs, predating fully indigenous IPHWR program.';
-- VVER-1200/392B description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'VVER-1200/392B' AND description = 'VVER-1200 variant for Novovoronezh-II. 392B reactor plant designation.';
-- VVER-1200/392M description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'VVER-1200/392M' AND description = 'Modified 392B variant with increased power output.';
-- M310 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'M310' AND description = 'Export variant of CP2, specifically adapted for Guangdong (China). Became the basis for China''s CPR-1000 program.';
-- M310+ description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'M310+' AND description = 'Improved, more-localized M310 (higher domestic content than the original Framatome M310 at Daya Bay). Units: Ling''ao 1-2 (CGN) and Fuqing 1-4 (CNNC).';
-- BWR/69 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'BWR/69' AND description = 'First Siemens/KWU BWR design. Internal recirculation pumps and fine-motion CRDs from the start (unlike GE). Spherical pressure suppression containment. Wuergassen (earliest), Brunsbuettel, Philippsburg-1, Isar-1, Kruemmel.';
-- Siemens 4-Loop description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'Siemens 4-Loop' AND description = 'Four-loop designs from Biblis A through Brokdorf. Large dry containment. Includes Stade, Unterweser, Grafenrheinfeld, Grohnde, Philippsburg-2.';
-- SNUPPS description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'SNUPPS' AND description = 'Standardized Nuclear Unit Power Plant System. Two identical Westinghouse 4-loop units: Callaway and Wolf Creek. Represented the US push for standardization.';
-- CFR-600 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'CFR-600' AND description = 'China''s fast reactor, based on BN-800 technology transfer. Two units under construction at Xiapu (Fujian).';
-- CP2 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'CP2' AND description = 'Further improved 900 MWe series. 10 units at Chinon B, Cruas, St-Laurent B. The M310 export variant went to China (Guangdong/Daya Bay) and Korea (Ulchin).';
-- MHI 2-Loop description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'MHI 2-Loop' AND description = 'Mitsubishi 2-loop PWRs for Japan. Westinghouse-derived design with Japanese seismic standards. Genkai 1/2, Takahama 1/2, Mihama 1/2/3, Tsuruga-2.';
-- MHI 3-Loop description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'MHI 3-Loop' AND description = 'Mitsubishi 3-loop design. Ikata 1/2/3, Ohi 1/2, Sendai 1/2, Tomari 1/2.';
-- MHI 4-Loop description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'MHI 4-Loop' AND description = 'Largest MHI design. Ohi 3/4, Genkai 3/4, Takahama 3/4. 4-loop arrangement.';
-- VVER-1000/412 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'VVER-1000/412' AND description = 'AES-92 design for export (India Kudankulam, China Tianwan). Improved safety systems and double containment.';
-- CE Pre-System 80 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'CE Pre-System 80' AND description = 'Combustion Engineering''s initial PWR designs with 2x4 loop arrangement. Ranges from small (Fort Calhoun, ~500 MWe) to large (Palo Verde, ~1300 MWe). Maine Yankee was unique with 3 loops.';
-- BWR/75 description contradicts the reactor filings or is plainly false: removed.
UPDATE design_series_info SET description = NULL WHERE design_series = 'BWR/75' AND description = 'Most advanced Swedish BWR. Forsmark-3, Oskarshamn-3. Named for the ~75% thermal efficiency target.';

-- ===== 2. Families and series names
INSERT INTO design_lineages (name, slug, description, origin_country, original_designer, technology_type)
  SELECT 'Siemens/KWU PHWR', 'siemens-kwu-phwr', NULL, 'Germany', 'Siemens/KWU', 'PHWR' WHERE NOT EXISTS (SELECT 1 FROM design_lineages WHERE slug = 'siemens-kwu-phwr');
-- MZFR was the only unit of series "PHWR" (Indian family); Atucha's KWU PHWR follows it (IAEA TRS-407 sec. 2.5).
UPDATE design_series_info SET design_series = 'MZFR', generation_label = NULL, lineage_id = (SELECT id FROM design_lineages WHERE slug = 'siemens-kwu-phwr') WHERE design_series = 'PHWR';
UPDATE design_series_specs SET design_series = 'MZFR' WHERE design_series = 'PHWR';
UPDATE design_series_info SET lineage_id = (SELECT id FROM design_lineages WHERE slug = 'siemens-kwu-phwr'), generation_order = 2 WHERE design_series = 'KWU PHWR' AND lineage_id = 15;
-- V-392B is a VVER-1000 (Umweltbundesamt REP-0441, 2013, p.8).
UPDATE design_series_info SET design_series = 'VVER-1000/392B', generation_label = NULL WHERE design_series = 'VVER-1200/392B';
UPDATE design_series_specs SET design_series = 'VVER-1000/392B' WHERE design_series = 'VVER-1200/392B';

-- ===== 3. Reactors refiled
-- Tianwan 5: ACPR-1000 -> M310+ (brief sec. 4 row 3)
UPDATE reactors SET design_series = 'M310+', updated_at = CURRENT_TIMESTAMP WHERE id = 106 AND design_series = 'ACPR-1000';
-- Tianwan 6: ACPR-1000 -> M310+ (brief sec. 4 row 3)
UPDATE reactors SET design_series = 'M310+', updated_at = CURRENT_TIMESTAMP WHERE id = 107 AND design_series = 'ACPR-1000';
-- HDR Großwelzheim 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 233 AND design_series = 'BWR/1';
-- Lingen 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 231 AND design_series = 'BWR/1';
-- Vak Kahl 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 228 AND design_series = 'BWR/1';
-- Bonus 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 559 AND design_series = 'BWR/1';
-- Elk River 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 590 AND design_series = 'BWR/1';
-- GE Vallecitos 1: BWR/1 -> no series (packet D2.7)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 598 AND design_series = 'BWR/1';
-- Lacrosse 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 612 AND design_series = 'BWR/1';
-- Pathfinder 1: BWR/1 -> no series (brief sec. 3 move 11)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 636 AND design_series = 'BWR/1';
-- Würgassen 1: BWR/69 -> no series (packet D2.8)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 217 AND design_series = 'BWR/69';
-- Tihange 1: CP0 -> no series (packet D2.4)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 16 AND design_series = 'CP0';
-- Chooz-A 1: CP0 -> no series (packet D2.3)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 132 AND design_series = 'CP0';
-- Fangjiashan 1: CPR-1000 -> M310+ (brief sec. 4 row 3)
UPDATE reactors SET design_series = 'M310+', updated_at = CURRENT_TIMESTAMP WHERE id = 64 AND design_series = 'CPR-1000';
-- Fangjiashan 2: CPR-1000 -> M310+ (brief sec. 4 row 3)
UPDATE reactors SET design_series = 'M310+', updated_at = CURRENT_TIMESTAMP WHERE id = 65 AND design_series = 'CPR-1000';
-- Rajasthan 7: IPHWR -> PHWR-700 (brief sec. 3 move 10)
UPDATE reactors SET design_series = 'PHWR-700', updated_at = CURRENT_TIMESTAMP WHERE id = 261 AND design_series = 'IPHWR';
-- Rajasthan 8: IPHWR -> PHWR-700 (brief sec. 3 move 10)
UPDATE reactors SET design_series = 'PHWR-700', updated_at = CURRENT_TIMESTAMP WHERE id = 262 AND design_series = 'IPHWR';
-- Tarapur 3: IPHWR -> no series (brief sec. 3 move 10)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 265 AND design_series = 'IPHWR';
-- Tarapur 4: IPHWR -> no series (brief sec. 3 move 10)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 266 AND design_series = 'IPHWR';
-- Ling Ao 1: M310+ -> M310 (packet D3.1)
UPDATE reactors SET design_series = 'M310', updated_at = CURRENT_TIMESTAMP WHERE id = 80 AND design_series = 'M310+';
-- Ling Ao 2: M310+ -> M310 (packet D3.1)
UPDATE reactors SET design_series = 'M310', updated_at = CURRENT_TIMESTAMP WHERE id = 81 AND design_series = 'M310+';
-- MZFR 1: PHWR -> MZFR (packet D2.6 (series PHWR renamed MZFR))
UPDATE reactors SET design_series = 'MZFR', updated_at = CURRENT_TIMESTAMP WHERE id = 229 AND design_series = 'PHWR';
-- Brokdorf 1: Siemens 4-Loop -> Pre-Konvoi (packet D2.5)
UPDATE reactors SET design_series = 'Pre-Konvoi', updated_at = CURRENT_TIMESTAMP WHERE id = 202 AND design_series = 'Siemens 4-Loop';
-- Grafenrheinfeld 1: Siemens 4-Loop -> Pre-Konvoi (packet D2.5)
UPDATE reactors SET design_series = 'Pre-Konvoi', updated_at = CURRENT_TIMESTAMP WHERE id = 206 AND design_series = 'Siemens 4-Loop';
-- Grohnde 1: Siemens 4-Loop -> Pre-Konvoi (packet D2.5)
UPDATE reactors SET design_series = 'Pre-Konvoi', updated_at = CURRENT_TIMESTAMP WHERE id = 203 AND design_series = 'Siemens 4-Loop';
-- Philippsburg 2: Siemens 4-Loop -> Pre-Konvoi (packet D2.5)
UPDATE reactors SET design_series = 'Pre-Konvoi', updated_at = CURRENT_TIMESTAMP WHERE id = 205 AND design_series = 'Siemens 4-Loop';
-- Rheinsberg 1: VVER-210 -> no series (packet D2.2)
UPDATE reactors SET design_series = NULL, updated_at = CURRENT_TIMESTAMP WHERE id = 220 AND design_series = 'VVER-210';
-- Kori 3: W 2-Loop -> W 3-Loop (packet D2.1)
UPDATE reactors SET design_series = 'W 3-Loop', updated_at = CURRENT_TIMESTAMP WHERE id = 427 AND design_series = 'W 2-Loop';
-- Kori 4: W 2-Loop -> W 3-Loop (packet D2.1)
UPDATE reactors SET design_series = 'W 3-Loop', updated_at = CURRENT_TIMESTAMP WHERE id = 428 AND design_series = 'W 2-Loop';
-- Callaway 1: W 4-Loop -> SNUPPS (packet D3.5)
UPDATE reactors SET design_series = 'SNUPPS', updated_at = CURRENT_TIMESTAMP WHERE id = 569 AND design_series = 'W 4-Loop';
-- Wolf Creek 1: W 4-Loop -> SNUPPS (packet D3.5)
UPDATE reactors SET design_series = 'SNUPPS', updated_at = CURRENT_TIMESTAMP WHERE id = 685 AND design_series = 'W 4-Loop';
-- Model names follow the filing for the refiled Chinese units, as in migrations 003 and 010.
-- Tianwan 5: model ACPR-1000 -> M310+
UPDATE reactors SET model_id = 162, updated_at = CURRENT_TIMESTAMP WHERE id = 106 AND model_id = 33;
-- Tianwan 6: model ACPR-1000 -> M310+
UPDATE reactors SET model_id = 162, updated_at = CURRENT_TIMESTAMP WHERE id = 107 AND model_id = 33;
-- Fangjiashan 1: model CPR-1000 -> M310+
UPDATE reactors SET model_id = 162, updated_at = CURRENT_TIMESTAMP WHERE id = 64 AND model_id = 29;
-- Fangjiashan 2: model CPR-1000 -> M310+
UPDATE reactors SET model_id = 162, updated_at = CURRENT_TIMESTAMP WHERE id = 65 AND model_id = 29;
-- Takahama 1 supplier: PRIS gives Westinghouse and Mitsubishi.
INSERT INTO suppliers (name) SELECT 'Westinghouse and Mitsubishi' WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE name = 'Westinghouse and Mitsubishi');
UPDATE reactors SET supplier_id = (SELECT id FROM suppliers WHERE name = 'Westinghouse and Mitsubishi'), updated_at = CURRENT_TIMESTAMP WHERE id = 324 AND supplier_id = 24;

-- ===== 4. Source note on the specification rows (replaces internal editing notes)
UPDATE design_series_specs SET source = 'REG design-value check, December 2026; document for each changed value in migrations/049_design_values.sql';

COMMIT;
