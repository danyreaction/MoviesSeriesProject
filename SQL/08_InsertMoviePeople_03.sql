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
-- 21. Home Alone
(21, N'Macaulay Culkin', N'Actor'),
(21, N'Joe Pesci', N'Actor'),
(21, N'Daniel Stern', N'Actor'),
(21, N'Chris Columbus', N'Director'),
(21, N'John Hughes', N'Writer'),

-- 22. Days of Thunder
(22, N'Tom Cruise', N'Actor'),
(22, N'Robert Duvall', N'Actor'),
(22, N'Nicole Kidman', N'Actor'),
(22, N'Tony Scott', N'Director'),
(22, N'Robert Towne', N'Writer'),
(22, N'Tom Cruise', N'Writer'),

-- 23. Hook
(23, N'Dustin Hoffman', N'Actor'),
(23, N'Robin Williams', N'Actor'),
(23, N'Julia Roberts', N'Actor'),
(23, N'Steven Spielberg', N'Director'),
(23, N'James V. Hart', N'Writer'),
(23, N'Malia Scotch Marmo', N'Writer'),

-- 24. The Addams Family
(24, N'Anjelica Huston', N'Actor'),
(24, N'Raul Julia', N'Actor'),
(24, N'Christopher Lloyd', N'Actor'),
(24, N'Barry Sonnenfeld', N'Director'),
(24, N'Paul Rudnick', N'Writer'),
(24, N'Caroline Thompson', N'Writer'),
(24, N'Larry Wilson', N'Writer'),

-- 25. Batman Returns
(25, N'Michael Keaton', N'Actor'),
(25, N'Danny DeVito', N'Actor'),
(25, N'Michelle Pfeiffer', N'Actor'),
(25, N'Tim Burton', N'Director'),
(25, N'Daniel Waters', N'Writer'),
(25, N'Sam Hamm', N'Writer'),

-- 26. Cool World
(26, N'Kim Basinger', N'Actor'),
(26, N'Gabriel Byrne', N'Actor'),
(26, N'Brad Pitt', N'Actor'),
(26, N'Ralph Bakshi', N'Director'),
(26, N'Michael Grais', N'Writer'),
(26, N'Mark Victor', N'Writer'),

-- 27. Jurassic Park
(27, N'Sam Neill', N'Actor'),
(27, N'Laura Dern', N'Actor'),
(27, N'Jeff Goldblum', N'Actor'),
(27, N'Steven Spielberg', N'Director'),
(27, N'Michael Crichton', N'Writer'),
(27, N'David Koepp', N'Writer'),

-- 28. Demolition Man
(28, N'Sylvester Stallone', N'Actor'),
(28, N'Wesley Snipes', N'Actor'),
(28, N'Sandra Bullock', N'Actor'),
(28, N'Marco Brambilla', N'Director'),
(28, N'Daniel Waters', N'Writer'),
(28, N'Robert Reneau', N'Writer'),
(28, N'Peter M. Lenkov', N'Writer'),

-- 29. The Mask
(29, N'Jim Carrey', N'Actor'),
(29, N'Peter Riegert', N'Actor'),
(29, N'Peter Greene', N'Actor'),
(29, N'Charles Russell', N'Director'),
(29, N'Mike Werb', N'Writer'),
(29, N'Michael Fallon', N'Writer'),
(29, N'Mark Verheiden', N'Writer'),

-- 30. Street Fighter
(30, N'Jean-Claude Van Damme', N'Actor'),
(30, N'Raul Julia', N'Actor'),
(30, N'Ming-Na Wen', N'Actor'),
(30, N'Steven E. de Souza', N'Director'),
(30, N'Steven E. de Souza', N'Writer');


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
        THROW 50001, 'One or more WorkIDs were not found.', 1;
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
        THROW 50002, 'One or more RoleNames were not found.', 1;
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