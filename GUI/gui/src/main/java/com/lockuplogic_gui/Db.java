package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class Db {

    // Diese Werte sind für alle gleich (Uni-Server / XE)
    private static final String HOST = "rs03-db-inf-min.ad.fh-bielefeld.de";
    private static final String PORT = "1521";
    private static final String SERVICE = "orcl.rs03-db-inf-min.ad.fh-bielefeld.de"; // ggf. anpassen!

    public static Connection connect(String user, String pass) throws SQLException {
        String url = "jdbc:oracle:thin:@//" + HOST + ":" + PORT + "/" + SERVICE;
        return DriverManager.getConnection(url, user, pass);
    }

    public static List<String> getUserTables(Connection con) throws SQLException {
        List<String> tables = new ArrayList<>();
        String sql = "SELECT table_name FROM user_tables ORDER BY table_name";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) tables.add(rs.getString(1));
        }
        return tables;
    }

    public static List<String> getColumns(Connection con, String table) throws SQLException {
        List<String> cols = new ArrayList<>();
        if (!validateIdentifier(table)) return cols;
        String sql = "SELECT column_name FROM user_tab_columns WHERE table_name = ? ORDER BY column_id";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, table.toUpperCase());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) cols.add(rs.getString(1));
            }
        }
        return cols;
    }

    private static boolean validateIdentifier(String s) {
        return s != null && s.matches("[A-Za-z0-9_]+");
    }

    public static int deleteRow(Connection con, String table, String column, String value) throws SQLException {
        if (!validateIdentifier(table) || !validateIdentifier(column))
            throw new SQLException("Ungültiger Tabellen- oder Spaltenname");
        String sql = "DELETE FROM " + table + " WHERE " + column + " = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, value);
            return ps.executeUpdate();
        }
    }

    public static void dropColumn(Connection con, String table, String column) throws SQLException {
        if (!validateIdentifier(table) || !validateIdentifier(column))
            throw new SQLException("Ungültiger Tabellen- oder Spaltenname");
        String sql = "ALTER TABLE " + table + " DROP COLUMN " + column;
        try (Statement s = con.createStatement()) {
            s.execute(sql);
        }
    }

    public static void dropTable(Connection con, String table) throws SQLException {
        if (!validateIdentifier(table)) throw new SQLException("Ungültiger Tabellenname");
        String sql = "DROP TABLE " + table + " CASCADE CONSTRAINTS";
        try (Statement s = con.createStatement()) {
            s.execute(sql);
        }
    }
}
