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
-- 51. Ghost Rider (2007)
(51, N'Nicolas Cage', N'Actor'),
(51, N'Eva Mendes', N'Actor'),
(51, N'Wes Bentley', N'Actor'),
(51, N'Mark Steven Johnson', N'Director'),
(51, N'Mark Steven Johnson', N'Writer'),

-- 52. The Happening (2008)
(52, N'Mark Wahlberg', N'Actor'),
(52, N'Zooey Deschanel', N'Actor'),
(52, N'John Leguizamo', N'Actor'),
(52, N'M. Night Shyamalan', N'Director'),
(52, N'M. Night Shyamalan', N'Writer'),

-- 53. 2012 (2009)
(53, N'John Cusack', N'Actor'),
(53, N'Chiwetel Ejiofor', N'Actor'),
(53, N'Amanda Peet', N'Actor'),
(53, N'Roland Emmerich', N'Director'),
(53, N'Roland Emmerich', N'Writer'),
(53, N'Harald Kloser', N'Writer'),

-- 54. Clash of the Titans (2010)
(54, N'Sam Worthington', N'Actor'),
(54, N'Gemma Arterton', N'Actor'),
(54, N'Mads Mikkelsen', N'Actor'),
(54, N'Louis Leterrier', N'Director'),
(54, N'Travis Beacham', N'Writer'),
(54, N'Matt Manfredi', N'Writer'),
(54, N'Phil Hay', N'Writer'),

-- 55. The Tourist (2010)
(55, N'Johnny Depp', N'Actor'),
(55, N'Angelina Jolie', N'Actor'),
(55, N'Paul Bettany', N'Actor'),
(55, N'Florian Henckel von Donnersmarck', N'Director'),
(55, N'Florian Henckel von Donnersmarck', N'Writer'),
(55, N'Christopher McQuarrie', N'Writer'),
(55, N'Julian Fellowes', N'Writer'),

-- 56. Green Lantern (2011)
(56, N'Ryan Reynolds', N'Actor'),
(56, N'Blake Lively', N'Actor'),
(56, N'Peter Sarsgaard', N'Actor'),
(56, N'Martin Campbell', N'Director'),
(56, N'Greg Berlanti', N'Writer'),
(56, N'Michael Green', N'Writer'),
(56, N'Marc Guggenheim', N'Writer'),
(56, N'Michael Goldenberg', N'Writer'),

-- 57. Battleship (2012)
(57, N'Taylor Kitsch', N'Actor'),
(57, N'Alexander Skarsgard', N'Actor'),
(57, N'Rihanna', N'Actor'),
(57, N'Peter Berg', N'Director'),
(57, N'Jon Hoeber', N'Writer'),
(57, N'Erich Hoeber', N'Writer'),

-- 58. After Earth (2013)
(58, N'Jaden Smith', N'Actor'),
(58, N'Will Smith', N'Actor'),
(58, N'Zoe Kravitz', N'Actor'),
(58, N'M. Night Shyamalan', N'Director'),
(58, N'Gary Whitta', N'Writer'),
(58, N'M. Night Shyamalan', N'Writer'),
(58, N'Will Smith', N'Writer'),

-- 59. Lucy (2014)
(59, N'Scarlett Johansson', N'Actor'),
(59, N'Morgan Freeman', N'Actor'),
(59, N'Choi Min-sik', N'Actor'),
(59, N'Luc Besson', N'Director'),
(59, N'Luc Besson', N'Writer'),

-- 60. Transformers: Age of Extinction (2014)
(60, N'Mark Wahlberg', N'Actor'),
(60, N'Stanley Tucci', N'Actor'),
(60, N'Nicola Peltz', N'Actor'),
(60, N'Michael Bay', N'Director'),
(60, N'Ehren Kruger', N'Writer');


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

    -- Insert unique people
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

    -- Summary
    SELECT
        RoleName,
        COUNT(*) AS TotalCredits
    FROM @Credits
    GROUP BY RoleName
    ORDER BY
        CASE RoleName
            WHEN N'Actor' THEN 1
            WHEN N'Director' THEN 2
            WHEN N'Writer' THEN 3
        END;

    -- Details
    SELECT
        W.WorkID,
        W.Title,
        R.RoleName,
        P.FullName
    FROM @Credits AS C
    INNER JOIN dbo.Works AS W
        ON W.WorkID = C.WorkID
    INNER JOIN dbo.People AS P
        ON P.FullName = C.FullName
    INNER JOIN dbo.Roles AS R
        ON R.RoleName = C.RoleName
    ORDER BY
        W.WorkID,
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