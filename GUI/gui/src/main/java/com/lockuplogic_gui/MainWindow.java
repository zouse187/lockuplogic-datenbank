package com.lockuplogic_gui;

import java.sql.Connection;

import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class MainWindow {

    public static void mainWindow(Stage stage, Connection con, String user) {
        Label lbl = new Label("Angemeldet als: " + user);

        // Buttons für die verschiedenen Aktionen
        Button btnAbfragen = new Button("Usecases");
        btnAbfragen.setPrefWidth(85);
        btnAbfragen.setPrefHeight(15);
        btnAbfragen.setOnAction(e -> {
            App.abfragenWindow(stage, con, user);
        });

        Button btnUpdate = new Button("Ändern");
        btnUpdate.setPrefWidth(85);
        btnUpdate.setPrefHeight(15);
        btnUpdate.setTranslateX(100);
        btnUpdate.setTranslateY(-36);
        btnUpdate.setOnAction(e -> {
            App.updateWindow(stage, con, user);
        });

        Button btnDelete = new Button("Löschen");
        btnDelete.setPrefWidth(85);
        btnDelete.setPrefHeight(15);
        btnDelete.setTranslateY(-31);
        btnDelete.setOnAction(e -> {
            App.deleteWindow(stage, con, user);
        });

        Button btnInsert = new Button("Einfügen");
        btnInsert.setPrefWidth(85);
        btnInsert.setPrefHeight(15);
        btnInsert.setTranslateX(100);
        btnInsert.setTranslateY(-67);
        btnInsert.setOnAction(e -> {
            App.insertWindow(stage, con, user);
        });

        Button btnClose = new Button("Abmelden");
        btnClose.setStyle("-fx-background-color: #ff0000ff");
        btnClose.setTranslateY(-62);
        btnClose.setOnAction(e -> {
            try { con.close(); } catch (Exception ignored) {}
            // Zurück zum Login: App neu starten ist unschön, besser: Login-Szene wieder setzen.
            App.loginWindow(stage);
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
    
}
