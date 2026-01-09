package com.lockuplogic_gui;

import java.sql.Connection;

import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class Update {

    public static void update(Stage stage, Connection con, String user) {
        Label l = new Label("Update Fenster");

        // Zurück-Button zum Hauptfenster
        Button btnBack = new Button("Zurück");
        btnBack.setOnAction(e -> {
            App.showMainWindow(stage, con, user);
        });

        VBox root = new VBox(10, l, btnBack);
        root.setStyle("-fx-padding: 20;");

        stage.setTitle("Oracle GUI – Update");
        stage.setScene(new Scene(root, 200, 100));
    }
    
}
