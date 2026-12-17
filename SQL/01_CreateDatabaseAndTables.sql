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
Go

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
GO

CREATE TABLE dbo.People
(
    PersonID INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(150) NOT NULL,

    CONSTRAINT PK_People
        PRIMARY KEY (PersonID),

    CONSTRAINT CK_People_FullName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(FullName))) > 0)
);
GO

CREATE TABLE dbo.Roles
(
    RoleID TINYINT IDENTITY(1,1) NOT NULL,
    RoleName NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Roles
        PRIMARY KEY (RoleID),

    CONSTRAINT UQ_Roles_RoleName
        UNIQUE (RoleName),

    CONSTRAINT CK_Roles_RoleName_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(RoleName))) > 0)
);
GO

CREATE TABLE dbo.Works
(
    WorkID INT IDENTITY(1,1) NOT NULL,
    WorkTypeID TINYINT NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    ReleaseYear SMALLINT NOT NULL,
    IMDbRating TINYINT NOT NULL,
    RuntimeMinutes SMALLINT NULL,

    CONSTRAINT PK_Works
        PRIMARY KEY (WorkID),

    CONSTRAINT FK_Works_WorkTypes
        FOREIGN KEY (WorkTypeID)
        REFERENCES dbo.WorkTypes(WorkTypeID),

    CONSTRAINT CK_Works_Title_NotEmpty
        CHECK (LEN(LTRIM(RTRIM(Title))) > 0),

    CONSTRAINT CK_Works_ReleaseYear
        CHECK (ReleaseYear > 0),

    CONSTRAINT CK_Works_IMDbRating
        CHECK (IMDbRating BETWEEN 0 AND 10),

    CONSTRAINT CK_Works_RuntimeMinutes
        CHECK (RuntimeMinutes IS NULL OR RuntimeMinutes > 0)
);
GO

CREATE TABLE dbo.WorkGenres
(
    WorkID INT NOT NULL,
    GenreID TINYINT NOT NULL,

    CONSTRAINT PK_WorkGenres
        PRIMARY KEY (WorkID, GenreID),

    CONSTRAINT FK_WorkGenres_Works
        FOREIGN KEY (WorkID)
        REFERENCES dbo.Works(WorkID),

    CONSTRAINT FK_WorkGenres_Genres
        FOREIGN KEY (GenreID)
        REFERENCES dbo.Genres(GenreID)
);
GO

CREATE TABLE dbo.WorkPeople
(
    WorkID INT NOT NULL,
    PersonID INT NOT NULL,
    RoleID TINYINT NOT NULL,

    CONSTRAINT PK_WorkPeople
        PRIMARY KEY (WorkID, PersonID, RoleID),

    CONSTRAINT FK_WorkPeople_Works
        FOREIGN KEY (WorkID)
        REFERENCES dbo.Works(WorkID),

    CONSTRAINT FK_WorkPeople_People
        FOREIGN KEY (PersonID)
        REFERENCES dbo.People(PersonID),

    CONSTRAINT FK_WorkPeople_Roles
        FOREIGN KEY (RoleID)
        REFERENCES dbo.Roles(RoleID)
);
GO

CREATE TABLE dbo.SeriesDetails
(
    WorkID INT NOT NULL,
    SeasonCount SMALLINT NOT NULL,
    EpisodeCount SMALLINT NOT NULL,

    CONSTRAINT PK_SeriesDetails
        PRIMARY KEY (WorkID),

    CONSTRAINT FK_SeriesDetails_Works
        FOREIGN KEY (WorkID)
        REFERENCES dbo.Works(WorkID),

    CONSTRAINT CK_SeriesDetails_SeasonCount
        CHECK (SeasonCount > 0),

    CONSTRAINT CK_SeriesDetails_EpisodeCount
        CHECK (EpisodeCount > 0)
);
GO