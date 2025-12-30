package com.lockuplogic_gui;

import java.sql.Connection;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.Button;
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

        TextField tfUser = new TextField("mborghardt");
        tfUser.setPromptText("Username");
        //tfUser.seti

        PasswordField pfPass = new PasswordField();
        pfPass.setPromptText("Password");
        pfPass.setText("M15d26m26!");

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

        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Delete");
        stage.setScene(new Scene(root, 200, 100));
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
