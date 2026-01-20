SELECT 
    p.Nachname,        -- Der Familienname des Gefangenen aus der Personen-Tabelle
    b.VON_DATUM,       -- Das Datum, an dem die aktuelle Belegung begann
    b.Zelle_ID,        -- Die eindeutige Kennung der Zelle
    z.Max_Belegung     -- Die Kapazität der Zelle (wie viele Personen maximal Platz haben)
FROM Belegung b
-- Verknüpfung der Belegung mit dem Gefangenen, um die Person_ID zu erhalten
JOIN Gefangener g ON b.Gefangener_ID = g.Gefangener_ID
-- Verknüpfung mit der Personentabelle, um den Klarnamen (Nachname) aufzulösen
JOIN Person p ON g.Person_ID = p.Person_ID
-- Verknüpfung mit der Zellentabelle, um Details zur Zelle (Max_Belegung) abzurufen
JOIN Zelle z ON b.Zelle_ID = z.Zelle_ID
-- Filter: Es werden nur Datensätze angezeigt, bei denen kein Enddatum gesetzt ist.
-- Dies repräsentiert in der Regel den aktuellen Status (Gefangener ist noch in der Zelle).
WHERE b.Bis_Datum IS NULL;