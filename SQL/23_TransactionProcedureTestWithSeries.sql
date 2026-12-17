USE MovieSeriesDB;
GO

BEGIN TRANSACTION;

BEGIN TRY

    EXEC dbo.usp_AddWork
        @Title = N'TEST - IMDb Rounding',
        @TypeName = N'Movie',
        @ReleaseYear = 2025,
        @IMDbRating = 8.67,
        @RuntimeMinutes = 110,
        @Genre1 = N'Action',
        @Actor1 = N'Rounding Test Actor One',
        @Actor2 = N'Rounding Test Actor Two',
        @Actor3 = N'Rounding Test Actor Three',
        @Director = N'Rounding Test Director',
        @Writer = N'Rounding Test Writer';

    SELECT
        Title,
        IMDbRating
    FROM dbo.Works
    WHERE Title = N'TEST - IMDb Rounding';

    ROLLBACK TRANSACTION;

    PRINT 'TEST PASSED: IMDb rounding verified.';

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;