USE MovieSeriesDB;
GO

SELECT
    W.WorkID,
    W.Title,
    W.ReleaseYear,
    W.IMDbRating,
    SD.EpisodeCount
FROM dbo.Works AS W
INNER JOIN dbo.WorkTypes AS WT
    ON WT.WorkTypeID = W.WorkTypeID
INNER JOIN dbo.SeriesDetails AS SD
    ON SD.WorkID = W.WorkID
WHERE
    WT.TypeName = N'Series'
    AND SD.EpisodeCount <= 14
    AND W.IMDbRating >= 8
ORDER BY W.IMDbRating DESC, SD.EpisodeCount;