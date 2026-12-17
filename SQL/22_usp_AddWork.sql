USE MovieSeriesDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddWork
    @Title NVARCHAR(200),
    @TypeName NVARCHAR(20),
    @ReleaseYear SMALLINT,
    @IMDbRating DECIMAL(4,2),
    @RuntimeMinutes SMALLINT = NULL,
    @SeasonCount SMALLINT = NULL,
    @EpisodeCount SMALLINT = NULL,

    @Genre1 NVARCHAR(60),
    @Genre2 NVARCHAR(60) = NULL,
    @Genre3 NVARCHAR(60) = NULL,

    @Actor1 NVARCHAR(150),
    @Director NVARCHAR(150),
    @Writer NVARCHAR(150),
    @Actor2 NVARCHAR(150) = NULL,
    @Actor3 NVARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    --------------------------------------------------
    -- 1. Normalize input values
    --------------------------------------------------

    SET @Title = LTRIM(RTRIM(@Title));
    SET @TypeName = LTRIM(RTRIM(@TypeName));

    SET @Genre1 = NULLIF(LTRIM(RTRIM(@Genre1)), N'');
    SET @Genre2 = NULLIF(LTRIM(RTRIM(@Genre2)), N'');
    SET @Genre3 = NULLIF(LTRIM(RTRIM(@Genre3)), N'');

    SET @Actor1 = NULLIF(LTRIM(RTRIM(@Actor1)), N'');
    SET @Actor2 = NULLIF(LTRIM(RTRIM(@Actor2)), N'');
    SET @Actor3 = NULLIF(LTRIM(RTRIM(@Actor3)), N'');

    SET @Director = NULLIF(LTRIM(RTRIM(@Director)), N'');
    SET @Writer = NULLIF(LTRIM(RTRIM(@Writer)), N'');

    --------------------------------------------------
    -- 2. Validate common inputs
    --------------------------------------------------

    IF @Title IS NULL
    BEGIN
        THROW 50010, 'Title cannot be empty.', 1;
    END;

    IF @ReleaseYear IS NULL OR @ReleaseYear <= 0
    BEGIN
        THROW 50011, 'ReleaseYear must be positive.', 1;
    END;

    IF @IMDbRating IS NULL OR @IMDbRating < 0 OR @IMDbRating > 10
    BEGIN
        THROW 50012, 'IMDbRating must be between 0 and 10.', 1;
    END;

    IF @Genre1 IS NULL
    BEGIN
        THROW 50013, 'At least one genre is required.', 1;
    END;

    IF @Actor1 IS NULL
       OR @Director IS NULL
       OR @Writer IS NULL
    BEGIN
        THROW 50014, 'At least one actor, director and writer are required.', 1;
    END;

    --------------------------------------------------
    -- 3. Identify work type
    --------------------------------------------------

    DECLARE @WorkTypeID TINYINT;

    SELECT @WorkTypeID = WorkTypeID
    FROM dbo.WorkTypes
    WHERE TypeName = @TypeName;

    IF @WorkTypeID IS NULL
    BEGIN
        THROW 50015, 'Invalid work type. Use Movie or Series.', 1;
    END;

    --------------------------------------------------
    -- 4. Validate Movie / Series specific inputs
    --------------------------------------------------

    IF @TypeName = N'Movie'
    BEGIN
        IF @RuntimeMinutes IS NULL OR @RuntimeMinutes <= 0
           OR @SeasonCount IS NOT NULL
           OR @EpisodeCount IS NOT NULL
        BEGIN
            THROW 50016, 'Invalid Movie runtime or series details.', 1;
        END;
    END;

    IF @TypeName = N'Series'
    BEGIN
        IF @RuntimeMinutes IS NOT NULL
           OR @SeasonCount IS NULL OR @SeasonCount <= 0
           OR @EpisodeCount IS NULL OR @EpisodeCount <= 0
        BEGIN
            THROW 50017, 'Invalid Series runtime, season or episode count.', 1;
        END;
    END;

    --------------------------------------------------
    -- 5. Round IMDb rating
    --------------------------------------------------

    DECLARE @RoundedIMDbRating TINYINT;

    SET @RoundedIMDbRating =
        CONVERT(TINYINT, ROUND(@IMDbRating, 0));

    --------------------------------------------------
    -- 6. Prepare genres and credits
    --------------------------------------------------

    DECLARE @GenreNames TABLE
    (
        GenreName NVARCHAR(60) PRIMARY KEY
    );

    DECLARE @Credits TABLE
    (
        FullName NVARCHAR(150) NOT NULL,
        RoleName NVARCHAR(20) NOT NULL,
        PRIMARY KEY (FullName, RoleName)
    );

    DECLARE @WorkID INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        --------------------------------------------------
        -- 7. Collect genres
        --------------------------------------------------

        INSERT INTO @GenreNames (GenreName)
        VALUES (@Genre1);

        IF @Genre2 IS NOT NULL
            INSERT INTO @GenreNames (GenreName)
            VALUES (@Genre2);

        IF @Genre3 IS NOT NULL
            INSERT INTO @GenreNames (GenreName)
            VALUES (@Genre3);

        IF EXISTS
        (
            SELECT 1
            FROM @GenreNames AS GN
            LEFT JOIN dbo.Genres AS G
                ON G.GenreName = GN.GenreName
            WHERE G.GenreID IS NULL
        )
        BEGIN
            THROW 50018, 'One or more genres do not exist.', 1;
        END;

        --------------------------------------------------
        -- 8. Collect people and their roles
        --------------------------------------------------

        INSERT INTO @Credits (FullName, RoleName)
        VALUES
            (@Actor1, N'Actor'),
            (@Director, N'Director'),
            (@Writer, N'Writer');

        IF @Actor2 IS NOT NULL
        BEGIN
            INSERT INTO @Credits (FullName, RoleName)
            VALUES (@Actor2, N'Actor');
        END;

        IF @Actor3 IS NOT NULL
        BEGIN
            INSERT INTO @Credits (FullName, RoleName)
            VALUES (@Actor3, N'Actor');
        END;

        --------------------------------------------------
        -- 9. Validate required roles
        --------------------------------------------------

        IF
        (
            SELECT COUNT(*)
            FROM dbo.Roles
            WHERE RoleName IN (N'Actor', N'Director', N'Writer')
        ) <> 3
        BEGIN
            THROW 50019, 'Required roles are missing from dbo.Roles.', 1;
        END;

        --------------------------------------------------
        -- 10. Insert new people only
        --------------------------------------------------

        INSERT INTO dbo.People (FullName)
        SELECT DISTINCT C.FullName
        FROM @Credits AS C
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.People AS P
            WHERE P.FullName = C.FullName
        );

        --------------------------------------------------
        -- 11. Insert work
        --------------------------------------------------

        INSERT INTO dbo.Works
        (
            WorkTypeID,
            Title,
            ReleaseYear,
            IMDbRating,
            RuntimeMinutes
        )
        VALUES
        (
            @WorkTypeID,
            @Title,
            @ReleaseYear,
            @RoundedIMDbRating,
            @RuntimeMinutes
        );

        SET @WorkID = CONVERT(INT, SCOPE_IDENTITY());

        --------------------------------------------------
        -- 12. Insert series details if applicable
        --------------------------------------------------

        IF @TypeName = N'Series'
        BEGIN
            INSERT INTO dbo.SeriesDetails
            (
                WorkID,
                SeasonCount,
                EpisodeCount
            )
            VALUES
            (
                @WorkID,
                @SeasonCount,
                @EpisodeCount
            );
        END;

        --------------------------------------------------
        -- 13. Insert work genres
        --------------------------------------------------

        INSERT INTO dbo.WorkGenres (WorkID, GenreID)
        SELECT @WorkID, G.GenreID
        FROM @GenreNames AS GN
        INNER JOIN dbo.Genres AS G
            ON G.GenreName = GN.GenreName;

        --------------------------------------------------
        -- 14. Insert work people
        --------------------------------------------------

        INSERT INTO dbo.WorkPeople
        (
            WorkID,
            PersonID,
            RoleID
        )
        SELECT
            @WorkID,
            P.PersonID,
            R.RoleID
        FROM @Credits AS C
        INNER JOIN dbo.People AS P
            ON P.FullName = C.FullName
        INNER JOIN dbo.Roles AS R
            ON R.RoleName = C.RoleName;

        --------------------------------------------------
        -- 15. Commit transaction
        --------------------------------------------------

        COMMIT TRANSACTION;

        SELECT
            @WorkID AS WorkID,
            @Title AS Title,
            @TypeName AS TypeName,
            @ReleaseYear AS ReleaseYear,
            @RoundedIMDbRating AS IMDbRating,
            N'Work added successfully.' AS Result;

    END TRY
    BEGIN CATCH

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO