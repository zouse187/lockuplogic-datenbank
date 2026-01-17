SELECT m.Nachname AS Mitarbeiter, v.Nachname AS Vorgesetzter
FROM Angestellter a1
JOIN Person m ON a1.Person_ID = m.Person_ID
LEFT JOIN Angestellter a2 ON a1.Vorgesetzten_ID = a2.Angestellter_ID
LEFT JOIN Person v ON a2.Person_ID = v.Person_ID;