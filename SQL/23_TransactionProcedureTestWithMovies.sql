USE MovieSeriesDB;
GO

BEGIN TRANSACTION;

BEGIN TRY

    EXEC dbo.usp_AddWork
        @Title = N'TEST - Procedure Validation',
        @TypeName = N'Movie',
        @ReleaseYear = 2025,
        @IMDbRating = 9,
        @RuntimeMinutes = 120,
        @Genre1 = N'Action',
        @Genre2 = N'Drama',
        @Actor1 = N'Test Actor One',
        @Actor2 = N'Test Actor Two',
        @Actor3 = N'Test Actor Three',
        @Director = N'Test Director',
        @Writer = N'Test Writer';

    SELECT
        W.WorkID,
        W.Title,
        WT.TypeName,
        W.ReleaseYear,
        W.IMDbRating,
        W.RuntimeMinutes,
        G.GenreName,
        P.FullName,
        R.RoleName
    FROM dbo.Works AS W
    INNER JOIN dbo.WorkTypes AS WT
        ON WT.WorkTypeID = W.WorkTypeID
    LEFT JOIN dbo.WorkGenres AS WG
        ON WG.WorkID = W.WorkID
    LEFT JOIN dbo.Genres AS G
        ON G.GenreID = WG.GenreID
    LEFT JOIN dbo.WorkPeople AS WP
        ON WP.WorkID = W.WorkID
    LEFT JOIN dbo.People AS P
        ON P.PersonID = WP.PersonID
    LEFT JOIN dbo.Roles AS R
        ON R.RoleID = WP.RoleID
    WHERE W.Title = N'TEST - Procedure Validation';

    ROLLBACK TRANSACTION;

    PRINT 'TEST PASSED: Transaction rolled back successfully.';

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;


--Roleback
USE MovieSeriesDB;
GO
