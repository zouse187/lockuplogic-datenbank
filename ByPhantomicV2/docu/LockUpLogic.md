# LockUpLogic Datenmodell (Markdown-Overview)

## Inhaltsverzeichnis

- [Legende & Schnellzugriff](#legende--schnellzugriff)
- [Entitaeten und Attribute (geclustert)](#entitaeten-und-attribute-geclustert)
- [Beziehungen (Barker-Notation) nach Themen](#beziehungen-barker-notation-nach-themen)
- [Fachliche und technische Annahmen (vollstaendig)](#fachliche-und-technische-annahmen-vollstaendig)
- [Minimal-Checkliste DB-Aufbau (Ablauf)](#minimal-checkliste-db-aufbau-ablauf)
  - [0. Verbindung](#0-verbindung)
  - [1. Drop (00_drop_rueckbau.sql)](#1-drop-00_drop_rueckbausql)
  - [2. Schema (01_schema_definition_schemadefinition.sql)](#2-schema-01_schema_definition_schemadefinitionsql)
  - [3. Seed (02_seeds_fiktive_daten.sql)](#3-seed-02_seeds_fiktive_datensql)
  - [4. Views (03_views_ansichten.sql)](#4-views-03_views_ansichtensql)
  - [5. Beispielabfragen (04_queries_abfragen.sql)](#5-beispielabfragen-04_queries_abfragensql)
  - [6. Frontend-Doku (LockUpLogichtml)](#6-frontend-doku-lockuplogichtml)
  - [7. Standardablauf](#7-standardablauf)
- [Hinweis zu den Erweiterungen](#hinweis-zu-den-erweiterungen)
- [Erweiterungen (Zusaetzliche Entitaeten)](#erweiterungen-zusaetzliche-entitaeten)
  - [Bildung](#bildung)
  - [Versorgung](#versorgung)
  - [Therapie](#therapie)

## Legende & Schnellzugriff

- Notation: `#` = Primary Key, `*` = Pflicht, `o` = optional. Barker-Kardinalitaeten: `||` = genau 1, `o|` = optional 1, `|{` = mind. 1 bis viele, `o{` = 0 bis viele.
- Abschnitte: Entitaeten, Beziehungen, Annahmen, Minimal-Checkliste, Erweiterungen.

## Entitaeten und Attribute (geclustert)

### Personen & Rollen
- `PERSON`: #person_id, *vorname, *nachname, *geburtsdatum, o geschlecht, *strasse, *plz, *ort, o telefon, o email (unique)
  - `GEFANGENER`: #gefangener_id, *eintrittsdatum, o entlassungsdatum, o sicherheitsstufe (Niedrig/Mittel/Hoch), *akt_status (inhaftiert/entlassen/verlegt)
  - `ANGESTELLTER`: #angestellter_id, *rolle, o abteilung, *einstellungsdatum, *standort_id
  - `BESUCHER`: #besucher_id, *registriert_am, o bemerkung

### Infrastruktur
- `STANDORT`: #standort_id, *name, *strasse, *plz, *ort
- `GEBAEUDE`: #gebaeude_id, *standort_id, *bezeichnung, o bauart
- `RAUM`: #raum_id, *gebaeude_id, *raumnr, *typ (z. B. Zelle/Arbeitsraum/Besuchsraum)
- `ZELLE` (Subset RAUM): #zelle_id, *raum_id, *max_belegung, o sicherheitsstufe (Niedrig/Mittel/Hoch)

### Unterbringung & Einsatz
- `BELEGUNG`: #belegung_id, *gefangener_id, *zelle_id, *von_datum, o bis_datum
- `BESCHAEFTIGUNG`: #beschaeftigung_id, *bezeichnung, o beschreibung, o ort_raum_id
- `GEFANGENER_BESCHAEFTIGUNG`: #gefangener_beschaeftigung_id, *gefangener_id, *beschaeftigung_id, *von_datum, o bis_datum

### Risiko & Besuch
- `RISIKOKAT`: #risikokat_id, *code, *bezeichnung, o beschreibung
- `GEFANGENER_RISIKO`: #gefangener_risiko_id, *gefangener_id, *risikokat_id, *gueltig_ab, o gueltig_bis
- `BESUCH`: #besuch_id, *gefangener_id, *besucher_id, *raum_id, *besuchsdatum, o bemerkung

### Recht & Disziplin
- `DELIKT`: #delikt_id, *code, *bezeichnung, o beschreibung, o max_strafe_monate
- `VERURTEILUNG`: #verurteilung_id, *gefangener_id, *delikt_id, *urteil_datum, *strafdauer_monate, o strafende_datum, o bewaehrung_flag (J/N), o gericht, o aktenzeichen
- `DISZIPLINMASSNAHME`: #massnahme_id, *gefangener_id, o angestellter_id, o raum_id, *datum, *typ, o dauer_tage, o beschreibung

### Rechtliche Vertretung
- `ANWALT` (Subtyp BESUCHER): #anwalt_id, *besucher_id, *kanzlei_name, o fachgebiet, o kammer_nummer, o telefon_kanzlei, o email_kanzlei
- `GEFANGENER_ANWALT`: #gefangener_anwalt_id, *gefangener_id, *anwalt_id, *mandat_ab, o mandat_bis, o typ, o bemerkung

### Bildung
- `SCHULBILDUNG`: #schulbildung_id, *person_id, *abschlussart, o schulname, o ort, o abschluss_jahr, o bemerkung
- `AUSBILDUNG`: #ausbildung_id, *person_id, *bezeichnung, o betrieb_name, o ort, o beginn_datum, o ende_datum, o abschlussart, o bemerkung

### Versorgung (Lieferkette)
- `LIEFERANT`: #lieferant_id, *name, o typ, o strasse, o plz, o ort, o telefon, o email, o status
- `ARTIKEL`: #artikel_id, *bezeichnung, o kategorie, o einheit, o bemerkung
- `LIEFERUNG`: #lieferung_id, *lieferant_id, *standort_id, *lieferdatum, o status, o bemerkung
- `LIEFERPOSITION`: #lieferposition_id, *lieferung_id, *artikel_id, *menge, o einzelpreis, o bemerkung

### Therapie
- `THERAPIEART`: #therapieart_id, *bezeichnung, o kategorie, o standard_dauer_min, o beschreibung
- `THERAPIE`: #therapie_id, *gefangener_id, *therapieart_id, *datum, o dauer_min, o angestellter_id, o raum_id, o status, o bemerkung

## Beziehungen (Barker-Notation) nach Themen

### Rollen & Personen
- PERSON ||--o{ GEFANGENER / ANGESTELLTER / BESUCHER
- PERSON ||--o{ SCHULBILDUNG / AUSBILDUNG

### Infrastruktur & Belegung
- STANDORT ||--o{ GEBAEUDE ||--o{ RAUM ||--o{ ZELLE ||--o{ BELEGUNG
- STANDORT ||--o{ LIEFERUNG

### Historien & Arbeit
- GEFANGENER ||--o{ BELEGUNG / GEFANGENER_BESCHAEFTIGUNG / GEFANGENER_RISIKO / BESUCH / VERURTEILUNG / DISZIPLINMASSNAHME / GEFANGENER_ANWALT / THERAPIE
- BESCHAEFTIGUNG ||--o{ GEFANGENER_BESCHAEFTIGUNG
- RISIKOKAT ||--o{ GEFANGENER_RISIKO
- RAUM o|--o{ BESUCH / DISZIPLINMASSNAHME / THERAPIE
- ANGESTELLTER o|--o{ DISZIPLINMASSNAHME / THERAPIE

### Recht & Mandate
- DELIKT ||--o{ VERURTEILUNG
- ANWALT ||--o{ GEFANGENER_ANWALT
- BESUCHER ||--o{ BESUCH / ANWALT

### Versorgung & Therapie
- LIEFERANT ||--o{ LIEFERUNG ||--o{ LIEFERPOSITION }--|| ARTIKEL
- THERAPIEART ||--o{ THERAPIE

## Fachliche und technische Annahmen (vollstaendig)

1. Eine reale Person existiert genau einmal; Rollen (Gefangener, Angestellter, Besucher) sind Subtypen. Keine Mehrfachrolle pro Person.

2. Ein Gefangener hat zu einem Zeitpunkt hoechstens eine aktive Belegung.

3. Sicherheitsstufen nur Niedrig/Mittel/Hoch fuer Zellen und Gefangene.

4. Beschaeftigungen/Risiken sind nicht ueberlappend; Intervalle sind zusammenhaengend.

5. Aktive Gefangene = Status inhaftiert; entlassen/verlegt = nicht aktiv.

6. "Aktuell" bezieht sich auf SYSDATE in allen Views.

7. Hierarchie: Zelle -> Raum -> Gebaeude -> Standort (jeweils genau eins).

8. Kapazitaet einer Zelle = max_belegung; frei = max_belegung minus aktuelle Belegung.

9. Seed-Daten sind Beispiele, keine Vollabdeckung aller Faelle.

10. Besuche finden nur in definierten Besuchsraeumen statt.

11. Fachliche Konflikte (z. B. Ueberbelegung) werden nicht technisch verhindert, sondern ausgewertet.

12. Jeder Angestellte hat genau einen Standort.

13. Jede Verurteilung hat genau ein Hauptdelikt und eine Strafdauer; Bewaehrung_flag = J/N.

14. Disziplinmassnahme ist punktuell; verantwortlicher Angestellter/Raum optional. Anwaelte sind Subtypen von Besuchern; mehrere Mandate pro Gefangener moeglich.

15. Schulbildung/Ausbildung: mehrere Eintraege pro Person; Abschlussarten sind eingeschraenkt; Intervalle muessen konsistent sein.

16. Therapien: Einzelsitzungen mit Status (geplant/durchgefuehrt/abgebrochen); Dauer kann Standard der Therapieart nutzen; Therapeut/Raum optional.

17. Lieferkette: Lieferung hat genau einen Lieferant und Standort; Status geplant/geliefert/storniert; stornierte behalten Historie.

## Minimal-Checkliste DB-Aufbau (Ablauf)

### 0. Verbindung
- Verbindung in SQL Developer herstellen (Arbeitsblatt oeffnen).

### 1. Drop (00_drop_rueckbau.sql)
- `00_drop_rueckbau.sql` ausfuehren (F5) -> alte Views/Tabellen entfernen; "does not exist" ist ok.

### 2. Schema (01_schema_definition_schemadefinition.sql)
- `01_schema_definition_schemadefinition.sql` ausfuehren -> Tabellen, Constraints, Indizes erzeugen; im Objekt-Browser pruefen.

### 3. Seed (02_seeds_fiktive_daten.sql)
- `02_seeds_fiktive_daten.sql` ausfuehren -> Testdaten laden (endet mit COMMIT).

### 4. Views (03_views_ansichten.sql)
- `03_views_ansichten.sql` ausfuehren -> Views erzeugen (`vw_gefangener_aktuell`, `vw_zellen_auslastung`, `vw_gefangener_beschaeftigung`, `vw_gefangener_risiko`, `vw_besuche`, `vw_gefangener_strafen`, `vw_gefangener_disziplin`, `vw_person_bildung`, `vw_lieferungen_uebersicht`, `vw_gefangener_therapie`).

### 5. Beispielabfragen (04_queries_abfragen.sql)
- `04_queries_abfragen.sql` ausfuehren -> Beispielabfragen/Reports (keine DML).

### 6. Frontend-Doku (LockUpLogic.html)
- `LockUpLogic.html` oeffnen -> Abfragen dokumentiert, zum Kopieren ins SQL-Tool.

### 7. Standardablauf
- Verbinden -> Drop -> Schema -> Seed -> Views -> Queries -> HTML-Doku nutzen.

## Erweiterungen (Zusaetzliche Entitaeten)

### Bildung
- `SCHULBILDUNG`: Schulische Abschluesse je Person; PERSON ||--o{ SCHULBILDUNG.
- `AUSBILDUNG`: Berufliche Ausbildung je Person; PERSON ||--o{ AUSBILDUNG.

### Versorgung
- `LIEFERANT`: Externe Firmen.
- `ARTIKEL`: Katalog bestellbarer Gueter.
- `LIEFERUNG`: Lieferung von Lieferant an Standort mit Datum/Status; LIEFERANT ||--o{ LIEFERUNG, STANDORT ||--o{ LIEFERUNG.
- `LIEFERPOSITION`: Positionen einer Lieferung; LIEFERUNG ||--o{ LIEFERPOSITION }--|| ARTIKEL.

### Therapie
- `THERAPIEART`: Katalog Therapieangebote.
- `THERAPIE`: Einzelne Sitzung; GEFANGENER ||--o{ THERAPIE, THERAPIEART ||--o{ THERAPIE, optional ANGESTELLTER o|--o{ THERAPIE, RAUM o|--o{ THERAPIE.

## Hinweis zu den Erweiterungen

Die beiden Erweiterungsdokumente (`LockUpLogic-ErweiterungEntitaeten.txt` und `LockUpLogic-ErweiterungEntitaeten!2!.txt`) fuegen zusaetzliche Fachobjekte hinzu (Bildung, Lieferkette, Therapie), um das Modell umfangreicher und fachlich realistischer zu machen. Sie ergaenzen das Basis-ERD um:
- Bildungs-Historien je Person (Schulbildung, Ausbildung),
- Beschaffungsprozesse (Lieferant, Artikel, Lieferung, Lieferposition),
- Therapeutische Angebote und Sitzungen (Therapieart, Therapie) inklusive optionaler Kopplung an Mitarbeitende und Raeume.


ByPh4ntomic/LeonardoParrino






