USE MovieSeriesDB;
GO

--Work Types
INSERT INTO dbo.WorkTypes (TypeName)
VALUES
    (N'Movie'),
    (N'Series');


--Roles
INSERT INTO dbo.Roles (RoleName)
VALUES
    (N'Actor'),
    (N'Director'),
    (N'Writer');


--Genres
INSERT INTO dbo.Genres (GenreName)
VALUES
    (N'Action'),
    (N'Adventure'),
    (N'Animation'),
    (N'Biography'),
    (N'Crime'),
    (N'Drama'),
    (N'Fantasy'),
    (N'Horror'),
    (N'Mystery'),
    (N'Sci-Fi'),
    (N'Thriller'),
    (N'Comedy'),
    (N'Documentary'),
    (N'Family'),
    (N'History'),
    (N'Music'),
    (N'Musical'),
    (N'Romance'),
    (N'Sport'),
    (N'War'),
    (N'Western'),
    (N'Film-Noir'),
    (N'Superhero'),
    (N'Disaster'),
    (N'Psychological'),
    (N'Mystery-Thriller'),
    (N'Psychological Thriller'),
    (N'Martial Arts'),
    (N'Spy'),
    (N'Political');


