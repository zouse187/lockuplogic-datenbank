SELECT 
    p.Nachname, 
    ta.Bezeichnung AS Therapieform, 
    t.Datum, 
    t.Status, 
    t.Dauer_Min
FROM Therapie t
JOIN Therapieart ta ON t.Therapieart_ID = ta.Therapieart_ID
JOIN Gefangener g ON t.Gefangener_ID = g.Gefangener_ID
JOIN Person p ON g.Person_ID = p.Person_ID
WHERE ta.Bezeichnung = 'Aggressionsbewältigung'
ORDER BY t.Datum DESC;