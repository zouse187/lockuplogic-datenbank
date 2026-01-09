package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import javafx.application.Application;
import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.scene.Node;
import javafx.scene.Scene;
import javafx.scene.control.Alert;
import javafx.scene.control.Button;
import javafx.scene.control.ChoiceBox;
import javafx.scene.control.ComboBox;
import javafx.scene.control.DatePicker;
import javafx.scene.control.Label;
import javafx.scene.control.PasswordField;
import javafx.scene.control.TableView;
import javafx.scene.control.TextField;
import javafx.scene.control.ToggleButton;
import javafx.scene.layout.HBox;
import javafx.scene.layout.Priority;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class App extends Application {

    // Login Fenster
    @Override
    public void start(Stage stage) {
        stage.setTitle("Oracle Login");

        // Benutzername und Passwort Eingabefelder
        TextField tfUser = new TextField();
        tfUser.setPromptText("Username");

        PasswordField pfPass = new PasswordField();
        pfPass.setPromptText("Password");

        // sichtbares TextField, das den gleichen Text wie das PasswordField zeigt
        TextField tfPassVisible = new TextField();
        tfPassVisible.setPromptText("Password");
        tfPassVisible.setVisible(false);
        tfPassVisible.setManaged(false);
        tfPassVisible.textProperty().bindBidirectional(pfPass.textProperty());

        // Toggle-Button zum Ein-/Ausblenden des Passworts
        ToggleButton btnShow = new ToggleButton("👁");
        btnShow.setFocusTraversable(false);
        btnShow.setOnAction(e -> {
            boolean show = btnShow.isSelected();
            tfPassVisible.setVisible(show);
            tfPassVisible.setManaged(show);
            pfPass.setVisible(!show);
            pfPass.setManaged(!show);
            if (show) tfPassVisible.requestFocus(); else pfPass.requestFocus();
        });

        // Status-Label für Login-Ergebnisse
        Label status = new Label();

        // Login-Button
        Button btnLogin = new Button("Verbinden");
        btnLogin.setOnAction(e -> {
            String user = tfUser.getText();
            String pass = pfPass.getText();

            try {
                // Datenbankverbindung herstellen
                Connection con = Db.connect(user, pass);
                status.setText("✅ Verbindung OK");

                // nach erfolgreichem Login: Hauptfenster öffnen
                showMainWindow(stage, con, user);

            } catch (Exception ex) {
                status.setText("❌ Login/Verbindung fehlgeschlagen: " + ex.getMessage());
            }
        });

        // Passwort-Eingabe + Toggle in einer Zeile
        HBox passRow = new HBox(8);
        HBox.setHgrow(pfPass, Priority.ALWAYS);
        HBox.setHgrow(tfPassVisible, Priority.ALWAYS);
        pfPass.setMaxWidth(Double.MAX_VALUE);
        tfPassVisible.setMaxWidth(Double.MAX_VALUE);
        passRow.getChildren().addAll(pfPass, tfPassVisible, btnShow);

        // Layout
        VBox root = new VBox(10,
            new Label("Bitte DB-Zugang eingeben:"),
            tfUser,
            passRow,
            btnLogin,
            status
        );
        root.setStyle("-fx-padding: 20;");

        stage.setScene(new Scene(root, 420, 220));
        stage.show();
    }

    // Hauptfenster nach Login
    private void showMainWindow(Stage stage, Connection con, String user) {
        Label lbl = new Label("Angemeldet als: " + user);

        // Buttons für die verschiedenen Aktionen
        Button btnAbfragen = new Button("Usecases");
        btnAbfragen.setPrefWidth(85);
        btnAbfragen.setPrefHeight(15);
        btnAbfragen.setOnAction(e -> {
            abfragenWindow(stage, con, user);
        });

        Button btnUpdate = new Button("Ändern");
        btnUpdate.setPrefWidth(85);
        btnUpdate.setPrefHeight(15);
        btnUpdate.setTranslateX(100);
        btnUpdate.setTranslateY(-36);
        btnUpdate.setOnAction(e -> {
            updateWindow(stage, con, user);
        });

        Button btnDelete = new Button("Löschen");
        btnDelete.setPrefWidth(85);
        btnDelete.setPrefHeight(15);
        btnDelete.setTranslateY(-31);
        btnDelete.setOnAction(e -> {
            deleteWindow(stage, con, user);
        });

        Button btnInsert = new Button("Einfügen");
        btnInsert.setPrefWidth(85);
        btnInsert.setPrefHeight(15);
        btnInsert.setTranslateX(100);
        btnInsert.setTranslateY(-67);
        btnInsert.setOnAction(e -> {
            insertWindow(stage, con, user);
        });

        Button btnClose = new Button("Abmelden");
        btnClose.setStyle("-fx-background-color: #ff0000ff");
        btnClose.setTranslateY(-62);
        btnClose.setOnAction(e -> {
            try { con.close(); } catch (Exception ignored) {}
            // Zurück zum Login: App neu starten ist unschön, besser: Login-Szene wieder setzen.
            start(stage);
        });

        VBox root = new VBox(10, 
            lbl, 
            btnAbfragen,
            btnUpdate,
            btnDelete,
            btnInsert,
            btnClose
        );
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Hauptfenster");
        stage.setScene(new Scene(root, 225, 180));
    }

    // Abfragen Fenster
    public void abfragenWindow(Stage stage, Connection con, String user) {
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
            "Wie hoch sind die Ausgaben pro Lieferant"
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
                                                            SELECT p.Nachname, b.Zelle_ID, z.Max_Belegung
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
                                                            SELECT p.Vorname, p.Nachname, g.Eintrittsdatum, g.Sicherheitsstufe
                                                            FROM Person p
                                                            JOIN Gefangener g ON p.Person_ID = g.Person_ID
                                                            WHERE g.Entlassungsdatum IS NULL OR g.Entlassungsdatum > SYSDATE"""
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
            }
        });

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, usecaseDropdown, queryTable, status, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Abfragen");
        stage.setScene(new Scene(root, 600, 400));
    }
    
    // Update Fenster
    public void updateWindow(Stage stage, Connection con, String user) {
        Label l = new Label("Update Fenster");

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Update");
        stage.setScene(new Scene(root, 200, 100));
    }

    // Delete Fenster
    public void deleteWindow(Stage stage, Connection con, String user) {
        // Status-Label für Lösch-Ergebnisse
        Label status = new Label();

        // Query-Tabelle, die die Tabell anzeigt, in der was gelöscht werden soll, um zu sehen wie die Tabelle aussieht
        TableView<ObservableList<String>> queryTable = new TableView<>();

        // Dropdowns und Eingabefelder
        ComboBox<String> cbTables = new ComboBox<>();
        ComboBox<String> cbColumns = new ComboBox<>();

        ChoiceBox<String> actionChoice = new ChoiceBox<>(FXCollections.observableArrayList("Delete Row", "Delete Column", "Delete Table"));
        actionChoice.setValue("Delete Row");

        TextField tfIdValue = new TextField();
        tfIdValue.setPromptText("ID/Wert zum Löschen");

        // lädt Tabellen in das Tabellen-Dropdown
        try {
            cbTables.getItems().addAll(Db.getUserTables(con));
            // Setze Standardwert auf die erste Tabelle, falls vorhanden
            if (!cbTables.getItems().isEmpty()) cbTables.setValue(cbTables.getItems().get(0));
        } catch (Exception ex) {
            status.setText("Fehler beim Laden der Tabellen: " + ex.getMessage());
        }

        // lädt Spalten basierend auf der ausgewählten Tabelle
        cbTables.setOnAction(e -> {
            String t = cbTables.getValue();
            cbColumns.getItems().clear();
            // prüft, ob eine Tabelle ausgewählt ist
            if (t != null) {
                // Spalten der Tabelle abrufen und in das Spalten-Dropdown laden
                try {
                    cbColumns.getItems().addAll(Db.getColumns(con, t));
                    if (!cbColumns.getItems().isEmpty()) cbColumns.setValue(cbColumns.getItems().get(0));
                } catch (Exception ex) {
                    status.setText("Fehler beim Laden der Spalten: " + ex.getMessage());
                }
            }

            try {
                Db.loadResultSetIntoTable(Db.executeQuery(con, "SELECT * FROM " + t), queryTable);
            } catch (Exception ex) {
                status.setText("Tabelle gibt es nicht: " + ex.getMessage());
            }

            stage.sizeToScene();
        });

        // passt die Eingabefelder basierend auf der ausgewählten Aktion an
        actionChoice.setOnAction(e -> {
            String a = actionChoice.getValue();
            boolean row = "Delete Row".equals(a);
            boolean col = "Delete Column".equals(a);
            cbColumns.setDisable(!row && !col);
            tfIdValue.setVisible(row);
            tfIdValue.setManaged(row);
        });

        // initiale Ausführung, um die Spalten der ersten Tabelle zu laden
        if (cbTables.getValue() != null) cbTables.getOnAction().handle(null);

        // Execute-Button zum Ausführen der Löschaktion
        Button btnExecute = new Button("Ausführen");
        btnExecute.setOnAction(e -> {
            String table = cbTables.getValue();
            String action = actionChoice.getValue();
            // Validierungen
            if (table == null || table.isEmpty()) { status.setText("Keine Tabelle ausgewählt"); return; }

            try {
                // prüft, welche Aktion ausgeführt werden soll
                if ("Delete Row".equals(action)) {
                    String col = cbColumns.getValue();
                    String val = tfIdValue.getText();
                    // Validierungen
                    if (col == null || col.isEmpty() || val == null || val.isEmpty()) {
                        status.setText("Spalte und Wert sind erforderlich für Zeilenlöschung");
                        return;
                    }
                    // Alert zur Bestätigung
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Zeile '" + val + "' aus Tabelle '" + table + "' wirklich löschen?");
                    aConfirm.showAndWait().filter(r -> r.getText().equals("OK") || r.getText().equals("Allow") || r.getText().equals("Yes"));
                    // Zeile löschen
                    int changed = Db.deleteRow(con, table, col, val);
                    status.setText("Gelöschte Zeilen: " + changed);
                    // aktualisiere Spaltenliste
                    cbTables.getOnAction().handle(null);

                } else if ("Delete Column".equals(action)) {
                    String col = cbColumns.getValue();
                    // Validierungen
                    if (col == null || col.isEmpty()) { status.setText("Keine Spalte ausgewählt"); return; }
                    // Alert zur Bestätigung
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Spalte '" + col + "' aus Tabelle '" + table + "' wirklich löschen?");
                    aConfirm.showAndWait().filter(r -> r.getText().equals("OK") || r.getText().equals("Allow") || r.getText().equals("Yes"));
                    // Spalte löschen
                    Db.dropColumn(con, table, col);
                    status.setText("Spalte gelöscht: " + col);
                    // aktualisiere Spaltenliste
                    cbTables.getOnAction().handle(null);

                } else if ("Drop Table".equals(action)) {
                    // Alert zur Bestätigung
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Tabelle '" + table + "' wirklich löschen? Alle Daten gehen verloren.");
                    aConfirm.showAndWait().filter(r -> r.getText().equals("OK") || r.getText().equals("Allow") || r.getText().equals("Yes"));
                    // Tabelle löschen
                    Db.dropTable(con, table);
                    status.setText("Tabelle gelöscht: " + table);
                    // aktualisiere Tabellenliste
                    cbTables.getItems().clear();
                    cbColumns.getItems().clear();
                    cbTables.getItems().addAll(Db.getUserTables(con));
                    if (!cbTables.getItems().isEmpty()) cbTables.setValue(cbTables.getItems().get(0));
                    if (cbTables.getValue() != null) cbTables.getOnAction().handle(null);
                }
            } catch (Exception ex) {
                status.setText("Fehler: " + ex.getMessage());
            }
        });

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        // Layout
        HBox tableRow = new HBox(8, new Label("Tabelle:"), cbTables);
        HBox colRow = new HBox(8, new Label("Spalte:"), cbColumns);
        HBox rowDelete = new HBox(8, new Label("Wert:"), tfIdValue);

        VBox main = new VBox(10,
            tableRow,
            colRow,
            new HBox(8, new Label("Aktion:"), actionChoice),
            rowDelete,
            new HBox(8, btnExecute, btnBack),
            status
        );

        VBox root = new VBox(10, new HBox(8, main, queryTable));

        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Delete");
        stage.setScene(new Scene(root));
        stage.sizeToScene();
    }

    // Insert Fenster
    public void insertWindow(Stage stage, Connection con, String user) {
        // Status-Label für Insert-Ergebnisse
        Label status = new Label();

        // Query-Tabelle, die die Tabell anzeigt, in der eingefügt wird, um zu sehen wie die Daten aussehen
        TableView<ObservableList<String>> queryTable = new TableView<>();

        // Tabellen-Dropdown
        ComboBox<String> cbTables = new ComboBox<>();
        cbTables.setPromptText("Tabelle auswählen");

        // lädt Tabellen in das Tabellen-Dropdown
        try {
            cbTables.getItems().addAll(Db.getUserTables(con));
        } catch (Exception ex) {
            status.setText("Fehler beim Laden der Tabellen: " + ex.getMessage());
        }

        // Dynamisches Formular für die Spalten der ausgewählten Tabelle
        VBox dynamicFomular = new VBox(10);

        HBox tableRow = new HBox(8, new Label("Tabelle:"), cbTables);

        // Insert-Button hinzufügen
        Button btnInsert = new Button("Einfügen");

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        // Hauptlayout
        VBox main = new VBox(10, 
            new HBox(8, tableRow, queryTable),
            dynamicFomular,
            btnBack,
            status
        );

        // lädt Spalten basierend auf der ausgewählten Tabelle und erstellt Eingabefelder
        cbTables.setOnAction(e -> {
            // Formular zurücksetzen
            dynamicFomular.getChildren().clear();
            String table = cbTables.getValue();

            // Spalten der Tabelle abrufen und Eingabefelder erstellen
            try {
                DatabaseMetaData meta = con.getMetaData();
                ResultSet columns = meta.getColumns(null, null, table, null);

                while (columns.next()) {
                    String colName = columns.getString("COLUMN_NAME");
                    int type = columns.getInt("DATA_TYPE");

                    Label label = new Label(colName);
                    Node inputField;

                    // Eingabefeld basierend auf dem Datentyp erstellen
                    switch (type) {
                        case java.sql.Types.VARCHAR, java.sql.Types.CHAR -> inputField = new TextField();
                        case java.sql.Types.INTEGER, java.sql.Types.NUMERIC -> {
                            TextField numberField = new TextField();
                            numberField.setPromptText("Nur Zahlen");
                            inputField = numberField;
                        }

                            case java.sql.Types.DATE -> inputField = new DatePicker();
                            default -> inputField = new TextField(); // fallback
                    }

                    // Zeile zum Formular hinzufügen
                    HBox row = new HBox(10, label, inputField);
                    dynamicFomular.getChildren().add(row);
                }

                // Zeige aktuelle Daten der Tabelle in der Query-Tabelle an
                Db.loadResultSetIntoTable(Db.executeQuery(con, "SELECT * FROM " + table), queryTable);

            } catch (Exception ex) {
                status.setText("Fehler beim Laden Der Spalten: " + ex.getMessage());
            }

            /* Wir wollte, dass der "Zurück" Button auch angezeigt wird, wenn keine Tabelle 
            im Dropdown ausgewählt ist, deshalb wird der Button hier vom main-Layout 
            entfernt und zum Fomular-Layout hinzugefügt, sobald 
            eine Tabelle ausgewählt ist. So siaht das Layout besser aus. */
            main.getChildren().remove(btnBack);
            dynamicFomular.getChildren().add(new HBox(8, btnInsert, btnBack));

            // Fenstergröße anpassen, es sind ja je nach Tabelle unterschiedlich viele Eingabefelder da
            stage.sizeToScene();

        });

        // Wenn Insert-Button geklickt wird, werden die Daten aus dem Formular gelesen und in die Datenbank eingefügt
        btnInsert.setOnAction(ev -> {
            try {
                // Spalten und Werte aus dem dynamischen Formular sammeln
                ObservableList<Node> rows = dynamicFomular.getChildren();

                // Listen für Spaltennamen und Werte
                List<String> columnsList = new ArrayList<>();
                List<String> valuesList = new ArrayList<>();

                // durch alle Zeilen des Formulars iterieren
                for (Node node : rows) {
                    // nur HBoxen verarbeiten (jede Zeile ist eine HBox)
                    if (node instanceof HBox row) {
                        Node labelNode = row.getChildren().get(0);
                        Node input = row.getChildren().get(1);

                        // In der HBox dürfen nur Label und Eingabefeld sein. Es gibt aber eine HBox mit Buttons,
                        // die überspringen wir.
                        if(!(labelNode instanceof Label)) continue;

                        // Spaltenname und Wert extrahieren
                        Label label = (Label) labelNode;
                        String colName = label.getText();
                        String value;

                        // Wert basierend auf dem Eingabefeldtyp extrahieren
                        if (input instanceof TextField tf) {
                            value = "'" + tf.getText() + "'";
                        } else if (input instanceof DatePicker dp) {
                            value = "DATE '" + dp.getValue().toString() + "'";
                        } else {
                            continue;
                        }

                        // Spaltenname und Wert zur Liste hinzufügen
                        columnsList.add(colName);
                        valuesList.add(value);
                        
                    }
                }

                // SQL INSERT Statement erstellen und ausführen
                String sql = "INSERT INTO " + cbTables.getValue() +
                        " (" + String.join(", ", columnsList) + ")" +       // String.join fügt die Listeneinträge mit Komma getrennt zusammen
                        " VALUES (" + String.join(", ", valuesList) + ")";
                
                // SQL ausführen
                Db.executeInsert(con, sql);
                status.setText("✅ Datensatz erfolgreich eingefügt");

            } catch (Exception ex) {
                status.setText("❌ Fehler: " + ex.getMessage());
            }
            
        });

        // Alle Layouts zusammenfügen zu einem großen Layout
        VBox root = new VBox(10, new HBox(8, main, queryTable));

        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Insert");
        stage.setScene(new Scene(root));
        stage.sizeToScene();
    }

    public static void main(String[] args) {
        // Start der JavaFX-Anwendung
        launch();
    }
}
