USE MovieSeriesDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @SeriesTypeID TINYINT;

SELECT @SeriesTypeID = WorkTypeID
FROM dbo.WorkTypes
WHERE TypeName = N'Series';

IF @SeriesTypeID IS NULL
    THROW 50001, 'WorkType Series was not found in dbo.WorkTypes.', 1;

DECLARE @Series TABLE
(
    Title NVARCHAR(200) NOT NULL,
    ReleaseYear SMALLINT NOT NULL,
    IMDbRating TINYINT NOT NULL,
    SeasonCount SMALLINT NOT NULL,
    EpisodeCount SMALLINT NOT NULL,
    PRIMARY KEY (Title, ReleaseYear)
);

INSERT INTO @Series
    (Title, ReleaseYear, IMDbRating, SeasonCount, EpisodeCount)
VALUES
    -- Rating group 9 (15 series)
    (N'Breaking Bad', 2008, 9, 5, 62),
    (N'Band of Brothers', 2001, 9, 1, 10),
    (N'Chernobyl', 2019, 9, 1, 5),
    (N'Avatar: The Last Airbender', 2005, 9, 3, 61),
    (N'The Wire', 2002, 9, 5, 60),
    (N'The Sopranos', 1999, 9, 6, 86),
    (N'Game of Thrones', 2011, 9, 8, 73),
    (N'Sherlock', 2010, 9, 4, 12),
    (N'Better Call Saul', 2015, 9, 6, 63),
    (N'The Office (US)', 2005, 9, 9, 195),
    (N'Firefly', 2002, 9, 1, 14),
    (N'The West Wing', 1999, 9, 7, 154),
    (N'Seinfeld', 1989, 9, 9, 180),
    (N'Friends', 1994, 9, 10, 236),
    (N'BoJack Horseman', 2014, 9, 6, 77),

    -- Rating group 8 (14 series)
    (N'Lost', 2004, 8, 6, 121),
    (N'Spartacus', 2010, 8, 4, 39),
    (N'Person of Interest', 2011, 8, 5, 103),
    (N'Vikings', 2013, 8, 6, 89),
    (N'The Americans', 2013, 8, 6, 75),
    (N'Mr. Robot', 2015, 8, 4, 45),
    (N'The Queen''s Gambit', 2020, 8, 1, 7),
    (N'The Good Place', 2016, 8, 4, 53),
    (N'The Last Kingdom', 2015, 8, 5, 46),
    (N'Money Heist', 2017, 8, 5, 41),
    (N'Prison Break', 2005, 8, 5, 90),
    (N'How I Met Your Mother', 2005, 8, 9, 208),
    (N'Community', 2009, 8, 6, 110),
    (N'Fringe', 2008, 8, 5, 100),

    -- Rating group 7 (14 series)
    (N'The 100', 2014, 7, 7, 100),
    (N'13 Reasons Why', 2017, 7, 4, 49),
    (N'The Following', 2013, 7, 3, 45),
    (N'Sleepy Hollow', 2013, 7, 4, 62),
    (N'The Last Ship', 2014, 7, 5, 56),
    (N'Falling Skies', 2011, 7, 5, 52),
    (N'The Strain', 2014, 7, 4, 46),
    (N'Dracula', 2013, 7, 1, 10),
    (N'Killjoys', 2015, 7, 5, 50),
    (N'Covert Affairs', 2010, 7, 5, 75),
    (N'Glitch', 2015, 7, 3, 18),
    (N'Alphas', 2011, 7, 2, 24),
    (N'Disenchantment', 2018, 7, 5, 50),
    (N'Outer Range', 2022, 7, 2, 15),

    -- Rating group 6 (7 series)
    (N'Under the Dome', 2013, 6, 3, 39),
    (N'Riverdale', 2017, 6, 7, 137),
    (N'Iron Fist', 2017, 6, 2, 23),
    (N'Extant', 2014, 6, 2, 26),
    (N'The Rain', 2018, 6, 3, 20),
    (N'War of the Worlds', 2019, 6, 3, 24),
    (N'The Protector', 2018, 6, 4, 32);

IF (SELECT COUNT(*) FROM @Series) <> 50
    THROW 50002, 'The staging list does not contain exactly 50 series.', 1;

IF EXISTS
(
    SELECT 1
    FROM @Series AS s
    INNER JOIN dbo.Works AS w
        ON w.Title = s.Title
       AND w.ReleaseYear = s.ReleaseYear
    WHERE w.WorkTypeID <> @SeriesTypeID
)
    THROW 50003, 'A title/year in the series list already exists as a non-series work.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Works
        (WorkTypeID, Title, ReleaseYear, IMDbRating, RuntimeMinutes)
    SELECT
        @SeriesTypeID,
        s.Title,
        s.ReleaseYear,
        s.IMDbRating,
        NULL
    FROM @Series AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.Works AS w
        WHERE w.Title = s.Title
          AND w.ReleaseYear = s.ReleaseYear
          AND w.WorkTypeID = @SeriesTypeID
    );

    INSERT INTO dbo.SeriesDetails
        (WorkID, SeasonCount, EpisodeCount)
    SELECT
        w.WorkID,
        s.SeasonCount,
        s.EpisodeCount
    FROM @Series AS s
    INNER JOIN dbo.Works AS w
        ON w.Title = s.Title
       AND w.ReleaseYear = s.ReleaseYear
       AND w.WorkTypeID = @SeriesTypeID
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.SeriesDetails AS sd
        WHERE sd.WorkID = w.WorkID
    );

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS SeriesInScript,
        SUM(CASE WHEN IMDbRating = 9 THEN 1 ELSE 0 END) AS Rating9Count,
        SUM(CASE WHEN IMDbRating = 8 THEN 1 ELSE 0 END) AS Rating8Count,
        SUM(CASE WHEN IMDbRating = 7 THEN 1 ELSE 0 END) AS Rating7Count,
        SUM(CASE WHEN IMDbRating = 6 THEN 1 ELSE 0 END) AS Rating6Count
    FROM @Series;

    SELECT
        w.WorkID,
        w.Title,
        w.ReleaseYear,
        w.IMDbRating,
        w.RuntimeMinutes,
        sd.SeasonCount,
        sd.EpisodeCount
    FROM dbo.Works AS w
    INNER JOIN dbo.SeriesDetails AS sd
        ON sd.WorkID = w.WorkID
    WHERE w.WorkTypeID = @SeriesTypeID
      AND EXISTS
      (
          SELECT 1
          FROM @Series AS s
          WHERE s.Title = w.Title
            AND s.ReleaseYear = w.ReleaseYear
      )
    ORDER BY w.IMDbRating DESC, w.Title;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
