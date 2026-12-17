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
-- Movie 11: Rambo: First Blood Part II
(11, N'Sylvester Stallone', N'Actor'),
(11, N'Richard Crenna', N'Actor'),
(11, N'Charles Napier', N'Actor'),
(11, N'George P. Cosmatos', N'Director'),
(11, N'Sylvester Stallone', N'Writer'),
(11, N'James Cameron', N'Writer'),
(11, N'Kevin Jarre', N'Writer'),

-- Movie 12: Commando
(12, N'Arnold Schwarzenegger', N'Actor'),
(12, N'Rae Dawn Chong', N'Actor'),
(12, N'Dan Hedaya', N'Actor'),
(12, N'Mark L. Lester', N'Director'),
(12, N'Steven E. de Souza', N'Writer'),
(12, N'Joseph Loeb III', N'Writer'),
(12, N'Matthew Weisman', N'Writer'),

-- Movie 13: Highlander
(13, N'Christopher Lambert', N'Actor'),
(13, N'Sean Connery', N'Actor'),
(13, N'Clancy Brown', N'Actor'),
(13, N'Russell Mulcahy', N'Director'),
(13, N'Gregory Widen', N'Writer'),
(13, N'Peter Bellwood', N'Writer'),
(13, N'Larry Ferguson', N'Writer'),

-- Movie 14: Howard the Duck
(14, N'Lea Thompson', N'Actor'),
(14, N'Jeffrey Jones', N'Actor'),
(14, N'Tim Robbins', N'Actor'),
(14, N'Willard Huyck', N'Director'),
(14, N'Willard Huyck', N'Writer'),
(14, N'Gloria Katz', N'Writer'),

-- Movie 15: Predator
(15, N'Arnold Schwarzenegger', N'Actor'),
(15, N'Carl Weathers', N'Actor'),
(15, N'Jesse Ventura', N'Actor'),
(15, N'John McTiernan', N'Director'),
(15, N'Jim Thomas', N'Writer'),
(15, N'John Thomas', N'Writer'),

-- Movie 16: RoboCop
(16, N'Peter Weller', N'Actor'),
(16, N'Nancy Allen', N'Actor'),
(16, N'Kurtwood Smith', N'Actor'),
(16, N'Paul Verhoeven', N'Director'),
(16, N'Edward Neumeier', N'Writer'),
(16, N'Michael Miner', N'Writer'),

-- Movie 17: Cocktail
(17, N'Tom Cruise', N'Actor'),
(17, N'Bryan Brown', N'Actor'),
(17, N'Elisabeth Shue', N'Actor'),
(17, N'Roger Donaldson', N'Director'),
(17, N'Heywood Gould', N'Writer'),

-- Movie 18: Beetlejuice
(18, N'Michael Keaton', N'Actor'),
(18, N'Alec Baldwin', N'Actor'),
(18, N'Geena Davis', N'Actor'),
(18, N'Tim Burton', N'Director'),
(18, N'Michael McDowell', N'Writer'),
(18, N'Warren Skaaren', N'Writer'),
(18, N'Larry Wilson', N'Writer'),

-- Movie 19: Batman
(19, N'Michael Keaton', N'Actor'),
(19, N'Jack Nicholson', N'Actor'),
(19, N'Kim Basinger', N'Actor'),
(19, N'Tim Burton', N'Director'),
(19, N'Sam Hamm', N'Writer'),
(19, N'Warren Skaaren', N'Writer'),

-- Movie 20: Ghostbusters II
(20, N'Bill Murray', N'Actor'),
(20, N'Dan Aykroyd', N'Actor'),
(20, N'Sigourney Weaver', N'Actor'),
(20, N'Ivan Reitman', N'Director'),
(20, N'Harold Ramis', N'Writer'),
(20, N'Dan Aykroyd', N'Writer');

BEGIN TRY
    BEGIN TRANSACTION;

    -- Validate Works
    IF
    (
        SELECT COUNT(*)
        FROM dbo.Works
        WHERE WorkID BETWEEN 11 AND 20
    ) <> 10
    BEGIN
        THROW 50001, 'One or more Works records were not found.', 1;
    END;

    -- Validate Roles
    IF EXISTS
    (
        SELECT DISTINCT RoleName
        FROM @Credits
        EXCEPT
        SELECT RoleName
        FROM dbo.Roles
    )
    BEGIN
        THROW 50002, 'One or more roles were not found.', 1;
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

    -- Insert work-person relationships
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
        R.RoleName,
        COUNT(*) AS TotalCredits
    FROM dbo.WorkPeople AS WP
    INNER JOIN dbo.Roles AS R
        ON R.RoleID = WP.RoleID
    WHERE WP.WorkID BETWEEN 11 AND 20
    GROUP BY R.RoleName
    ORDER BY R.RoleName;

    -- Details
    SELECT
        W.WorkID,
        W.Title,
        R.RoleName,
        P.FullName
    FROM dbo.WorkPeople AS WP
    INNER JOIN dbo.Works AS W
        ON W.WorkID = WP.WorkID
    INNER JOIN dbo.People AS P
        ON P.PersonID = WP.PersonID
    INNER JOIN dbo.Roles AS R
        ON R.RoleID = WP.RoleID
    WHERE W.WorkID BETWEEN 11 AND 20
    ORDER BY W.WorkID, R.RoleID, P.FullName;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO