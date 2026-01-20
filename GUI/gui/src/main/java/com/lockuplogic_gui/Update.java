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

public class Update {

    public static void update(Stage stage, Connection con, String user) {
        Label status = new Label();

        TableView<ObservableList<String>> queryTable = new TableView<>();

        ComboBox<String> cbTables = new ComboBox<>();
        cbTables.setPromptText("Tabelle auswählen");

        // ID Eingabe (eigentlich: PK-Wert)
        Label lblPk = new Label("ID:");
        TextField tfId = new TextField();
        tfId.setPromptText("Zeile ändern (Pflicht)");

        // merkt sich die aktuelle PK-Spalte
        final String[] pkColHolder = new String[1];

        try {
            cbTables.getItems().addAll(Db.getUserTables(con));
        } catch (Exception ex) {
            status.setText("Fehler beim Laden der Tabellen: " + ex.getMessage());
        }

        VBox dynamicFomular = new VBox(10);

        HBox tableRow = new HBox(8, new Label("Tabelle:"), cbTables);
        HBox idRow = new HBox(8, lblPk, tfId);

        Button btnUpdate = new Button("Aktualisieren");
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> App.showMainWindow(stage, con, user));

        VBox left = new VBox(10,
            tableRow,
            idRow,
            dynamicFomular,
            btnBack,
            status
        );

        HBox right = new HBox(8, queryTable);

        HBox main = new HBox(10, left, right);

        // Klick auf eine Zeile übernimmt PK-Wert ins Textfeld
        queryTable.setOnMouseClicked(ev -> {
            try {
                ObservableList<String> selected = queryTable.getSelectionModel().getSelectedItem();
                if (selected == null || selected.isEmpty()) return;

                String table = cbTables.getValue();
                if (table == null) return;

                String pkCol = pkColHolder[0];
                if (pkCol == null) return;

                // PK-Spalte in der TableView anhand der Spaltenüberschrift finden
                int pkIndex = -1;
                for (int i = 0; i < queryTable.getColumns().size(); i++) {
                    String header = queryTable.getColumns().get(i).getText();
                    if (header != null && header.equalsIgnoreCase(pkCol)) {
                        pkIndex = i;
                        break;
                    }
                }

                // Wenn gefunden: PK-Wert übernehmen
                if (pkIndex >= 0 && pkIndex < selected.size()) {
                    tfId.setText(selected.get(pkIndex));
                }
            } catch (Exception ex) {
                status.setText("Fehler beim Übernehmen der ID: " + ex.getMessage());
            }
        });

        cbTables.setOnAction(e -> {
            dynamicFomular.getChildren().clear();
            String table = cbTables.getValue();

            try {
                // PK-Spalte merken und Label anzeigen, damit klar ist, was ins Feld muss
                String pkCol = Db.getPrimaryKeyColumn(con, table);
                pkColHolder[0] = pkCol;

                if (pkCol != null) {
                    lblPk.setText(pkCol + ":");
                } else {
                    lblPk.setText("ID:"); // fallback
                    status.setText("⚠️ Keine PK-Spalte gefunden. Update braucht dann eine andere WHERE-Logik.");
                }

                DatabaseMetaData meta = con.getMetaData();
                ResultSet columns = meta.getColumns(null, null, table, null);

                while (columns.next()) {

                    // PK-Spalte überspringen, weil die nicht geändert werden soll (Könnte irgendwo als FK referenziert sein)
                    if (columns.getString("COLUMN_NAME").equalsIgnoreCase(pkCol)) {
                        continue;
                    }

                    String colName = columns.getString("COLUMN_NAME");
                    int type = columns.getInt("DATA_TYPE");

                    Label label = new Label(colName);
                    label.setWrapText(true);

                    Node inputField;

                    switch (type) {
                        case java.sql.Types.VARCHAR, java.sql.Types.CHAR -> {
                            TextField tf = new TextField();
                            tf.setPromptText("leer = nicht ändern");
                            inputField = tf;
                        }
                        case java.sql.Types.INTEGER, java.sql.Types.NUMERIC -> {
                            TextField numberField = new TextField();
                            numberField.setPromptText("Nur Zahlen (leer = nicht ändern)");
                            inputField = numberField;
                        }
                        case java.sql.Types.TIMESTAMP -> {
                            DatePicker dp = new DatePicker();
                            dp.setPromptText("leer = nicht ändern");

                            TextField timestampField = new TextField();
                            timestampField.setPromptText("Time (Optional, z.B. 12:30:00)");

                            inputField = new HBox(8, dp, timestampField);
                        }
                        default -> {
                            TextField tf = new TextField();
                            tf.setPromptText("leer = nicht ändern");
                            inputField = tf;
                        }
                    }

                    HBox row = new HBox(10, label, inputField);
                    dynamicFomular.getChildren().add(row);
                }

                // Tabelle laden (wie bei Insert)
                queryTable.getItems().clear();
                Db.loadResultSetIntoTable(
                    Db.executeQuery(con, "SELECT * FROM " + table + " ORDER BY 1"),
                    queryTable
                );

            } catch (Exception ex) {
                status.setText("Fehler beim Laden der Spalten: " + ex.getMessage());
            }

            // Buttons ans Formular hängen
            main.getChildren().remove(btnBack);
            dynamicFomular.getChildren().removeIf(n ->
                (n instanceof HBox hb) && hb.getChildren().stream().anyMatch(x -> x instanceof Button)
            );
            dynamicFomular.getChildren().add(new HBox(8, btnUpdate, btnBack));

            stage.sizeToScene();
        });

        btnUpdate.setOnAction(ev -> {
            try {
                String table = cbTables.getValue();
                if (table == null) {
                    status.setText("❌ Bitte zuerst eine Tabelle auswählen.");
                    return;
                }

                String pkCol = pkColHolder[0];
                if (pkCol == null) {
                    status.setText("❌ Keine PK-Spalte gefunden – Update ist so nicht möglich.");
                    return;
                }

                String idRaw = tfId.getText().trim();
                if (idRaw.isBlank()) {
                    status.setText("❌ Bitte den Wert für " + pkCol + " eingeben.");
                    return;
                }

                List<String> setClauses = new ArrayList<>();
                ObservableList<Node> rows = dynamicFomular.getChildren();

                for (Node node : rows) {
                    if (!(node instanceof HBox row)) continue;

                    Node labelNode = row.getChildren().get(0);
                    Node input = row.getChildren().get(1);

                    // Button-Zeile überspringen
                    if (!(labelNode instanceof Label label)) continue;

                    String colName = label.getText();

                    // PK nicht ändern
                    if (colName.equalsIgnoreCase(pkCol)) continue;

                    String valueSql = null;

                    if (input instanceof TextField tf) {
                        String raw = tf.getText().trim();
                        if (raw.isBlank()) continue; // leer = nicht ändern

                        // Apostrophe escapen
                        String safe = raw.replace("'", "''");

                        // wie bei Insert: als String setzen (funktioniert für VARCHAR sicher)
                        valueSql = "'" + safe + "'";
                    } else if (input instanceof HBox hbox) {
                        Node dateNode = hbox.getChildren().get(0);
                        Node timeNode = hbox.getChildren().get(1);

                        if (dateNode instanceof DatePicker dp && timeNode instanceof TextField tfTime) {
                            if (dp.getValue() == null) continue;

                            String date = dp.getValue().toString();
                            String time = tfTime.getText().trim();
                            if (time.isBlank()) time = "00:00:00";

                            valueSql = "TO_TIMESTAMP('" + date + " " + time + "', 'YYYY-MM-DD HH24:MI:SS')";
                        }
                    }

                    if (valueSql != null) {
                        setClauses.add(colName + " = " + valueSql);
                    }
                }

                if (setClauses.isEmpty()) {
                    status.setText("❌ Keine Änderungen eingegeben (alle Felder leer).");
                    return;
                }

                // WHERE passend zum PK-Typ bauen (NUMBER ohne Quotes, String mit Quotes)
                int pkType = Db.getColumnSqlType(con, table, pkCol);
                String whereValue;
                if (pkType == java.sql.Types.INTEGER || pkType == java.sql.Types.NUMERIC || pkType == java.sql.Types.DECIMAL
                        || pkType == java.sql.Types.BIGINT || pkType == java.sql.Types.SMALLINT || pkType == java.sql.Types.TINYINT) {
                    whereValue = idRaw; // numeric
                } else {
                    whereValue = "'" + idRaw.replace("'", "''") + "'"; // string
                }

                String sql =
                    "UPDATE " + table +
                    " SET " + String.join(", ", setClauses) +
                    " WHERE " + pkCol + " = " + whereValue;

                Db.executeUpdate(con, sql);

                // refresh (wie Insert)
                queryTable.getItems().clear();
                Db.loadResultSetIntoTable(
                    Db.executeQuery(con, "SELECT * FROM " + table + " ORDER BY 1"),
                    queryTable
                );

                status.setText("✅ Datensatz (" + pkCol + "=" + idRaw + ") erfolgreich aktualisiert");

                // leert alle Eingabefelder nach dem Update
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

        VBox root = new VBox(10, main);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Update");
        stage.setScene(new Scene(root));
        stage.sizeToScene();
    }
}
