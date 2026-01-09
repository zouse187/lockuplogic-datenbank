package com.lockuplogic_gui;

import java.sql.Connection;

import javafx.application.Application;
import javafx.stage.Stage;

public class App extends Application {

    @Override
    public void start(Stage stage) throws Exception {
        // Start mit dem Login Fenster
        loginWindow(stage);
    }

    // Login Fenster
    public static void loginWindow(Stage stage) {
        // ruft die Login-Klasse auf
        Login.login(stage);
    }

    // Hauptfenster nach Login
    public static void showMainWindow(Stage stage, Connection con, String user) {
        // ruft die MainWindow-Klasse auf
        MainWindow.mainWindow(stage, con, user);
    }

    // Abfragen Fenster
    public static void abfragenWindow(Stage stage, Connection con, String user) {
        // ruft die Abfragen-Klasse auf
        Abfragen.abfragen(stage, con, user);
    }
    
    // Update Fenster
    public static void updateWindow(Stage stage, Connection con, String user) {
        // ruft die Update-Klasse auf
        Update.update(stage, con, user);
    }

    // Delete Fenster
    public static void deleteWindow(Stage stage, Connection con, String user) {
        // ruft die Delete-Klasse auf
        Delete.delete(stage, con, user);
    }

    // Insert Fenster
    public static void insertWindow(Stage stage, Connection con, String user) {
        // ruft die Insert-Klasse auf
        Insert.insert(stage, con, user);
    }

    public static void main(String[] args) {
        // Start der JavaFX-Anwendung
        launch();
    }
}
