package com.lockuplogic_gui;

import java.sql.Connection;
import java.util.Optional;

import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.scene.Scene;
import javafx.scene.control.Alert;
import javafx.scene.control.Button;
import javafx.scene.control.ButtonType;
import javafx.scene.control.ChoiceBox;
import javafx.scene.control.ComboBox;
import javafx.scene.control.Label;
import javafx.scene.control.TableView;
import javafx.scene.control.TextField;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class Delete {

    public static void delete(Stage stage, Connection con, String user) {
        // Status-Label für Lösch-Ergebnisse
        Label status = new Label();

        // Query-Tabelle, die die Tabelle anzeigt, in der was gelöscht werden soll, um zu sehen wie die Tabelle aussieht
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
            // löscht alte Spalteneinträge
            cbColumns.getItems().clear();
            // leert das ID-Eingabefeld beim Tabellwechsel
            tfIdValue.clear();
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
                Db.loadResultSetIntoTable(Db.executeQuery(con, "SELECT * FROM " + t + " ORDER BY 1"), queryTable);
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
                    Optional<ButtonType> result = aConfirm.showAndWait();
                    if (result.isEmpty() || result.get() != ButtonType.OK) {
                        status.setText("Löschen abgebrochen");
                        return; // NICHT löschen
                    }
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
                    Optional<ButtonType> result = aConfirm.showAndWait();
                    if (result.isEmpty() || result.get() != ButtonType.OK) {
                        status.setText("Löschen abgebrochen");
                        return; // NICHT löschen
                    }
                    // Spalte löschen
                    Db.dropColumn(con, table, col);
                    status.setText("Spalte gelöscht: " + col);
                    // aktualisiere Spaltenliste
                    cbTables.getOnAction().handle(null);

                } else if ("Drop Table".equals(action)) {
                    // Alert zur Bestätigung
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Tabelle '" + table + "' wirklich löschen? Alle Daten gehen verloren.");
                    Optional<ButtonType> result = aConfirm.showAndWait();
                    if (result.isEmpty() || result.get() != ButtonType.OK) {
                        status.setText("Löschen abgebrochen");
                        return; // NICHT löschen
                    }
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
            App.showMainWindow(stage, con, user);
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

        VBox root = new VBox(10, new HBox(10, main, queryTable));

        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Delete");
        stage.setScene(new Scene(root));
        stage.sizeToScene();
    }
    
}
