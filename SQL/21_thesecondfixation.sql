USE MovieSeriesDB;
GO

ALTER TABLE dbo.Works
DROP CONSTRAINT CK_Works_RuntimeMinutes;
GO



USE MovieSeriesDB;
GO

CREATE TRIGGER dbo.TR_Works_ValidateRuntime
ON dbo.Works
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS I
        INNER JOIN dbo.WorkTypes AS WT
            ON WT.WorkTypeID = I.WorkTypeID
        WHERE
            (WT.TypeName = N'Movie'
             AND (I.RuntimeMinutes IS NULL OR I.RuntimeMinutes <= 0))
            OR
            (WT.TypeName = N'Series'
             AND I.RuntimeMinutes IS NOT NULL)
    )
    BEGIN
        THROW 50001,
              'Invalid RuntimeMinutes for the selected work type.',
              1;
    END;
END;
GO


USE MovieSeriesDB;
GO

SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS ParentTable,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE name = N'TR_Works_ValidateRuntime';


USE MovieSeriesDB;
GO

BEGIN TRANSACTION;

BEGIN TRY

    UPDATE dbo.Works
    SET RuntimeMinutes = NULL
    WHERE WorkID = 1;

    ROLLBACK TRANSACTION;

    PRINT 'TEST FAILED: Invalid update was allowed.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 50001
        PRINT 'TEST PASSED: Trigger rejected invalid RuntimeMinutes.';

    ELSE
        THROW;

END CATCH;
GO