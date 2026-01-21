SELECT 
    d.Bezeichnung,                      -- Name des Delikts (z. B. "Diebstahl", "Körperverletzung")
    -- Berechnet den Mittelwert der Spalte Strafdauer_Monate für alle zugeordneten Verurteilungen
    AVG(v.Strafdauer_Monate) AS Durchschnitt_Monate 
FROM Verurteilung v
-- Verknüpfung der Verurteilung mit der Delikt-Tabelle, um die Bezeichnung zu erhalten
JOIN Delikt d ON v.Delikt_ID = d.Delikt_ID
-- Gruppierung nach der Bezeichnung, damit die AVG-Funktion für jedes Delikt separat rechnet
GROUP BY d.Bezeichnung;