SELECT 
    l.Name, -- Der Name des Lieferanten
    -- Berechnet den Zeilenumsatz (Menge * Preis) und summiert diesen für alle Lieferungen
    SUM(lp.Menge * lp.Einzelpreis) AS Gesamtumsatz 
FROM Lieferant l
-- Verknüpfung mit der Kopf-Tabelle der Lieferung (enthält Datum, Lieferant-ID etc.)
JOIN Lieferung lie ON l.Lieferant_ID = lie.Lieferant_ID
-- Verknüpfung mit den einzelnen Positionen der Lieferung (enthält Mengen und Preise)
JOIN Lieferposition lp ON lie.Lieferung_ID = lp.Lieferung_ID
-- Gruppierung nach Lieferantenname, um die Summenbildung pro Lieferant zu ermöglichen
GROUP BY l.Name;