USE MovieSeriesDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @NameMap TABLE
(
    OldName NVARCHAR(150) NOT NULL,
    NewName NVARCHAR(150) NOT NULL
);

INSERT INTO @NameMap (OldName, NewName)
VALUES
    (N'Çağatay Ulusoy', N'Cagatay Ulusoy'),
    (N'Hazar Ergüçlü', N'Hazar Erguclu'),
    (N'Okan Yalabık', N'Okan Yalabik'),
    (N'Yasemin Yılmaz', N'Yasemin Yilmaz'),
    (N'Mikkel Boe Følsgaard', N'Mikkel Boe Foelsgaard'),
    (N'Léa Drucker', N'Lea Drucker');

BEGIN TRY
    BEGIN TRANSACTION;

    -- Check 1: Each original name must exist exactly once.
    IF EXISTS
    (
        SELECT 1
        FROM @NameMap AS M
        WHERE
        (
            SELECT COUNT(*)
            FROM dbo.People AS P
            WHERE P.FullName = M.OldName
        ) <> 1
    )
    BEGIN
        RAISERROR(
            'One or more original names are missing or duplicated.',
            16, 1
        );
    END;

    -- Check 2: New names must not already belong to another record.
    IF EXISTS
    (
        SELECT 1
        FROM @NameMap AS M
        INNER JOIN dbo.People AS P
            ON P.FullName = M.NewName
    )
    BEGIN
        RAISERROR(
            'One or more normalized names already exist in People.',
            16, 1
        );
    END;

    -- Update existing records.
    UPDATE P
    SET P.FullName = M.NewName
    FROM dbo.People AS P
    INNER JOIN @NameMap AS M
        ON P.FullName = M.OldName;

    COMMIT TRANSACTION;

    -- Display updated records.
    SELECT
        PersonID,
        FullName
    FROM dbo.People
    WHERE FullName IN
    (
        N'Cagatay Ulusoy',
        N'Hazar Erguclu',
        N'Okan Yalabik',
        N'Yasemin Yilmaz',
        N'Mikkel Boe Foelsgaard',
        N'Lea Drucker'
    )
    ORDER BY FullName;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    THROW;

END CATCH;
GO