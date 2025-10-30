-- Educators Recruit Business Scenario Implementation
-- T-SQL script to create table, insert sample data, and produce required reports.

-- Drop table if it already exists to allow script re-runs.
DROP TABLE IF EXISTS dbo.EducatorPlacement;
GO

-- Create the main table capturing educator contacts and placements.
CREATE TABLE dbo.EducatorPlacement
(
    EducatorPlacementID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName           NVARCHAR(50)  NOT NULL,
    LastName            NVARCHAR(50)  NOT NULL,
    DateOfBirth         DATE          NOT NULL,
    Gender              NVARCHAR(10)  NOT NULL,
    CollegeAttended     NVARCHAR(100) NOT NULL,
    TitleOfDegree       NVARCHAR(100) NOT NULL,
    MediaSource         NVARCHAR(50)  NOT NULL,
    DateContacted       DATE          NOT NULL,
    SchoolPlaced        NVARCHAR(100) NULL,
    DateFoundJob        DATE          NULL,
    CONSTRAINT CK_EducatorPlacement_Gender
        CHECK (Gender IN (N'male', N'female')),
    CONSTRAINT CK_EducatorPlacement_MediaSource
        CHECK (MediaSource IN (N'magazine', N'newspaper', N'social media', N'social media site', N'word of mouth')),
    CONSTRAINT CK_EducatorPlacement_ContactDates
        CHECK (DateContacted >= '2017-02-17' AND DateContacted >= DateOfBirth),
    CONSTRAINT CK_EducatorPlacement_PlacementConsistency
        CHECK (
            (DateFoundJob IS NULL AND SchoolPlaced IS NULL)
            OR (
                DateFoundJob IS NOT NULL
                AND SchoolPlaced IS NOT NULL
                AND DateFoundJob >= DateContacted
            )
        )
);
GO

-- Insert the provided sample data.
INSERT INTO dbo.EducatorPlacement
    (FirstName, LastName, DateOfBirth, Gender, CollegeAttended, TitleOfDegree,
     MediaSource, DateContacted, SchoolPlaced, DateFoundJob)
VALUES
    ('Mary',     'Lynn',    '2000-09-13', 'female', 'Excelsior College',      'BA in Mathematics Education',   'magazine',
      '2022-05-02', 'Brooklyn High School',        '2022-05-09'),
    ('Josh',     'Frank',   '1998-04-23', 'male',   'Georgia State University','MA in Social Studies Education','social media site',
      '2022-02-12', 'Manhattan Elementary School', '2022-05-09'),
    ('Charles',  'Smith',   '1994-07-09', 'male',   'Excelsior College',      'PhD in Education',              'social media site',
      '2021-08-07', 'New York City Day School',    '2021-08-12'),
    ('Samantha', 'Brown',   '1999-09-24', 'female', 'Columbia University',    'BA in English Education',       'newspaper',
      '2021-05-23', 'Brooklyn High School',        '2021-07-30'),
    ('Howard',   'Lang',    '1998-08-04', 'male',   'Georgia State University','MA in History Education',       'word of mouth',
       '2022-01-31', NULL,                           NULL),
    ('Sarah',    'Blanks',  '1995-10-20', 'female', 'Columbia University',    'MA in Science Education',       'social media',
      '2020-05-23', 'New York City Day School',    '2020-08-17'),
    ('Ella',     'Lewis',   '2000-08-22', 'female', 'Excelsior College',      'BA in English Education',       'word of mouth',
      '2022-04-01', NULL,                           NULL),
    ('Julie',    'Goldman', '1997-03-30', 'female', 'University of Denver',    'MA in Social Studies Education','social media',
       '2020-07-14', 'Manhattan Elementary School', '2020-08-17');
GO

/*
Report 1: Number of educators from each college placed within 14 days of contacting the company.
*/
SELECT
    CollegeAttended,
    COUNT(*) AS PlacementsWithin14Days
FROM dbo.EducatorPlacement
WHERE DateFoundJob IS NOT NULL
  AND DATEDIFF(DAY, DateContacted, DateFoundJob) <= 14
GROUP BY CollegeAttended
ORDER BY CollegeAttended;
GO

/*
Report 2: Placement counts by gender to evaluate success among males vs. females.
*/
SELECT
    Gender,
    COUNT(*) AS SuccessfulPlacements
FROM dbo.EducatorPlacement
WHERE DateFoundJob IS NOT NULL
GROUP BY Gender
ORDER BY Gender;
GO

/*
Report 3a: Average number of contacts received per day.
*/
WITH ContactsPerDay AS
(
    SELECT DateContacted, COUNT(*) AS ContactCount
    FROM dbo.EducatorPlacement
    GROUP BY DateContacted
)
SELECT AVG(1.0 * ContactCount) AS AvgContactsPerDay
FROM ContactsPerDay;
GO

/*
Report 3b: Average number of contacts per day for each media source.
*/
WITH ContactsPerMediaDay AS
(
    SELECT MediaSource, DateContacted, COUNT(*) AS ContactCount
    FROM dbo.EducatorPlacement
    GROUP BY MediaSource, DateContacted
)
SELECT
    MediaSource,
    AVG(1.0 * ContactCount) AS AvgContactsPerDay
FROM ContactsPerMediaDay
ORDER BY MediaSource;
GO

/*
Report 4: Average number of successful placements per day.
*/
WITH PlacementsPerDay AS
(
    SELECT DateFoundJob, COUNT(*) AS PlacementCount
    FROM dbo.EducatorPlacement
    WHERE DateFoundJob IS NOT NULL
    GROUP BY DateFoundJob
)
SELECT AVG(1.0 * PlacementCount) AS AvgPlacementsPerDay
FROM PlacementsPerDay;
GO

/*
Report 5: Number of educators placed per day per degree type.
*/
SELECT
    TitleOfDegree,
    DateFoundJob,
    COUNT(*) AS PlacementsCount
FROM dbo.EducatorPlacement
WHERE DateFoundJob IS NOT NULL
GROUP BY TitleOfDegree, DateFoundJob
ORDER BY TitleOfDegree, DateFoundJob;
GO

/*
Report 6: List of educators with name, age, and degree.
*/
SELECT
    FirstName,
    LastName,
    DATEDIFF(YEAR, DateOfBirth, GETDATE())
      - CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, DateOfBirth, GETDATE()), DateOfBirth) > CAST(GETDATE() AS DATE) THEN 1
            ELSE 0
        END AS Age,
    TitleOfDegree
FROM dbo.EducatorPlacement
ORDER BY LastName, FirstName;
GO
