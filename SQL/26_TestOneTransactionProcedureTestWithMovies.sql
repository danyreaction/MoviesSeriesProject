
USE MovieSeriesDB;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC dbo.usp_AddWork
        @Title = N'TEST - One Actor',
        @TypeName = N'Movie',
        @ReleaseYear = 2025,
        @IMDbRating = 8.67,
        @RuntimeMinutes = 110,
        @Genre1 = N'Action',
        @Actor1 = N'Test Actor One',
        @Director = N'Test Director',
        @Writer = N'Test Writer';

    SELECT
        W.Title,
        P.FullName,
        R.RoleName
    FROM dbo.Works AS W
    INNER JOIN dbo.WorkPeople AS WP
        ON WP.WorkID = W.WorkID
    INNER JOIN dbo.People AS P
        ON P.PersonID = WP.PersonID
    INNER JOIN dbo.Roles AS R
        ON R.RoleID = WP.RoleID
    WHERE W.Title = N'TEST - One Actor';

    ROLLBACK TRANSACTION;

    PRINT 'TEST PASSED: One actor was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
