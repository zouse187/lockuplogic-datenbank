WITH bildung AS (
    SELECT
        person_id,
        COUNT(*) AS bildungseintraege
    FROM vw_person_bildung
    GROUP BY person_id
),
therapie_stats AS (
    SELECT
        gefangener_id,
        COUNT(*) AS therapien,
        SUM(NVL(dauer_minuten, 0)) AS minuten_summe
    FROM vw_gefangener_therapie
    GROUP BY gefangener_id
),
kombiniert AS (
    SELECT
        g.gefangener_id,
        p.vorname || ' ' || p.nachname AS gefangener,
        NVL(b.bildungseintraege, 0) AS bildungsstationen,
        NVL(t.therapien, 0) AS therapien,
        NVL(t.minuten_summe, 0) AS therapieminuten
    FROM gefangener g
    JOIN person p
      ON p.person_id = g.person_id
    LEFT JOIN bildung b
      ON b.person_id = p.person_id
    LEFT JOIN therapie_stats t
      ON t.gefangener_id = g.gefangener_id
)
SELECT
    k.*,
    DENSE_RANK() OVER (ORDER BY therapieminuten DESC) AS rang_therapie_min,
    DENSE_RANK() OVER (ORDER BY bildungsstationen DESC) AS rang_bildung
FROM kombiniert k
ORDER BY therapieminuten DESC, bildungsstationen DESC;