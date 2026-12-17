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

-- 111. The Protector
(111, N'Cagatay Ulusoy', N'Actor'),
(111, N'Hazar Erguclu', N'Actor'),
(111, N'Okan Yalabik', N'Actor'),
(111, N'Umut Aral', N'Director'),
(111, N'Jason George', N'Writer'),
(111, N'Yasemin Yilmaz', N'Writer'),
(111, N'Kerim Ceylan', N'Writer'),

-- 112. The Queen's Gambit
(112, N'Anya Taylor-Joy', N'Actor'),
(112, N'Thomas Brodie-Sangster', N'Actor'),
(112, N'Moses Ingram', N'Actor'),
(112, N'Scott Frank', N'Director'),
(112, N'Scott Frank', N'Writer'),
(112, N'Allan Scott', N'Writer'),

-- 113. The Rain
(113, N'Alba August', N'Actor'),
(113, N'Lucas Lynggaard Toennesen', N'Actor'),
(113, N'Mikkel Boe Foelsgaard', N'Actor'),
(113, N'Kenneth Kainz', N'Director'),
(113, N'Jannik Tai Mosholt', N'Writer'),
(113, N'Christian Potalivo', N'Writer'),

-- 114. The Sopranos
(114, N'James Gandolfini', N'Actor'),
(114, N'Lorraine Bracco', N'Actor'),
(114, N'Edie Falco', N'Actor'),
(114, N'Timothy Van Patten', N'Director'),
(114, N'David Chase', N'Writer'),
(114, N'Terence Winter', N'Writer'),

-- 115. The Strain
(115, N'Corey Stoll', N'Actor'),
(115, N'David Bradley', N'Actor'),
(115, N'Kevin Durand', N'Actor'),
(115, N'Guillermo del Toro', N'Director'),
(115, N'Guillermo del Toro', N'Writer'),
(115, N'Chuck Hogan', N'Writer'),
(115, N'Carlton Cuse', N'Writer'),

-- 116. The West Wing
(116, N'Martin Sheen', N'Actor'),
(116, N'Allison Janney', N'Actor'),
(116, N'Bradley Whitford', N'Actor'),
(116, N'Thomas Schlamme', N'Director'),
(116, N'Aaron Sorkin', N'Writer'),

-- 117. The Wire
(117, N'Dominic West', N'Actor'),
(117, N'Idris Elba', N'Actor'),
(117, N'Michael K. Williams', N'Actor'),
(117, N'Clark Johnson', N'Director'),
(117, N'David Simon', N'Writer'),
(117, N'Ed Burns', N'Writer'),

-- 118. Under the Dome
(118, N'Mike Vogel', N'Actor'),
(118, N'Rachelle Lefevre', N'Actor'),
(118, N'Dean Norris', N'Actor'),
(118, N'Jack Bender', N'Director'),
(118, N'Brian K. Vaughan', N'Writer'),
(118, N'Stephen King', N'Writer'),

-- 119. Vikings
(119, N'Travis Fimmel', N'Actor'),
(119, N'Katheryn Winnick', N'Actor'),
(119, N'Clive Standen', N'Actor'),
(119, N'Ciaran Donnelly', N'Director'),
(119, N'Michael Hirst', N'Writer'),

-- 120. War of the Worlds
(120, N'Gabriel Byrne', N'Actor'),
(120, N'Daisy Edgar-Jones', N'Actor'),
(120, N'Lea Drucker', N'Actor'),
(120, N'Gilles Coulier', N'Director'),
(120, N'Howard Overman', N'Writer');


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