USE MovieSeriesDB;
GO

SELECT
    P.PersonID,
    P.FullName,
    COUNT(DISTINCT W.WorkID) AS WorksCount,
    AVG(CAST(W.IMDbRating AS DECIMAL(5,2))) AS AverageIMDbRating,
    MIN(W.ReleaseYear) AS FirstReleaseYear,
    MAX(W.ReleaseYear) AS LastReleaseYear
FROM dbo.People AS P
INNER JOIN dbo.WorkPeople AS WP
    ON WP.PersonID = P.PersonID
INNER JOIN dbo.Roles AS R
    ON R.RoleID = WP.RoleID
INNER JOIN dbo.Works AS W
    ON W.WorkID = WP.WorkID
WHERE
    R.RoleName = N'Actor'
GROUP BY
    P.PersonID,
    P.FullName
HAVING
    COUNT(DISTINCT W.WorkID) >= 2
ORDER BY
    WorksCount DESC,
    AverageIMDbRating DESC,
    P.FullName;