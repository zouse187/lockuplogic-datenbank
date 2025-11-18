-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 02_seed.sql - Beispiel- und Testdaten                            |
-- | Zweck: Schneller Systemaufbau fuer Schulung, Tests und Beispielabfragen  |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Stand: 2024-05-17                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Fuettert alle Tabellen aus 01_schema.sql mit Demo-Daten.
-- - Reihenfolge beachtet FK-Abhaengigkeiten (Personen -> Rollen -> Infrastruktur -> Fachobjekte).
-- - Am Ende COMMIT; kann beliebig erneut geladen werden, wenn vorher 00_drop.sql + 01_schema.sql liefen.

INSERT ALL
    INTO person VALUES (1001, 'Max',    'Berger',  TO_DATE('1985-03-12','YYYY-MM-DD'), 'm', 'Bahnhofstr. 12', '20095', 'Hamburg',  '01515550101', 'max.berger@demo.local')
    INTO person VALUES (1002, 'Leonie', 'Kraus',   TO_DATE('1990-07-08','YYYY-MM-DD'), 'w', 'Parkallee 8',    '20097', 'Hamburg',  '01515550102', 'leonie.kraus@demo.local')
    INTO person VALUES (1003, 'Cem',    'Aydin',   TO_DATE('1982-11-02','YYYY-MM-DD'), 'm', 'Fleetstr. 22',   '20099', 'Hamburg',  '01515550103', 'cem.aydin@demo.local')
    INTO person VALUES (1004, 'Sarah',  'Fink',    TO_DATE('1994-01-19','YYYY-MM-DD'), 'w', 'Elbchaussee 5',  '22605', 'Hamburg',  '01515550104', 'sarah.fink@demo.local')
    INTO person VALUES (1005, 'Jonas',  'Weigel',  TO_DATE('1988-09-03','YYYY-MM-DD'), 'm', 'Lindenweg 4',    '81373', 'Muenchen', '01515550105', 'jonas.weigel@demo.local')
    INTO person VALUES (2001, 'Julia',  'Steiner', TO_DATE('1979-05-30','YYYY-MM-DD'), 'w', 'Heideweg 11',    '20095', 'Hamburg',  '01515550201', 'julia.steiner@lockuplogic.local')
    INTO person VALUES (2002, 'Michael','Sommer',  TO_DATE('1974-02-16','YYYY-MM-DD'), 'm', 'Hafenring 7',    '20095', 'Hamburg',  '01515550202', 'michael.sommer@lockuplogic.local')
    INTO person VALUES (2003, 'Petra',  'Kranz',   TO_DATE('1981-08-11','YYYY-MM-DD'), 'w', 'Isarstr. 12',    '80333', 'Muenchen', '01515550203', 'petra.kranz@lockuplogic.local')
    INTO person VALUES (3001, 'Anna',   'Berger',  TO_DATE('1960-10-22','YYYY-MM-DD'), 'w', 'Hauptstr. 44',   '21073', 'Hamburg',  '01515550301', 'anna.berger@friends.local')
    INTO person VALUES (3002, 'Tobias', 'Reimann', TO_DATE('1987-12-05','YYYY-MM-DD'), 'm', 'Seestr. 9',      '80339', 'Muenchen', '01515550302', 'tobias.reimann@friends.local')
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
SELECT 1 FROM dual;

INSERT ALL
    INTO besucher VALUES (701, 3001, TO_DATE('2024-02-01','YYYY-MM-DD'), 'Mutter von Gefangener 501')
    INTO besucher VALUES (702, 3002, TO_DATE('2024-03-10','YYYY-MM-DD'), 'Freund von Gefangener 505')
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

COMMIT;
