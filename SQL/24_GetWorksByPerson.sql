USE MovieSeriesDB;
GO

CREATE OR ALTER FUNCTION dbo.GetWorksByPerson
(
    @FullName NVARCHAR(150),
    @RoleName NVARCHAR(20) = NULL,
    @StartYear SMALLINT = NULL,
    @EndYear SMALLINT = NULL
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        W.WorkID,
        W.Title,
        WT.TypeName,
        W.ReleaseYear,
        W.IMDbRating,
        W.RuntimeMinutes,
        P.FullName,
        R.RoleName
    FROM dbo.People AS P
    INNER JOIN dbo.WorkPeople AS WP
        ON WP.PersonID = P.PersonID
    INNER JOIN dbo.Works AS W
        ON W.WorkID = WP.WorkID
    INNER JOIN dbo.WorkTypes AS WT
        ON WT.WorkTypeID = W.WorkTypeID
    INNER JOIN dbo.Roles AS R
        ON R.RoleID = WP.RoleID
    WHERE
        P.FullName = @FullName
        AND (@RoleName IS NULL OR R.RoleName = @RoleName)
        AND (@StartYear IS NULL OR W.ReleaseYear >= @StartYear)
        AND (@EndYear IS NULL OR W.ReleaseYear <= @EndYear)
);
GO