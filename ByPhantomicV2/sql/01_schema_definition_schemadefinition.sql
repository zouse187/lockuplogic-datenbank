-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 01_schema_definition_schemadefinition.sql - Konsolidierte DDL                     |
-- | Autor: Phanotmic / LeonardoRosarioParrino                                |
-- | Erstellt am: 2024-05-17                                                 |
-- | Stand: 2025-12-05                                                        |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Legt alle Grundtabellen für Personen, Rollen, Infrastruktur (Standort, Gebaeude, Raum, Zelle)
--   sowie Fachobjekte (Belegung, Beschaeftigung, Risiko, Besuch) an.
-- - Reihenfolge ist bereits abhaengigkeitsgerecht; keine Commits noetig.
-- - Vor Nutzung: ggf. mit 00_drop_rueckbau.sql alles loeschen, dann dieses Skript ausfuehren.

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

-- Schulische Abschluesse je Person
CREATE TABLE schulbildung (
    schulbildung_id NUMBER(10)   CONSTRAINT pk_schulbildung PRIMARY KEY,
    person_id       NUMBER(10)   NOT NULL,
    abschlussart    VARCHAR2(30) NOT NULL,
    schulname       VARCHAR2(100),
    ort             VARCHAR2(50),
    abschluss_jahr  NUMBER(4),
    bemerkung       VARCHAR2(255),
    CONSTRAINT fk_schulbildung_person FOREIGN KEY (person_id)
        REFERENCES person (person_id),
    CONSTRAINT ck_schulbildung_abschluss CHECK (
        abschlussart IN ('Hauptschule', 'Realschule', 'Abitur', 'kein Abschluss', 'Sonstiges')
    ),
    CONSTRAINT ck_schulbildung_jahr CHECK (
        abschluss_jahr IS NULL OR (abschluss_jahr BETWEEN 1950 AND 2100)
    )
);

-- Berufliche Ausbildung je Person
CREATE TABLE ausbildung (
    ausbildung_id  NUMBER(10)    CONSTRAINT pk_ausbildung PRIMARY KEY,
    person_id      NUMBER(10)    NOT NULL,
    bezeichnung    VARCHAR2(100) NOT NULL,
    betrieb_name   VARCHAR2(100),
    ort            VARCHAR2(50),
    beginn_datum   DATE,
    ende_datum     DATE,
    abschlussart   VARCHAR2(30),
    bemerkung      VARCHAR2(255),
    CONSTRAINT fk_ausbildung_person FOREIGN KEY (person_id)
        REFERENCES person (person_id),
    CONSTRAINT ck_ausbildung_abschluss CHECK (
        abschlussart IN ('bestanden', 'abgebrochen', 'offen') OR abschlussart IS NULL
    ),
    CONSTRAINT ck_ausbildung_dauer CHECK (
        ende_datum IS NULL OR beginn_datum IS NULL OR ende_datum >= beginn_datum
    )
);

-- Lieferantenkatalog
CREATE TABLE lieferant (
    lieferant_id   NUMBER(10)    CONSTRAINT pk_lieferant PRIMARY KEY,
    name           VARCHAR2(100) NOT NULL,
    typ            VARCHAR2(30),
    strasse        VARCHAR2(100),
    plz            VARCHAR2(20),
    ort            VARCHAR2(50),
    telefon        VARCHAR2(50),
    email          VARCHAR2(255),
    status         VARCHAR2(20) DEFAULT 'aktiv',
    CONSTRAINT ck_lieferant_typ CHECK (
        typ IN ('Lebensmittel', 'Kleidung', 'Medikamente', 'Technik', 'Dienstleistung', 'Sonstiges')
        OR typ IS NULL
    ),
    CONSTRAINT ck_lieferant_status CHECK (
        status IN ('aktiv', 'inaktiv', 'gesperrt') OR status IS NULL
    )
);

-- Artikelkatalog
CREATE TABLE artikel (
    artikel_id    NUMBER(10)    CONSTRAINT pk_artikel PRIMARY KEY,
    bezeichnung   VARCHAR2(100) NOT NULL,
    kategorie     VARCHAR2(30),
    einheit       VARCHAR2(20),
    bemerkung     VARCHAR2(255),
    CONSTRAINT ck_artikel_kategorie CHECK (
        kategorie IN ('Nahrung', 'Kleidung', 'Hygiene', 'Technik', 'Medikamente', 'Sonstiges')
        OR kategorie IS NULL
    ),
    CONSTRAINT ck_artikel_einheit CHECK (
        einheit IN ('Stueck', 'kg', 'Paket', 'Karton', 'Liter') OR einheit IS NULL
    )
);

-- Lieferungen pro Standort
CREATE TABLE lieferung (
    lieferung_id  NUMBER(10)   CONSTRAINT pk_lieferung PRIMARY KEY,
    lieferant_id  NUMBER(10)   NOT NULL,
    standort_id   NUMBER(10)   NOT NULL,
    lieferdatum   DATE         NOT NULL,
    status        VARCHAR2(20) DEFAULT 'geplant',
    bemerkung     VARCHAR2(255),
    CONSTRAINT fk_lieferung_lieferant FOREIGN KEY (lieferant_id)
        REFERENCES lieferant (lieferant_id),
    CONSTRAINT fk_lieferung_standort FOREIGN KEY (standort_id)
        REFERENCES standort (standort_id),
    CONSTRAINT ck_lieferung_status CHECK (
        status IN ('geplant', 'geliefert', 'storniert') OR status IS NULL
    )
);

-- Positionen je Lieferung
CREATE TABLE lieferposition (
    lieferposition_id NUMBER(10)   CONSTRAINT pk_lieferposition PRIMARY KEY,
    lieferung_id      NUMBER(10)   NOT NULL,
    artikel_id        NUMBER(10)   NOT NULL,
    menge             NUMBER(10,2) NOT NULL,
    einzelpreis       NUMBER(10,2),
    bemerkung         VARCHAR2(255),
    CONSTRAINT fk_lieferposition_lieferung FOREIGN KEY (lieferung_id)
        REFERENCES lieferung (lieferung_id),
    CONSTRAINT fk_lieferposition_artikel FOREIGN KEY (artikel_id)
        REFERENCES artikel (artikel_id),
    CONSTRAINT ck_lieferposition_menge CHECK (menge > 0),
    CONSTRAINT ck_lieferposition_preis CHECK (einzelpreis IS NULL OR einzelpreis >= 0)
);

-- Deliktkatalog
CREATE TABLE delikt (
    delikt_id          NUMBER(10)    CONSTRAINT pk_delikt PRIMARY KEY,
    code               VARCHAR2(30)  NOT NULL,
    bezeichnung        VARCHAR2(100) NOT NULL,
    beschreibung       VARCHAR2(255),
    max_strafe_monate  NUMBER(4),
    CONSTRAINT uq_delikt_code UNIQUE (code),
    CONSTRAINT ck_delikt_maxstrafe CHECK (max_strafe_monate IS NULL OR max_strafe_monate > 0)
);

-- Verurteilungen der Gefangenen
CREATE TABLE verurteilung (
    verurteilung_id    NUMBER(10)   CONSTRAINT pk_verurteilung PRIMARY KEY,
    gefangener_id      NUMBER(10)   NOT NULL,
    delikt_id          NUMBER(10)   NOT NULL,
    urteil_datum       DATE         NOT NULL,
    strafdauer_monate  NUMBER(4)    NOT NULL,
    strafende_datum    DATE,
    bewaehrung_flag    CHAR(1) DEFAULT 'N',
    gericht            VARCHAR2(100),
    aktenzeichen       VARCHAR2(50),
    CONSTRAINT fk_verurteilung_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_verurteilung_delikt FOREIGN KEY (delikt_id)
        REFERENCES delikt (delikt_id),
    CONSTRAINT ck_verurteilung_flag CHECK (
        bewaehrung_flag IN ('J', 'N') OR bewaehrung_flag IS NULL
    ),
    CONSTRAINT ck_verurteilung_dauer CHECK (strafdauer_monate > 0),
    CONSTRAINT ck_verurteilung_zeit CHECK (
        strafende_datum IS NULL OR strafende_datum >= urteil_datum
    )
);

-- Disziplinarhistorie
CREATE TABLE disziplinmassnahme (
    massnahme_id    NUMBER(10)   CONSTRAINT pk_disziplinmassnahme PRIMARY KEY,
    gefangener_id   NUMBER(10)   NOT NULL,
    angestellter_id NUMBER(10),
    raum_id         NUMBER(10),
    datum           DATE         NOT NULL,
    typ             VARCHAR2(30) NOT NULL,
    dauer_tage      NUMBER(4),
    beschreibung    VARCHAR2(255),
    CONSTRAINT fk_dm_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_dm_angestellter FOREIGN KEY (angestellter_id)
        REFERENCES angestellter (angestellter_id),
    CONSTRAINT fk_dm_raum FOREIGN KEY (raum_id)
        REFERENCES raum (raum_id),
    CONSTRAINT ck_dm_typ CHECK (
        typ IN ('Verwarnung', 'Arrest', 'Besuchseinschraenkung', 'Sicherheitsstufe erhoeht', 'Privilegienentzug')
    ),
    CONSTRAINT ck_dm_dauer CHECK (dauer_tage IS NULL OR dauer_tage >= 0)
);

-- Anwalt als Subtyp von Besucher (1:1)
CREATE TABLE anwalt (
    anwalt_id       NUMBER(10)    CONSTRAINT pk_anwalt PRIMARY KEY,
    besucher_id     NUMBER(10)    NOT NULL,
    kanzlei_name    VARCHAR2(100) NOT NULL,
    fachgebiet      VARCHAR2(50),
    kammer_nummer   VARCHAR2(50),
    telefon_kanzlei VARCHAR2(50),
    email_kanzlei   VARCHAR2(255),
    CONSTRAINT fk_anwalt_besucher FOREIGN KEY (besucher_id)
        REFERENCES besucher (besucher_id),
    CONSTRAINT uq_anwalt_besucher UNIQUE (besucher_id)
);

-- Mandatsbeziehungen zwischen Gefangenen und Anwaelten
CREATE TABLE gefangener_anwalt (
    gefangener_anwalt_id NUMBER(10)   CONSTRAINT pk_gefangener_anwalt PRIMARY KEY,
    gefangener_id        NUMBER(10)   NOT NULL,
    anwalt_id            NUMBER(10)   NOT NULL,
    mandat_ab            DATE         NOT NULL,
    mandat_bis           DATE,
    typ                  VARCHAR2(30),
    bemerkung            VARCHAR2(255),
    CONSTRAINT fk_ga_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_ga_anwalt FOREIGN KEY (anwalt_id)
        REFERENCES anwalt (anwalt_id),
    CONSTRAINT ck_ga_typ CHECK (
        typ IN ('Pflichtverteidiger', 'Wahlverteidiger', 'Notanwalt') OR typ IS NULL
    ),
    CONSTRAINT ck_ga_zeitraum CHECK (mandat_bis IS NULL OR mandat_bis >= mandat_ab)
);

-- Therapieangebot-Katalog
CREATE TABLE therapieart (
    therapieart_id     NUMBER(10)    CONSTRAINT pk_therapieart PRIMARY KEY,
    bezeichnung        VARCHAR2(100) NOT NULL,
    kategorie          VARCHAR2(30),
    standard_dauer_min NUMBER(4),
    beschreibung       VARCHAR2(255),
    CONSTRAINT ck_therapieart_kategorie CHECK (
        kategorie IN ('Einzel', 'Gruppe', 'Medizinisch', 'Psychologisch', 'Sport') OR kategorie IS NULL
    ),
    CONSTRAINT ck_therapieart_dauer CHECK (standard_dauer_min IS NULL OR standard_dauer_min > 0)
);

-- Therapiesitzungen je Gefangener
CREATE TABLE therapie (
    therapie_id     NUMBER(10)   CONSTRAINT pk_therapie PRIMARY KEY,
    gefangener_id   NUMBER(10)   NOT NULL,
    therapieart_id  NUMBER(10)   NOT NULL,
    datum           DATE         NOT NULL,
    dauer_min       NUMBER(4),
    angestellter_id NUMBER(10),
    raum_id         NUMBER(10),
    status          VARCHAR2(20) DEFAULT 'geplant',
    bemerkung       VARCHAR2(255),
    CONSTRAINT fk_therapie_gefangener FOREIGN KEY (gefangener_id)
        REFERENCES gefangener (gefangener_id),
    CONSTRAINT fk_therapie_therapieart FOREIGN KEY (therapieart_id)
        REFERENCES therapieart (therapieart_id),
    CONSTRAINT fk_therapie_angestellter FOREIGN KEY (angestellter_id)
        REFERENCES angestellter (angestellter_id),
    CONSTRAINT fk_therapie_raum FOREIGN KEY (raum_id)
        REFERENCES raum (raum_id),
    CONSTRAINT ck_therapie_status CHECK (
        status IN ('geplant', 'durchgefuehrt', 'abgebrochen') OR status IS NULL
    ),
    CONSTRAINT ck_therapie_dauer CHECK (dauer_min IS NULL OR dauer_min > 0)
);

-- Indizes fuer Fremdschluessel
CREATE INDEX idx_angestellter_standort_id    ON angestellter (standort_id);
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
CREATE INDEX idx_schulbildung_person_id      ON schulbildung (person_id);
CREATE INDEX idx_ausbildung_person_id        ON ausbildung (person_id);
CREATE INDEX idx_lieferung_lieferant_id      ON lieferung (lieferant_id);
CREATE INDEX idx_lieferung_standort_id       ON lieferung (standort_id);
CREATE INDEX idx_lieferposition_lieferung_id ON lieferposition (lieferung_id);
CREATE INDEX idx_lieferposition_artikel_id   ON lieferposition (artikel_id);
CREATE INDEX idx_verurteilung_gefangener_id  ON verurteilung (gefangener_id);
CREATE INDEX idx_verurteilung_delikt_id      ON verurteilung (delikt_id);
CREATE INDEX idx_disziplinmassnahme_gefangener_id   ON disziplinmassnahme (gefangener_id);
CREATE INDEX idx_disziplinmassnahme_angestellter_id ON disziplinmassnahme (angestellter_id);
CREATE INDEX idx_disziplinmassnahme_raum_id         ON disziplinmassnahme (raum_id);
CREATE INDEX idx_ga_gefangener_id             ON gefangener_anwalt (gefangener_id);
CREATE INDEX idx_ga_anwalt_id                 ON gefangener_anwalt (anwalt_id);
CREATE INDEX idx_therapie_gefangener_id       ON therapie (gefangener_id);
CREATE INDEX idx_therapie_therapieart_id      ON therapie (therapieart_id);
CREATE INDEX idx_therapie_angestellter_id     ON therapie (angestellter_id);
CREATE INDEX idx_therapie_raum_id             ON therapie (raum_id);
CREATE INDEX idx_verurteilung_gefangener_datum ON verurteilung (gefangener_id, urteil_datum DESC);
CREATE INDEX idx_disziplinmassnahme_gefangener_datum ON disziplinmassnahme (gefangener_id, datum DESC);
CREATE INDEX idx_therapie_gefangener_datum    ON therapie (gefangener_id, datum DESC);
CREATE INDEX idx_lieferung_standort_datum     ON lieferung (standort_id, lieferdatum DESC);


-- ByPh4ntomic/LeonardoParrino

