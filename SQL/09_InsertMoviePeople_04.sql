USE MovieSeriesDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Credits TABLE
(
    WorkID INT NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    RoleName NVARCHAR(20) NOT NULL,
    PRIMARY KEY (WorkID, FullName, RoleName)
);

INSERT INTO @Credits (WorkID, FullName, RoleName)
VALUES
-- 31. Mortal Kombat
(31, N'Robin Shou', N'Actor'),
(31, N'Christopher Lambert', N'Actor'),
(31, N'Linden Ashby', N'Actor'),
(31, N'Paul W. S. Anderson', N'Director'),
(31, N'Kevin Droney', N'Writer'),

-- 32. Jumanji
(32, N'Robin Williams', N'Actor'),
(32, N'Kirsten Dunst', N'Actor'),
(32, N'David Alan Grier', N'Actor'),
(32, N'Joe Johnston', N'Director'),
(32, N'Jonathan Hensleigh', N'Writer'),
(32, N'Greg Taylor', N'Writer'),
(32, N'Jim Strain', N'Writer'),
(32, N'Chris Van Allsburg', N'Writer'),

-- 33. The Island of Dr. Moreau
(33, N'Marlon Brando', N'Actor'),
(33, N'Val Kilmer', N'Actor'),
(33, N'David Thewlis', N'Actor'),
(33, N'John Frankenheimer', N'Director'),
(33, N'Richard Stanley', N'Writer'),
(33, N'Ron Hutchinson', N'Writer'),

-- 34. Independence Day
(34, N'Will Smith', N'Actor'),
(34, N'Bill Pullman', N'Actor'),
(34, N'Jeff Goldblum', N'Actor'),
(34, N'Roland Emmerich', N'Director'),
(34, N'Dean Devlin', N'Writer'),
(34, N'Roland Emmerich', N'Writer'),

-- 35. Batman & Robin
(35, N'Arnold Schwarzenegger', N'Actor'),
(35, N'George Clooney', N'Actor'),
(35, N'Chris O''Donnell', N'Actor'),
(35, N'Joel Schumacher', N'Director'),
(35, N'Akiva Goldsman', N'Writer'),

-- 36. The Lost World: Jurassic Park
(36, N'Jeff Goldblum', N'Actor'),
(36, N'Julianne Moore', N'Actor'),
(36, N'Pete Postlethwaite', N'Actor'),
(36, N'Steven Spielberg', N'Director'),
(36, N'David Koepp', N'Writer'),

-- 37. Armageddon
(37, N'Bruce Willis', N'Actor'),
(37, N'Ben Affleck', N'Actor'),
(37, N'Liv Tyler', N'Actor'),
(37, N'Michael Bay', N'Director'),
(37, N'Jonathan Hensleigh', N'Writer'),
(37, N'J. J. Abrams', N'Writer'),
(37, N'Robert Roy Pool', N'Writer'),

-- 38. Godzilla
(38, N'Matthew Broderick', N'Actor'),
(38, N'Jean Reno', N'Actor'),
(38, N'Maria Pitillo', N'Actor'),
(38, N'Roland Emmerich', N'Director'),
(38, N'Dean Devlin', N'Writer'),
(38, N'Roland Emmerich', N'Writer'),
(38, N'Ted Elliott', N'Writer'),
(38, N'Terry Rossio', N'Writer'),

-- 39. The Mummy
(39, N'Brendan Fraser', N'Actor'),
(39, N'Rachel Weisz', N'Actor'),
(39, N'John Hannah', N'Actor'),
(39, N'Stephen Sommers', N'Director'),
(39, N'Stephen Sommers', N'Writer'),
(39, N'Lloyd Fonvielle', N'Writer'),
(39, N'Kevin Jarre', N'Writer'),

-- 40. Wild Wild West
(40, N'Will Smith', N'Actor'),
(40, N'Kevin Kline', N'Actor'),
(40, N'Kenneth Branagh', N'Actor'),
(40, N'Barry Sonnenfeld', N'Director'),
(40, N'S. S. Wilson', N'Writer'),
(40, N'Brent Maddock', N'Writer'),
(40, N'Jeffrey Price', N'Writer'),
(40, N'Peter S. Seaman', N'Writer'),
(40, N'Jim Thomas', N'Writer'),
(40, N'John Thomas', N'Writer');


BEGIN TRY

    BEGIN TRANSACTION;

    -- Validate WorkIDs
    IF EXISTS
    (
        SELECT 1
        FROM @Credits AS C
        LEFT JOIN dbo.Works AS W
            ON W.WorkID = C.WorkID
        WHERE W.WorkID IS NULL
    )
    BEGIN
        RAISERROR('One or more WorkIDs were not found.', 16, 1);
    END;

    -- Validate RoleNames
    IF EXISTS
    (
        SELECT 1
        FROM @Credits AS C
        LEFT JOIN dbo.Roles AS R
            ON R.RoleName = C.RoleName
        WHERE R.RoleID IS NULL
    )
    BEGIN
        RAISERROR('One or more RoleNames were not found.', 16, 1);
    END;

    -- Insert new people
    INSERT INTO dbo.People (FullName)
    SELECT DISTINCT C.FullName
    FROM @Credits AS C
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.People AS P
        WHERE P.FullName = C.FullName
    );

    -- Insert work-people relationships
    INSERT INTO dbo.WorkPeople (WorkID, PersonID, RoleID)
    SELECT
        C.WorkID,
        P.PersonID,
        R.RoleID
    FROM @Credits AS C
    INNER JOIN dbo.People AS P
        ON P.FullName = C.FullName
    INNER JOIN dbo.Roles AS R
        ON R.RoleName = C.RoleName
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.WorkPeople AS WP
        WHERE WP.WorkID = C.WorkID
          AND WP.PersonID = P.PersonID
          AND WP.RoleID = R.RoleID
    );

    COMMIT TRANSACTION;

    -- Summary by role
    SELECT
        R.RoleName,
        COUNT(*) AS TotalCredits
    FROM @Credits AS C
    INNER JOIN dbo.Roles AS R
        ON R.RoleName = C.RoleName
    GROUP BY R.RoleName
    ORDER BY R.RoleName;

    -- Detailed credits
    SELECT
        C.WorkID,
        W.Title,
        P.FullName,
        R.RoleName
    FROM @Credits AS C
    INNER JOIN dbo.Works AS W
        ON W.WorkID = C.WorkID
    INNER JOIN dbo.People AS P
        ON P.FullName = C.FullName
    INNER JOIN dbo.Roles AS R
        ON R.RoleName = C.RoleName
    ORDER BY
        C.WorkID,
        R.RoleID,
        P.FullName;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    THROW;

END CATCH;
GO