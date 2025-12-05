-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 02_seeds_fiktive_daten.sql - Beispiel- und Testdaten              |
-- | Zweck: Schneller Systemaufbau fuer Schulung, Tests und Beispielabfragen  |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Erstellt am: 2024-05-17                                                 |
-- | Stand: 2025-12-05                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Fuettert alle Tabellen aus 01_schema_definition_schemadefinition.sql mit Demo-Daten.
-- - Reihenfolge beachtet FK-Abhaengigkeiten (Personen -> Rollen -> Infrastruktur -> Fachobjekte).
-- - Am Ende COMMIT; kann beliebig erneut geladen werden, wenn vorher 00_drop_rueckbau.sql + 01_schema_definition_schemadefinition.sql liefen.

SET DEFINE OFF;

INSERT ALL
    INTO person VALUES (1001, 'Max',    'Berger',  TO_DATE('1985-03-12','YYYY-MM-DD'), 'm', 'Bahnhofstr. 12', '20095', 'Hamburg',  '01515550101', 'max.berger@demo.local')
    INTO person VALUES (1002, 'Leonie', 'Kraus',   TO_DATE('1990-07-08','YYYY-MM-DD'), 'w', 'Parkallee 8',    '20097', 'Hamburg',  '01515550102', 'leonie.kraus@demo.local')
    INTO person VALUES (1003, 'Cem',    'Aydin',   TO_DATE('1982-11-02','YYYY-MM-DD'), 'm', 'Fleetstr. 22',   '20099', 'Hamburg',  '01515550103', 'cem.aydin@demo.local')
    INTO person VALUES (1004, 'Sarah',  'Fink',    TO_DATE('1994-01-19','YYYY-MM-DD'), 'w', 'Elbchaussee 5',  '22605', 'Hamburg',  '01515550104', 'sarah.fink@demo.local')
    INTO person VALUES (1005, 'Jonas',  'Weigel',  TO_DATE('1988-09-03','YYYY-MM-DD'), 'm', 'Lindenweg 4',    '81373', 'Muenchen', '01515550105', 'jonas.weigel@demo.local')
    INTO person VALUES (2001, 'Julia',  'Steiner', TO_DATE('1979-05-30','YYYY-MM-DD'), 'w', 'Heideweg 11',    '20095', 'Hamburg',  '01515550201', 'julia.steiner@lockuplogic.local')
    INTO person VALUES (2002, 'Michael','Sommer',  TO_DATE('1974-02-16','YYYY-MM-DD'), 'm', 'Hafenring 7',    '20095', 'Hamburg',  '01515550202', 'michael.sommer@lockuplogic.local')
    INTO person VALUES (2003, 'Petra',  'Kranz',   TO_DATE('1981-08-11','YYYY-MM-DD'), 'w', 'Isarstr. 12',    '80333', 'Muenchen', '01515550203', 'petra.kranz@lockuplogic.local')
    INTO person VALUES (2004, 'Nina',   'Keller',  TO_DATE('1987-04-18','YYYY-MM-DD'), 'w', 'Theresienstr. 33','80333', 'Muenchen', '01515550204', 'nina.keller@lockuplogic.local')
    INTO person VALUES (3001, 'Anna',   'Berger',  TO_DATE('1960-10-22','YYYY-MM-DD'), 'w', 'Hauptstr. 44',   '21073', 'Hamburg',  '01515550301', 'anna.berger@friends.local')
    INTO person VALUES (3002, 'Tobias', 'Reimann', TO_DATE('1987-12-05','YYYY-MM-DD'), 'm', 'Seestr. 9',      '80339', 'Muenchen', '01515550302', 'tobias.reimann@friends.local')
    INTO person VALUES (3003, 'Felix',  'Hartmann',TO_DATE('1976-09-14','YYYY-MM-DD'), 'm', 'Kanzleistr. 5',  '20099', 'Hamburg',  '01515550303', 'felix.hartmann@kanzlei-hh.local')
    INTO person VALUES (3004, 'Mara',   'Vogel',   TO_DATE('1983-12-22','YYYY-MM-DD'), 'w', 'Rechtshof 3',    '80335', 'Muenchen', '01515550304', 'mara.vogel@kanzlei-muc.local')
SELECT 1 FROM dual;

INSERT ALL
    INTO standort VALUES (1, 'JVA Nord', 'Hanseallee 1', '20095', 'Hamburg')
    INTO standort VALUES (2, 'JVA Sued', 'Isarweg 5',    '80331', 'Muenchen')
SELECT 1 FROM dual;

INSERT ALL
    INTO gefangener VALUES (501, 1001, TO_DATE('2023-09-01','YYYY-MM-DD'), NULL, 'Hoch',    'inhaftiert')
    INTO gefangener VALUES (502, 1002, TO_DATE('2024-02-15','YYYY-MM-DD'), NULL, 'Mittel',  'inhaftiert')
    INTO gefangener VALUES (503, 1003, TO_DATE('2024-01-10','YYYY-MM-DD'), NULL, 'Niedrig', 'inhaftiert')
    INTO gefangener VALUES (504, 1004, TO_DATE('2023-11-05','YYYY-MM-DD'), NULL, 'Mittel',  'inhaftiert')
    INTO gefangener VALUES (505, 1005, TO_DATE('2024-03-22','YYYY-MM-DD'), NULL, 'Niedrig', 'inhaftiert')
SELECT 1 FROM dual;

INSERT ALL
    INTO angestellter VALUES (601, 2001, 'Aufseherin',     'Sicherheit',       TO_DATE('2012-04-01','YYYY-MM-DD'), 1)
    INTO angestellter VALUES (602, 2002, 'Sozialarbeiter', 'Resozialisierung', TO_DATE('2015-09-15','YYYY-MM-DD'), 1)
    INTO angestellter VALUES (603, 2003, 'Sicherheitschef','Leitung',          TO_DATE('2010-02-10','YYYY-MM-DD'), 2)
    INTO angestellter VALUES (604, 2004, 'Psychologin',    'Therapie',         TO_DATE('2018-03-01','YYYY-MM-DD'), 2)
SELECT 1 FROM dual;

INSERT ALL
    INTO besucher VALUES (701, 3001, TO_DATE('2024-02-01','YYYY-MM-DD'), 'Mutter von Gefangener 501')
    INTO besucher VALUES (702, 3002, TO_DATE('2024-03-10','YYYY-MM-DD'), 'Freund von Gefangener 505')
    INTO besucher VALUES (703, 3003, TO_DATE('2023-12-12','YYYY-MM-DD'), 'Pflichtverteidiger von Gefangener 501')
    INTO besucher VALUES (704, 3004, TO_DATE('2024-01-22','YYYY-MM-DD'), 'Wahlverteidigerin, Schwerpunkt Strafrecht')
SELECT 1 FROM dual;

-- Schulbildung je Person
INSERT ALL
    INTO schulbildung VALUES (7301, 1001, 'Realschule', 'Stadtteilschule Altona', 'Hamburg', 2001, 'Mittlerer Abschluss vor Lehre')
    INTO schulbildung VALUES (7302, 1002, 'Abitur', 'Gymnasium Innenstadt', 'Hamburg', 2009, NULL)
    INTO schulbildung VALUES (7303, 1003, 'kein Abschluss', 'Berufsvorbereitung Mitte', 'Hamburg', NULL, 'Abgebrochen in Klasse 9')
    INTO schulbildung VALUES (7304, 1005, 'Hauptschule', 'Schule an der Wuerm', 'Muenchen', 2004, NULL)
    INTO schulbildung VALUES (7305, 2002, 'Abitur', 'Gymnasium Nord', 'Hamburg', 1994, NULL)
    INTO schulbildung VALUES (7306, 2004, 'Abitur', 'Maria-Ward-Schule', 'Muenchen', 2005, 'Schwerpunkt Paedagogik')
SELECT 1 FROM dual;

-- Berufsausbildungen / Studien
INSERT ALL
    INTO ausbildung VALUES (7401, 1001, 'Elektriker-Lehre', 'Elektro Berger', 'Hamburg', TO_DATE('2002-08-01','YYYY-MM-DD'), TO_DATE('2003-05-31','YYYY-MM-DD'), 'abgebrochen', 'Nach Verurteilung abgebrochen')
    INTO ausbildung VALUES (7402, 1002, 'Kauffrau im Einzelhandel', 'Nordkauf GmbH', 'Hamburg', TO_DATE('2010-08-01','YYYY-MM-DD'), TO_DATE('2013-07-31','YYYY-MM-DD'), 'bestanden', NULL)
    INTO ausbildung VALUES (7403, 1005, 'Anlagenmechaniker SHK', 'Werkhof Sued', 'Muenchen', TO_DATE('2006-09-01','YYYY-MM-DD'), TO_DATE('2009-08-31','YYYY-MM-DD'), 'bestanden', NULL)
    INTO ausbildung VALUES (7404, 2001, 'Justizvollzugsdienst', 'JVA Nord Akademie', 'Hamburg', TO_DATE('2009-04-01','YYYY-MM-DD'), TO_DATE('2011-03-31','YYYY-MM-DD'), 'bestanden', 'Dienstpruefung bestanden')
    INTO ausbildung VALUES (7405, 2002, 'Sozialarbeit B.A.', 'HAW Hamburg', 'Hamburg', TO_DATE('1996-10-01','YYYY-MM-DD'), TO_DATE('2000-09-30','YYYY-MM-DD'), 'bestanden', NULL)
    INTO ausbildung VALUES (7406, 2004, 'Psychologie M.Sc.', 'LMU Muenchen', 'Muenchen', TO_DATE('2006-10-01','YYYY-MM-DD'), TO_DATE('2012-09-30','YYYY-MM-DD'), 'bestanden', 'Forensische Psychologie')
SELECT 1 FROM dual;

INSERT ALL
    INTO gebaeude VALUES (10, 1, 'Nordblock A', 'Hochsicherheitsblock')
    INTO gebaeude VALUES (11, 1, 'Werkhof 1',   'Werkhalle')
    INTO gebaeude VALUES (20, 2, 'Ostfluegel',  'Regelvollzug')
SELECT 1 FROM dual;

INSERT ALL
    INTO raum VALUES (100, 10, 'A-101',  'Zelle')
    INTO raum VALUES (101, 10, 'A-102',  'Zelle')
    INTO raum VALUES (102, 10, 'A-201',  'Zelle')
    INTO raum VALUES (103, 10, 'A-202',  'Zelle')
    INTO raum VALUES (110, 11, 'W-01',   'Arbeitsraum')
    INTO raum VALUES (111, 11, 'W-02',   'Arbeitsraum')
    INTO raum VALUES (120, 11, 'BES-01', 'Besuchsraum')
    INTO raum VALUES (121, 11, 'BES-02', 'Besuchsraum')
    INTO raum VALUES (122, 11, 'BIB-01', 'Arbeitsraum')
    INTO raum VALUES (130, 20, 'B-101',  'Zelle')
    INTO raum VALUES (131, 20, 'B-102',  'Zelle')
SELECT 1 FROM dual;

INSERT ALL
    INTO zelle VALUES (1000, 100, 2, 'Hoch')
    INTO zelle VALUES (1001, 101, 1, 'Hoch')
    INTO zelle VALUES (1002, 102, 2, 'Mittel')
    INTO zelle VALUES (1003, 103, 1, 'Mittel')
    INTO zelle VALUES (1004, 130, 2, 'Mittel')
    INTO zelle VALUES (1005, 131, 1, 'Niedrig')
SELECT 1 FROM dual;

INSERT ALL
    INTO belegung VALUES (9001, 501, 1000, TO_DATE('2023-09-01','YYYY-MM-DD'), NULL)
    INTO belegung VALUES (9002, 502, 1001, TO_DATE('2024-02-15','YYYY-MM-DD'), NULL)
    INTO belegung VALUES (9003, 503, 1002, TO_DATE('2024-01-10','YYYY-MM-DD'), TO_DATE('2024-06-30','YYYY-MM-DD'))
    INTO belegung VALUES (9004, 503, 1003, TO_DATE('2024-07-01','YYYY-MM-DD'), NULL)
    INTO belegung VALUES (9005, 504, 1004, TO_DATE('2023-11-05','YYYY-MM-DD'), NULL)
    INTO belegung VALUES (9006, 505, 1005, TO_DATE('2024-03-22','YYYY-MM-DD'), NULL)
SELECT 1 FROM dual;

INSERT ALL
    INTO beschaeftigung VALUES (8001, 'Kuechenhilfe',      'Vorbereitung der Mahlzeiten im Werkhof', 110)
    INTO beschaeftigung VALUES (8002, 'Schreinerei',       'Holzarbeiten fuer interne Auftraege',    111)
    INTO beschaeftigung VALUES (8003, 'Bibliotheksdienst', 'Ausgabe und Pflege von Medien',          122)
SELECT 1 FROM dual;

INSERT ALL
    INTO gefangener_beschaeftigung VALUES (8501, 501, 8001, TO_DATE('2024-01-10','YYYY-MM-DD'), NULL)
    INTO gefangener_beschaeftigung VALUES (8502, 503, 8002, TO_DATE('2024-02-01','YYYY-MM-DD'), TO_DATE('2024-06-30','YYYY-MM-DD'))
    INTO gefangener_beschaeftigung VALUES (8503, 504, 8002, TO_DATE('2024-07-01','YYYY-MM-DD'), NULL)
    INTO gefangener_beschaeftigung VALUES (8504, 505, 8003, TO_DATE('2024-04-01','YYYY-MM-DD'), NULL)
SELECT 1 FROM dual;

INSERT ALL
    INTO risikokat VALUES (301, 'LOW',  'Niedriges Risiko',  'Keine Hinweise auf Flucht- oder Gewaltbereitschaft')
    INTO risikokat VALUES (302, 'MED',  'Mittleres Risiko',  'Verlegungen nur mit Begleitung')
    INTO risikokat VALUES (303, 'HIGH', 'Hohes Risiko',      'Maximale Sicherheitsanforderungen')
SELECT 1 FROM dual;

INSERT ALL
    INTO gefangener_risiko VALUES (8801, 501, 302, TO_DATE('2023-09-01','YYYY-MM-DD'), NULL)
    INTO gefangener_risiko VALUES (8802, 502, 303, TO_DATE('2024-02-15','YYYY-MM-DD'), NULL)
    INTO gefangener_risiko VALUES (8803, 503, 301, TO_DATE('2024-01-10','YYYY-MM-DD'), NULL)
    INTO gefangener_risiko VALUES (8804, 504, 302, TO_DATE('2023-11-05','YYYY-MM-DD'), NULL)
    INTO gefangener_risiko VALUES (8805, 505, 301, TO_DATE('2024-03-22','YYYY-MM-DD'), NULL)
SELECT 1 FROM dual;

INSERT ALL
    INTO besuch VALUES (9201, 501, 701, 120, TO_DATE('2024-06-25','YYYY-MM-DD'), 'Monatlicher Familienbesuch')
    INTO besuch VALUES (9202, 502, 702, 121, TO_DATE('2024-07-02','YYYY-MM-DD'), 'Freundschaftsbesuch')
    INTO besuch VALUES (9203, 504, 701, 120, TO_DATE('2024-08-10','YYYY-MM-DD'), 'Begleiteter Besuch')
SELECT 1 FROM dual;

-- Deliktkatalog
INSERT ALL
    INTO delikt VALUES (7601, '211 StGB', 'Mord', 'Vorsaetzliche Toetung', 360)
    INTO delikt VALUES (7602, '249 StGB', 'Raub', 'Schwerer Raub mit Waffen', 180)
    INTO delikt VALUES (7603, '223 StGB', 'Koerperverletzung', 'Einfache Koerperverletzung', 60)
    INTO delikt VALUES (7604, '29 BtMG',  'Drogenhandel', 'Handel mit Betaeubungsmitteln', 120)
    INTO delikt VALUES (7605, '129 StGB', 'Kriminelle Vereinigung', 'Mitgliedschaft in Bande', 120)
SELECT 1 FROM dual;

-- Verurteilungen je Gefangener
INSERT ALL
    INTO verurteilung VALUES (7701, 501, 7602, TO_DATE('2023-05-10','YYYY-MM-DD'), 48,  TO_DATE('2027-05-09','YYYY-MM-DD'), 'N', 'LG Hamburg', 'LG-HH 2023/145')
    INTO verurteilung VALUES (7702, 501, 7603, TO_DATE('2022-03-14','YYYY-MM-DD'), 12,  TO_DATE('2023-03-13','YYYY-MM-DD'), 'J', 'AG Hamburg', 'AG-HH 2022/311')
    INTO verurteilung VALUES (7703, 502, 7601, TO_DATE('2024-02-01','YYYY-MM-DD'), 180, TO_DATE('2039-02-01','YYYY-MM-DD'), 'N', 'LG Hamburg', 'LG-HH 2024/021')
    INTO verurteilung VALUES (7704, 503, 7603, TO_DATE('2023-11-20','YYYY-MM-DD'), 24,  TO_DATE('2025-11-19','YYYY-MM-DD'), 'J', 'LG Hamburg', 'LG-HH 2023/559')
    INTO verurteilung VALUES (7705, 504, 7605, TO_DATE('2023-09-18','YYYY-MM-DD'), 72,  TO_DATE('2029-09-17','YYYY-MM-DD'), 'N', 'LG Muenchen', 'LG-MUC 2023/099')
    INTO verurteilung VALUES (7706, 505, 7604, TO_DATE('2024-03-10','YYYY-MM-DD'), 36,  TO_DATE('2027-03-09','YYYY-MM-DD'), 'N', 'LG Muenchen', 'LG-MUC 2024/204')
SELECT 1 FROM dual;

-- Disziplinarmassnahmen
INSERT ALL
    INTO disziplinmassnahme VALUES (7801, 501, 603, 120, TO_DATE('2024-04-12','YYYY-MM-DD'), 'Verwarnung', NULL, 'Lauter Streit im Besuchsraum')
    INTO disziplinmassnahme VALUES (7802, 502, 601, 100, TO_DATE('2024-05-01','YYYY-MM-DD'), 'Privilegienentzug', NULL, 'Ruecknahme von Freigangspunkten')
    INTO disziplinmassnahme VALUES (7803, 503, 602, 103, TO_DATE('2024-02-05','YYYY-MM-DD'), 'Arrest', 3, 'Arbeitsverweigerung in der Schreinerei')
    INTO disziplinmassnahme VALUES (7804, 504, 604, 121, TO_DATE('2024-06-18','YYYY-MM-DD'), 'Besuchseinschraenkung', 7, 'Unangekuendigter Telefonkontakt')
    INTO disziplinmassnahme VALUES (7805, 505, 601, 111, TO_DATE('2024-05-02','YYYY-MM-DD'), 'Sicherheitsstufe erhoeht', NULL, 'Schmuggelversuch vereitelt')
SELECT 1 FROM dual;

-- Anwaelte (Subtyp Besucher)
INSERT ALL
    INTO anwalt VALUES (8001, 703, 'Hartmann & Partner', 'Strafrecht', 'HH-22771', '040-555-3322', 'kanzlei@hartmann-partner.local')
    INTO anwalt VALUES (8002, 704, 'Kanzlei Vogel & Roth', 'Strafrecht', 'MUC-88442', '089-6622-8811', 'kontakt@vogel-roth.local')
SELECT 1 FROM dual;

-- Mandatsbeziehungen
INSERT ALL
    INTO gefangener_anwalt VALUES (8051, 501, 8001, TO_DATE('2023-09-15','YYYY-MM-DD'), NULL, 'Pflichtverteidiger', 'Hauptverfahren und Revision')
    INTO gefangener_anwalt VALUES (8052, 502, 8002, TO_DATE('2024-02-20','YYYY-MM-DD'), NULL, 'Wahlverteidiger', 'Berufungsverfahren')
    INTO gefangener_anwalt VALUES (8053, 504, 8002, TO_DATE('2024-01-05','YYYY-MM-DD'), TO_DATE('2024-06-30','YYYY-MM-DD'), 'Wahlverteidiger', 'Mandat fuer Disziplinarsachen beendet')
    INTO gefangener_anwalt VALUES (8054, 503, 8001, TO_DATE('2024-03-01','YYYY-MM-DD'), NULL, 'Notanwalt', 'Zwischenfall bei Arbeitszuweisung')
SELECT 1 FROM dual;

-- Therapieangebote
INSERT ALL
    INTO therapieart VALUES (8101, 'Anti-Gewalt-Training', 'Gruppe', 90, 'Deeskalation und Rollenspiele')
    INTO therapieart VALUES (8102, 'Suchttherapie', 'Medizinisch', 60, 'Rueckfallpraevention und Medikamentenplan')
    INTO therapieart VALUES (8103, 'Resozialisierungscoaching', 'Einzel', 45, 'Alltagsplanung und Bewerbungen')
SELECT 1 FROM dual;

-- Therapiesitzungen
INSERT ALL
    INTO therapie VALUES (8151, 501, 8101, TO_DATE('2024-05-12','YYYY-MM-DD'), 90, 602, 122, 'durchgefuehrt', 'Aktive Teilnahme, keine Zwischenfaelle')
    INTO therapie VALUES (8152, 502, 8102, TO_DATE('2024-06-02','YYYY-MM-DD'), 75, 604, 111, 'durchgefuehrt', 'Dosisplan angepasst')
    INTO therapie VALUES (8153, 503, 8103, TO_DATE('2024-07-05','YYYY-MM-DD'), NULL, 604, 120, 'geplant', 'Einzelcoaching vor Entlassungsvorbereitung')
    INTO therapie VALUES (8154, 504, 8102, TO_DATE('2024-05-28','YYYY-MM-DD'), 40, 602, 110, 'abgebrochen', 'Sitzung wegen Aggression vorzeitig beendet')
    INTO therapie VALUES (8155, 505, 8101, TO_DATE('2024-07-20','YYYY-MM-DD'), 90, NULL, 121, 'geplant', 'Gruppenstart angekuendigt')
SELECT 1 FROM dual;

-- Lieferanten
INSERT ALL
    INTO lieferant VALUES (8201, 'NordFood GmbH', 'Lebensmittel', 'Hafengasse 12', '20095', 'Hamburg', '040-220044', 'kontakt@nordfood.local', 'aktiv')
    INTO lieferant VALUES (8202, 'CleanWear AG', 'Kleidung', 'Textilring 7', '20097', 'Hamburg', '040-330055', 'service@cleanwear.local', 'aktiv')
    INTO lieferant VALUES (8203, 'MediCare Services', 'Medikamente', 'Sanitaetsweg 3', '80331', 'Muenchen', '089-440022', 'vertrieb@medicare.local', 'aktiv')
SELECT 1 FROM dual;

-- Artikelkatalog
INSERT ALL
    INTO artikel VALUES (8301, 'Vollkornbrot', 'Nahrung', 'kg', 'Frische Brote fuer Kantine')
    INTO artikel VALUES (8302, 'Arbeitsoverall', 'Kleidung', 'Stueck', 'Schutzkleidung fuer Werkhof')
    INTO artikel VALUES (8303, 'Desinfektionsmittel', 'Hygiene', 'Liter', 'Grundbedarf Sanitaet')
    INTO artikel VALUES (8304, 'Therapiekartenset', 'Sonstiges', 'Paket', 'Material fuer Gruppensitzungen')
SELECT 1 FROM dual;

-- Lieferungen
INSERT ALL
    INTO lieferung VALUES (8401, 8201, 1, TO_DATE('2024-07-15','YYYY-MM-DD'), 'geliefert', 'Wochenlieferung frische Ware')
    INTO lieferung VALUES (8402, 8202, 1, TO_DATE('2024-07-18','YYYY-MM-DD'), 'geplant', 'Neue Arbeitskleidung Werkhof')
    INTO lieferung VALUES (8403, 8203, 2, TO_DATE('2024-07-10','YYYY-MM-DD'), 'geliefert', 'Medikamentenpaket Sanitaet')
    INTO lieferung VALUES (8404, 8201, 2, TO_DATE('2024-06-28','YYYY-MM-DD'), 'storniert', 'Lieferung kurzfristig abbestellt')
SELECT 1 FROM dual;

-- Lieferpositionen
INSERT ALL
    INTO lieferposition VALUES (8451, 8401, 8301, 120.50, 2.50, 'Brot und Getreideprodukte')
    INTO lieferposition VALUES (8452, 8401, 8303, 30, 12.00, 'Hygienepaket fuer Kueche')
    INTO lieferposition VALUES (8453, 8402, 8302, 45, 35.00, 'Groessenmix fuer Werkhof-Teams')
    INTO lieferposition VALUES (8454, 8403, 8303, 60, 9.80, 'Desinfektion fuer alle Stationen')
    INTO lieferposition VALUES (8455, 8403, 8304, 4, 150.00, 'Material fuer Gruppenraum')
    INTO lieferposition VALUES (8456, 8404, 8301, 80, 2.40, 'Stornierte Lieferung Brot')
SELECT 1 FROM dual;

COMMIT;

SET DEFINE ON;


-- ByPh4ntomic/LeonardoParrino


