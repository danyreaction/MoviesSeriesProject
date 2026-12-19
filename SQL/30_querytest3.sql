USE MovieSeriesDB;
GO

SELECT
    W.WorkID,
    W.Title,
    W.ReleaseYear,
    W.IMDbRating,
    G.GenreName
FROM dbo.Works AS W
INNER JOIN dbo.WorkTypes AS WT
    ON WT.WorkTypeID = W.WorkTypeID
INNER JOIN dbo.WorkGenres AS WG
    ON WG.WorkID = W.WorkID
INNER JOIN dbo.Genres AS G
    ON G.GenreID = WG.GenreID
WHERE
    WT.TypeName = N'Movie'
    AND G.GenreName IN (N'Crime', N'Thriller')
    AND W.IMDbRating >= 7
ORDER BY W.IMDbRating DESC, W.Title;