SELECT 
    p.Vorname,             -- Vorname der Person
    p.Nachname,            -- Nachname der Person
    z.ZELLE_ID,            -- Die ID der Zelle, in der die Person aktuell untergebracht ist
    g.Eintrittsdatum,      -- Datum, an dem die Person in die Anstalt aufgenommen wurde
    g.Sicherheitsstufe     -- Klassifizierung der Gefährlichkeit/Fluchtgefahr
FROM Person p
-- Verknüpft die Personendaten mit der Rolle "Gefangener"
JOIN Gefangener g ON p.Person_ID = g.Person_ID
-- Verknüpft den Gefangenen mit seinen Belegungsdatensätzen
JOIN Belegung b ON g.GEFANGENER_ID = b.GEFANGENER_ID
-- Verknüpft die Belegung mit der physischen Zelle
JOIN Zelle z ON b.ZELLE_ID = z.ZELLE_ID
-- Filtert auf "aktive" Belegungen:
-- 1. BIS_DATUM IS NULL: Die Belegung ist zeitlich noch nicht begrenzt (Standardfall für "jetzt").
-- 2. BIS_DATUM > SYSDATE: Die Belegung endet erst in der Zukunft.
WHERE b.BIS_DATUM IS NULL OR b.BIS_DATUM > SYSDATE;