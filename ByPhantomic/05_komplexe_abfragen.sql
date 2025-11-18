-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 05_komplexe_abfragen.sql - Drei anspruchsvollere Beispielabfragen|
-- | Grundlage: 01_schema.sql + 03_views.sql                                  |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Stand: 2024-11-18                                                        |
-- +--------------------------------------------------------------------------+
-- | Ueberblick der drei komplexen Abfragen:                                  |
-- | 1) Kapazitaetsabgleich: Soll (max_plaetze) vs. Ist (belegte_plaetze) je  |
-- |    Standort & Sicherheitsstufe inkl. fehlzugeordneter Sicherheitsstufe.  |
-- | 2) Zeitraum-Ueberlappungen: Findet ueberschneidende Belegungs- oder      |
-- |    Beschaeftigungszeitraeume pro Gefangenen mit Window-Funktionen.       |
-- | 3) 360-Grad-Lagebild: Aktueller Standort, aggregiertes Risikoprofil,     |
-- |    aktive Taetigkeiten und naechster Besuch samt Hinweis.                |
-- +--------------------------------------------------------------------------+

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ==== Komplexe Abfrage 1: Kapazitaetsabgleich je Standort und Sicherheitsstufe ====
-- Kurz erklaert:
-- - Wie viele Plaetze gibt es (max_plaetze) pro Standort & Sicherheitsstufe?
-- - Wie viele sind belegt (belegte_plaetze) und noch frei (freie_plaetze)?
-- - Gibt es Fehlzuordnungen (Gefangene mit anderer Sicherheitsstufe als die Zelle)?
WITH zellen_kapazitaet AS (
    -- Basis: Kapazitaet je Standort & Sicherheitsstufe
    SELECT
        s.name AS standort,
        z.sicherheitsstufe,
        SUM(z.max_belegung) AS max_plaetze
    FROM zelle z
    JOIN raum r
      ON r.raum_id = z.raum_id
    JOIN gebaeude g
      ON g.gebaeude_id = r.gebaeude_id
    JOIN standort s
      ON s.standort_id = g.standort_id
    GROUP BY s.name, z.sicherheitsstufe
),
belegung_aktuell AS (
    -- Aktuell belegte Plaetze und Fehlzuordnungen
    SELECT
        s.name AS standort,
        z.sicherheitsstufe,
        COUNT(DISTINCT b.gefangener_id) AS belegte_plaetze,
        COUNT(DISTINCT CASE
                           WHEN NVL(gef.sicherheitsstufe, '-') <> NVL(z.sicherheitsstufe, '-')
                               THEN b.gefangener_id
                       END) AS fehlzuordnung_gefangener
    FROM belegung b
    JOIN zelle z
      ON z.zelle_id = b.zelle_id
    JOIN raum r
      ON r.raum_id = z.raum_id
    JOIN gebaeude geb
      ON geb.gebaeude_id = r.gebaeude_id
    JOIN standort s
      ON s.standort_id = geb.standort_id
    JOIN gefangener gef
      ON gef.gefangener_id = b.gefangener_id
    WHERE b.von_datum <= SYSDATE
      AND (b.bis_datum IS NULL OR b.bis_datum >= SYSDATE)
    GROUP BY s.name, z.sicherheitsstufe
),
kapazitaet_vs_bedarf AS (
    -- Zusammenfuehren: Soll vs. Ist (auch wenn eine Seite kein Match hat)
    SELECT
        COALESCE(k.standort, b.standort) AS standort,
        COALESCE(k.sicherheitsstufe, b.sicherheitsstufe) AS sicherheitsstufe,
        NVL(k.max_plaetze, 0) AS max_plaetze,
        NVL(b.belegte_plaetze, 0) AS belegte_plaetze,
        NVL(k.max_plaetze, 0) - NVL(b.belegte_plaetze, 0) AS freie_plaetze,
        NVL(b.fehlzuordnung_gefangener, 0) AS fehlzuordnung_gefangener,
        CASE
            WHEN NVL(k.max_plaetze, 0) > 0
                THEN ROUND(NVL(b.belegte_plaetze, 0) / k.max_plaetze, 4)
        END AS auslastungsgrad
    FROM zellen_kapazitaet k
    FULL OUTER JOIN belegung_aktuell b
      ON b.standort = k.standort
     AND b.sicherheitsstufe = k.sicherheitsstufe
)
SELECT
    standort,
    sicherheitsstufe,
    max_plaetze,
    belegte_plaetze,
    freie_plaetze,
    fehlzuordnung_gefangener,
    auslastungsgrad
FROM kapazitaet_vs_bedarf
ORDER BY standort, sicherheitsstufe;
-- Ergebnis: Pro Standort & Sicherheitsstufe die Soll-/Ist-Kapazitaet,
-- freie Plaetze, Auslastung und Zahl der Fehlzuordnungen.

PROMPT ==== Komplexe Abfrage 2: Zeitraeume mit Ueberlappungen (Belegung & Jobs) ====
-- Kurz erklaert:
-- - Sammelt alle Zeitraeume aus Belegung und Beschaeftigung.
-- - Mit LAG vergleichen wir Startdatum mit dem Ende des vorherigen Zeitraums.
-- - Zeigt nur Faelle, in denen es eine echte Ueberschneidung gibt.
WITH zeitraeume AS (
    SELECT
        'ZELLENBELEGUNG' AS kategorie,
        b.gefangener_id,
        b.zelle_id AS referenz_id,
        b.von_datum,
        b.bis_datum,
        LAG(COALESCE(b.bis_datum, DATE '9999-12-31'))
            OVER (PARTITION BY b.gefangener_id ORDER BY b.von_datum) AS bis_vorher
    FROM belegung b

    UNION ALL

    SELECT
        'BESCHAEFTIGUNG' AS kategorie,
        gb.gefangener_id,
        gb.beschaeftigung_id AS referenz_id,
        gb.von_datum,
        gb.bis_datum,
        LAG(COALESCE(gb.bis_datum, DATE '9999-12-31'))
            OVER (PARTITION BY gb.gefangener_id ORDER BY gb.von_datum) AS bis_vorher
    FROM gefangener_beschaeftigung gb
),
konflikte AS (
    -- Nur behalten, wenn sich Zeitraeume ueberschneiden
    SELECT *
    FROM zeitraeume
    WHERE bis_vorher IS NOT NULL
      AND bis_vorher >= von_datum
),
personen AS (
    SELECT g.gefangener_id, p.vorname, p.nachname
    FROM gefangener g
    JOIN person p
      ON p.person_id = g.person_id
)
SELECT
    k.kategorie,
    k.gefangener_id,
    per.vorname || ' ' || per.nachname AS gefangener,
    k.referenz_id,
    k.bis_vorher AS ende_vorheriger_zeitraum,
    k.von_datum AS start_ueberlappung,
    k.bis_datum AS ende_ueberlappung
FROM konflikte k
JOIN personen per
  ON per.gefangener_id = k.gefangener_id
ORDER BY k.kategorie, k.gefangener_id, k.von_datum;
-- Ergebnis: Alle Zeitraeume mit Ueberschneidung (Belegung oder Job) pro Gefangener.

PROMPT ==== Komplexe Abfrage 3: 360-Grad Lagebild je Gefangener (Standort, Risiko, Termine) ====
-- Kurz erklaert:
-- - Standort/Belegung kommt aus vw_gefangener_aktuell.
-- - Risiken und Jobs werden je Gefangener zusammengefasst (LISTAGG).
-- - Naechster Besuch: kleinstes kuenftiges Datum + Statushinweis.
WITH risiko AS (
    SELECT
        gefangener_id,
        LISTAGG(code, ', ') WITHIN GROUP (ORDER BY code) AS risikoprofil
    FROM vw_gefangener_risiko
    GROUP BY gefangener_id
),
taetigkeiten AS (
    SELECT
        gefangener_id,
        LISTAGG(taetigkeit, ', ') WITHIN GROUP (ORDER BY taetigkeit) AS aktive_taetigkeiten
    FROM vw_gefangener_beschaeftigung
    GROUP BY gefangener_id
),
naechste_besuche AS (
    SELECT
        be.gefangener_id,
        MIN(be.besuchsdatum) AS naechster_besuch
    FROM besuch be
    WHERE be.besuchsdatum >= TRUNC(SYSDATE)
    GROUP BY be.gefangener_id
)
SELECT
    va.gefangener_id,
    va.vorname,
    va.nachname,
    va.standort,
    va.gebaeude,
    va.raumnr,
    NVL(r.risikoprofil, 'kein aktuelles Risiko hinterlegt') AS risiken,
    NVL(t.aktive_taetigkeiten, 'keine aktive Taetigkeit') AS taetigkeiten,
    nb.naechster_besuch,
    CASE
        WHEN nb.naechster_besuch IS NOT NULL
            THEN nb.naechster_besuch - TRUNC(SYSDATE)
    END AS tage_bis_besuch,
    CASE
        WHEN nb.naechster_besuch IS NULL THEN 'Besuch terminieren'
        WHEN (nb.naechster_besuch - TRUNC(SYSDATE)) <= 3 THEN 'kurzfristiger Termin'
        ELSE 'Termin geplant'
    END AS besuchsstatus
FROM vw_gefangener_aktuell va
LEFT JOIN risiko r
  ON r.gefangener_id = va.gefangener_id
LEFT JOIN taetigkeiten t
  ON t.gefangener_id = va.gefangener_id
LEFT JOIN naechste_besuche nb
  ON nb.gefangener_id = va.gefangener_id
WHERE va.akt_status = 'inhaftiert'
ORDER BY va.standort, va.gefangener_id;
-- Ergebnis: 360-Grad-Ansicht je Gefangener mit Standort, Risiko, aktiven Jobs,
-- naechstem Besuch und einem einfachen Terminstatus.

PROMPT ==== Ende der komplexen Abfragen ====

SET DEFINE ON;
