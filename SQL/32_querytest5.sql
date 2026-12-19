USE MovieSeriesDB;
GO

SELECT
    P.FullName,
    COUNT(DISTINCT CASE
        WHEN WT.TypeName = N'Movie' THEN W.WorkID
    END) AS MovieCount,
    COUNT(DISTINCT CASE
        WHEN WT.TypeName = N'Series' THEN W.WorkID
    END) AS SeriesCount,
    COUNT(DISTINCT W.WorkID) AS TotalWorks
FROM dbo.People AS P
INNER JOIN dbo.WorkPeople AS WP
    ON WP.PersonID = P.PersonID
INNER JOIN dbo.Roles AS R
    ON R.RoleID = WP.RoleID
INNER JOIN dbo.Works AS W
    ON W.WorkID = WP.WorkID
INNER JOIN dbo.WorkTypes AS WT
    ON WT.WorkTypeID = W.WorkTypeID
WHERE R.RoleName = N'Actor'
GROUP BY
    P.PersonID,
    P.FullName
HAVING
    COUNT(DISTINCT CASE
        WHEN WT.TypeName = N'Movie' THEN W.WorkID
    END) > 0
    AND
    COUNT(DISTINCT CASE
        WHEN WT.TypeName = N'Series' THEN W.WorkID
    END) > 0
ORDER BY TotalWorks DESC;