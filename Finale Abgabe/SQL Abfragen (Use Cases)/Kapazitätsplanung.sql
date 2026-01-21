SELECT 
    z.Zelle_ID, 
    z.Max_Belegung, 
    -- Zählt die Anzahl der Gefangenen, auf die die JOIN-Bedingung zutrifft
    COUNT(b.Gefangener_ID) AS Aktuelle_Belegung,
    -- Berechnet die Differenz zwischen Kapazität und aktueller Belegung
    (z.Max_Belegung - COUNT(b.Gefangener_ID)) AS Freie_Plaetze
FROM Zelle z
-- LEFT JOIN stellt sicher, dass auch komplett leere Zellen (ohne Belegungs-Eintrag) erscheinen
LEFT JOIN Belegung b ON z.Zelle_ID = b.Zelle_ID 
    -- Logik für "aktive" Belegung: Kein Enddatum vorhanden oder Enddatum liegt in der Zukunft
    AND (b.Bis_Datum IS NULL OR b.Bis_Datum > SYSDATE)
-- Gruppierung notwendig, da Aggregatfunktionen (COUNT) verwendet werden
GROUP BY z.Zelle_ID, z.Max_Belegung
-- Filtert das Gesamtergebnis: Nur Zellen anzeigen, in denen noch Platz ist
HAVING COUNT(b.Gefangener_ID) < z.Max_Belegung
-- Sortierung: Zellen mit den meisten freien Plätzen stehen oben
ORDER BY Freie_Plaetze DESC;