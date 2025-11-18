-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 04_queries.sql - Beispielabfragen                                |
-- | Grundlage: 01_schema.sql + 03_views.sql                                  |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Stand: 2024-05-17                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Beispielabfragen fuer Alltag: aktuelle Gefangene/Standorte, kritische Zellen,
--   Gefangene ohne Job, Risikoportfolio, Besuchskalender, Historien, Mitarbeiter,
--   Plausibilitaetscheck fuer unbelegte Zellen.
-- - Alle SELECT-only, keine Commits noetig.

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ==== Abfrage 1: Aktuell belegte Gefangene mit Standort ====
SELECT *
FROM vw_gefangener_aktuell
WHERE zelle_id IS NOT NULL
ORDER BY standort, gebaeude, raumnr;

PROMPT ==== Abfrage 2: Zellen mit kritischer Auslastung (>90%) ====
SELECT *
FROM vw_zellen_auslastung
WHERE max_belegung > 0
  AND auslastungsgrad > 0.9
ORDER BY freie_plaetze;

PROMPT ==== Abfrage 3: Gefangene ohne aktuelle Beschaeftigung ====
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

PROMPT ==== Abfrage 4: Risikoportfolio nach Standort ====
SELECT va.standort,
       vr.code,
       vr.bezeichnung,
       COUNT(*) AS anzahl_gefangene
FROM vw_gefangener_aktuell va
JOIN vw_gefangener_risiko vr
  ON vr.gefangener_id = va.gefangener_id
GROUP BY va.standort, vr.code, vr.bezeichnung
ORDER BY va.standort, vr.code;

PROMPT ==== Abfrage 5: Besuchskalender der kommenden 14 Tage ====
SELECT *
FROM vw_besuche
WHERE besuchsdatum BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 14
ORDER BY besuchsdatum;

PROMPT ==== Abfrage 6: Historie eines Gefangenen (Belegung und Jobs) ====
VARIABLE gef_id NUMBER;
BEGIN
    :gef_id := 501; -- andere ID bei Bedarf setzen
END;
/

PROMPT -- Zellenhistorie
SELECT b.gefangener_id,
       b.zelle_id,
       b.von_datum,
       b.bis_datum
FROM belegung b
WHERE b.gefangener_id = :gef_id
ORDER BY von_datum;

PROMPT -- Beschaeftigungs-Historie
SELECT gb.gefangener_id,
       gb.beschaeftigung_id,
       gb.von_datum,
       gb.bis_datum
FROM gefangener_beschaeftigung gb
WHERE gb.gefangener_id = :gef_id
ORDER BY von_datum;

PROMPT ==== Abfrage 7: Mitarbeiter mit zugeordneten Standorten ====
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

PROMPT ==== Abfrage 8: Plausibilitaetscheck - Zellen ohne belegung aber max > 0 ====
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

PROMPT ==== Ende der Beispielabfragen ====
-- Keine COMMITs erforderlich, alle Statements sind SELECTs.

SET DEFINE ON;
