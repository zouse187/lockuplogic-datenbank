SELECT p.Nachname, b.VON_DATUM, b.Zelle_ID, z.Max_Belegung
FROM Belegung b
JOIN Gefangener g ON b.Gefangener_ID = g.Gefangener_ID
JOIN Person p ON g.Person_ID = p.Person_ID
JOIN Zelle z ON b.Zelle_ID = z.Zelle_ID
WHERE b.Bis_Datum IS NULL;