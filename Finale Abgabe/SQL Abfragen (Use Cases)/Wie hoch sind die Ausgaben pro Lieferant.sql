SELECT l.Name, SUM(lp.Menge * lp.Einzelpreis) as Gesamtumsatz
FROM Lieferant l
JOIN Lieferung lie ON l.Lieferant_ID = lie.Lieferant_ID
JOIN Lieferposition lp ON lie.Lieferung_ID = lp.Lieferung_ID
GROUP BY l.Name;