 -- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 04_queries_abfragen.sql - Beispielabfragen                       |
-- | Script: 04_queries_abfragen.sql - Sample queries                         |
-- | Grundlage: 01_schema_definition_schemadefinition.sql + 03_views_ansichten.sql             |
-- | Based on: 01_schema_definition_schemadefinition.sql + 03_views_ansichten.sql              |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Erstellt am: 2024-05-17                                                 |
-- | Stand: 2025-12-05                                                        |
-- | Stand: 2025-12-05                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Beispielabfragen fuer Alltag: aktuelle Gefangene/Standorte, kritische Zellen,
--   Gefangene ohne Job, Risikoportfolio, Besuchskalender, Historien, Mitarbeiter,
--   Plausibilitaetscheck fuer unbelegte Zellen.
-- - Alle SELECT-only, keine Commits noetig.
-- In short (EN):
-- - Sample queries for daily use: current inmates/locations, critical cells,
--   inmates without jobs, risk portfolio, visit calendar, histories, staff,
--   sanity check for unassigned cells.
-- - All SELECT-only, no commits needed.

-- Hinweis: Ausgabeformat (beta) nur fuer Bildschirm; Ausdruck/Speichern kann noch abgehackt sein.
-- Note: Output formatting (beta) for screen; print/save may still truncate.
SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 150;
SET PAGESIZE 50000;
SET NEWPAGE 0;
SET TRIMSPOOL ON;
SET TRIMOUT ON;
SET TAB OFF;
SET COLSEP ' | ';

COLUMN gefangener_id   FORMAT 999999;
COLUMN verurteilung_id FORMAT 999999;
COLUMN person_id       FORMAT 999999;
COLUMN besuch_id       FORMAT 999999;
COLUMN lieferung_id    FORMAT 999999;
COLUMN lieferant_id    FORMAT 999999;
COLUMN anwalt_id       FORMAT 999999;

COLUMN vorname         FORMAT A18;
COLUMN nachname        FORMAT A18;
COLUMN gefangener      FORMAT A24;
COLUMN gefangener_name FORMAT A24;
COLUMN mitarbeiter     FORMAT A26;
COLUMN anwalt          FORMAT A26;

COLUMN standort        FORMAT A12;
COLUMN gebaeude        FORMAT A14;
COLUMN raumnr          FORMAT A10;
COLUMN sicherheitsstufe FORMAT A10;
COLUMN risiko          FORMAT A10;
COLUMN code            FORMAT A6;
COLUMN bezeichnung     FORMAT A24;
COLUMN delikt          FORMAT A24;
COLUMN delikt_code     FORMAT A10;
COLUMN status          FORMAT A12;
COLUMN profil          FORMAT A80;
COLUMN therapieart     FORMAT A20;
COLUMN therapie_kategorie FORMAT A12;
COLUMN lieferant       FORMAT A22;
COLUMN artikel         FORMAT A22;
-- Hinweis Ende Ausgabeformat (beta): Bei Ausdruck/Speichern ggf. noch unvollstaendig.
-- End of output formatting (beta): printing/export might still be incomplete.

PROMPT ==== Abfrage 1: Aktuell belegte Gefangene mit Standort ====
PROMPT ==== Query 1: Currently housed inmates with location path ====
SELECT *
FROM vw_gefangener_aktuell
WHERE zelle_id IS NOT NULL
ORDER BY standort, gebaeude, raumnr;
-- Ergebnis: Alle aktuell belegten Gefangenen mit Standortpfad (Standort/Gebaeude/Raum/Zelle).

PROMPT ==== Abfrage 2: Zellen mit kritischer Auslastung (>90%) ====
PROMPT ==== Query 2: Cells with critical utilization (>90%) ====
SELECT *
FROM vw_zellen_auslastung
WHERE max_belegung > 0
  AND auslastungsgrad > 0.9
ORDER BY freie_plaetze;
-- Ergebnis: Zellen, die zu >90% belegt sind, inkl. freie Plaetze und Auslastungsgrad.

PROMPT ==== Abfrage 3: Gefangene ohne aktuelle Beschaeftigung ====
PROMPT ==== Query 3: Inmates without current occupation ====
SELECT g.gefangener_id,
       p.vorname,
       p.nachname,
       g.akt_status
FROM gefangener g
JOIN person p
  ON p.person_id = g.person_id
LEFT JOIN vw_gefangener_beschaeftigung gb
  ON gb.gefangener_id = g.gefangener_id
WHERE gb.gefangener_id IS NULL
ORDER BY g.gefangener_id;
-- Ergebnis: Liste aller Gefangenen ohne aktive Beschaeftigung.

PROMPT ==== Abfrage 4: Risikoportfolio nach Standort ====
PROMPT ==== Query 4: Risk portfolio by site ====
SELECT va.standort,
       vr.code,
       vr.bezeichnung,
       COUNT(*) AS anzahl_gefangene
FROM vw_gefangener_aktuell va
JOIN vw_gefangener_risiko vr
  ON vr.gefangener_id = va.gefangener_id
GROUP BY va.standort, vr.code, vr.bezeichnung
ORDER BY va.standort, vr.code;
-- Ergebnis: Anzahl Gefangener je Risikocode pro Standort.

PROMPT ==== Abfrage 5: Besuchskalender der kommenden 14 Tage ====
PROMPT ==== Query 5: Visit calendar for the next 14 days ====
SELECT *
FROM vw_besuche
WHERE besuchsdatum BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 14
ORDER BY besuchsdatum;
-- Ergebnis: Alle Besuche in den kommenden 14 Tagen mit Gefangenen- und Besucherinfos.

PROMPT ==== Abfrage 6: Historie eines Gefangenen (Belegung und Jobs) ====
PROMPT ==== Query 6: Inmate history (cells and jobs) ====
VARIABLE gef_id NUMBER;
BEGIN
    :gef_id := 501; -- andere ID bei Bedarf setzen
END;
/

PROMPT -- Zellenhistorie
PROMPT -- Cell history
SELECT b.gefangener_id,
       b.zelle_id,
       b.von_datum,
       b.bis_datum
FROM belegung b
WHERE b.gefangener_id = :gef_id
ORDER BY von_datum;

PROMPT -- Beschaeftigungs-Historie
PROMPT -- Job history
SELECT gb.gefangener_id,
       gb.beschaeftigung_id,
       gb.von_datum,
       gb.bis_datum
FROM gefangener_beschaeftigung gb
WHERE gb.gefangener_id = :gef_id
ORDER BY von_datum;
-- Ergebnis: Historie der Beschaeftigungen fuer den angegebenen Gefangenen.

PROMPT ==== Abfrage 7: Mitarbeiter mit zugeordneten Standorten ====
PROMPT ==== Query 7: Employees with assigned locations ====
SELECT a.angestellter_id,
       p.vorname || ' ' || p.nachname AS mitarbeiter,
       a.rolle,
       a.abteilung,
       s.name AS hauptstandort
FROM angestellter a
JOIN person p
  ON p.person_id = a.person_id
LEFT JOIN standort s
  ON s.standort_id = a.standort_id
ORDER BY a.angestellter_id;
-- Ergebnis: Mitarbeiter mit Name, Rolle, Abteilung und Hauptstandort.

PROMPT ==== Abfrage 8: Plausibilitaetscheck - Zellen ohne belegung aber max > 0 ====
PROMPT ==== Query 8: Sanity check - cells unassigned but max > 0 ====
SELECT z.zelle_id,
       z.max_belegung,
       r.raumnr,
       s.name AS standort
FROM zelle z
JOIN raum r ON r.raum_id = z.raum_id
JOIN gebaeude g ON g.gebaeude_id = r.gebaeude_id
JOIN standort s ON s.standort_id = g.standort_id
LEFT JOIN belegung b
  ON b.zelle_id = z.zelle_id
 AND b.bis_datum IS NULL
WHERE b.zelle_id IS NULL
ORDER BY s.name, r.raumnr;
-- Ergebnis: Zellen mit Kapazitaet > 0, die aktuell nicht belegt sind.

PROMPT ==== Abfrage 9: Verurteilungen und Restlaufzeit je Gefangener ====
PROMPT ==== Query 9: Convictions and remaining sentence per inmate ====
SELECT gefangener_id,
       vorname || ' ' || nachname AS gefangener,
       delikt_code,
       delikt,
       urteil_datum,
       strafdauer_monate,
       strafende_berechnet,
       resttage_bis_strafende,
       bewaehrung_flag
FROM vw_gefangener_strafen
ORDER BY resttage_bis_strafende NULLS LAST, strafdauer_monate DESC;
-- Ergebnis: Alle Verurteilungen inkl. Delikt, Dauer und verbleibender Restlaufzeit.

PROMPT ==== Abfrage 10: Disziplinarmassnahmen der letzten 180 Tage ====
PROMPT ==== Query 10: Disciplinary actions of last 180 days ====
SELECT gefangener_id,
       gefangener_name,
       COUNT(*) AS anzahl_massnahmen,
       LISTAGG(typ || ' (' || TO_CHAR(datum, 'YYYY-MM-DD') || ')', '; ')
           WITHIN GROUP (ORDER BY datum DESC) AS details
FROM vw_gefangener_disziplin
WHERE datum >= TRUNC(SYSDATE) - 180
GROUP BY gefangener_id, gefangener_name
ORDER BY anzahl_massnahmen DESC, gefangener_id;
-- Ergebnis: Uebersicht, wie viele Disziplinarmaassnahmen ein Gefangener in den letzten 180 Tagen hatte.

PROMPT ==== Abfrage 11: Bildungsprofil je Person ====
PROMPT ==== Query 11: Education profile per person ====
SELECT person_id,
       vorname || ' ' || nachname AS name,
       LISTAGG(kategorie || ': ' || NVL(station, 'ohne Station') || ' [' || abschluss || ']',
               ' | ')
           WITHIN GROUP (ORDER BY kategorie, station) AS profil
FROM vw_person_bildung
GROUP BY person_id, vorname, nachname
ORDER BY name;
-- Ergebnis: Verdichtetes Bildungsprofil (Schule + Ausbildung) je Person.

PROMPT ==== Abfrage 12: Lieferwerte pro Standort und Lieferant ====
PROMPT ==== Query 12: Delivery amounts per site and supplier ====
WITH lieferbasis AS (
    SELECT l.*,
           ROW_NUMBER() OVER (PARTITION BY lieferung_id ORDER BY lieferposition_id) AS rn
    FROM vw_lieferungen_uebersicht l
)
SELECT standort,
       lieferant,
       status,
       COUNT(DISTINCT lieferung_id) AS lieferungen,
       SUM(positionswert) AS positionswert_summe,
       SUM(CASE WHEN rn = 1 THEN gesamtwert_lieferung END) AS lieferwert_summe
FROM lieferbasis
GROUP BY standort, lieferant, status
ORDER BY standort, lieferant, status;
-- Ergebnis: Lieferungen mit Wertausweis pro Standort/Lieferant/Status (ohne doppelte Summen pro Lieferung).

PROMPT ==== Abfrage 13: Therapieplan kommende 30 Tage ====
PROMPT ==== Query 13: Therapy schedule next 30 days ====
SELECT gefangener_id,
       gefangener_name,
       therapieart,
       therapie_kategorie,
       datum,
       status,
       therapeut,
       raumnr,
       standort
FROM vw_gefangener_therapie
WHERE datum BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 30
ORDER BY datum, gefangener_name;
-- Ergebnis: Anstehende Therapietermine inklusive Raum und Therapeut.

PROMPT ==== Abfrage 14: Mandate je Anwalt ====
PROMPT ==== Query 14: Mandates per lawyer ====
SELECT ga.anwalt_id,
       pers.vorname || ' ' || pers.nachname AS anwalt,
       a.kanzlei_name,
       COUNT(*) AS mandatsanzahl,
       COUNT(CASE WHEN ga.mandat_bis IS NULL OR ga.mandat_bis >= TRUNC(SYSDATE) THEN 1 END) AS aktive_mandate
FROM gefangener_anwalt ga
JOIN anwalt a
  ON a.anwalt_id = ga.anwalt_id
JOIN besucher b
  ON b.besucher_id = a.besucher_id
JOIN person pers
  ON pers.person_id = b.person_id
GROUP BY ga.anwalt_id, pers.vorname, pers.nachname, a.kanzlei_name
ORDER BY mandatsanzahl DESC, anwalt;
-- Ergebnis: Mandatsauslastung je Anwalt inkl. Anzahl aktuell laufender Mandate.

PROMPT ==== Abfrage 15: Mandate mit Besuchshistorie der Anwaelte ====
PROMPT ==== Query 15: Mandates with lawyers' visit history ====
SELECT ga.gefangener_id,
       gper.vorname || ' ' || gper.nachname AS gefangener,
       ga.anwalt_id,
       aper.vorname || ' ' || aper.nachname AS anwalt,
       ga.typ,
       ga.mandat_ab,
       ga.mandat_bis,
       COUNT(be.besuch_id) AS besuche_im_mandat
FROM gefangener_anwalt ga
JOIN gefangener g ON g.gefangener_id = ga.gefangener_id
JOIN person gper   ON gper.person_id = g.person_id
JOIN anwalt a      ON a.anwalt_id = ga.anwalt_id
JOIN besucher b    ON b.besucher_id = a.besucher_id
JOIN person aper   ON aper.person_id = b.person_id
LEFT JOIN besuch be
  ON be.gefangener_id = ga.gefangener_id
 AND be.besucher_id  = b.besucher_id
 AND be.besuchsdatum BETWEEN ga.mandat_ab AND NVL(ga.mandat_bis, DATE '9999-12-31')
GROUP BY ga.gefangener_id, gper.vorname, gper.nachname,
         ga.anwalt_id, aper.vorname, aper.nachname,
         ga.typ, ga.mandat_ab, ga.mandat_bis
ORDER BY besuche_im_mandat DESC, ga.gefangener_id;
-- Ergebnis: Mandate inkl. Anzahl der Besuche durch den Anwalt innerhalb der Mandatslaufzeit.

PROMPT ==== Abfrage 16: Anteil stornierter Lieferungen je Lieferant/Standort ====
PROMPT ==== Query 16: Share of cancelled deliveries per supplier/site ====
WITH lieferbasis AS (
    SELECT DISTINCT lieferung_id, lieferant, standort, status
    FROM vw_lieferungen_uebersicht
)
SELECT standort,
       lieferant,
       COUNT(*) AS lieferungen,
       SUM(CASE WHEN status = 'storniert' THEN 1 END) AS storniert,
       ROUND(SUM(CASE WHEN status = 'storniert' THEN 1 END)/COUNT(*) ,4) AS storno_quote
FROM lieferbasis
GROUP BY standort, lieferant
ORDER BY storno_quote DESC, lieferungen DESC;
-- Ergebnis: Storno-Quote pro Lieferant/Standort.

PROMPT ==== Ende der Beispielabfragen ====
PROMPT ==== End of sample queries ====
-- Keine COMMITs erforderlich, alle Statements sind SELECTs.

SET DEFINE ON;


-- ByPh4ntomic/LeonardoParrino

