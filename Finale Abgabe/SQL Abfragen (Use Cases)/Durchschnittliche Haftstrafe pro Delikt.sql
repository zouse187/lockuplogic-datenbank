SELECT d.Bezeichnung, AVG(v.Strafdauer_Monate) as Durchschnitt_Monate
FROM Verurteilung v
JOIN Delikt d ON v.Delikt_ID = d.Delikt_ID
GROUP BY d.Bezeichnung;