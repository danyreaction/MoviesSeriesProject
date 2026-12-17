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

-- 71. 13 Reasons Why
(71, N'Dylan Minnette', N'Actor'),
(71, N'Katherine Langford', N'Actor'),
(71, N'Alisha Boe', N'Actor'),
(71, N'Tom McCarthy', N'Director'),
(71, N'Brian Yorkey', N'Writer'),

-- 72. Alphas
(72, N'David Strathairn', N'Actor'),
(72, N'Ryan Cartwright', N'Actor'),
(72, N'Warren Christie', N'Actor'),
(72, N'Jack Bender', N'Director'),
(72, N'Zak Penn', N'Writer'),
(72, N'Michael Karnow', N'Writer'),

-- 73. Avatar: The Last Airbender
(73, N'Zach Tyler Eisen', N'Actor'),
(73, N'Mae Whitman', N'Actor'),
(73, N'Jack De Sena', N'Actor'),
(73, N'Dave Filoni', N'Director'),
(73, N'Michael Dante DiMartino', N'Writer'),
(73, N'Bryan Konietzko', N'Writer'),
(73, N'Aaron Ehasz', N'Writer'),

-- 74. Band of Brothers
(74, N'Damian Lewis', N'Actor'),
(74, N'Ron Livingston', N'Actor'),
(74, N'Donnie Wahlberg', N'Actor'),
(74, N'Phil Alden Robinson', N'Director'),
(74, N'Erik Jendresen', N'Writer'),
(74, N'John Orloff', N'Writer'),

-- 75. Better Call Saul
(75, N'Bob Odenkirk', N'Actor'),
(75, N'Jonathan Banks', N'Actor'),
(75, N'Rhea Seehorn', N'Actor'),
(75, N'Vince Gilligan', N'Director'),
(75, N'Vince Gilligan', N'Writer'),
(75, N'Peter Gould', N'Writer'),

-- 76. BoJack Horseman
(76, N'Will Arnett', N'Actor'),
(76, N'Alison Brie', N'Actor'),
(76, N'Aaron Paul', N'Actor'),
(76, N'Joel Moser', N'Director'),
(76, N'Raphael Bob-Waksberg', N'Writer'),
(76, N'Kate Purdy', N'Writer'),

-- 77. Breaking Bad
(77, N'Bryan Cranston', N'Actor'),
(77, N'Aaron Paul', N'Actor'),
(77, N'Anna Gunn', N'Actor'),
(77, N'Vince Gilligan', N'Director'),
(77, N'Vince Gilligan', N'Writer'),
(77, N'Peter Gould', N'Writer'),

-- 78. Chernobyl
(78, N'Jared Harris', N'Actor'),
(78, N'Stellan Skarsgard', N'Actor'),
(78, N'Emily Watson', N'Actor'),
(78, N'Johan Renck', N'Director'),
(78, N'Craig Mazin', N'Writer'),

-- 79. Community
(79, N'Joel McHale', N'Actor'),
(79, N'Gillian Jacobs', N'Actor'),
(79, N'Danny Pudi', N'Actor'),
(79, N'Anthony Russo', N'Director'),
(79, N'Dan Harmon', N'Writer'),

-- 80. Covert Affairs
(80, N'Piper Perabo', N'Actor'),
(80, N'Christopher Gorham', N'Actor'),
(80, N'Kari Matchett', N'Actor'),
(80, N'Tim Matheson', N'Director'),
(80, N'Matt Corman', N'Writer'),
(80, N'Chris Ord', N'Writer');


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