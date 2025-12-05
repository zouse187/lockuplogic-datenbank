-- +--------------------------------------------------------------------------+
-- | LockUpLogic - Gefaengnisverwaltung (IFM-1.3 Datenbanken)                 |
-- | Skript: 00_drop_rueckbau.sql - Rueckbau aller Views und Tabellen         |
-- | Zweck: Sauberer Neustart des Schemas vor erneuter Installation           |
-- | Autor: Phantomic                                                         |
-- +--------------------------------------------------------------------------+
-- Kurz erklaert:
-- - Entfernt zuerst alle Views, dann alle Tabellen (CASCADE CONSTRAINTS).
-- - Vor Neuinstallation einmal ausfuehren, damit das Schema sauber ist.

DROP VIEW vw_lieferungen_uebersicht;
DROP VIEW vw_gefangener_therapie;
DROP VIEW vw_person_bildung;
DROP VIEW vw_gefangener_disziplin;
DROP VIEW vw_gefangener_strafen;
DROP VIEW vw_besuche;
DROP VIEW vw_gefangener_risiko;
DROP VIEW vw_gefangener_beschaeftigung;
DROP VIEW vw_zellen_auslastung;
DROP VIEW vw_gefangener_aktuell;

DROP TABLE gefangener_anwalt CASCADE CONSTRAINTS;
DROP TABLE anwalt CASCADE CONSTRAINTS;
DROP TABLE disziplinmassnahme CASCADE CONSTRAINTS;
DROP TABLE therapie CASCADE CONSTRAINTS;
DROP TABLE therapieart CASCADE CONSTRAINTS;
DROP TABLE lieferposition CASCADE CONSTRAINTS;
DROP TABLE lieferung CASCADE CONSTRAINTS;
DROP TABLE artikel CASCADE CONSTRAINTS;
DROP TABLE lieferant CASCADE CONSTRAINTS;
DROP TABLE verurteilung CASCADE CONSTRAINTS;
DROP TABLE delikt CASCADE CONSTRAINTS;
DROP TABLE ausbildung CASCADE CONSTRAINTS;
DROP TABLE schulbildung CASCADE CONSTRAINTS;
DROP TABLE besuch CASCADE CONSTRAINTS;
DROP TABLE gefangener_risiko CASCADE CONSTRAINTS;
DROP TABLE gefangener_beschaeftigung CASCADE CONSTRAINTS;
DROP TABLE belegung CASCADE CONSTRAINTS;
DROP TABLE beschaeftigung CASCADE CONSTRAINTS;
DROP TABLE zelle CASCADE CONSTRAINTS;
DROP TABLE raum CASCADE CONSTRAINTS;
DROP TABLE gebaeude CASCADE CONSTRAINTS;
DROP TABLE standort CASCADE CONSTRAINTS;
DROP TABLE angestellter CASCADE CONSTRAINTS;
DROP TABLE besucher CASCADE CONSTRAINTS;
DROP TABLE gefangener CASCADE CONSTRAINTS;
DROP TABLE risikokat CASCADE CONSTRAINTS;
DROP TABLE person CASCADE CONSTRAINTS;


-- ByPh4ntomic/LeonardoParrino
