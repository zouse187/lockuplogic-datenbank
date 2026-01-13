package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.ResultSet;

import javafx.collections.ObservableList;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.ComboBox;
import javafx.scene.control.Label;
import javafx.scene.control.TableView;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class Abfragen {

    public static void abfragen(Stage stage, Connection con, String user) {
        // TableView zur Anzeige der Abfrageergebnisse
        TableView<ObservableList<String>> queryTable = new TableView<>();

        // Status-Label für Abfrageergebnisse
        Label status = new Label();

        // Usecase Dropdown
        ComboBox<String> usecaseDropdown = new ComboBox<>();
        usecaseDropdown.getItems().addAll(
            "Durchschnittliche Haftstrafe pro Delikt",
            "In welcher Zelle liegt welcher Gefangene",
            "Kapazitätsplanung",
            "Personal und Organisation",
            "Therapie-Monitoring",
            "Wer sitzt aktuell im Gefängnis",
            "Wie hoch sind die Ausgaben pro Lieferant",
            "Gefangene mit aktiven Therapien in den letzten 6 Monaten",
            "Lieferanten‑Performance (gelieferte Menge und Wert für abgeschlosseneteilweise Lieferungen)"
        );
        usecaseDropdown.setPromptText("Usecase auswählen");

        // Aktion bei Auswahl eines Usecases
        usecaseDropdown.setOnAction(e -> {
            // Ausgewählten Usecase ermitteln und entsprechende Abfrage ausführen
            String selected = usecaseDropdown.getValue();
            switch (selected) {
                case "Durchschnittliche Haftstrafe pro Delikt" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT d.Bezeichnung, AVG(v.Strafdauer_Monate) as Durchschnitt_Monate
                                                            FROM Verurteilung v
                                                            JOIN Delikt d ON v.Delikt_ID = d.Delikt_ID
                                                            GROUP BY d.Bezeichnung"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "In welcher Zelle liegt welcher Gefangene" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT p.Nachname, b.VON_DATUM, b.Zelle_ID, z.Max_Belegung
                                                            FROM Belegung b
                                                            JOIN Gefangener g ON b.Gefangener_ID = g.Gefangener_ID
                                                            JOIN Person p ON g.Person_ID = p.Person_ID
                                                            JOIN Zelle z ON b.Zelle_ID = z.Zelle_ID
                                                            WHERE b.Bis_Datum IS NULL"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Kapazitätsplanung" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT 
                                                                z.Zelle_ID, 
                                                                z.Max_Belegung, 
                                                                COUNT(b.Gefangener_ID) AS Aktuelle_Belegung,
                                                                (z.Max_Belegung - COUNT(b.Gefangener_ID)) AS Freie_Plaetze
                                                            FROM Zelle z
                                                            LEFT JOIN Belegung b ON z.Zelle_ID = b.Zelle_ID 
                                                                AND (b.Bis_Datum IS NULL OR b.Bis_Datum > SYSDATE)
                                                            GROUP BY z.Zelle_ID, z.Max_Belegung
                                                            HAVING COUNT(b.Gefangener_ID) < z.Max_Belegung
                                                            ORDER BY Freie_Plaetze DESC"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Personal und Organisation" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT m.Nachname AS Mitarbeiter, v.Nachname AS Vorgesetzter
                                                            FROM Angestellter a1
                                                            JOIN Person m ON a1.Person_ID = m.Person_ID
                                                            LEFT JOIN Angestellter a2 ON a1.Vorgesetzten_ID = a2.Angestellter_ID
                                                            LEFT JOIN Person v ON a2.Person_ID = v.Person_ID"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Therapie-Monitoring" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT 
                                                                p.Nachname, 
                                                                ta.Bezeichnung AS Therapieart, 
                                                                t.Datum, 
                                                                t.Dauer_Min, 
                                                                t.Bemerkung
                                                            FROM THERAPIE t
                                                            JOIN THERAPIEART ta ON t.THERAPIEART_ID = ta.THERAPIEART_ID
                                                            JOIN GEFANGENER g ON t.GEFANGENER_ID = g.GEFANGENER_ID
                                                            JOIN PERSON p ON g.PERSON_ID = p.PERSON_ID
                                                            ORDER BY t.Datum DESC"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Wer sitzt aktuell im Gefängnis" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT p.Vorname, p.Nachname, z.ZELLE_ID, g.Eintrittsdatum, g.Sicherheitsstufe
                                                            FROM Person p
                                                            JOIN Gefangener g ON p.Person_ID = g.Person_ID
                                                            JOIN Belegung b ON g.GEFANGENER_ID = b.GEFANGENER_ID
                                                            JOIN Zelle z ON b.ZELLE_ID = z.ZELLE_ID
                                                            WHERE b.BIS_DATUM IS NULL OR b.BIS_DATUM > SYSDATE"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Wie hoch sind die Ausgaben pro Lieferant" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT l.Name, SUM(lp.Menge * lp.Einzelpreis) as Gesamtumsatz
                                                            FROM Lieferant l
                                                            JOIN Lieferung lie ON l.Lieferant_ID = lie.Lieferant_ID
                                                            JOIN Lieferposition lp ON lie.Lieferung_ID = lp.Lieferung_ID
                                                            GROUP BY l.Name"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Gefangene mit aktiven Therapien in den letzten 6 Monaten" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT
                                                            g.GEFANGENER_ID,
                                                            p.VORNAME || ' ' || p.NACHNAME AS NAME,
                                                            COUNT(ts.GEFANGENER_ID) AS THERAPIEN_6M,
                                                            MAX(ts.DATUM) AS LETZTE_THERAPIE
                                                            FROM GEFANGENER g
                                                            JOIN PERSON p
                                                            ON p.PERSON_ID = g.PERSON_ID
                                                            JOIN THERAPIE ts
                                                            ON ts.GEFANGENER_ID = g.GEFANGENER_ID
                                                            AND ts.DATUM >= ADD_MONTHS(TRUNC(SYSDATE), -6)
                                                            GROUP BY g.GEFANGENER_ID, p.VORNAME, p.NACHNAME
                                                            ORDER BY THERAPIEN_6M DESC, LETZTE_THERAPIE DESC"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
                case "Lieferanten‑Performance (gelieferte Menge und Wert für abgeschlosseneteilweise Lieferungen)" -> {
                    try {
                        // SQL-Abfrage ausführen
                        ResultSet rs = Db.executeQuery(con, """
                                                            SELECT
                                                            li.LIEFERANT_ID,
                                                            li.NAME AS LIEFERANT_NAME,
                                                            COUNT(DISTINCT l.LIEFERUNG_ID) AS ANZAHL_LIEFERUNGEN,
                                                            NVL(SUM(NVL(lp.MENGE,0)),0) AS GESAMT_MENGE,
                                                            ROUND(NVL(SUM(NVL(lp.MENGE,0) * NVL(lp.EINZELPREIS,0)),0), 2) AS GESAMT_WERT,
                                                            COUNT(DISTINCT lp.ARTIKEL_ID) AS DISTINCT_ARTIKEL,
                                                            MAX(l.LIEFERDATUM) AS LETZTE_LIEFERUNG
                                                            FROM LIEFERANT li
                                                            JOIN LIEFERUNG l ON l.LIEFERANT_ID = li.LIEFERANT_ID
                                                            LEFT JOIN LIEFERPOSITION lp ON lp.LIEFERUNG_ID = l.LIEFERUNG_ID
                                                            WHERE l.STATUS IN ('abgeschlossen', 'teilweise')   -- nur abgeschlossene/teilweise Lieferungen betrachten
                                                            GROUP BY li.LIEFERANT_ID, li.NAME
                                                            ORDER BY GESAMT_MENGE DESC, GESAMT_WERT DESC"""
                        );
                        // Ergebnis in die Tabelle laden
                        Db.loadResultSetIntoTable(rs, queryTable);
                        status.setText("✅ Abfrage erfolgreich ausgeführt");
                    } catch (Exception ex) {
                        status.setText("❌ Fehler: " + ex.getMessage());
                    }
                }
            }
        });

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            App.showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, usecaseDropdown, queryTable, status, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Abfragen");
        stage.setScene(new Scene(root, 600, 400));
    }
    
}
