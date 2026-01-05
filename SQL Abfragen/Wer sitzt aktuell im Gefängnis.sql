SELECT p.Vorname, p.Nachname, g.Eintrittsdatum, g.Sicherheitsstufe
FROM Person p
JOIN Gefangener g ON p.Person_ID = g.Person_ID
WHERE g.Entlassungsdatum IS NULL OR g.Entlassungsdatum > SYSDATE;