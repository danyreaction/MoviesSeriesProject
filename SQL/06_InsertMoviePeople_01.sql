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
-- Movie 1: The Shining
(1, N'Jack Nicholson', N'Actor'),
(1, N'Shelley Duvall', N'Actor'),
(1, N'Danny Lloyd', N'Actor'),
(1, N'Stanley Kubrick', N'Director'),
(1, N'Stanley Kubrick', N'Writer'),
(1, N'Diane Johnson', N'Writer'),

-- Movie 2: The Empire Strikes Back
(2, N'Mark Hamill', N'Actor'),
(2, N'Harrison Ford', N'Actor'),
(2, N'Carrie Fisher', N'Actor'),
(2, N'Irvin Kershner', N'Director'),
(2, N'Leigh Brackett', N'Writer'),
(2, N'Lawrence Kasdan', N'Writer'),
(2, N'George Lucas', N'Writer'),

-- Movie 3: The Blue Lagoon
(3, N'Brooke Shields', N'Actor'),
(3, N'Christopher Atkins', N'Actor'),
(3, N'Leo McKern', N'Actor'),
(3, N'Randal Kleiser', N'Director'),
(3, N'Douglas Day Stewart', N'Writer'),

-- Movie 4: Clash of the Titans
(4, N'Harry Hamlin', N'Actor'),
(4, N'Judi Bowker', N'Actor'),
(4, N'Burgess Meredith', N'Actor'),
(4, N'Desmond Davis', N'Director'),
(4, N'Beverley Cross', N'Writer'),

-- Movie 5: Conan the Barbarian
(5, N'Arnold Schwarzenegger', N'Actor'),
(5, N'James Earl Jones', N'Actor'),
(5, N'Sandahl Bergman', N'Actor'),
(5, N'John Milius', N'Director'),
(5, N'John Milius', N'Writer'),
(5, N'Oliver Stone', N'Writer'),

-- Movie 6: The Thing
(6, N'Kurt Russell', N'Actor'),
(6, N'Wilford Brimley', N'Actor'),
(6, N'T.K. Carter', N'Actor'),
(6, N'John Carpenter', N'Director'),
(6, N'Bill Lancaster', N'Writer'),

-- Movie 7: Flashdance
(7, N'Jennifer Beals', N'Actor'),
(7, N'Michael Nouri', N'Actor'),
(7, N'Lilia Skala', N'Actor'),
(7, N'Adrian Lyne', N'Director'),
(7, N'Joe Eszterhas', N'Writer'),
(7, N'Tom Hedley', N'Writer'),

-- Movie 8: Superman III
(8, N'Christopher Reeve', N'Actor'),
(8, N'Richard Pryor', N'Actor'),
(8, N'Jackie Cooper', N'Actor'),
(8, N'Richard Lester', N'Director'),
(8, N'David Newman', N'Writer'),
(8, N'Leslie Newman', N'Writer'),

-- Movie 9: The Terminator
(9, N'Arnold Schwarzenegger', N'Actor'),
(9, N'Michael Biehn', N'Actor'),
(9, N'Linda Hamilton', N'Actor'),
(9, N'James Cameron', N'Director'),
(9, N'James Cameron', N'Writer'),
(9, N'Gale Anne Hurd', N'Writer'),

-- Movie 10: The Karate Kid
(10, N'Ralph Macchio', N'Actor'),
(10, N'Pat Morita', N'Actor'),
(10, N'Elisabeth Shue', N'Actor'),
(10, N'John G. Avildsen', N'Director'),
(10, N'Robert Mark Kamen', N'Writer');

BEGIN TRY
    BEGIN TRANSACTION;

    -- Validate Works
    IF (SELECT COUNT(*)
        FROM dbo.Works
        WHERE WorkID BETWEEN 1 AND 10) <> 10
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
    WHERE WP.WorkID BETWEEN 1 AND 10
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
    WHERE W.WorkID BETWEEN 1 AND 10
    ORDER BY W.WorkID, R.RoleID, P.FullName;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO