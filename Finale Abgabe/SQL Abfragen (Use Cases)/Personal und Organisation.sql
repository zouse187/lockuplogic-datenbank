SELECT 
    m.Nachname AS Mitarbeiter,    -- Nachname des Angestellten (Alias für Klarheit)
    v.Nachname AS Vorgesetzter    -- Nachname des Vorgesetzten (Alias für Klarheit)
FROM Angestellter a1
-- Verknüpfung der ersten Angestellten-Instanz (a1) mit Person (m), um den Namen zu erhalten
JOIN Person m ON a1.Person_ID = m.Person_ID
-- Self-Join auf die Tabelle Angestellter (a2): 
-- Sucht den Datensatz, dessen ID als Vorgesetzter in a1 hinterlegt ist.
-- LEFT JOIN wird verwendet, damit auch der "Chef" (der keinen Vorgesetzten hat) angezeigt wird.
LEFT JOIN Angestellter a2 ON a1.Vorgesetzten_ID = a2.Angestellter_ID
-- Verknüpfung der Vorgesetzten-Instanz (a2) mit Person (v), um dessen Namen zu erhalten
LEFT JOIN Person v ON a2.Person_ID = v.Person_ID;