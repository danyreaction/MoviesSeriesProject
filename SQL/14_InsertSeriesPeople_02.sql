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

-- 81. Disenchantment
(81, N'Abbi Jacobson', N'Actor'),
(81, N'Nat Faxon', N'Actor'),
(81, N'Eric André', N'Actor'),
(81, N'Dwayne Carey-Hill', N'Director'),
(81, N'Matt Groening', N'Writer'),
(81, N'Josh Weinstein', N'Writer'),

-- 82. Dracula
(82, N'Jonathan Rhys Meyers', N'Actor'),
(82, N'Jessica De Gouw', N'Actor'),
(82, N'Thomas Kretschmann', N'Actor'),
(82, N'Tim Fywell', N'Director'),
(82, N'Daniel Knauf', N'Writer'),
(82, N'Cole Haddon', N'Writer'),

-- 83. Extant
(83, N'Halle Berry', N'Actor'),
(83, N'Goran Visnjic', N'Actor'),
(83, N'Pierce Gagnon', N'Actor'),
(83, N'Allen Coulter', N'Director'),
(83, N'Mickey Fisher', N'Writer'),
(83, N'Peter Ocko', N'Writer'),
(83, N'Leslie Bohem', N'Writer'),

-- 84. Falling Skies
(84, N'Noah Wyle', N'Actor'),
(84, N'Moon Bloodgood', N'Actor'),
(84, N'Will Patton', N'Actor'),
(84, N'Greg Beeman', N'Director'),
(84, N'Robert Rodat', N'Writer'),
(84, N'Graham Yost', N'Writer'),
(84, N'Mark Verheiden', N'Writer'),

-- 85. Firefly
(85, N'Nathan Fillion', N'Actor'),
(85, N'Gina Torres', N'Actor'),
(85, N'Alan Tudyk', N'Actor'),
(85, N'Joss Whedon', N'Director'),
(85, N'Joss Whedon', N'Writer'),
(85, N'Tim Minear', N'Writer'),

-- 86. Friends
(86, N'Jennifer Aniston', N'Actor'),
(86, N'Courteney Cox', N'Actor'),
(86, N'Lisa Kudrow', N'Actor'),
(86, N'James Burrows', N'Director'),
(86, N'David Crane', N'Writer'),
(86, N'Marta Kauffman', N'Writer'),

-- 87. Fringe
(87, N'Anna Torv', N'Actor'),
(87, N'Joshua Jackson', N'Actor'),
(87, N'John Noble', N'Actor'),
(87, N'Alex Graves', N'Director'),
(87, N'J.J. Abrams', N'Writer'),
(87, N'Alex Kurtzman', N'Writer'),
(87, N'Roberto Orci', N'Writer'),

-- 88. Game of Thrones
(88, N'Emilia Clarke', N'Actor'),
(88, N'Kit Harington', N'Actor'),
(88, N'Peter Dinklage', N'Actor'),
(88, N'Tim Van Patten', N'Director'),
(88, N'David Benioff', N'Writer'),
(88, N'D. B. Weiss', N'Writer'),

-- 89. Glitch
(89, N'Patrick Brammall', N'Actor'),
(89, N'Genevieve O''Reilly', N'Actor'),
(89, N'Emma Booth', N'Actor'),
(89, N'Emma Freeman', N'Director'),
(89, N'Tony Ayres', N'Writer'),
(89, N'Louise Fox', N'Writer'),
(89, N'Kris Mrksa', N'Writer'),

-- 90. How I Met Your Mother
(90, N'Josh Radnor', N'Actor'),
(90, N'Jason Segel', N'Actor'),
(90, N'Cobie Smulders', N'Actor'),
(90, N'Pamela Fryman', N'Director'),
(90, N'Carter Bays', N'Writer'),
(90, N'Craig Thomas', N'Writer');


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