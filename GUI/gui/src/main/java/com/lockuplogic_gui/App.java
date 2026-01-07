package com.lockuplogic_gui;

import java.sql.Connection;

import javafx.application.Application;
import javafx.collections.FXCollections;
import javafx.scene.Scene;
import javafx.scene.control.Alert;
import javafx.scene.control.Button;
import javafx.scene.control.ChoiceBox;
import javafx.scene.control.ComboBox;
import javafx.scene.control.Label;
import javafx.scene.control.PasswordField;
import javafx.scene.control.TextField;
import javafx.scene.control.ToggleButton;
import javafx.scene.layout.HBox;
import javafx.scene.layout.Priority;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class App extends Application {

    @Override
    public void start(Stage stage) {
        stage.setTitle("Oracle Login");

        TextField tfUser = new TextField();
        tfUser.setPromptText("Username");
        //tfUser.seti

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

        Label status = new Label();

        Button btnLogin = new Button("Verbinden");
        btnLogin.setOnAction(e -> {
            String user = tfUser.getText();
            String pass = pfPass.getText();

            try {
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

    private void showMainWindow(Stage stage, Connection con, String user) {
        Label lbl = new Label("Angemeldet als: " + user);

        Button btnAbfragen = new Button("Abfragen");
        btnAbfragen.setPrefWidth(85);
        btnAbfragen.setPrefHeight(15);
        btnAbfragen.setOnAction(e -> {
            abfragenWindow(stage, con, user);
        });

        Button btnUpdate = new Button("Update");
        btnUpdate.setPrefWidth(85);
        btnUpdate.setPrefHeight(15);
        btnUpdate.setTranslateX(100);
        btnUpdate.setTranslateY(-36);
        btnUpdate.setOnAction(e -> {
            updateWindow(stage, con, user);
        });

        Button btnDelete = new Button("Delete");
        btnDelete.setPrefWidth(85);
        btnDelete.setPrefHeight(15);
        btnDelete.setTranslateY(-31);
        btnDelete.setOnAction(e -> {
            deleteWindow(stage, con, user);
        });

        Button btnInsert = new Button("Insert");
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

    public void abfragenWindow(Stage stage, Connection con, String user) {
        Label l = new Label("Abfragen Fenster");

        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Abfragen");
        stage.setScene(new Scene(root, 200, 100));
    }
    
    public void updateWindow(Stage stage, Connection con, String user) {
        Label l = new Label("Update Fenster");

        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Update");
        stage.setScene(new Scene(root, 200, 100));
    }

    public void deleteWindow(Stage stage, Connection con, String user) {
        Label l = new Label("Delete Fenster");

        Label status = new Label();

        ComboBox<String> cbTables = new ComboBox<>();
        ComboBox<String> cbColumns = new ComboBox<>();

        ChoiceBox<String> actionChoice = new ChoiceBox<>(FXCollections.observableArrayList("Delete Row", "Delete Column", "Drop Table"));
        actionChoice.setValue("Delete Row");

        TextField tfIdValue = new TextField();
        tfIdValue.setPromptText("ID/Wert zum Löschen");

        // load tables
        try {
            cbTables.getItems().addAll(Db.getUserTables(con));
            if (!cbTables.getItems().isEmpty()) cbTables.setValue(cbTables.getItems().get(0));
        } catch (Exception ex) {
            status.setText("Fehler beim Laden der Tabellen: " + ex.getMessage());
        }

        cbTables.setOnAction(e -> {
            String t = cbTables.getValue();
            cbColumns.getItems().clear();
            if (t != null) {
                try {
                    cbColumns.getItems().addAll(Db.getColumns(con, t));
                    if (!cbColumns.getItems().isEmpty()) cbColumns.setValue(cbColumns.getItems().get(0));
                } catch (Exception ex) {
                    status.setText("Fehler beim Laden der Spalten: " + ex.getMessage());
                }
            }
        });

        actionChoice.setOnAction(e -> {
            String a = actionChoice.getValue();
            boolean row = "Delete Row".equals(a);
            boolean col = "Delete Column".equals(a);
            cbColumns.setDisable(!row && !col);
            tfIdValue.setVisible(row);
            tfIdValue.setManaged(row);
        });

        // trigger initial load of columns for default table
        if (cbTables.getValue() != null) cbTables.getOnAction().handle(null);

        Button btnExecute = new Button("Ausführen");
        btnExecute.setOnAction(e -> {
            String table = cbTables.getValue();
            String action = actionChoice.getValue();
            if (table == null || table.isEmpty()) { status.setText("Keine Tabelle ausgewählt"); return; }

            try {
                if ("Delete Row".equals(action)) {
                    String col = cbColumns.getValue();
                    String val = tfIdValue.getText();
                    if (col == null || col.isEmpty() || val == null || val.isEmpty()) {
                        status.setText("Spalte und Wert sind erforderlich für Zeilenlöschung");
                        return;
                    }
                    int changed = Db.deleteRow(con, table, col, val);
                    status.setText("Gelöschte Zeilen: " + changed);
                    // refresh columns
                    cbTables.getOnAction().handle(null);

                } else if ("Delete Column".equals(action)) {
                    String col = cbColumns.getValue();
                    if (col == null || col.isEmpty()) { status.setText("Keine Spalte ausgewählt"); return; }
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Spalte '" + col + "' aus Tabelle '" + table + "' wirklich löschen?");
                    aConfirm.showAndWait().filter(r -> r.getText().equals("OK") || r.getText().equals("Allow") || r.getText().equals("Yes"));
                    Db.dropColumn(con, table, col);
                    status.setText("Spalte gelöscht: " + col);
                    cbTables.getOnAction().handle(null);

                } else if ("Drop Table".equals(action)) {
                    Alert aConfirm = new Alert(Alert.AlertType.CONFIRMATION, "Tabelle '" + table + "' wirklich löschen? Alle Daten gehen verloren.");
                    aConfirm.showAndWait().filter(r -> r.getText().equals("OK") || r.getText().equals("Allow") || r.getText().equals("Yes"));
                    Db.dropTable(con, table);
                    status.setText("Tabelle gelöscht: " + table);
                    // refresh table list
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

        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        HBox tableRow = new HBox(8, new Label("Tabelle:"), cbTables);
        HBox colRow = new HBox(8, new Label("Spalte:"), cbColumns);
        HBox rowDelete = new HBox(8, new Label("Wert:"), tfIdValue);

        VBox root = new VBox(10,
            l,
            tableRow,
            colRow,
            new HBox(8, new Label("Aktion:"), actionChoice),
            rowDelete,
            new HBox(8, btnExecute, btnBack),
            status
        );
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Delete");
        stage.setScene(new Scene(root, 480, 260));
    }

    public void insertWindow(Stage stage, Connection con, String user) {
        Label l = new Label("Insert Fenster");

        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Insert");
        stage.setScene(new Scene(root, 200, 100));
    }

    public static void main(String[] args) {
        launch();
    }
}
