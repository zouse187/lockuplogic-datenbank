package com.lockuplogic_gui;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.scene.control.TableColumn;
import javafx.scene.control.TableView;

public class Db {

    // Diese Werte sind für alle gleich (Uni-Server / XE)
    private static final String HOST = "rs03-db-inf-min.ad.fh-bielefeld.de";
    private static final String PORT = "1521";
    private static final String SERVICE = "orcl.rs03-db-inf-min.ad.fh-bielefeld.de";

    // Mit der Datenbank verbinden
    public static Connection connect(String user, String pass) throws SQLException, ClassNotFoundException {
        /*try {
            Class.forName("oracle.jdbc.OracleDriver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }*/

        String url = "jdbc:oracle:thin:@//" + HOST + ":" + PORT + "/" + SERVICE;
        return DriverManager.getConnection(url, user, pass);
    }

//Methoden für Abfragen-Bereich
    // SQL-Abfrage ausführen
    public static ResultSet executeQuery(Connection conn, String sql) throws SQLException {
        Statement stmt = conn.createStatement();
        return stmt.executeQuery(sql);
    }

    // Daten aus ResultSet in TableView laden
    public static void loadResultSetIntoTable(ResultSet rs, TableView<ObservableList<String>> tableView) throws SQLException {
        tableView.getItems().clear();
        tableView.getColumns().clear();

        ResultSetMetaData meta = rs.getMetaData();
        int columnCount = meta.getColumnCount();

        // Spalten dynamisch erzeugen
        for (int i = 1; i <= columnCount; i++) {
            final int colIndex = i - 1;
            TableColumn<ObservableList<String>, String> column = new TableColumn<>(meta.getColumnName(i));
            column.setCellValueFactory(data -> new javafx.beans.property.SimpleStringProperty(data.getValue().get(colIndex)));
            tableView.getColumns().add(column);
        }

        // Zeilen füllen
        while (rs.next()) {
            ObservableList<String> row = FXCollections.observableArrayList();
            for (int i = 1; i <= columnCount; i++) {
                row.add(rs.getString(i));
            }
            tableView.getItems().add(row);
        }
    }

//Methoden für Delete-Bereich
    // Alle Benutzertabellen abrufen
    public static List<String> getUserTables(Connection con) throws SQLException {
        List<String> tables = new ArrayList<>();
        String sql = "SELECT table_name FROM user_tables ORDER BY table_name";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) tables.add(rs.getString(1));
        }
        return tables;
    }

    // Spalten einer Tabelle abrufen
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

    // Validierung von Tabellen- und Spaltennamen
    private static boolean validateIdentifier(String s) {
        return s != null && s.matches("[A-Za-z0-9_]+");
    }

    // Zeile löschen
    public static int deleteRow(Connection con, String table, String column, String value) throws SQLException {
        if (!validateIdentifier(table) || !validateIdentifier(column))
            throw new SQLException("Ungültiger Tabellen- oder Spaltenname");
        String sql = "DELETE FROM " + table + " WHERE " + column + " = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, value);
            return ps.executeUpdate();
        }
    }

    // Spalte löschen
    public static void dropColumn(Connection con, String table, String column) throws SQLException {
        if (!validateIdentifier(table) || !validateIdentifier(column))
            throw new SQLException("Ungültiger Tabellen- oder Spaltenname");
        String sql = "ALTER TABLE " + table + " DROP COLUMN " + column;
        try (Statement s = con.createStatement()) {
            s.execute(sql);
        }
    }

    // Tabelle löschen
    public static void dropTable(Connection con, String table) throws SQLException {
        if (!validateIdentifier(table)) throw new SQLException("Ungültiger Tabellenname");
        String sql = "DROP TABLE " + table + " CASCADE CONSTRAINTS";
        try (Statement s = con.createStatement()) {
            s.execute(sql);
        }
    }

//Methode für Insert-Bereich
    // Datensatz einfügen
    public static int executeInsert(Connection conn, String sql) throws SQLException {
        Statement stmt = conn.createStatement();
        return stmt.executeUpdate(sql);
    }

//Methoden für Update-Bereich
    // Datensatz aktualisieren
    public static void executeUpdate(Connection con, String sql) throws Exception {
        try (var st = con.createStatement()) {
            st.executeUpdate(sql);
        }
    }

    // Holt die Primary-Key-Spalte der Tabelle (1 Spalte; für zusammengesetzte PKs muss erweitert werden)
    public static String getPrimaryKeyColumn(Connection con, String table) throws Exception {
        DatabaseMetaData meta = con.getMetaData();
        try (ResultSet pk = meta.getPrimaryKeys(null, null, table)) {
            if (pk.next()) {
                return pk.getString("COLUMN_NAME");
            }
        }
        return null;
    }

    // Holt den SQL-Typ der PK-Spalte, damit wir wissen ob Quotes nötig sind
    public static int getColumnSqlType(Connection con, String table, String col) throws Exception {
        DatabaseMetaData meta = con.getMetaData();
        try (ResultSet cols = meta.getColumns(null, null, table, col)) {
            if (cols.next()) {
                return cols.getInt("DATA_TYPE");
            }
        }
        return java.sql.Types.VARCHAR; // fallback
    }
}
