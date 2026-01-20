package com.lockuplogic_gui;

import java.sql.Connection;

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

public class Login {

    public static void login(Stage stage) {
        stage.setTitle("Oracle Login");

        // Benutzername und Passwort Eingabefelder
        TextField tfUser = new TextField("mborghardt");
        tfUser.setPromptText("Username");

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
                App.showMainWindow(stage, con, user);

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
    
}
