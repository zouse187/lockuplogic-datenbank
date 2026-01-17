SELECT 
    z.Zelle_ID, 
    z.Max_Belegung, 
    COUNT(b.Gefangener_ID) AS Aktuelle_Belegung,
    (z.Max_Belegung - COUNT(b.Gefangener_ID)) AS Freie_Plaetze
FROM Zelle z
LEFT JOIN Belegung b ON z.Zelle_ID = b.Zelle_ID 
    AND (b.Bis_Datum IS NULL OR b.Bis_Datum > SYSDATE)
GROUP BY z.Zelle_ID, z.Max_Belegung
HAVING COUNT(b.Gefangener_ID) < z.Max_Belegung
ORDER BY Freie_Plaetze DESC;