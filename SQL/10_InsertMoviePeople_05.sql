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
-- 41. Mission: Impossible II
(41, N'Tom Cruise', N'Actor'),
(41, N'Dougray Scott', N'Actor'),
(41, N'Thandiwe Newton', N'Actor'),
(41, N'John Woo', N'Director'),
(41, N'Brannon Braga', N'Writer'),
(41, N'Ronald D. Moore', N'Writer'),
(41, N'Robert Towne', N'Writer'),

-- 42. The Beach
(42, N'Leonardo DiCaprio', N'Actor'),
(42, N'Tilda Swinton', N'Actor'),
(42, N'Virginie Ledoyen', N'Actor'),
(42, N'Danny Boyle', N'Director'),
(42, N'John Hodge', N'Writer'),

-- 43. Pearl Harbor
(43, N'Ben Affleck', N'Actor'),
(43, N'Josh Hartnett', N'Actor'),
(43, N'Kate Beckinsale', N'Actor'),
(43, N'Michael Bay', N'Director'),
(43, N'Randall Wallace', N'Writer'),

-- 44. Planet of the Apes
(44, N'Mark Wahlberg', N'Actor'),
(44, N'Tim Roth', N'Actor'),
(44, N'Helena Bonham Carter', N'Actor'),
(44, N'Tim Burton', N'Director'),
(44, N'William Broyles Jr.', N'Writer'),
(44, N'Lawrence Konner', N'Writer'),
(44, N'Mark Rosenthal', N'Writer'),

-- 45. The Scorpion King
(45, N'Dwayne Johnson', N'Actor'),
(45, N'Steven Brand', N'Actor'),
(45, N'Kelly Hu', N'Actor'),
(45, N'Chuck Russell', N'Director'),
(45, N'Stephen Sommers', N'Writer'),
(45, N'William Osborne', N'Writer'),
(45, N'David Hayter', N'Writer'),
(45, N'Jonathan Hales', N'Writer'),

-- 46. The League of Extraordinary Gentlemen
(46, N'Sean Connery', N'Actor'),
(46, N'Naseeruddin Shah', N'Actor'),
(46, N'Peta Wilson', N'Actor'),
(46, N'Stephen Norrington', N'Director'),
(46, N'James Robinson', N'Writer'),

-- 47. Van Helsing
(47, N'Hugh Jackman', N'Actor'),
(47, N'Kate Beckinsale', N'Actor'),
(47, N'Richard Roxburgh', N'Actor'),
(47, N'Stephen Sommers', N'Director'),
(47, N'Stephen Sommers', N'Writer'),

-- 48. Catwoman
(48, N'Halle Berry', N'Actor'),
(48, N'Benjamin Bratt', N'Actor'),
(48, N'Sharon Stone', N'Actor'),
(48, N'Pitof', N'Director'),
(48, N'John Brancato', N'Writer'),
(48, N'Michael Ferris', N'Writer'),
(48, N'John Rogers', N'Writer'),
(48, N'Theresa Rebeck', N'Writer'),

-- 49. Fantastic Four
(49, N'Ioan Gruffudd', N'Actor'),
(49, N'Jessica Alba', N'Actor'),
(49, N'Chris Evans', N'Actor'),
(49, N'Tim Story', N'Director'),
(49, N'Mark Frost', N'Writer'),
(49, N'Michael France', N'Writer'),

-- 50. The Da Vinci Code
(50, N'Tom Hanks', N'Actor'),
(50, N'Audrey Tautou', N'Actor'),
(50, N'Ian McKellen', N'Actor'),
(50, N'Ron Howard', N'Director'),
(50, N'Akiva Goldsman', N'Writer');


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