SELECT
    G.GenreName,
    COUNT(DISTINCT WG.WorkID) AS WorksCount
FROM dbo.Genres AS G
LEFT JOIN dbo.WorkGenres AS WG
    ON WG.GenreID = G.GenreID
GROUP BY G.GenreID, G.GenreName
ORDER BY WorksCount DESC, G.GenreName;