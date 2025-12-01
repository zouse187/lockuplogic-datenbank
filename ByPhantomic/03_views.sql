-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 03_views.sql - Hilfs-Views zur Auswertung                        |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Stand: 2024-05-17                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - vw_gefangener_aktuell: aktueller Standortpfad je Gefangener (inkl. Gebaeude/Raum/Zelle).
-- - vw_zellen_auslastung: Kennzahlen pro Zelle (belegt/frei/Auslastungsgrad).
-- - vw_gefangener_beschaeftigung: aktive Beschaeftigungen je Gefangener.
-- - vw_gefangener_risiko: aktive Risiko-Einstufungen je Gefangener.
-- - vw_besuche: Besuchstermine inkl. Besucher- und Rauminfos.

-- Aktueller Standort der Gefangenen (inkl. Infrastrukturpfad)
CREATE OR REPLACE VIEW vw_gefangener_aktuell AS
WITH belegung_aktuell AS (
    SELECT
        b.*,
        ROW_NUMBER() OVER (PARTITION BY b.gefangener_id ORDER BY b.von_datum DESC) AS rn
    FROM belegung b
    WHERE b.von_datum <= SYSDATE
      AND (b.bis_datum IS NULL OR b.bis_datum >= SYSDATE)
)
SELECT
    g.gefangener_id,
    p.vorname,
    p.nachname,
    g.eintrittsdatum,
    g.sicherheitsstufe,
    g.akt_status,
    z.zelle_id,
    r.raumnr,
    geb.bezeichnung AS gebaeude,
    s.name AS standort,
    b.von_datum AS belegung_ab
FROM gefangener g
JOIN person p
    ON p.person_id = g.person_id
LEFT JOIN belegung_aktuell b
    ON b.gefangener_id = g.gefangener_id
   AND b.rn = 1
LEFT JOIN zelle z
    ON z.zelle_id = b.zelle_id
LEFT JOIN raum r
    ON r.raum_id = z.raum_id
LEFT JOIN gebaeude geb
    ON geb.gebaeude_id = r.gebaeude_id
LEFT JOIN standort s
    ON s.standort_id = geb.standort_id;

-- Auslastung je Zelle inklusive Kennzahl
CREATE OR REPLACE VIEW vw_zellen_auslastung AS
SELECT
    z.zelle_id,
    r.raumnr,
    geb.bezeichnung AS gebaeude,
    s.name AS standort,
    z.max_belegung,
    COUNT(DISTINCT b.gefangener_id) AS belegte_plaetze,
    z.max_belegung - COUNT(DISTINCT b.gefangener_id) AS freie_plaetze,
    CASE
        WHEN z.max_belegung > 0
            THEN ROUND(COUNT(DISTINCT b.gefangener_id) / z.max_belegung, 4)
        ELSE 0
    END AS auslastungsgrad
FROM zelle z
JOIN raum r
    ON r.raum_id = z.raum_id
JOIN gebaeude geb
    ON geb.gebaeude_id = r.gebaeude_id
JOIN standort s
    ON s.standort_id = geb.standort_id
LEFT JOIN belegung b
    ON b.zelle_id = z.zelle_id
   AND b.von_datum <= SYSDATE
   AND (b.bis_datum IS NULL OR b.bis_datum >= SYSDATE)
GROUP BY
    z.zelle_id,
    r.raumnr,
    geb.bezeichnung,
    s.name,
    z.max_belegung;

-- Aktuelle Beschaeftigungen
CREATE OR REPLACE VIEW vw_gefangener_beschaeftigung AS
SELECT
    g.gefangener_id,
    p.vorname,
    p.nachname,
    bescht.bezeichnung AS taetigkeit,
    bescht.beschreibung AS taetigkeit_info,
    rb.raumnr AS arbeitsraum,
    gb.von_datum,
    gb.bis_datum
FROM gefangener g
JOIN person p
    ON p.person_id = g.person_id
JOIN gefangener_beschaeftigung gb
    ON gb.gefangener_id = g.gefangener_id
   AND gb.von_datum <= SYSDATE
   AND (gb.bis_datum IS NULL OR gb.bis_datum >= SYSDATE)
JOIN beschaeftigung bescht
    ON bescht.beschaeftigung_id = gb.beschaeftigung_id
LEFT JOIN raum rb
    ON rb.raum_id = bescht.ort_raum_id;

-- Aktuelle Risikoeinstufungen
CREATE OR REPLACE VIEW vw_gefangener_risiko AS
SELECT
    g.gefangener_id,
    p.vorname,
    p.nachname,
    rk.code,
    rk.bezeichnung,
    rk.beschreibung,
    gr.gueltig_ab,
    gr.gueltig_bis
FROM gefangener g
JOIN person p
    ON p.person_id = g.person_id
JOIN gefangener_risiko gr
    ON gr.gefangener_id = g.gefangener_id
   AND gr.gueltig_ab <= SYSDATE
   AND (gr.gueltig_bis IS NULL OR gr.gueltig_bis >= SYSDATE)
JOIN risikokat rk
    ON rk.risikokat_id = gr.risikokat_id;

-- Besuchskalender
CREATE OR REPLACE VIEW vw_besuche AS
SELECT
    be.besuch_id,
    be.besuchsdatum,
    g.gefangener_id,
    pg.vorname || ' ' || pg.nachname AS gefangener_name,
    b.besucher_id,
    pb.vorname || ' ' || pb.nachname AS besucher_name,
    r.raumnr,
    be.bemerkung
FROM besuch be
JOIN gefangener g
    ON g.gefangener_id = be.gefangener_id
JOIN person pg
    ON pg.person_id = g.person_id
JOIN besucher b
    ON b.besucher_id = be.besucher_id
JOIN person pb
    ON pb.person_id = b.person_id
JOIN raum r
    ON r.raum_id = be.raum_id;
