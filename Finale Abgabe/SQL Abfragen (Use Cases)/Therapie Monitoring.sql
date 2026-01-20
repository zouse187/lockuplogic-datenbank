SELECT 
    p.Nachname,            -- Der Name des Gefangenen aus der Personentabelle
    ta.Bezeichnung AS Therapieart, -- Klarname der Therapie (z.B. "Aggressionsbewältigung")
    t.Datum,               -- Zeitpunkt der Durchführung
    t.Dauer_Min,           -- Dauer der Sitzung in Minuten
    t.Bemerkung            -- Qualitative Notizen zum Verlauf der Therapie
FROM THERAPIE t
-- Verknüpft die Therapie mit ihrer Definition (Art der Therapie)
JOIN THERAPIEART ta ON t.THERAPIEART_ID = ta.THERAPIEART_ID
-- Verknüpft die Therapie mit dem Gefangenen-Profil
JOIN GEFANGENER g ON t.GEFANGENER_ID = g.GEFANGENER_ID
-- Verknüpft das Gefangenen-Profil mit den persönlichen Daten (Name)
JOIN PERSON p ON g.PERSON_ID = p.PERSON_ID
-- Sortiert die Liste so, dass die aktuellsten Einträge oben stehen
ORDER BY t.Datum DESC;