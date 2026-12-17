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

-- 101. Sherlock
(101, N'Benedict Cumberbatch', N'Actor'),
(101, N'Martin Freeman', N'Actor'),
(101, N'Andrew Scott', N'Actor'),
(101, N'Paul McGuigan', N'Director'),
(101, N'Steven Moffat', N'Writer'),
(101, N'Mark Gatiss', N'Writer'),
(101, N'Stephen Thompson', N'Writer'),

-- 102. Sleepy Hollow
(102, N'Tom Mison', N'Actor'),
(102, N'Nicole Beharie', N'Actor'),
(102, N'Orlando Jones', N'Actor'),
(102, N'Len Wiseman', N'Director'),
(102, N'Alex Kurtzman', N'Writer'),
(102, N'Roberto Orci', N'Writer'),
(102, N'Phillip Iscove', N'Writer'),

-- 103. Spartacus
(103, N'Liam McIntyre', N'Actor'),
(103, N'Manu Bennett', N'Actor'),
(103, N'Lucy Lawless', N'Actor'),
(103, N'T. J. Scott', N'Director'),
(103, N'Steven S. DeKnight', N'Writer'),

-- 104. The 100
(104, N'Eliza Taylor', N'Actor'),
(104, N'Bob Morley', N'Actor'),
(104, N'Marie Avgeropoulos', N'Actor'),
(104, N'Dean White', N'Director'),
(104, N'Jason Rothenberg', N'Writer'),

-- 105. The Americans
(105, N'Keri Russell', N'Actor'),
(105, N'Matthew Rhys', N'Actor'),
(105, N'Noah Emmerich', N'Actor'),
(105, N'Thomas Schlamme', N'Director'),
(105, N'Joseph Weisberg', N'Writer'),

-- 106. The Following
(106, N'Kevin Bacon', N'Actor'),
(106, N'James Purefoy', N'Actor'),
(106, N'Shawn Ashmore', N'Actor'),
(106, N'Marcos Siega', N'Director'),
(106, N'Kevin Williamson', N'Writer'),

-- 107. The Good Place
(107, N'Kristen Bell', N'Actor'),
(107, N'Ted Danson', N'Actor'),
(107, N'William Jackson Harper', N'Actor'),
(107, N'Dean Holland', N'Director'),
(107, N'Michael Schur', N'Writer'),

-- 108. The Last Kingdom
(108, N'Alexander Dreymon', N'Actor'),
(108, N'David Dawson', N'Actor'),
(108, N'Emily Cox', N'Actor'),
(108, N'Peter Hoar', N'Director'),
(108, N'Stephen Butchard', N'Writer'),

-- 109. The Last Ship
(109, N'Eric Dane', N'Actor'),
(109, N'Adam Baldwin', N'Actor'),
(109, N'Charles Parnell', N'Actor'),
(109, N'Jack Bender', N'Director'),
(109, N'Hank Steinberg', N'Writer'),
(109, N'Steven Kane', N'Writer'),

-- 110. The Office (US)
(110, N'Steve Carell', N'Actor'),
(110, N'John Krasinski', N'Actor'),
(110, N'Jenna Fischer', N'Actor'),
(110, N'Ken Kwapis', N'Director'),
(110, N'Greg Daniels', N'Writer'),
(110, N'Ricky Gervais', N'Writer'),
(110, N'Stephen Merchant', N'Writer');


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