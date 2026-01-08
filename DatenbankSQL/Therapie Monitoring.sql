SELECT 
    p.Nachname, 
    ta.Bezeichnung AS Therapieart, 
    t.Datum, 
    t.Dauer_Min, 
    t.Bemerkung
FROM THERAPIE t
JOIN THERAPIEART ta ON t.THERAPIEART_ID = ta.THERAPIEART_ID
JOIN GEFANGENER g ON t.GEFANGENER_ID = g.GEFANGENER_ID
JOIN PERSON p ON g.PERSON_ID = p.PERSON_ID
ORDER BY t.Datum DESC;