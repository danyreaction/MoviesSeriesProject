USE MovieSeriesDB;
Go

CREATE TABLE dbo.WorkTypes
(
    WorkTypeID TINYINT IDENTITY(1,1) NOT NULL,
    TypeName NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_WorkTypes
        PRIMARY KEY (WorkTypeID),

    CONSTRAINT UQ_WorkTypes_TypeName
        UNIQUE (TypeName),

    CONSTRAINT CK_WorkTypes_TypeName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(TypeName))) > 0)
);
CREATE TABLE dbo.Genres
(
    GenreID TINYINT IDENTITY(1,1) NOT NULL,
    GenreName NVARCHAR(60) NOT NULL,

    CONSTRAINT PK_Genres
        PRIMARY KEY (GenreID),

    CONSTRAINT UQ_Genres_GenreName
        UNIQUE (GenreName),

    CONSTRAINT CK_Genres_GenreName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(GenreName))) > 0)
);