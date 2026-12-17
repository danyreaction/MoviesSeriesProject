USE MovieSeriesDB;
GO

ALTER TABLE dbo.People
ADD CONSTRAINT UQ_People_FullName
UNIQUE (FullName);
GO