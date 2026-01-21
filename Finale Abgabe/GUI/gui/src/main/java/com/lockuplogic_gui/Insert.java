package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import javafx.collections.ObservableList;
import javafx.scene.Node;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.ComboBox;
import javafx.scene.control.DatePicker;
import javafx.scene.control.Label;
import javafx.scene.control.TableView;
import javafx.scene.control.TextField;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class Insert {

    public static void insert(Stage stage, Connection con, String user) {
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
            App.showMainWindow(stage, con, user);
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

                // für jede Spalte ein Eingabefeld erstellen
                while (columns.next()) {
                    String colName = columns.getString("COLUMN_NAME");
                    int type = columns.getInt("DATA_TYPE");

                    Label label = new Label(colName);
                    // Damit Labels nicht geschnitten werden bei langen Namen, sondern ganz angezeigt werden
                    label.setWrapText(true);
                    Node inputField;

                    // Eingabefeld basierend auf dem Datentyp erstellen
                    switch (type) {
                        // Textfeld für String-Datentypen
                        case java.sql.Types.VARCHAR, java.sql.Types.CHAR -> {
                            inputField = new TextField();
                            // Prüft ob etwas in dieser Spalte stehen muss
                            if (columns.getInt("NULLABLE") == DatabaseMetaData.columnNoNulls) {
                                ((TextField) inputField).setPromptText("Pflichtfeld");
                            } else {
                                ((TextField) inputField).setPromptText("Optional");
                            }
                        }
                        // Nur Zahlen erlauben
                        case java.sql.Types.INTEGER, java.sql.Types.NUMERIC -> {
                            TextField numberField = new TextField();
                            // Prüft ob etwas in dieser Spalte stehen muss
                            if (columns.getInt("NULLABLE") == DatabaseMetaData.columnNoNulls) {
                                numberField.setPromptText("Nur Zahlen (Pflichtfeld)");
                            } else {
                                numberField.setPromptText("Nur Zahlen (Optional)");
                            }

                            inputField = numberField;
                        }
                        // Datums- und Zeit-Eingabefeld für TIMESTAMP
                        case java.sql.Types.TIMESTAMP -> {
                            DatePicker dp = new DatePicker();
                            // Eingabefeld für Timestamp
                            TextField timestampField = new TextField();
                            // Zeit-Eingabe ist immer optional
                            timestampField.setPromptText("Time (Optional)");
                            // Prüft ob etwas in dieser Spalte stehen muss
                            if (columns.getInt("NULLABLE") == DatabaseMetaData.columnNoNulls) {
                                dp.setPromptText("Pflichtfeld");
                            } else {
                                dp.setPromptText("Optional");
                            }

                            inputField = new HBox(8, dp, timestampField);
                        }
                        default -> inputField = new TextField(); // fallback
                    }

                    // Zeile zum Formular hinzufügen
                    HBox row = new HBox(10, label, inputField);
                    dynamicFomular.getChildren().add(row);
                }

                // Zeige aktuelle Daten der Tabelle in der Query-Tabelle an
                Db.loadResultSetIntoTable(Db.executeQuery(con, "SELECT * FROM " + table + " ORDER BY 1"), queryTable);

            } catch (Exception ex) {
                status.setText("Fehler beim Laden Der Spalten: " + ex.getMessage());
            }

            /* Wir wollte, dass der "Zurück" Button auch angezeigt wird, wenn keine Tabelle 
            im Dropdown ausgewählt ist, deshalb wird der Button hier vom main-Layout 
            entfernt und zum Fomular-Layout hinzugefügt, sobald 
            eine Tabelle ausgewählt ist. So wird der Button immer angezeigt. */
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
                        //String time = timestampField.getText();
                        String value;

                        // Prüft welchen Datentyp das Eingabefeld hat und liest den Wert entsprechend aus
                        if (input instanceof TextField tf) {
                            // behandelt leere Eingaben als NULL und befüllte Eingaben normal
                            value = tf.getText().isBlank() ? "NULL" : "'" + tf.getText().trim() + "'";
                        } else if (input instanceof HBox hbox) {
                            // Annahme: HBox enthält DatePicker und TextField für Zeit
                            Node dateNode = hbox.getChildren().get(0);
                            Node timeNode = hbox.getChildren().get(1);

                            // Datum und Zeit kombinieren zu einem Timestamp-Wert
                            if (dateNode instanceof DatePicker dp && timeNode instanceof TextField tfTime) {
                                // behandelt leere Eingaben als NULL und befüllte Eingaben normal
                                if (dp.getValue() != null && !tfTime.getText().isBlank()) {
                                    String date = dp.getValue().toString();
                                    String time = tfTime.getText().trim();
                                    value = "TO_TIMESTAMP('" + date + " " + time + "', 'YYYY-MM-DD HH24:MI:SS')";
                                } else if (dp.getValue() != null && tfTime.getText().isBlank()) {
                                    // nur Datum angegeben, Zeit auf Standartwert 00:00:00 setzen
                                    String date = dp.getValue().toString();
                                    value = "TO_TIMESTAMP('" + date + " " + "00:00:00" + "', 'YYYY-MM-DD HH24:MI:SS')";
                                } else {
                                    value = "NULL"; // Feld bleibt leer
                                }
                            } else {
                                continue;
                            }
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

                // aktualisiere Tabellenliste
                queryTable.getItems().clear();
                Db.loadResultSetIntoTable(Db.executeQuery(con, "SELECT * FROM " + cbTables.getValue() + " ORDER BY 1"), queryTable);

                status.setText("✅ Datensatz erfolgreich eingefügt");

                // leert alle Eingabefelder nach dem Einfügen
                for (Node node : dynamicFomular.getChildren()) {
                    if (node instanceof HBox row) {
                        Node input = row.getChildren().get(1);

                        if (input instanceof TextField tf) {
                            tf.clear();
                        } else if (input instanceof DatePicker dp) {
                            dp.setValue(null);
                        } else if (input instanceof HBox hbox) {
                            Node dateNode = hbox.getChildren().get(0);
                            Node timeNode = hbox.getChildren().get(1);

                            if (dateNode instanceof DatePicker dp) dp.setValue(null);
                            if (timeNode instanceof TextField tfTime) tfTime.clear();
                        }
                    }
                }

            } catch (Exception ex) {
                status.setText("❌ Fehler: " + ex.getMessage());
            }
            
        });

        // Alle Layouts zusammenfügen zu einem großen Layout
        VBox root = new VBox(10, new HBox(10, main, queryTable));

        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Insert");
        stage.setScene(new Scene(root));
        stage.sizeToScene();
    }
    
}
