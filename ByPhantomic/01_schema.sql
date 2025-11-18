-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 01_schema.sql - Konsolidierte DDL                                |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Stand: 2024-05-17                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Legt alle Grundtabellen für Personen, Rollen, Infrastruktur (Standort, Gebaeude, Raum, Zelle)
--   sowie Fachobjekte (Belegung, Beschaeftigung, Risiko, Besuch) an.
-- - Reihenfolge ist bereits abhaengigkeitsgerecht; keine Commits noetig.
-- - Vor Nutzung: ggf. mit 00_drop.sql alles loeschen, dann dieses Skript ausfuehren.

-- Tabelle fuer allgemeine Personendaten
CREATE TABLE person (
    person_id        NUMBER(10)   CONSTRAINT pk_person PRIMARY KEY,
    vorname          VARCHAR2(50) NOT NULL,
    nachname         VARCHAR2(50) NOT NULL,
    geburtsdatum     DATE         NOT NULL,
    geschlecht       VARCHAR2(10),
    strasse          VARCHAR2(50) NOT NULL,
    plz              VARCHAR2(50) NOT NULL,
    ort              VARCHAR2(50) NOT NULL,
    telefon          VARCHAR2(50),
    email            VARCHAR2(255),
    CONSTRAINT uk_person_email UNIQUE (email)
);

-- Standorte der JVA
CREATE TABLE standort (
    standort_id      NUMBER(10)   CONSTRAINT pk_standort PRIMARY KEY,
    name             VARCHAR2(50) NOT NULL,
    strasse          VARCHAR2(50) NOT NULL,
    plz              VARCHAR2(50) NOT NULL,
    ort              VARCHAR2(50) NOT NULL
);

-- Gefangene (Subtyp von Person)
CREATE TABLE gefangener (
    gefangener_id    NUMBER(10)   CONSTRAINT pk_gefangener PRIMARY KEY,
    person_id        NUMBER(10)   NOT NULL,
    eintrittsdatum   DATE         NOT NULL,
    entlassungsdatum DATE,
    sicherheitsstufe VARCHAR2(20),
    akt_status       VARCHAR2(20) NOT NULL,
    CONSTRAINT fk_gefangener_person FOREIGN KEY (person_id)
        REFERENCES person (person_id),
    CONSTRAINT uq_gefangener_person UNIQUE (person_id),
    CONSTRAINT ck_gefangener_entlassung CHECK (
        entlassungsdatum IS NULL OR entlassungsdatum >= eintrittsdatum
    ),
    CONSTRAINT ck_gefangener_status CHECK (
        akt_status IN ('inhaftiert', 'entlassen', 'verlegt')
    ),
    CONSTRAINT ck_gefangener_sicherheitsstufe CHECK (
        sicherheitsstufe IN ('Niedrig', 'Mittel', 'Hoch')
    )
);

-- Angestellte (Subtyp von Person)
CREATE TABLE angestellter (
    angestellter_id  NUMBER(10)   CONSTRAINT pk_angestellter PRIMARY KEY,
    person_id        NUMBER(10)   NOT NULL,
    rolle            VARCHAR2(50) NOT NULL,
    abteilung        VARCHAR2(50),
    einstellungsdatum DATE        NOT NULL,
    standort_id      NUMBER(10)   NOT NULL,
    CONSTRAINT fk_angestellter_person FOREIGN KEY (person_id)
        REFERENCES person (person_id),
    CONSTRAINT fk_angestellter_standort FOREIGN KEY (standort_id)
        REFERENCES standort (standort_id),
    CONSTRAINT uq_angestellter_person UNIQUE (person_id)
);

-- Besucher (Subtyp von Person)
CREATE TABLE besucher (
    besucher_id      NUMBER(10)   CONSTRAINT pk_besucher PRIMARY KEY,
    person_id        NUMBER(10)   NOT NULL,
    registriert_am   DATE         NOT NULL,
    bemerkung        VARCHAR2(255),
    CONSTRAINT fk_besucher_person FOREIGN KEY (person_id)
        REFERENCES person (person_id),
    CONSTRAINT uq_besucher_person UNIQUE (person_id)
);

-- Gebaeude je Standort
CREATE TABLE gebaeude (
    gebaeude_id      NUMBER(10)   CONSTRAINT pk_gebaeude PRIMARY KEY,
    standort_id      NUMBER(10)   NOT NULL,
    bezeichnung      VARCHAR2(50) NOT NULL,
    bauart           VARCHAR2(50),
    CONSTRAINT fk_gebaeude_standort FOREIGN KEY (standort_id)
        REFERENCES standort (standort_id)
);

-- Raeume pro Gebaeude
CREATE TABLE raum (
    raum_id          NUMBER(10)   CONSTRAINT pk_raum PRIMARY KEY,
    gebaeude_id      NUMBER(10)   NOT NULL,
    raumnr           VARCHAR2(20) NOT NULL,
    typ              VARCHAR2(30) NOT NULL,
    CONSTRAINT fk_raum_gebaeude FOREIGN KEY (gebaeude_id)
        REFERENCES gebaeude (gebaeude_id)
);

-- Zellen (Subset der Raeume)
CREATE TABLE zelle (
    zelle_id         NUMBER(10)   CONSTRAINT pk_zelle PRIMARY KEY,
    raum_id          NUMBER(10)   NOT NULL,
    max_belegung     NUMBER(2)    NOT NULL,
    sicherheitsstufe VARCHAR2(20),
    CONSTRAINT fk_zelle_raum FOREIGN KEY (raum_id)
        REFERENCES raum (raum_id),
    CONSTRAINT ck_zelle_sicherheitsstufe CHECK (
        sicherheitsstufe IN ('Niedrig', 'Mittel', 'Hoch')
    )
);

-- Belegungen von Zellen
CREATE TABLE belegung (
    belegung_id      NUMBER(10)   CONSTRAINT pk_belegung PRIMARY KEY,
    gefangener_id    NUMBER(10)   NOT NULL,
    zelle_id         NUMBER(10)   NOT NULL,
    von_datum        DATE         NOT NULL,
    bis_datum        DATE,
    CONSTRAINT fk_belegung_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_belegung_zelle FOREIGN KEY (zelle_id)
        REFERENCES zelle (zelle_id),
    CONSTRAINT ck_belegung_dauer CHECK (bis_datum IS NULL OR bis_datum >= von_datum)
);

-- Beschaeftigungen
CREATE TABLE beschaeftigung (
    beschaeftigung_id NUMBER(10)  CONSTRAINT pk_beschaeftigung PRIMARY KEY,
    bezeichnung       VARCHAR2(50) NOT NULL,
    beschreibung      VARCHAR2(255),
    ort_raum_id       NUMBER(10),
    CONSTRAINT fk_beschaeftigung_raum FOREIGN KEY (ort_raum_id)
        REFERENCES raum (raum_id)
);

-- Zuordnung Gefangener zu Beschaeftigungen
CREATE TABLE gefangener_beschaeftigung (
    gefangener_beschaeftigung_id NUMBER(10) CONSTRAINT pk_gefangener_beschaeftigung PRIMARY KEY,
    gefangener_id   NUMBER(10)   NOT NULL,
    beschaeftigung_id NUMBER(10) NOT NULL,
    von_datum       DATE         NOT NULL,
    bis_datum       DATE,
    CONSTRAINT fk_gb_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_gb_beschaeftigung FOREIGN KEY (beschaeftigung_id)
        REFERENCES beschaeftigung (beschaeftigung_id),
    CONSTRAINT ck_gb_zeitraum CHECK (bis_datum IS NULL OR bis_datum >= von_datum)
);

-- Risikokategorien
CREATE TABLE risikokat (
    risikokat_id     NUMBER(10)   CONSTRAINT pk_risikokat PRIMARY KEY,
    code             VARCHAR2(10) NOT NULL,
    bezeichnung      VARCHAR2(50) NOT NULL,
    beschreibung     VARCHAR2(255),
    CONSTRAINT uq_risikokat_code UNIQUE (code)
);

-- Zuordnung Gefangener zu Risiken
CREATE TABLE gefangener_risiko (
    gefangener_risiko_id NUMBER(10) CONSTRAINT pk_gefangener_risiko PRIMARY KEY,
    gefangener_id    NUMBER(10)   NOT NULL,
    risikokat_id     NUMBER(10)   NOT NULL,
    gueltig_ab       DATE         NOT NULL,
    gueltig_bis      DATE,
    CONSTRAINT fk_gr_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_gr_risikokat FOREIGN KEY (risikokat_id)
        REFERENCES risikokat (risikokat_id),
    CONSTRAINT ck_gr_zeitraum CHECK (gueltig_bis IS NULL OR gueltig_bis >= gueltig_ab)
);

-- Besuche
CREATE TABLE besuch (
    besuch_id        NUMBER(10)   CONSTRAINT pk_besuch PRIMARY KEY,
    gefangener_id    NUMBER(10)   NOT NULL,
    besucher_id      NUMBER(10)   NOT NULL,
    raum_id          NUMBER(10)   NOT NULL,
    besuchsdatum     DATE         NOT NULL,
    bemerkung        VARCHAR2(255),
    CONSTRAINT fk_besuch_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_besuch_besucher FOREIGN KEY (besucher_id)
        REFERENCES besucher (besucher_id),
    CONSTRAINT fk_besuch_raum FOREIGN KEY (raum_id)
        REFERENCES raum (raum_id)
);

-- Indizes fuer Fremdschluessel
CREATE INDEX idx_gefangener_person_id        ON gefangener (person_id);
CREATE INDEX idx_angestellter_person_id      ON angestellter (person_id);
CREATE INDEX idx_angestellter_standort_id    ON angestellter (standort_id);
CREATE INDEX idx_besucher_person_id          ON besucher (person_id);
CREATE INDEX idx_gebaeude_standort_id        ON gebaeude (standort_id);
CREATE INDEX idx_raum_gebaeude_id            ON raum (gebaeude_id);
CREATE INDEX idx_zelle_raum_id               ON zelle (raum_id);
CREATE INDEX idx_belegung_gefangener_id      ON belegung (gefangener_id);
CREATE INDEX idx_belegung_zelle_id           ON belegung (zelle_id);
CREATE INDEX idx_gb_gefangener_id            ON gefangener_beschaeftigung (gefangener_id);
CREATE INDEX idx_gb_beschaeftigung_id        ON gefangener_beschaeftigung (beschaeftigung_id);
CREATE INDEX idx_gr_gefangener_id            ON gefangener_risiko (gefangener_id);
CREATE INDEX idx_gr_risikokat_id             ON gefangener_risiko (risikokat_id);
CREATE INDEX idx_besuch_gefangener_id        ON besuch (gefangener_id);
CREATE INDEX idx_besuch_besucher_id          ON besuch (besucher_id);
CREATE INDEX idx_besuch_raum_id              ON besuch (raum_id);
