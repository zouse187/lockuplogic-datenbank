SELECT p.Vorname, p.Nachname, z.ZELLE_ID, g.Eintrittsdatum, g.Sicherheitsstufe
FROM Person p
JOIN Gefangener g ON p.Person_ID = g.Person_ID
JOIN Belegung b ON g.GEFANGENER_ID = b.GEFANGENER_ID
JOIN Zelle z ON b.ZELLE_ID = z.ZELLE_ID
WHERE g.Entlassungsdatum IS NULL OR g.Entlassungsdatum > SYSDATE;