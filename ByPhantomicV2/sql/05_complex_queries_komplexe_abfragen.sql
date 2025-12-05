-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 05_complex_queries_komplexe_abfragen.sql - Drei anspruchsvollere Beispielabfragen|
-- | Script: 05_complex_queries_komplexe_abfragen.sql - Three advanced sample queries         |
-- | Grundlage: 01_schema_definition_schemadefinition.sql + 03_views_ansichten.sql             |
-- | Based on: 01_schema_definition_schemadefinition.sql + 03_views_ansichten.sql              |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Erstellt am: 2024-11-18                                                 |
-- | Stand: 2025-12-05                                                        |
-- | Stand: 2025-12-05                                                        |
-- +--------------------------------------------------------------------------+
-- | Ueberblick der drei komplexen Abfragen:                                  |
-- | 1) Kapazitaetsabgleich: Soll (max_plaetze) vs. Ist (belegte_plaetze) je  |
-- |    Standort & Sicherheitsstufe inkl. fehlzugeordneter Sicherheitsstufe.  |
-- | 2) Zeitraum-Ueberlappungen: Findet ueberschneidende Belegungs- oder      |
-- |    Beschaeftigungszeitraeume pro Gefangenen mit Window-Funktionen.       |
-- | 3) 360-Grad-Lagebild: Aktueller Standort, aggregiertes Risikoprofil,     |
-- |    aktive Taetigkeiten und naechster Besuch samt Hinweis.                |
-- +--------------------------------------------------------------------------+

-- Hinweis: Ausgabeformat (beta) fuer Bildschirm; Ausdruck/Speichern kann noch abgehackt sein.
-- Note: Output formatting (beta) for screen; print/save may still be truncated.
SET SERVEROUTPUT ON;
SET DEFINE OFF;
-- Ausgabe kompakter formatieren
SET LINESIZE 150;
SET PAGESIZE 50000;
SET NEWPAGE 0;
SET TRIMSPOOL ON;
SET TRIMOUT ON;
SET TAB OFF;
SET COLSEP ' | ';

COLUMN gefangener_id        FORMAT 999999;
COLUMN gefangener           FORMAT A24;
COLUMN vorname              FORMAT A16;
COLUMN nachname             FORMAT A16;
COLUMN standort             FORMAT A12;
COLUMN gebaeude             FORMAT A14;
COLUMN raumnr               FORMAT A10;
COLUMN sicherheitsstufe     FORMAT A10;
COLUMN risikocodes          FORMAT A26;
COLUMN risikoprofil         FORMAT A26;
COLUMN aktive_taetigkeiten  FORMAT A26;
COLUMN taetigkeiten         FORMAT A26;
COLUMN verurteilungen       FORMAT 9999;
COLUMN straf_monate         FORMAT 999999;
COLUMN therapien            FORMAT 9999;
COLUMN therapie_min         FORMAT 999999;
COLUMN therapie_status      FORMAT A18;
COLUMN gefangener_name      FORMAT A24;
COLUMN therapieart          FORMAT A20;
COLUMN therapie_kategorie   FORMAT A12;
COLUMN lieferant            FORMAT A22;
COLUMN status               FORMAT A12;
-- Hinweis Ende Ausgabeformat (beta): Beim Export/Druck ggf. noch nicht final.
-- End of output formatting (beta): export/print may still be incomplete.

PROMPT ==== Komplexe Abfrage 1: Kapazitaetsabgleich je Standort und Sicherheitsstufe ====
PROMPT ==== Complex Query 1: Capacity check per site and security level ====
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
PROMPT ==== Complex Query 2: Overlapping periods (housing & jobs) ====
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
PROMPT ==== Complex Query 3: 360-degree picture per inmate (location, risk, appointments) ====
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

PROMPT ==== Komplexe Abfrage 4: Ranking nach Gesamtstrafdauer und Delikten ====
PROMPT ==== Complex Query 4: Ranking by total sentence duration and offenses ====
-- Kurz erklaert:
-- - Aggregiert alle Verurteilungen pro Gefangener.
-- - Bildet ein Ranking nach kumulierter Strafdauer und zeigt Restlaufzeit.
WITH strafsumme AS (
    SELECT
        gefangener_id,
        vorname,
        nachname,
        SUM(strafdauer_monate) AS gesamt_monate,
        COUNT(*) AS verurteilungen,
        MAX(resttage_bis_strafende) AS resttage_max
    FROM vw_gefangener_strafen
    GROUP BY gefangener_id, vorname, nachname
),
ranking AS (
    SELECT
        s.*,
        DENSE_RANK() OVER (ORDER BY gesamt_monate DESC) AS rang_strafdauer,
        NTILE(3) OVER (ORDER BY gesamt_monate DESC) AS tercile_strafdauer
    FROM strafsumme s
)
SELECT
    rang_strafdauer,
    gefangener_id,
    vorname || ' ' || nachname AS gefangener,
    gesamt_monate,
    verurteilungen,
    resttage_max,
    tercile_strafdauer
FROM ranking
ORDER BY rang_strafdauer, gefangener_id;
-- Ergebnis: Ranking der Gefangenen nach kumulierter Strafdauer und Anzahl Verurteilungen.

PROMPT ==== Komplexe Abfrage 5: Rollierende Disziplinarbelastung (3 Monate) ====
PROMPT ==== Complex Query 5: Rolling disciplinary load (3 months) ====
-- Kurz erklaert:
-- - Zaehlt Disziplinarmassnahmen pro Monat.
-- - Bildet rollierende 3-Monats-Summen per Window-Funktion.
WITH dm_monat AS (
    SELECT
        gefangener_id,
        TRUNC(datum, 'MM') AS periode,
        COUNT(*) AS massnahmen_monat
    FROM disziplinmassnahme
    GROUP BY gefangener_id, TRUNC(datum, 'MM')
),
rolling AS (
    SELECT
        gefangener_id,
        periode,
        massnahmen_monat,
        SUM(massnahmen_monat) OVER (
            PARTITION BY gefangener_id
            ORDER BY periode
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS massnahmen_rollierend_3m
    FROM dm_monat
)
SELECT
    r.gefangener_id,
    p.vorname || ' ' || p.nachname AS gefangener,
    TO_CHAR(r.periode, 'YYYY-MM') AS periode,
    r.massnahmen_monat,
    r.massnahmen_rollierend_3m
FROM rolling r
JOIN gefangener g
  ON g.gefangener_id = r.gefangener_id
JOIN person p
  ON p.person_id = g.person_id
ORDER BY r.gefangener_id, r.periode;
-- Ergebnis: Rollierende 3-Monats-Summe der Disziplinarmassnahmen je Gefangener.

PROMPT ==== Komplexe Abfrage 6: Lieferwerte und Ranking pro Standort ====
PROMPT ==== Complex Query 6: Delivery values and ranking per site ====
-- Kurz erklaert:
-- - Nutzt die Liefer-View, fasst Wert je Lieferung zusammen.
-- - Ranking und Prozent-Rank pro Standort, Anteil am Standort-Volumen.
WITH lieferwerte AS (
    SELECT
        lieferung_id,
        standort,
        lieferant,
        status,
        MAX(gesamtwert_lieferung) AS gesamtwert
    FROM vw_lieferungen_uebersicht
    GROUP BY lieferung_id, standort, lieferant, status
),
ranking AS (
    SELECT
        lw.*,
        DENSE_RANK() OVER (PARTITION BY standort ORDER BY gesamtwert DESC) AS wert_rang,
        PERCENT_RANK() OVER (PARTITION BY standort ORDER BY gesamtwert) AS wert_percentile
    FROM lieferwerte lw
),
standort_summe AS (
    SELECT standort, SUM(gesamtwert) AS gesamtwert_standort
    FROM ranking
    GROUP BY standort
)
SELECT
    r.standort,
    r.lieferung_id,
    r.lieferant,
    r.status,
    r.gesamtwert,
    ROUND(r.gesamtwert / ss.gesamtwert_standort, 4) AS anteil_standort,
    r.wert_rang,
    r.wert_percentile
FROM ranking r
JOIN standort_summe ss
  ON ss.standort = r.standort
ORDER BY r.standort, r.wert_rang, r.lieferung_id;
-- Ergebnis: Wert-Ranking der Lieferungen pro Standort samt Anteil am Gesamtvolumen.

PROMPT ==== Komplexe Abfrage 7: Bildungsprofil vs. Therapieintensitaet ====
PROMPT ==== Complex Query 7: Education profile vs. therapy intensity ====
-- Kurz erklaert:
-- - Zaehlt Bildungsstationen pro Person.
-- - Stellt diesen Wert den Therapiesitzungen und -minuten je Gefangener gegenueber.
WITH bildung AS (
    SELECT
        person_id,
        COUNT(*) AS bildungseintraege
    FROM vw_person_bildung
    GROUP BY person_id
),
therapie_stats AS (
    SELECT
        gefangener_id,
        COUNT(*) AS therapien,
        SUM(NVL(dauer_minuten, 0)) AS minuten_summe
    FROM vw_gefangener_therapie
    GROUP BY gefangener_id
),
kombiniert AS (
    SELECT
        g.gefangener_id,
        p.vorname || ' ' || p.nachname AS gefangener,
        NVL(b.bildungseintraege, 0) AS bildungsstationen,
        NVL(t.therapien, 0) AS therapien,
        NVL(t.minuten_summe, 0) AS therapieminuten
    FROM gefangener g
    JOIN person p
      ON p.person_id = g.person_id
    LEFT JOIN bildung b
      ON b.person_id = p.person_id
    LEFT JOIN therapie_stats t
      ON t.gefangener_id = g.gefangener_id
)
SELECT
    k.*,
    DENSE_RANK() OVER (ORDER BY therapieminuten DESC) AS rang_therapie_min,
    DENSE_RANK() OVER (ORDER BY bildungsstationen DESC) AS rang_bildung
FROM kombiniert k
ORDER BY therapieminuten DESC, bildungsstationen DESC;
-- Ergebnis: Gegenueberstellung von Bildungsprofil und Therapieaufwand je Gefangener.

PROMPT ==== Komplexe Abfrage 8: Therapiebedarf nach Risiko- und Deliktprofil ====
PROMPT ==== Complex Query 8: Therapy need by risk and offense profile ====
-- Kurz erklaert:
-- - Kombiniert Risiko (Codes), Therapiezeit und Deliktanzahl.
-- - Bewertet, ob Therapiezeit zum Risiko passt (Heuristik).
WITH risiko AS (
    SELECT gefangener_id,
           LISTAGG(code, ',') WITHIN GROUP (ORDER BY code) AS risiken
    FROM vw_gefangener_risiko
    GROUP BY gefangener_id
),
strafen AS (
    SELECT gefangener_id,
           COUNT(*) AS verurteilungen,
           SUM(strafdauer_monate) AS straf_monate
    FROM vw_gefangener_strafen
    GROUP BY gefangener_id
),
therapie AS (
    SELECT gefangener_id,
           COUNT(*) AS therapien,
           SUM(NVL(dauer_minuten,0)) AS therapie_min
    FROM vw_gefangener_therapie
    GROUP BY gefangener_id
),
kombiniert AS (
    SELECT g.gefangener_id,
           p.vorname || ' ' || p.nachname AS gefangener,
           NVL(r.risiken, 'keine') AS risikocodes,
           NVL(s.verurteilungen,0) AS verurteilungen,
           NVL(s.straf_monate,0) AS straf_monate,
           NVL(t.therapien,0) AS therapien,
           NVL(t.therapie_min,0) AS therapie_min
    FROM gefangener g
    JOIN person p ON p.person_id = g.person_id
    LEFT JOIN risiko r ON r.gefangener_id = g.gefangener_id
    LEFT JOIN strafen s ON s.gefangener_id = g.gefangener_id
    LEFT JOIN therapie t ON t.gefangener_id = g.gefangener_id
)
SELECT
    k.*,
    CASE
        WHEN straf_monate >= 120 AND therapie_min < 120 THEN 'Therapiebedarf hoch'
        WHEN straf_monate >= 60  AND therapie_min < 60  THEN 'Therapiebedarf mittel'
        ELSE 'Therapie passend'
    END AS therapie_status
FROM kombiniert k
ORDER BY therapie_status, straf_monate DESC;
-- Ergebnis: Heuristik, ob Therapieumfang zur Schwere des Delikt- und Risikoprofils passt.

PROMPT ==== Ende der komplexen Abfragen ====
PROMPT ==== End of complex queries ====

SET DEFINE ON;


-- ByPh4ntomic/LeonardoParrino

