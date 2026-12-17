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

-- 91. Iron Fist
(91, N'Finn Jones', N'Actor'),
(91, N'Jessica Henwick', N'Actor'),
(91, N'Tom Pelphrey', N'Actor'),
(91, N'John Dahl', N'Director'),
(91, N'Scott Buck', N'Writer'),

-- 92. Killjoys
(92, N'Hannah John-Kamen', N'Actor'),
(92, N'Aaron Ashmore', N'Actor'),
(92, N'Luke Macfarlane', N'Actor'),
(92, N'Chris Grismer', N'Director'),
(92, N'Michelle Lovretta', N'Writer'),
(92, N'Jeremy Boxen', N'Writer'),

-- 93. Lost
(93, N'Matthew Fox', N'Actor'),
(93, N'Evangeline Lilly', N'Actor'),
(93, N'Josh Holloway', N'Actor'),
(93, N'Jack Bender', N'Director'),
(93, N'Damon Lindelof', N'Writer'),
(93, N'Carlton Cuse', N'Writer'),

-- 94. Money Heist
(94, N'Alvaro Morte', N'Actor'),
(94, N'Ursula Corbero', N'Actor'),
(94, N'Pedro Alonso', N'Actor'),
(94, N'Jesus Colmenar', N'Director'),
(94, N'Alex Pina', N'Writer'),

-- 95. Mr. Robot
(95, N'Rami Malek', N'Actor'),
(95, N'Christian Slater', N'Actor'),
(95, N'Carly Chaikin', N'Actor'),
(95, N'Sam Esmail', N'Director'),
(95, N'Sam Esmail', N'Writer'),

-- 96. Outer Range
(96, N'Josh Brolin', N'Actor'),
(96, N'Imogen Poots', N'Actor'),
(96, N'Lili Taylor', N'Actor'),
(96, N'Alonso Ruizpalacios', N'Director'),
(96, N'Brian Watkins', N'Writer'),

-- 97. Person of Interest
(97, N'Jim Caviezel', N'Actor'),
(97, N'Michael Emerson', N'Actor'),
(97, N'Taraji P. Henson', N'Actor'),
(97, N'Richard J. Lewis', N'Director'),
(97, N'Jonathan Nolan', N'Writer'),
(97, N'Greg Plageman', N'Writer'),

-- 98. Prison Break
(98, N'Wentworth Miller', N'Actor'),
(98, N'Dominic Purcell', N'Actor'),
(98, N'Sarah Wayne Callies', N'Actor'),
(98, N'Brett Ratner', N'Director'),
(98, N'Paul T. Scheuring', N'Writer'),

-- 99. Riverdale
(99, N'KJ Apa', N'Actor'),
(99, N'Lili Reinhart', N'Actor'),
(99, N'Camila Mendes', N'Actor'),
(99, N'Lee Toland Krieger', N'Director'),
(99, N'Roberto Aguirre-Sacasa', N'Writer'),

-- 100. Seinfeld
(100, N'Jerry Seinfeld', N'Actor'),
(100, N'Julia Louis-Dreyfus', N'Actor'),
(100, N'Jason Alexander', N'Actor'),
(100, N'Tom Cherones', N'Director'),
(100, N'Larry David', N'Writer'),
(100, N'Jerry Seinfeld', N'Writer');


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

    -- Insert WorkPeople relationships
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