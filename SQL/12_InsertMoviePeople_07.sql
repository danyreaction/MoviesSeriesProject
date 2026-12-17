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
-- 61. Fantastic Four (2015)
(61, N'Miles Teller', N'Actor'),
(61, N'Michael B. Jordan', N'Actor'),
(61, N'Kate Mara', N'Actor'),
(61, N'Josh Trank', N'Director'),
(61, N'Jeremy Slater', N'Writer'),
(61, N'Simon Kinberg', N'Writer'),
(61, N'Josh Trank', N'Writer'),

-- 62. Independence Day: Resurgence (2016)
(62, N'Liam Hemsworth', N'Actor'),
(62, N'Jeff Goldblum', N'Actor'),
(62, N'Bill Pullman', N'Actor'),
(62, N'Roland Emmerich', N'Director'),
(62, N'Nicolas Wright', N'Writer'),
(62, N'James A. Woods', N'Writer'),
(62, N'Dean Devlin', N'Writer'),
(62, N'Roland Emmerich', N'Writer'),
(62, N'James Vanderbilt', N'Writer'),

-- 63. The Mummy (2017)
(63, N'Tom Cruise', N'Actor'),
(63, N'Sofia Boutella', N'Actor'),
(63, N'Annabelle Wallis', N'Actor'),
(63, N'Alex Kurtzman', N'Director'),
(63, N'David Koepp', N'Writer'),
(63, N'Christopher McQuarrie', N'Writer'),
(63, N'Dylan Kussman', N'Writer'),

-- 64. Justice League (2017)
(64, N'Ben Affleck', N'Actor'),
(64, N'Gal Gadot', N'Actor'),
(64, N'Henry Cavill', N'Actor'),
(64, N'Zack Snyder', N'Director'),
(64, N'Chris Terrio', N'Writer'),
(64, N'Joss Whedon', N'Writer'),

-- 65. Venom (2018)
(65, N'Tom Hardy', N'Actor'),
(65, N'Michelle Williams', N'Actor'),
(65, N'Riz Ahmed', N'Actor'),
(65, N'Ruben Fleischer', N'Director'),
(65, N'Jeff Pinkner', N'Writer'),
(65, N'Scott Rosenberg', N'Writer'),
(65, N'Kelly Marcel', N'Writer'),

-- 66. Dark Phoenix (2019)
(66, N'Sophie Turner', N'Actor'),
(66, N'James McAvoy', N'Actor'),
(66, N'Michael Fassbender', N'Actor'),
(66, N'Simon Kinberg', N'Director'),
(66, N'Simon Kinberg', N'Writer'),

-- 67. The New Mutants (2020)
(67, N'Maisie Williams', N'Actor'),
(67, N'Anya Taylor-Joy', N'Actor'),
(67, N'Charlie Heaton', N'Actor'),
(67, N'Josh Boone', N'Director'),
(67, N'Josh Boone', N'Writer'),
(67, N'Knate Lee', N'Writer'),

-- 68. Morbius (2022)
(68, N'Jared Leto', N'Actor'),
(68, N'Matt Smith', N'Actor'),
(68, N'Adria Arjona', N'Actor'),
(68, N'Daniel Espinosa', N'Director'),
(68, N'Matt Sazama', N'Writer'),
(68, N'Burk Sharpless', N'Writer'),

-- 69. Ant-Man and the Wasp: Quantumania (2023)
(69, N'Paul Rudd', N'Actor'),
(69, N'Evangeline Lilly', N'Actor'),
(69, N'Jonathan Majors', N'Actor'),
(69, N'Peyton Reed', N'Director'),
(69, N'Jeff Loveness', N'Writer'),

-- 70. Kraven the Hunter (2024)
(70, N'Aaron Taylor-Johnson', N'Actor'),
(70, N'Ariana DeBose', N'Actor'),
(70, N'Russell Crowe', N'Actor'),
(70, N'J.C. Chandor', N'Director'),
(70, N'Richard Wenk', N'Writer'),
(70, N'Art Marcum', N'Writer'),
(70, N'Matt Holloway', N'Writer');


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