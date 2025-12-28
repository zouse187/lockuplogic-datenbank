package com.lockuplogic_gui;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.Label;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class App extends Application {
    @Override
    public void start(Stage stage) {
        VBox root = new VBox(10, new Label("Hallo JavaFX ✅"));
        root.setStyle("-fx-padding: 20;");

        stage.setScene(new Scene(root, 400, 200));
        stage.setTitle("Oracle GUI");
        stage.show();
    }

    public static void main(String[] args) {
        launch();
    }
}