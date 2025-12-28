package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Db {

    // Diese Werte sind für alle gleich (Uni-Server / XE)
    private static final String HOST = "rs03-db-inf-min.ad.fh-bielefeld.de";
    private static final String PORT = "1521";
    private static final String SERVICE = "orcl.rs03-db-inf-min.ad.fh-bielefeld.de"; // ggf. anpassen!

    public static Connection connect(String user, String pass) throws SQLException {
        String url = "jdbc:oracle:thin:@//" + HOST + ":" + PORT + "/" + SERVICE;
        return DriverManager.getConnection(url, user, pass);
    }
}
