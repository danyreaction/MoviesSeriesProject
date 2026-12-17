USE MovieSeriesDB;
GO

DECLARE @MovieTypeID TINYINT;

SELECT @MovieTypeID = WorkTypeID
FROM dbo.WorkTypes
WHERE TypeName = N'Movie';

IF @MovieTypeID IS NULL
    THROW 50001, 'Movie type was not found in WorkTypes.', 1;

INSERT INTO dbo.Works
(
    WorkTypeID,
    Title,
    ReleaseYear,
    IMDbRating,
    RuntimeMinutes
)
VALUES
(@MovieTypeID, N'The Shining', 1980, 8, 146),
(@MovieTypeID, N'The Empire Strikes Back', 1980, 9, 124),
(@MovieTypeID, N'The Blue Lagoon', 1980, 6, 104),
(@MovieTypeID, N'Clash of the Titans', 1981, 7, 118),
(@MovieTypeID, N'Conan the Barbarian', 1982, 7, 129),
(@MovieTypeID, N'The Thing', 1982, 8, 109),
(@MovieTypeID, N'Flashdance', 1983, 6, 95),
(@MovieTypeID, N'Superman III', 1983, 5, 125),
(@MovieTypeID, N'The Terminator', 1984, 8, 107),
(@MovieTypeID, N'The Karate Kid', 1984, 7, 126),
(@MovieTypeID, N'Rambo: First Blood Part II', 1985, 6, 96),
(@MovieTypeID, N'Commando', 1985, 7, 90),
(@MovieTypeID, N'Highlander', 1986, 7, 110),
(@MovieTypeID, N'Howard the Duck', 1986, 5, 110),
(@MovieTypeID, N'Predator', 1987, 8, 107),
(@MovieTypeID, N'RoboCop', 1987, 8, 102),
(@MovieTypeID, N'Cocktail', 1988, 6, 104),
(@MovieTypeID, N'Beetlejuice', 1988, 7, 92),
(@MovieTypeID, N'Batman', 1989, 7, 126),
(@MovieTypeID, N'Ghostbusters II', 1989, 7, 108),
(@MovieTypeID, N'Home Alone', 1990, 8, 103),
(@MovieTypeID, N'Days of Thunder', 1990, 6, 107),
(@MovieTypeID, N'Hook', 1991, 7, 142),
(@MovieTypeID, N'The Addams Family', 1991, 7, 99),
(@MovieTypeID, N'Batman Returns', 1992, 7, 126),
(@MovieTypeID, N'Cool World', 1992, 5, 102),
(@MovieTypeID, N'Jurassic Park', 1993, 8, 127),
(@MovieTypeID, N'Demolition Man', 1993, 7, 115),
(@MovieTypeID, N'The Mask', 1994, 7, 101),
(@MovieTypeID, N'Street Fighter', 1994, 4, 102),
(@MovieTypeID, N'Mortal Kombat', 1995, 6, 101),
(@MovieTypeID, N'Jumanji', 1995, 7, 104),
(@MovieTypeID, N'The Island of Dr. Moreau', 1996, 5, 96),
(@MovieTypeID, N'Independence Day', 1996, 7, 145),
(@MovieTypeID, N'Batman & Robin', 1997, 4, 125),
(@MovieTypeID, N'The Lost World: Jurassic Park', 1997, 7, 129),
(@MovieTypeID, N'Armageddon', 1998, 7, 151),
(@MovieTypeID, N'Godzilla', 1998, 5, 139),
(@MovieTypeID, N'The Mummy', 1999, 7, 124),
(@MovieTypeID, N'Wild Wild West', 1999, 5, 106),
(@MovieTypeID, N'Mission: Impossible II', 2000, 6, 123),
(@MovieTypeID, N'The Beach', 2000, 7, 119),
(@MovieTypeID, N'Pearl Harbor', 2001, 6, 183),
(@MovieTypeID, N'Planet of the Apes', 2001, 6, 120),
(@MovieTypeID, N'The Scorpion King', 2002, 5, 92),
(@MovieTypeID, N'The League of Extraordinary Gentlemen', 2003, 6, 110),
(@MovieTypeID, N'Van Helsing', 2004, 6, 131),
(@MovieTypeID, N'Catwoman', 2004, 3, 104),
(@MovieTypeID, N'Fantastic Four', 2005, 6, 106),
(@MovieTypeID, N'The Da Vinci Code', 2006, 7, 149),
(@MovieTypeID, N'Ghost Rider', 2007, 5, 110),
(@MovieTypeID, N'The Happening', 2008, 5, 90),
(@MovieTypeID, N'2012', 2009, 6, 158),
(@MovieTypeID, N'Clash of the Titans', 2010, 6, 106),
(@MovieTypeID, N'The Tourist', 2010, 6, 103),
(@MovieTypeID, N'Green Lantern', 2011, 5, 114),
(@MovieTypeID, N'Battleship', 2012, 6, 131),
(@MovieTypeID, N'After Earth', 2013, 5, 100),
(@MovieTypeID, N'Lucy', 2014, 6, 89),
(@MovieTypeID, N'Transformers: Age of Extinction', 2014, 6, 165),
(@MovieTypeID, N'Fantastic Four', 2015, 4, 100),
(@MovieTypeID, N'Independence Day: Resurgence', 2016, 5, 120),
(@MovieTypeID, N'The Mummy', 2017, 5, 110),
(@MovieTypeID, N'Justice League', 2017, 6, 120),
(@MovieTypeID, N'Venom', 2018, 7, 112),
(@MovieTypeID, N'Dark Phoenix', 2019, 6, 113),
(@MovieTypeID, N'The New Mutants', 2020, 5, 94),
(@MovieTypeID, N'Morbius', 2022, 5, 104),
(@MovieTypeID, N'Ant-Man and the Wasp: Quantumania', 2023, 6, 124),
(@MovieTypeID, N'Kraven the Hunter', 2024, 5, 127);
GO