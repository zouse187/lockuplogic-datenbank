-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 03_views_ansichten.sql - Hilfs-Views zur Auswertung              |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Erstellt am: 2024-05-17                                                 |
-- | Stand: 2025-12-05                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - vw_gefangener_aktuell: aktueller Standortpfad je Gefangener (inkl. Gebaeude/Raum/Zelle).
-- - vw_zellen_auslastung: Kennzahlen pro Zelle (belegt/frei/Auslastungsgrad).
-- - vw_gefangener_beschaeftigung: aktive Beschaeftigungen je Gefangener.
-- - vw_gefangener_risiko: aktive Risiko-Einstufungen je Gefangener.
-- - vw_besuche: Besuchstermine inkl. Besucher- und Rauminfos.
-- - vw_gefangener_strafen: Verurteilungen mit Delikt und Strafdauer pro Gefangener.
-- - vw_gefangener_disziplin: Disziplinarmassnahmen inkl. verantwortlichem Personal.
-- - vw_person_bildung: Schulbildung und Ausbildungen je Person.
-- - vw_lieferungen_uebersicht: Lieferungen mit Positionen, Lieferanten und Standort.
-- - vw_gefangener_therapie: Therapieverlauf inkl. Art, Raum und Therapeut.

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

-- Verurteilungen und Delikte pro Gefangener
CREATE OR REPLACE VIEW vw_gefangener_strafen AS
SELECT
    g.gefangener_id,
    p.vorname,
    p.nachname,
    v.verurteilung_id,
    v.urteil_datum,
    v.strafdauer_monate,
    COALESCE(v.strafende_datum, ADD_MONTHS(v.urteil_datum, v.strafdauer_monate)) AS strafende_berechnet,
    CASE
        WHEN COALESCE(v.strafende_datum, ADD_MONTHS(v.urteil_datum, v.strafdauer_monate)) >= TRUNC(SYSDATE)
            THEN COALESCE(v.strafende_datum, ADD_MONTHS(v.urteil_datum, v.strafdauer_monate)) - TRUNC(SYSDATE)
    END AS resttage_bis_strafende,
    v.bewaehrung_flag,
    v.gericht,
    v.aktenzeichen,
    d.code       AS delikt_code,
    d.bezeichnung AS delikt,
    d.beschreibung AS delikt_beschreibung,
    d.max_strafe_monate
FROM verurteilung v
JOIN gefangener g
    ON g.gefangener_id = v.gefangener_id
JOIN person p
    ON p.person_id = g.person_id
JOIN delikt d
    ON d.delikt_id = v.delikt_id;

-- Disziplinarhistorie der Gefangenen
CREATE OR REPLACE VIEW vw_gefangener_disziplin AS
SELECT
    dm.massnahme_id,
    dm.gefangener_id,
    pg.vorname || ' ' || pg.nachname AS gefangener_name,
    dm.datum,
    dm.typ,
    dm.dauer_tage,
    dm.beschreibung,
    dm.angestellter_id,
    pa.vorname || ' ' || pa.nachname AS verantwortlicher,
    dm.raum_id,
    r.raumnr,
    geb.bezeichnung AS gebaeude,
    s.name AS standort
FROM disziplinmassnahme dm
JOIN gefangener g
    ON g.gefangener_id = dm.gefangener_id
JOIN person pg
    ON pg.person_id = g.person_id
LEFT JOIN angestellter a
    ON a.angestellter_id = dm.angestellter_id
LEFT JOIN person pa
    ON pa.person_id = a.person_id
LEFT JOIN raum r
    ON r.raum_id = dm.raum_id
LEFT JOIN gebaeude geb
    ON geb.gebaeude_id = r.gebaeude_id
LEFT JOIN standort s
    ON s.standort_id = geb.standort_id;

-- Bildungs- und Ausbildungsprofil je Person
CREATE OR REPLACE VIEW vw_person_bildung AS
SELECT
    p.person_id,
    p.vorname,
    p.nachname,
    'Schulbildung' AS kategorie,
    sb.abschlussart AS abschluss,
    sb.schulname AS station,
    sb.ort,
    sb.abschluss_jahr AS start_jahr,
    sb.abschluss_jahr AS ende_jahr,
    sb.bemerkung
FROM schulbildung sb
JOIN person p
    ON p.person_id = sb.person_id
UNION ALL
SELECT
    p.person_id,
    p.vorname,
    p.nachname,
    'Ausbildung' AS kategorie,
    NVL(a.abschlussart, 'offen') AS abschluss,
    a.bezeichnung || CASE WHEN a.betrieb_name IS NOT NULL THEN ' @ ' || a.betrieb_name END AS station,
    a.ort,
    CASE WHEN a.beginn_datum IS NOT NULL THEN EXTRACT(YEAR FROM a.beginn_datum) END AS start_jahr,
    CASE WHEN a.ende_datum IS NOT NULL THEN EXTRACT(YEAR FROM a.ende_datum) END AS ende_jahr,
    a.bemerkung
FROM ausbildung a
JOIN person p
    ON p.person_id = a.person_id;

-- Liefer- und Versorgungsuebersicht
CREATE OR REPLACE VIEW vw_lieferungen_uebersicht AS
SELECT
    l.lieferung_id,
    l.lieferdatum,
    l.status,
    lie.name AS lieferant,
    lie.typ AS lieferant_typ,
    s.name AS standort,
    lp.lieferposition_id,
    a.bezeichnung AS artikel,
    a.kategorie AS artikel_kategorie,
    lp.menge,
    lp.einzelpreis,
    NVL(lp.menge, 0) * NVL(lp.einzelpreis, 0) AS positionswert,
    SUM(NVL(lp.menge, 0) * NVL(lp.einzelpreis, 0)) OVER (PARTITION BY l.lieferung_id) AS gesamtwert_lieferung,
    ROW_NUMBER() OVER (PARTITION BY l.lieferung_id ORDER BY lp.lieferposition_id) AS rp_lieferung
FROM lieferung l
JOIN lieferant lie
    ON lie.lieferant_id = l.lieferant_id
JOIN standort s
    ON s.standort_id = l.standort_id
JOIN lieferposition lp
    ON lp.lieferung_id = l.lieferung_id
JOIN artikel a
    ON a.artikel_id = lp.artikel_id;

-- Therapieverlauf der Gefangenen
CREATE OR REPLACE VIEW vw_gefangener_therapie AS
SELECT
    t.therapie_id,
    t.gefangener_id,
    pg.vorname || ' ' || pg.nachname AS gefangener_name,
    t.datum,
    ta.bezeichnung AS therapieart,
    ta.kategorie AS therapie_kategorie,
    NVL(t.dauer_min, ta.standard_dauer_min) AS dauer_minuten,
    t.status,
    t.bemerkung,
    t.angestellter_id,
    pa.vorname || ' ' || pa.nachname AS therapeut,
    t.raum_id,
    r.raumnr,
    geb.bezeichnung AS gebaeude,
    s.name AS standort
FROM therapie t
JOIN therapieart ta
    ON ta.therapieart_id = t.therapieart_id
JOIN gefangener g
    ON g.gefangener_id = t.gefangener_id
JOIN person pg
    ON pg.person_id = g.person_id
LEFT JOIN angestellter a
    ON a.angestellter_id = t.angestellter_id
LEFT JOIN person pa
    ON pa.person_id = a.person_id
LEFT JOIN raum r
    ON r.raum_id = t.raum_id
LEFT JOIN gebaeude geb
    ON geb.gebaeude_id = r.gebaeude_id
LEFT JOIN standort s
    ON s.standort_id = geb.standort_id;


-- ByPh4ntomic/LeonardoParrino
