# LockUpLogic – Skripte & Abläufe
Erstellt am: 2025-12-05  
Stand: 2025-12-05  
ByPh4ntomic/LeonardoParrino

## Reihenfolge der SQL-Skripte
1. `00_drop_rueckbau.sql` – alte Views/Tabellen löschen (sauberer Start).
2. `01_schema_definition_schemadefinition.sql` – DDL anlegen (Tabellen, Constraints, Indizes).
3. `02_seeds_fiktive_daten.sql` – Demodaten laden (endet mit COMMIT).
4. `03_views_ansichten.sql` – Views erzeugen.
5. `04_queries_abfragen.sql` – Beispielabfragen (SELECT-only).
6. `05_complex_queries_komplexe_abfragen.sql` – erweiterte Beispielabfragen (SELECT-only).
7. `06_placeholder_query_platzhalter_abfrage.sql` – leere Vorlage zum Einfügen eigener SQLs.
8. `07_versioncheck_versionspruefung.sql` – DB-Version anzeigen.

## Ordnerstruktur (Kurz)
- `sql/` – alle Skripte in obiger Reihenfolge.
- `docu/` – Dokumentation (Markdown + TXT) zum Modell und Ablauf.
- `cdbs/`, `cdms/` – Modell-Dateien.
- `aps/`, `archiv/`, `assets/`, `web/` – weitere Projektdaten/Assets.

## Hinweise
- Skripte sind bilingual benannt nach Schema `NN_englisch_deutsch.sql` (zweistellige Nummer, erst EN-Kurztitel, dann DE-Begriff).
- Formatierungen/Prompts sind DE/EN in den Abfrage-Skripten.
- Keine Commits in den Abfrage-Skripten n�tig; sie sind READ-only.








