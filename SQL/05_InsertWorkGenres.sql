USE MovieSeriesDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @WorkGenres TABLE
(
    WorkID INT NOT NULL,
    GenreID TINYINT NOT NULL,
    PRIMARY KEY (WorkID, GenreID)
);

INSERT INTO @WorkGenres (WorkID, GenreID)
VALUES
    (1, 8), -- Horror,
    (1, 9), -- Mystery,
    (1, 11), -- Thriller,
    (2, 1), -- Action,
    (2, 2), -- Adventure,
    (2, 10), -- Sci-Fi,
    (3, 2), -- Adventure,
    (3, 6), -- Drama,
    (3, 18), -- Romance,
    (4, 1), -- Action,
    (4, 2), -- Adventure,
    (4, 7), -- Fantasy,
    (5, 1), -- Action,
    (5, 2), -- Adventure,
    (5, 7), -- Fantasy,
    (6, 8), -- Horror,
    (6, 9), -- Mystery,
    (6, 10), -- Sci-Fi,
    (7, 6), -- Drama,
    (7, 16), -- Music,
    (7, 18), -- Romance,
    (8, 1), -- Action,
    (8, 2), -- Adventure,
    (8, 23), -- Superhero,
    (9, 1), -- Action,
    (9, 10), -- Sci-Fi,
    (9, 11), -- Thriller,
    (10, 1), -- Action,
    (10, 6), -- Drama,
    (10, 19), -- Sport,
    (11, 1), -- Action,
    (11, 2), -- Adventure,
    (11, 11), -- Thriller,
    (12, 1), -- Action,
    (12, 11), -- Thriller,
    (13, 1), -- Action,
    (13, 2), -- Adventure,
    (13, 7), -- Fantasy,
    (14, 2), -- Adventure,
    (14, 12), -- Comedy,
    (14, 10), -- Sci-Fi,
    (15, 1), -- Action,
    (15, 2), -- Adventure,
    (15, 10), -- Sci-Fi,
    (16, 1), -- Action,
    (16, 5), -- Crime,
    (16, 10), -- Sci-Fi,
    (17, 12), -- Comedy,
    (17, 6), -- Drama,
    (17, 18), -- Romance,
    (18, 12), -- Comedy,
    (18, 7), -- Fantasy,
    (18, 8), -- Horror,
    (19, 1), -- Action,
    (19, 5), -- Crime,
    (19, 23), -- Superhero,
    (20, 12), -- Comedy,
    (20, 7), -- Fantasy,
    (20, 10), -- Sci-Fi,
    (21, 12), -- Comedy,
    (21, 14), -- Family,
    (22, 1), -- Action,
    (22, 6), -- Drama,
    (22, 19), -- Sport,
    (23, 2), -- Adventure,
    (23, 12), -- Comedy,
    (23, 7), -- Fantasy,
    (24, 12), -- Comedy,
    (24, 7), -- Fantasy,
    (24, 14), -- Family,
    (25, 1), -- Action,
    (25, 7), -- Fantasy,
    (25, 23), -- Superhero,
    (26, 3), -- Animation,
    (26, 12), -- Comedy,
    (26, 7), -- Fantasy,
    (27, 2), -- Adventure,
    (27, 10), -- Sci-Fi,
    (27, 11), -- Thriller,
    (28, 1), -- Action,
    (28, 10), -- Sci-Fi,
    (28, 11), -- Thriller,
    (29, 1), -- Action,
    (29, 12), -- Comedy,
    (29, 7), -- Fantasy,
    (30, 1), -- Action,
    (30, 2), -- Adventure,
    (30, 28), -- Martial Arts,
    (31, 1), -- Action,
    (31, 2), -- Adventure,
    (31, 7), -- Fantasy,
    (32, 2), -- Adventure,
    (32, 12), -- Comedy,
    (32, 7), -- Fantasy,
    (33, 8), -- Horror,
    (33, 10), -- Sci-Fi,
    (33, 11), -- Thriller,
    (34, 1), -- Action,
    (34, 2), -- Adventure,
    (34, 10), -- Sci-Fi,
    (35, 1), -- Action,
    (35, 10), -- Sci-Fi,
    (35, 23), -- Superhero,
    (36, 1), -- Action,
    (36, 2), -- Adventure,
    (36, 10), -- Sci-Fi,
    (37, 1), -- Action,
    (37, 2), -- Adventure,
    (37, 10), -- Sci-Fi,
    (38, 1), -- Action,
    (38, 10), -- Sci-Fi,
    (38, 11), -- Thriller,
    (39, 1), -- Action,
    (39, 2), -- Adventure,
    (39, 7), -- Fantasy,
    (40, 1), -- Action,
    (40, 12), -- Comedy,
    (40, 21), -- Western,
    (41, 1), -- Action,
    (41, 2), -- Adventure,
    (41, 11), -- Thriller,
    (42, 2), -- Adventure,
    (42, 6), -- Drama,
    (42, 11), -- Thriller,
    (43, 1), -- Action,
    (43, 6), -- Drama,
    (43, 18), -- Romance,
    (44, 1), -- Action,
    (44, 2), -- Adventure,
    (44, 10), -- Sci-Fi,
    (45, 1), -- Action,
    (45, 2), -- Adventure,
    (45, 7), -- Fantasy,
    (46, 1), -- Action,
    (46, 2), -- Adventure,
    (46, 7), -- Fantasy,
    (47, 1), -- Action,
    (47, 2), -- Adventure,
    (47, 8), -- Horror,
    (48, 1), -- Action,
    (48, 5), -- Crime,
    (48, 23), -- Superhero,
    (49, 1), -- Action,
    (49, 2), -- Adventure,
    (49, 23), -- Superhero,
    (50, 9), -- Mystery,
    (50, 11), -- Thriller,
    (51, 1), -- Action,
    (51, 7), -- Fantasy,
    (51, 23), -- Superhero,
    (52, 6), -- Drama,
    (52, 9), -- Mystery,
    (52, 11), -- Thriller,
    (53, 1), -- Action,
    (53, 2), -- Adventure,
    (53, 24), -- Disaster,
    (54, 1), -- Action,
    (54, 2), -- Adventure,
    (54, 7), -- Fantasy,
    (55, 1), -- Action,
    (55, 5), -- Crime,
    (55, 11), -- Thriller,
    (56, 1), -- Action,
    (56, 2), -- Adventure,
    (56, 23), -- Superhero,
    (57, 1), -- Action,
    (57, 2), -- Adventure,
    (57, 10), -- Sci-Fi,
    (58, 1), -- Action,
    (58, 2), -- Adventure,
    (58, 10), -- Sci-Fi,
    (59, 1), -- Action,
    (59, 10), -- Sci-Fi,
    (59, 11), -- Thriller,
    (60, 1), -- Action,
    (60, 2), -- Adventure,
    (60, 10), -- Sci-Fi,
    (61, 1), -- Action,
    (61, 2), -- Adventure,
    (61, 10), -- Sci-Fi,
    (62, 1), -- Action,
    (62, 2), -- Adventure,
    (62, 10), -- Sci-Fi,
    (63, 1), -- Action,
    (63, 2), -- Adventure,
    (63, 7), -- Fantasy,
    (64, 1), -- Action,
    (64, 2), -- Adventure,
    (64, 23), -- Superhero,
    (65, 1), -- Action,
    (65, 10), -- Sci-Fi,
    (65, 23), -- Superhero,
    (66, 1), -- Action,
    (66, 2), -- Adventure,
    (66, 10), -- Sci-Fi,
    (67, 6), -- Drama,
    (67, 8), -- Horror,
    (67, 23), -- Superhero,
    (68, 1), -- Action,
    (68, 8), -- Horror,
    (68, 23), -- Superhero,
    (69, 1), -- Action,
    (69, 2), -- Adventure,
    (69, 10), -- Sci-Fi,
    (70, 1), -- Action,
    (70, 2), -- Adventure,
    (70, 23), -- Superhero,
    (71, 6), -- Drama,
    (71, 9), -- Mystery,
    (71, 11), -- Thriller,
    (72, 1), -- Action,
    (72, 6), -- Drama,
    (72, 10), -- Sci-Fi,
    (73, 3), -- Animation,
    (73, 2), -- Adventure,
    (73, 7), -- Fantasy,
    (74, 6), -- Drama,
    (74, 15), -- History,
    (74, 20), -- War,
    (75, 5), -- Crime,
    (75, 6), -- Drama,
    (76, 3), -- Animation,
    (76, 12), -- Comedy,
    (76, 6), -- Drama,
    (77, 5), -- Crime,
    (77, 6), -- Drama,
    (77, 11), -- Thriller,
    (78, 6), -- Drama,
    (78, 15), -- History,
    (78, 11), -- Thriller,
    (79, 12), -- Comedy,
    (80, 1), -- Action,
    (80, 5), -- Crime,
    (80, 6), -- Drama,
    (81, 3), -- Animation,
    (81, 2), -- Adventure,
    (81, 7), -- Fantasy,
    (82, 6), -- Drama,
    (82, 8), -- Horror,
    (82, 11), -- Thriller,
    (83, 6), -- Drama,
    (83, 9), -- Mystery,
    (83, 10), -- Sci-Fi,
    (84, 1), -- Action,
    (84, 6), -- Drama,
    (84, 10), -- Sci-Fi,
    (85, 1), -- Action,
    (85, 2), -- Adventure,
    (85, 10), -- Sci-Fi,
    (86, 12), -- Comedy,
    (86, 18), -- Romance,
    (87, 6), -- Drama,
    (87, 9), -- Mystery,
    (87, 10), -- Sci-Fi,
    (88, 1), -- Action,
    (88, 6), -- Drama,
    (88, 7), -- Fantasy,
    (89, 6), -- Drama,
    (89, 9), -- Mystery,
    (89, 10), -- Sci-Fi,
    (90, 12), -- Comedy,
    (90, 18), -- Romance,
    (91, 1), -- Action,
    (91, 2), -- Adventure,
    (91, 7), -- Fantasy,
    (92, 1), -- Action,
    (92, 2), -- Adventure,
    (92, 10), -- Sci-Fi,
    (93, 2), -- Adventure,
    (93, 6), -- Drama,
    (93, 9), -- Mystery,
    (94, 1), -- Action,
    (94, 5), -- Crime,
    (94, 11), -- Thriller,
    (95, 5), -- Crime,
    (95, 6), -- Drama,
    (95, 11), -- Thriller,
    (96, 6), -- Drama,
    (96, 9), -- Mystery,
    (96, 10), -- Sci-Fi,
    (97, 1), -- Action,
    (97, 5), -- Crime,
    (97, 10), -- Sci-Fi,
    (98, 1), -- Action,
    (98, 5), -- Crime,
    (98, 11), -- Thriller,
    (99, 5), -- Crime,
    (99, 6), -- Drama,
    (99, 9), -- Mystery,
    (100, 12), -- Comedy,
    (101, 5), -- Crime,
    (101, 6), -- Drama,
    (101, 9), -- Mystery,
    (102, 6), -- Drama,
    (102, 7), -- Fantasy,
    (102, 8), -- Horror,
    (103, 1), -- Action,
    (103, 6), -- Drama,
    (103, 15), -- History,
    (104, 1), -- Action,
    (104, 6), -- Drama,
    (104, 10), -- Sci-Fi,
    (105, 5), -- Crime,
    (105, 6), -- Drama,
    (105, 11), -- Thriller,
    (106, 5), -- Crime,
    (106, 6), -- Drama,
    (106, 11), -- Thriller,
    (107, 12), -- Comedy,
    (107, 7), -- Fantasy,
    (108, 1), -- Action,
    (108, 6), -- Drama,
    (108, 15), -- History,
    (109, 1), -- Action,
    (109, 6), -- Drama,
    (109, 11), -- Thriller,
    (110, 12), -- Comedy,
    (111, 1), -- Action,
    (111, 2), -- Adventure,
    (111, 7), -- Fantasy,
    (112, 6), -- Drama,
    (113, 6), -- Drama,
    (113, 10), -- Sci-Fi,
    (113, 11), -- Thriller,
    (114, 5), -- Crime,
    (114, 6), -- Drama,
    (115, 6), -- Drama,
    (115, 8), -- Horror,
    (115, 11), -- Thriller,
    (116, 6), -- Drama,
    (116, 30), -- Political,
    (117, 5), -- Crime,
    (117, 6), -- Drama,
    (117, 11), -- Thriller,
    (118, 6), -- Drama,
    (118, 9), -- Mystery,
    (118, 10), -- Sci-Fi,
    (119, 1), -- Action,
    (119, 2), -- Adventure,
    (119, 6), -- Drama,
    (120, 6), -- Drama,
    (120, 10), -- Sci-Fi,
    (120, 11); -- Thriller

-- Confirm that the script contains all 120 works.
IF (SELECT COUNT(DISTINCT WorkID) FROM @WorkGenres) <> 120
    THROW 50001, 'The genre assignment list must contain exactly 120 works.', 1;

-- Every work must have between 1 and 3 assigned genres.
IF EXISTS
(
    SELECT WorkID
    FROM @WorkGenres
    GROUP BY WorkID
    HAVING COUNT(*) < 1 OR COUNT(*) > 3
)
    THROW 50002, 'Each work must have between 1 and 3 genres.', 1;

-- Ensure every referenced WorkID exists.
IF EXISTS
(
    SELECT 1
    FROM @WorkGenres AS x
    LEFT JOIN dbo.Works AS w ON w.WorkID = x.WorkID
    WHERE w.WorkID IS NULL
)
    THROW 50003, 'A WorkID in the genre assignment list does not exist.', 1;

-- Ensure every referenced GenreID exists.
IF EXISTS
(
    SELECT 1
    FROM @WorkGenres AS x
    LEFT JOIN dbo.Genres AS g ON g.GenreID = x.GenreID
    WHERE g.GenreID IS NULL
)
    THROW 50004, 'A GenreID in the genre assignment list does not exist.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Insert only relationships that are not already present.
    INSERT INTO dbo.WorkGenres (WorkID, GenreID)
    SELECT x.WorkID, x.GenreID
    FROM @WorkGenres AS x
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.WorkGenres AS existing
        WHERE existing.WorkID = x.WorkID
          AND existing.GenreID = x.GenreID
    );

    COMMIT TRANSACTION;

    -- Summary: number of assigned genres per work type.
    SELECT
        wt.TypeName AS WorkType,
        COUNT(DISTINCT wg.WorkID) AS WorksWithGenres,
        COUNT(*) AS TotalGenreAssignments
    FROM dbo.WorkGenres AS wg
    INNER JOIN dbo.Works AS w ON w.WorkID = wg.WorkID
    INNER JOIN dbo.WorkTypes AS wt ON wt.WorkTypeID = w.WorkTypeID
    WHERE EXISTS
    (
        SELECT 1
        FROM @WorkGenres AS x
        WHERE x.WorkID = wg.WorkID
    )
    GROUP BY wt.TypeName
    ORDER BY wt.TypeName;

    -- Detailed result for the 120 works in this script.
    SELECT
        w.WorkID,
        wt.TypeName AS WorkType,
        w.Title,
        STRING_AGG(g.GenreName, N', ') WITHIN GROUP (ORDER BY g.GenreID) AS Genres
    FROM @WorkGenres AS x
    INNER JOIN dbo.Works AS w ON w.WorkID = x.WorkID
    INNER JOIN dbo.WorkTypes AS wt ON wt.WorkTypeID = w.WorkTypeID
    INNER JOIN dbo.WorkGenres AS wg
        ON wg.WorkID = x.WorkID
       AND wg.GenreID = x.GenreID
    INNER JOIN dbo.Genres AS g ON g.GenreID = x.GenreID
    GROUP BY w.WorkID, wt.TypeName, w.Title
    ORDER BY w.WorkID;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
