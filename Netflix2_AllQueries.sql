
create database netflix2
go
use database netflix2

CREATE TABLE Users (
    UserID    VARCHAR(10)  PRIMARY KEY,
    UserName  VARCHAR(50)  NOT NULL,
    Email     VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Plans (
    PlanID        INT          PRIMARY KEY IDENTITY(1,1),
    PlanName      VARCHAR(30)  NOT NULL UNIQUE,
    PriceMonthly  DECIMAL(6,2) NOT NULL,
    MaxStreams     TINYINT      NOT NULL DEFAULT 1,
    VideoQuality  VARCHAR(10)  NOT NULL DEFAULT 'HD',
    CONSTRAINT ck_Plan_Price   CHECK (PriceMonthly > 0),
    CONSTRAINT ck_Plan_Streams CHECK (MaxStreams BETWEEN 1 AND 6),
    CONSTRAINT ck_Plan_Quality CHECK (VideoQuality IN ('SD','HD','FHD','4K'))
);

CREATE TABLE Subscriptions (
    SubscriptionID INT          PRIMARY KEY,
    UserID         VARCHAR(10)  NOT NULL,
    PlanID         INT          NOT NULL,
    StartDate      DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    EndDate        DATE,
    Status         VARCHAR(20)  NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_Sub_User   FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
    CONSTRAINT fk_Sub_Plan   FOREIGN KEY (PlanID) REFERENCES Plans(PlanID),
    CONSTRAINT ck_Sub_Status CHECK (Status IN ('Active','Expired','Cancelled')),
    CONSTRAINT ck_Sub_Dates  CHECK (EndDate IS NULL OR EndDate >= StartDate)
);

CREATE TABLE Categories (
    CategoryID   INT         PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Content (
    ContentID   INT          PRIMARY KEY IDENTITY(1,1),
    Title       VARCHAR(150) NOT NULL,
    Genre       VARCHAR(50),
    Duration    INT,
    ReleaseYear SMALLINT,
    ContentType VARCHAR(20)  NOT NULL DEFAULT 'Movie',
    CategoryID  INT,
    CONSTRAINT fk_Content_Category FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID) ON DELETE SET NULL,
    CONSTRAINT ck_Content_Type     CHECK (ContentType IN ('Movie','Series','Documentary','Short')),
    CONSTRAINT ck_Content_Duration CHECK (Duration IS NULL OR Duration > 0),
    CONSTRAINT ck_Content_Year     CHECK (ReleaseYear IS NULL OR ReleaseYear BETWEEN 1888 AND 2100)
);

CREATE TABLE Episodes (
    EpisodeID     INT          PRIMARY KEY IDENTITY(1,1),
    ContentID     INT          NOT NULL,
    SeasonNumber  TINYINT      NOT NULL DEFAULT 1,
    EpisodeNumber SMALLINT     NOT NULL,
    Duration      INT          NOT NULL,
    EpisodeTitle  VARCHAR(150),
    CONSTRAINT fk_Episode_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID) ON DELETE CASCADE,
    CONSTRAINT uq_Episode         UNIQUE (ContentID, SeasonNumber, EpisodeNumber),
    CONSTRAINT ck_Episode_Duration CHECK (Duration > 0),
    CONSTRAINT ck_Episode_Season   CHECK (SeasonNumber >= 1),
    CONSTRAINT ck_Episode_Number   CHECK (EpisodeNumber >= 1)
);

CREATE TABLE WatchHistory (
    WatchID        VARCHAR(10) PRIMARY KEY,
    UserID         VARCHAR(10) NOT NULL,
    ContentID      INT         NOT NULL,
    EpisodeID      INT,
    WatchDateTime  DATETIME    NOT NULL DEFAULT GETDATE(),
    MinutesWatched INT         NOT NULL DEFAULT 0,
    CONSTRAINT fk_Watch_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT fk_Watch_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID),
    CONSTRAINT fk_Watch_Episode FOREIGN KEY (EpisodeID) REFERENCES Episodes(EpisodeID),
    CONSTRAINT ck_MinutesWatched CHECK (MinutesWatched >= 0),
    CONSTRAINT uq_WatchEntry     UNIQUE (UserID, ContentID, EpisodeID, WatchDateTime)
);

CREATE TABLE Recommendations (
    RecommendationID   INT          PRIMARY KEY IDENTITY(1,1),
    UserID             VARCHAR(10)  NOT NULL,
    ContentID          INT          NOT NULL,
    Reason             VARCHAR(255),
    RecommendationDate DATETIME     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_Rec_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT fk_Rec_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID) ON DELETE CASCADE
);

CREATE TABLE Ratings (
    RatingID    INT          PRIMARY KEY IDENTITY(1,1),
    UserID      VARCHAR(10)  NOT NULL,
    ContentID   INT          NOT NULL,
    RatingValue DECIMAL(2,1) NOT NULL,
    Feedback    VARCHAR(500),
    RatedAt     DATETIME     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_Rating_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT fk_Rating_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID) ON DELETE CASCADE,
    CONSTRAINT uq_UserContentRating UNIQUE (UserID, ContentID),
    CONSTRAINT ck_RatingValue CHECK (RatingValue BETWEEN 0.5 AND 5.0)
);

CREATE TABLE SearchHistory (
    SearchID   INT         PRIMARY KEY IDENTITY(1,1),
    UserID     VARCHAR(10) NOT NULL,
    ContentID  INT,
    SearchTime DATETIME    NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_Search_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT fk_Search_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID) ON DELETE SET NULL
);



CREATE TABLE WatchList (
    WatchListID INT         PRIMARY KEY IDENTITY(1,1),
    UserID      VARCHAR(10) NOT NULL,
    ContentID   INT         NOT NULL,
    AddedDate   DATETIME    NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_WL_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT fk_WL_Content FOREIGN KEY (ContentID) REFERENCES Content(ContentID) ON DELETE CASCADE,
    CONSTRAINT uq_WatchList  UNIQUE (UserID, ContentID)
);
GO



INSERT INTO Plans (PlanName, PriceMonthly, MaxStreams, VideoQuality) VALUES
('Basic',    7.99,  1, 'SD'),
('Standard', 13.99, 2, 'FHD'),
('Premium',  19.99, 4, '4K');

INSERT INTO Users (UserID, UserName, Email) VALUES
('U001', 'Alice Johnson',  'alice@gmail.com'),
('U002', 'Bob Smith',      'bob@gmail.com'),
('U003', 'Carlos Rivera',  'carlos@gmail.com'),
('U004', 'Diana Prince',   'diana@gmail.com'),
('U005', 'Ethan Hunt',     'ethan@gmail.com'),
('U006', 'Fiona Green',    'fiona@gmail.com'),
('U007', 'George Weasley', 'george@gmail.com'),
('U008', 'Hannah Montana', 'hannah@gmail.com');

INSERT INTO Subscriptions (SubscriptionID, UserID, PlanID, StartDate, EndDate, Status) VALUES
(1, 'U001', 3, '2025-01-01', NULL,         'Active'),
(2, 'U002', 2, '2025-03-15', '2026-03-15', 'Active'),
(3, 'U003', 1, '2024-11-01', '2025-11-01', 'Active'),
(4, 'U004', 4, '2025-06-01', '2025-12-01', 'Expired'),
(5, 'U005', 3, '2025-02-20', NULL,         'Active'),
(6, 'U006', 2, '2024-09-01', '2025-09-01', 'Cancelled'),
(7, 'U007', 1, '2025-04-01', NULL,         'Active'),
(8, 'U008', 3, '2026-01-10', NULL,         'Active');

INSERT INTO Categories (CategoryName) VALUES
('Action'),('Drama'),('Comedy'),('Sci-Fi'),('Horror'),
('Romance'),('Thriller'),('Animation'),('Documentary'),('Crime');

INSERT INTO Content (Title, Genre, Duration, ReleaseYear, ContentType, CategoryID) VALUES
('Inception',               'Sci-Fi',       148,  2010, 'Movie',       4),
('The Dark Knight',         'Action',        152,  2008, 'Movie',       1),
('Breaking Bad',            'Crime',        NULL,  2008, 'Series',     10),
('Stranger Things',         'Sci-Fi',       NULL,  2016, 'Series',      4),
('Planet Earth II',         'Documentary',   420,  2016, 'Documentary', 9),
('Parasite',                'Thriller',      132,  2019, 'Movie',       7),
('Interstellar',            'Sci-Fi',        169,  2014, 'Movie',       4),
('Money Heist',             'Crime',        NULL,  2017, 'Series',     10),
('The Crown',               'Drama',        NULL,  2016, 'Series',      2),
('Get Out',                 'Horror',        104,  2017, 'Movie',       5),
('Your Name',               'Romance',       107,  2016, 'Movie',       6),
('Squid Game',              'Thriller',     NULL,  2021, 'Series',      7),
('Soul',                    'Animation',     101,  2020, 'Movie',       8),
('Wednesday',               'Comedy',       NULL,  2022, 'Series',      3),
('Everything Everywhere',   'Action',        139,  2022, 'Movie',       1),
('The Last of Us',          'Drama',        NULL,  2023, 'Series',      2),


INSERT INTO Episodes (ContentID, SeasonNumber, EpisodeNumber, Duration, EpisodeTitle) VALUES
(3,1,1,58,'Pilot'),(3,1,2,48,'Cats in the Bag'),(3,1,3,48,'And the Bag''s in the River'),
(3,1,4,47,'Cancer Man'),(3,1,5,47,'Gray Matter'),(3,1,6,47,'Crazy Handful of Nothin'''),
(3,1,7,47,'A No-Rough-Stuff-Type Deal'),
(3,2,1,47,'Seven Thirty-Seven'),(3,2,2,47,'Grilled'),(3,2,3,47,'Bit by a Dead Bee');


INSERT INTO Episodes (ContentID, SeasonNumber, EpisodeNumber, Duration, EpisodeTitle) VALUES
(4,1,1,47,'The Vanishing of Will Byers'),(4,1,2,56,'The Weirdo on Maple Street'),
(4,1,3,51,'Holly, Jolly'),(4,1,4,49,'The Body'),(4,1,5,46,'The Flea and the Acrobat'),
(4,1,6,46,'The Monster'),(4,1,7,41,'The Bathtub'),(4,1,8,54,'The Upside Down');


INSERT INTO Episodes (ContentID, SeasonNumber, EpisodeNumber, Duration, EpisodeTitle) VALUES
(7,1,1,22,'Pilot'),(7,1,2,22,'Diversity Day'),(7,1,3,22,'Health Care'),
(7,1,4,22,'The Alliance'),(7,1,5,22,'Basketball'),(7,1,6,22,'Hot Girl');

INSERT INTO WatchHistory (WatchID, UserID, ContentID, EpisodeID, WatchDateTime, MinutesWatched) VALUES
('W001','U001',1,NULL,'2026-04-01 20:00:00',148),
('W002','U001',3,1,   '2026-04-02 21:00:00',58),
('W003','U002',4,11,  '2026-04-02 19:30:00',47),
('W004','U002',9,NULL,'2026-04-03 22:00:00',169),
('W005','U003',2,NULL,'2026-04-01 18:00:00',152),
('W006','U003',8,NULL,'2026-04-03 20:30:00',132),
('W007','U004',7,19,  '2026-04-04 21:00:00',22),
('W008','U005',14,NULL,'2026-04-02 23:00:00',60),
('W009','U005',16,NULL,'2026-04-05 20:00:00',180),
('W010','U006',5,NULL,'2026-04-01 17:00:00',142),
('W011','U007',20,NULL,'2026-04-06 21:30:00',166),
('W012','U008',15,NULL,'2026-04-05 19:00:00',101),
('W013','U001',18,NULL,'2026-04-07 20:00:00',139),
('W014','U002',6,NULL,'2026-04-06 16:00:00',420),
('W015','U008',19,NULL,'2026-04-07 22:00:00',55);

INSERT INTO Ratings (UserID, ContentID, RatingValue, Feedback) VALUES
('U001',1,5.0,'Mind-blowing plot and visuals!'),
('U001',3,5.0,'Best TV show ever made.'),
('U002',4,4.5,'Super nostalgic and thrilling.'),
('U002',9,5.0,'A cinematic masterpiece.'),
('U003',2,5.0,'The Joker scenes are legendary.'),
('U003',8,4.5,'Parasite deserved every award.'),
('U004',7,4.0,'Office humor never gets old.'),
('U005',16,4.5,'Oppenheimer is hauntingly good.'),
('U005',14,4.0,'Squid Game is intense.'),
('U006',5,5.0,'A timeless classic.'),
('U007',20,4.5,'Dune Part Two exceeded expectations.'),
('U008',15,5.0,'Soul made me emotional.'),
('U001',18,4.5,'Everything Everywhere is wild genius.'),
('U002',6,5.0,'Planet Earth II is breathtaking.');

INSERT INTO Recommendations (UserID, ContentID, Reason) VALUES
('U001',9, 'Because you loved Inception'),
('U001',20,'Popular Sci-Fi this month'),
('U002',3, 'Top-rated Crime series'),
('U002',14,'Trending worldwide'),
('U003',16,'Award-winning Drama'),
('U004',15,'Highly rated Animation'),
('U005',18,'Based on your watch history'),
('U006',12,'Popular in Horror category'),
('U007',4, 'Top Sci-Fi series'),
('U008',13,'Highly rated Romance');

INSERT INTO SearchHistory (UserID, ContentID, SearchTime) VALUES
('U001',1, '2026-04-01 19:50:00'),
('U001',9, '2026-04-03 20:00:00'),
('U002',4, '2026-04-02 19:00:00'),
('U003',8, '2026-04-03 20:00:00'),
('U004',7, '2026-04-04 20:50:00'),
('U005',16,'2026-04-05 19:45:00'),
('U006',5, '2026-04-01 16:50:00'),
('U007',20,'2026-04-06 21:00:00'),
('U008',15,'2026-04-05 18:50:00'),
('U001',18,'2026-04-07 19:55:00');


INSERT INTO WatchList (UserID, ContentID, AddedDate) VALUES
('U001',4, '2026-04-01 10:00:00'),
('U001',14,'2026-04-02 11:00:00'),
('U002',3, '2026-04-03 09:30:00'),
('U002',10,'2026-04-03 10:00:00'),
('U003',16,'2026-04-04 20:00:00'),
('U005',2, '2026-04-05 18:00:00'),
('U007',11,'2026-04-06 22:00:00'),
('U008',1, '2026-04-07 08:00:00');
GO



CREATE VIEW vw_ActiveSubscriptions AS
SELECT
    u.UserID,
    u.UserName,
    u.Email,
    p.PlanName,
    p.PriceMonthly,
    p.MaxStreams,
    p.VideoQuality,
    s.StartDate,
    s.EndDate,
    s.Status
FROM Subscriptions s
JOIN Users u ON u.UserID = s.UserID
JOIN Plans  p ON p.PlanID  = s.PlanID
WHERE s.Status = 'Active';
GO

CREATE VIEW vw_ContentStats AS
SELECT
    c.ContentID,
    c.Title,
    c.ContentType,
    c.Genre,
    c.ReleaseYear,
    cat.CategoryName,
    ISNULL(AVG(r.RatingValue), 0)     AS AvgRating,
    COUNT(DISTINCT r.RatingID)         AS TotalRatings,
    COUNT(DISTINCT wh.WatchID)         AS TotalWatches,
    ISNULL(SUM(wh.MinutesWatched), 0)  AS TotalMinutesWatched
FROM Content c
LEFT JOIN Categories   cat ON cat.CategoryID = c.CategoryID
LEFT JOIN Ratings      r   ON r.ContentID    = c.ContentID
LEFT JOIN WatchHistory wh  ON wh.ContentID   = c.ContentID
GROUP BY c.ContentID, c.Title, c.ContentType, c.Genre, c.ReleaseYear, cat.CategoryName;
GO


CREATE VIEW vw_Top5MostWatched AS
SELECT TOP 5
    c.ContentID,
    c.Title,
    c.ContentType,
    c.Genre,
    COUNT(wh.WatchID)      AS WatchCount,
    SUM(wh.MinutesWatched) AS TotalMinutes
FROM WatchHistory wh
JOIN Content c ON c.ContentID = wh.ContentID
GROUP BY c.ContentID, c.Title, c.ContentType, c.Genre
ORDER BY WatchCount DESC;
GO


CREATE VIEW vw_UserWatchSummary AS
SELECT
    u.UserID,
    u.UserName,
    COUNT(DISTINCT wh.ContentID)     AS UniqueContentWatched,
    COUNT(wh.WatchID)                AS TotalSessions,
    ISNULL(SUM(wh.MinutesWatched),0) AS TotalMinutesWatched,
    ISNULL(AVG(r.RatingValue), 0)    AS AvgRatingGiven
FROM Users u
LEFT JOIN WatchHistory wh ON wh.UserID = u.UserID
LEFT JOIN Ratings      r  ON r.UserID  = u.UserID
GROUP BY u.UserID, u.UserName;
GO


CREATE VIEW vw_EpisodeDetails AS
SELECT
    e.EpisodeID,
    c.ContentID,
    c.Title         AS SeriesTitle,
    e.SeasonNumber,
    e.EpisodeNumber,
    e.EpisodeTitle,
    e.Duration      AS DurationMinutes
FROM Episodes e
JOIN Content c ON c.ContentID = e.ContentID;
GO

CREATE VIEW vw_RevenueByPlan AS
SELECT
    p.PlanName,
    p.PriceMonthly,
    COUNT(s.SubscriptionID)                    AS ActiveSubscribers,
    COUNT(s.SubscriptionID) * p.PriceMonthly   AS MonthlyRevenue
FROM Subscriptions s
JOIN Plans p ON p.PlanID = s.PlanID
WHERE s.Status = 'Active'
GROUP BY p.PlanName, p.PriceMonthly;
GO


CREATE VIEW vw_WatchList AS
SELECT
    wl.WatchListID,
    u.UserID,
    u.UserName,
    c.ContentID,
    c.Title,
    c.Genre,
    c.ContentType,
    c.ReleaseYear,
    wl.AddedDate
FROM WatchList wl
JOIN Users   u ON u.UserID    = wl.UserID
JOIN Content c ON c.ContentID = wl.ContentID;
GO


CREATE VIEW vw_UserGenreBreakdown AS
SELECT
    u.UserID,
    u.UserName,
    c.Genre,
    COUNT(wh.WatchID)                 AS WatchCount,
    SUM(wh.MinutesWatched)            AS TotalMinutes
FROM WatchHistory wh
JOIN Users   u ON u.UserID    = wh.UserID
JOIN Content c ON c.ContentID = wh.ContentID
WHERE c.Genre IS NOT NULL
GROUP BY u.UserID, u.UserName, c.Genre;
GO


CREATE VIEW vw_RecentWatchHistory AS
SELECT
    wh.WatchID,
    u.UserName,
    c.Title,
    c.ContentType,
    e.EpisodeTitle,
    e.SeasonNumber,
    e.EpisodeNumber,
    wh.WatchDateTime,
    wh.MinutesWatched,
    CASE WHEN e.Duration > 0
         THEN CAST(wh.MinutesWatched AS DECIMAL) / e.Duration * 100
         ELSE NULL
    END AS CompletionPct
FROM WatchHistory wh
JOIN Users   u ON u.UserID    = wh.UserID
JOIN Content c ON c.ContentID = wh.ContentID
LEFT JOIN Episodes e ON e.EpisodeID = wh.EpisodeID
WHERE wh.WatchDateTime >= DATEADD(DAY, -30, GETDATE());
GO


CREATE VIEW vw_ExpiringSubscriptions AS
SELECT
    u.UserID,
    u.UserName,
    u.Email,
    p.PlanName,
    s.EndDate,
    DATEDIFF(DAY, CAST(GETDATE() AS DATE), s.EndDate) AS DaysLeft
FROM Subscriptions s
JOIN Users u ON u.UserID = s.UserID
JOIN Plans p ON p.PlanID = s.PlanID
WHERE s.Status = 'Active'
  AND s.EndDate IS NOT NULL
  AND s.EndDate BETWEEN CAST(GETDATE() AS DATE)
                    AND DATEADD(DAY, 7, CAST(GETDATE() AS DATE));
GO



CREATE PROCEDURE sp_RegisterUser
    @UserID   VARCHAR(10),
    @UserName VARCHAR(50),
    @Email    VARCHAR(50),
    @PlanID   INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Users WHERE UserID = @UserID)
    BEGIN RAISERROR('UserID already exists.', 16, 1); RETURN; END
    IF EXISTS (SELECT 1 FROM Users WHERE Email = @Email)
    BEGIN RAISERROR('Email already registered.', 16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Plans WHERE PlanID = @PlanID)
    BEGIN RAISERROR('Invalid PlanID.', 16, 1); RETURN; END

    INSERT INTO Users (UserID, UserName, Email)
    VALUES (@UserID, @UserName, @Email);

    DECLARE @SubID INT = (SELECT ISNULL(MAX(SubscriptionID),0)+1 FROM Subscriptions);
    INSERT INTO Subscriptions (SubscriptionID, UserID, PlanID, StartDate, EndDate, Status)
    VALUES (@SubID, @UserID, @PlanID,
            CAST(GETDATE() AS DATE),
            DATEADD(MONTH, 1, CAST(GETDATE() AS DATE)),
            'Active');

    SELECT 'User registered successfully.' AS Message,
           @UserID AS UserID, @SubID AS SubscriptionID;
END;
GO


CREATE PROCEDURE sp_SignIn
    @Email VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = @Email)
    BEGIN RAISERROR('Email not found.', 16, 1); RETURN; END

    SELECT
        u.UserID,
        u.UserName,
        u.Email,
        p.PlanName,
        p.VideoQuality,
        s.Status        AS SubscriptionStatus,
        s.EndDate
    FROM Users u
    LEFT JOIN Subscriptions s ON s.UserID = u.UserID AND s.Status = 'Active'
    LEFT JOIN Plans         p ON p.PlanID  = s.PlanID
    WHERE u.Email = @Email;
END;
GO


CREATE PROCEDURE sp_RecordWatch
    @WatchID        VARCHAR(10),
    @UserID         VARCHAR(10),
    @ContentID      INT,
    @EpisodeID      INT = NULL,
    @MinutesWatched INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Users   WHERE UserID    = @UserID)
    BEGIN RAISERROR('User not found.',    16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Content WHERE ContentID = @ContentID)
    BEGIN RAISERROR('Content not found.', 16, 1); RETURN; END

    INSERT INTO WatchHistory
        (WatchID, UserID, ContentID, EpisodeID, WatchDateTime, MinutesWatched)
    VALUES
        (@WatchID, @UserID, @ContentID, @EpisodeID, GETDATE(), @MinutesWatched);

    SELECT 'Watch recorded.' AS Message;
END;
GO


CREATE PROCEDURE sp_RateContent
    @UserID      VARCHAR(10),
    @ContentID   INT,
    @RatingValue DECIMAL(2,1),
    @Feedback    VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @RatingValue NOT BETWEEN 0.5 AND 5.0
    BEGIN RAISERROR('Rating must be between 0.5 and 5.0.', 16, 1); RETURN; END

    IF EXISTS (SELECT 1 FROM Ratings WHERE UserID = @UserID AND ContentID = @ContentID)
        UPDATE Ratings
        SET RatingValue = @RatingValue, Feedback = @Feedback, RatedAt = GETDATE()
        WHERE UserID = @UserID AND ContentID = @ContentID;
    ELSE
        INSERT INTO Ratings (UserID, ContentID, RatingValue, Feedback)
        VALUES (@UserID, @ContentID, @RatingValue, @Feedback);

    SELECT 'Rating saved.' AS Message;
END;
GO


CREATE PROCEDURE sp_GetRecommendations
    @UserID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 10
        c.ContentID,
        c.Title,
        c.Genre,
        c.ContentType,
        c.ReleaseYear,
        r.Reason,
        ISNULL(cs.AvgRating, 0) AS AvgRating
    FROM Recommendations r
    JOIN Content          c  ON c.ContentID = r.ContentID
    LEFT JOIN vw_ContentStats cs ON cs.ContentID = c.ContentID
    WHERE r.UserID = @UserID
      AND c.ContentID NOT IN (
          SELECT ContentID FROM WatchHistory WHERE UserID = @UserID
      )
    ORDER BY cs.AvgRating DESC;
END;
GO


CREATE PROCEDURE sp_SearchContent
    @SearchTerm VARCHAR(100),
    @UserID     VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @UserID IS NOT NULL
        INSERT INTO SearchHistory (UserID, ContentID, SearchTime)
        SELECT @UserID, ContentID, GETDATE()
        FROM Content
        WHERE Title LIKE '%' + @SearchTerm + '%'
           OR Genre LIKE '%' + @SearchTerm + '%';

    SELECT
        c.ContentID,
        c.Title,
        c.Genre,
        c.ContentType,
        c.ReleaseYear,
        c.Duration,
        cat.CategoryName,
        ISNULL(cs.AvgRating, 0)    AS AvgRating,
        ISNULL(cs.TotalWatches, 0) AS TotalWatches
    FROM Content c
    LEFT JOIN Categories    cat ON cat.CategoryID = c.CategoryID
    LEFT JOIN vw_ContentStats cs  ON cs.ContentID  = c.ContentID
    WHERE c.Title LIKE '%' + @SearchTerm + '%'
       OR c.Genre LIKE '%' + @SearchTerm + '%'
    ORDER BY cs.AvgRating DESC;
END;
GO


CREATE PROCEDURE sp_CancelSubscription
    @UserID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Subscriptions WHERE UserID = @UserID AND Status = 'Active')
    BEGIN RAISERROR('No active subscription found for this user.', 16, 1); RETURN; END

    UPDATE Subscriptions
    SET Status  = 'Cancelled',
        EndDate = CAST(GETDATE() AS DATE)
    WHERE UserID = @UserID AND Status = 'Active';

    SELECT 'Subscription cancelled.' AS Message;
END;
GO


CREATE PROCEDURE sp_ChangePlan
    @UserID    VARCHAR(10),
    @NewPlanID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Plans WHERE PlanID = @NewPlanID)
    BEGIN RAISERROR('Invalid PlanID.', 16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Subscriptions WHERE UserID = @UserID AND Status = 'Active')
    BEGIN RAISERROR('No active subscription to change.', 16, 1); RETURN; END

    UPDATE Subscriptions
    SET PlanID = @NewPlanID
    WHERE UserID = @UserID AND Status = 'Active';

    SELECT 'Plan updated.' AS Message,
           (SELECT PlanName FROM Plans WHERE PlanID = @NewPlanID) AS NewPlan;
END;
GO


CREATE PROCEDURE sp_UserDashboard
    @UserID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT u.UserID, u.UserName, u.Email,
           p.PlanName, p.VideoQuality, s.Status, s.StartDate, s.EndDate
    FROM Users u
    JOIN Subscriptions s ON s.UserID = u.UserID
    JOIN Plans         p ON p.PlanID = s.PlanID
    WHERE u.UserID = @UserID AND s.Status = 'Active';

    
    SELECT UniqueContentWatched, TotalSessions, TotalMinutesWatched, AvgRatingGiven
    FROM vw_UserWatchSummary WHERE UserID = @UserID;

   
    SELECT TOP 5 c.Title, wh.WatchDateTime, wh.MinutesWatched
    FROM WatchHistory wh
    JOIN Content c ON c.ContentID = wh.ContentID
    WHERE wh.UserID = @UserID
    ORDER BY wh.WatchDateTime DESC;
END;
GO


CREATE PROCEDURE sp_PlatformStats
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM Users)                                 AS TotalUsers,
        (SELECT COUNT(*) FROM Subscriptions WHERE Status = 'Active') AS ActiveSubscriptions,
        (SELECT COUNT(*) FROM Content)                               AS TotalContent,
        (SELECT COUNT(*) FROM WatchHistory)                          AS TotalWatchSessions,
        (SELECT ISNULL(SUM(MinutesWatched),0) FROM WatchHistory)     AS TotalMinutesStreamed,
        (SELECT ISNULL(AVG(RatingValue),0) FROM Ratings)             AS OverallAvgRating,
        (SELECT ISNULL(SUM(p.PriceMonthly),0)
         FROM Subscriptions s JOIN Plans p ON p.PlanID = s.PlanID
         WHERE s.Status = 'Active')                                   AS MonthlyRevenue;
END;
GO


CREATE PROCEDURE sp_AddToWatchList
    @UserID    VARCHAR(10),
    @ContentID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Users   WHERE UserID    = @UserID)
    BEGIN RAISERROR('User not found.', 16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Content WHERE ContentID = @ContentID)
    BEGIN RAISERROR('Content not found.', 16, 1); RETURN; END
    IF EXISTS (SELECT 1 FROM WatchList WHERE UserID = @UserID AND ContentID = @ContentID)
    BEGIN SELECT 'Already in watchlist.' AS Message; RETURN; END

    INSERT INTO WatchList (UserID, ContentID, AddedDate)
    VALUES (@UserID, @ContentID, GETDATE());

    SELECT 'Added to watchlist.' AS Message;
END;
GO


CREATE PROCEDURE sp_RemoveFromWatchList
    @UserID    VARCHAR(10),
    @ContentID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM WatchList
    WHERE UserID = @UserID AND ContentID = @ContentID;
    SELECT 'Removed from watchlist.' AS Message;
END;
GO


CREATE PROCEDURE sp_GetWatchList
    @UserID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT wl.WatchListID, c.ContentID, c.Title, c.Genre,
           c.ContentType, c.ReleaseYear, wl.AddedDate
    FROM WatchList wl
    JOIN Content c ON c.ContentID = wl.ContentID
    WHERE wl.UserID = @UserID
    ORDER BY wl.AddedDate DESC;
END;
GO


CREATE PROCEDURE sp_DeleteUser
    @UserID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @UserID)
    BEGIN RAISERROR('User not found.', 16, 1); RETURN; END

    DELETE FROM Users WHERE UserID = @UserID;
    SELECT 'User deleted.' AS Message;
END;
GO


CREATE PROCEDURE sp_RenewSubscription
    @UserID  VARCHAR(10),
    @Months  INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Subscriptions WHERE UserID = @UserID)
    BEGIN RAISERROR('No subscription record found.', 16, 1); RETURN; END

    UPDATE Subscriptions
    SET Status  = 'Active',
        EndDate = DATEADD(MONTH, @Months,
                    CASE WHEN EndDate < CAST(GETDATE() AS DATE)
                         THEN CAST(GETDATE() AS DATE)
                         ELSE EndDate
                    END)
    WHERE UserID = @UserID
      AND Status IN ('Expired','Cancelled');

    SELECT 'Subscription renewed.' AS Message;
END;
GO


CREATE PROCEDURE sp_GetContentByGenre
    @Genre VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        c.ContentID, c.Title, c.Genre, c.ContentType,
        c.Duration, c.ReleaseYear,
        ISNULL(cs.AvgRating,0)    AS AvgRating,
        ISNULL(cs.TotalWatches,0) AS TotalWatches
    FROM Content c
    LEFT JOIN vw_ContentStats cs ON cs.ContentID = c.ContentID
    WHERE c.Genre = @Genre
    ORDER BY cs.AvgRating DESC;
END;
GO



CREATE FUNCTION fn_TotalWatchMinutes(@UserID VARCHAR(10))
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT ISNULL(SUM(MinutesWatched), 0)
        FROM WatchHistory WHERE UserID = @UserID
    );
END;
GO


CREATE FUNCTION fn_AvgContentRating(@ContentID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    RETURN (
        SELECT ISNULL(AVG(RatingValue), 0)
        FROM Ratings WHERE ContentID = @ContentID
    );
END;
GO


CREATE FUNCTION fn_IsSubscriptionActive(@UserID VARCHAR(10))
RETURNS BIT
AS
BEGIN
    DECLARE @Result BIT = 0;
    IF EXISTS (
        SELECT 1 FROM Subscriptions
        WHERE UserID = @UserID
          AND Status = 'Active'
          AND (EndDate IS NULL OR EndDate >= CAST(GETDATE() AS DATE))
    ) SET @Result = 1;
    RETURN @Result;
END;
GO


CREATE FUNCTION fn_WatchCompletionPct(@WatchID VARCHAR(10))
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Pct DECIMAL(5,2) = 0;
    SELECT @Pct =
        CASE WHEN e.Duration > 0
             THEN CAST(wh.MinutesWatched AS DECIMAL) / e.Duration * 100
             ELSE 0
        END
    FROM WatchHistory wh
    JOIN Episodes e ON e.EpisodeID = wh.EpisodeID
    WHERE wh.WatchID = @WatchID;
    RETURN @Pct;
END;
GO


CREATE FUNCTION fn_ContentByType(@ContentType VARCHAR(20))
RETURNS TABLE
AS
RETURN (
    SELECT
        c.ContentID,
        c.Title,
        c.Genre,
        c.ReleaseYear,
        c.Duration,
        dbo.fn_AvgContentRating(c.ContentID) AS AvgRating
    FROM Content c
    WHERE c.ContentType = @ContentType
);
GO


CREATE FUNCTION fn_IsInWatchList(@UserID VARCHAR(10), @ContentID INT)
RETURNS BIT
AS
BEGIN
    DECLARE @Result BIT = 0;
    IF EXISTS (
        SELECT 1 FROM WatchList
        WHERE UserID = @UserID AND ContentID = @ContentID
    ) SET @Result = 1;
    RETURN @Result;
END;
GO


CREATE FUNCTION fn_WatchListCount(@UserID VARCHAR(10))
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT COUNT(*) FROM WatchList
        WHERE UserID = @UserID
          AND ContentID NOT IN (
              SELECT ContentID FROM WatchHistory WHERE UserID = @UserID
          )
    );
END;
GO


CREATE FUNCTION fn_DaysUntilExpiry(@UserID VARCHAR(10))
RETURNS INT
AS
BEGIN
    DECLARE @Days INT = NULL;
    SELECT @Days = DATEDIFF(DAY, CAST(GETDATE() AS DATE), EndDate)
    FROM Subscriptions
    WHERE UserID = @UserID AND Status = 'Active' AND EndDate IS NOT NULL;
    RETURN @Days; 
END;
GO




CREATE TRIGGER trg_AutoExpireSubscription
ON Subscriptions
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Subscriptions
    SET Status = 'Expired'
    WHERE Status = 'Active'
      AND EndDate IS NOT NULL
      AND EndDate < CAST(GETDATE() AS DATE);
END;
GO


CREATE TRIGGER trg_BlockWatchWithoutSubscription
ON WatchHistory
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        WHERE dbo.fn_IsSubscriptionActive(i.UserID) = 0
    )
    BEGIN
        RAISERROR('Cannot record watch – user has no active subscription.', 16, 1);
        RETURN;
    END
    INSERT INTO WatchHistory
        (WatchID, UserID, ContentID, EpisodeID, WatchDateTime, MinutesWatched)
    SELECT WatchID, UserID, ContentID, EpisodeID, WatchDateTime, MinutesWatched
    FROM inserted;
END;
GO


CREATE TRIGGER trg_RecommendOnHighRating
ON Ratings
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Recommendations (UserID, ContentID, Reason)
    SELECT DISTINCT
        i.UserID,
        c2.ContentID,
        'Recommended because you loved ' + c1.Title
    FROM inserted i
    JOIN Content c1 ON c1.ContentID = i.ContentID
    JOIN Content c2 ON c2.Genre     = c1.Genre
                   AND c2.ContentID <> c1.ContentID
    WHERE i.RatingValue >= 4.5
      AND NOT EXISTS (
          SELECT 1 FROM WatchHistory wh
          WHERE wh.UserID = i.UserID AND wh.ContentID = c2.ContentID
      )
      AND NOT EXISTS (
          SELECT 1 FROM Recommendations r
          WHERE r.UserID = i.UserID AND r.ContentID = c2.ContentID
      );
END;
GO


CREATE TRIGGER trg_LogRatingDelete
ON Ratings
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Recommendations
    WHERE UserID    IN (SELECT UserID    FROM deleted WHERE RatingValue >= 4.5)
      AND ContentID IN (SELECT ContentID FROM deleted WHERE RatingValue >= 4.5)
      AND Reason LIKE 'Recommended because you loved%';
END;
GO


CREATE TRIGGER trg_RemoveFromWatchListOnWatch
ON WatchHistory
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM WatchList
    WHERE UserID    IN (SELECT UserID    FROM inserted)
      AND ContentID IN (SELECT ContentID FROM inserted);
END;
GO


CREATE TRIGGER trg_PreventDuplicateActiveSub
ON Subscriptions
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN Subscriptions s ON s.UserID = i.UserID AND s.Status = 'Active'
    )
    BEGIN
        RAISERROR('User already has an active subscription.', 16, 1);
        RETURN;
    END
    INSERT INTO Subscriptions
        (SubscriptionID, UserID, PlanID, StartDate, EndDate, Status)
    SELECT SubscriptionID, UserID, PlanID, StartDate, EndDate, Status
    FROM inserted;
END;
GO



SELECT UserID, UserName, Email FROM Users;


SELECT * FROM Plans ORDER BY PriceMonthly;


SELECT * FROM vw_ActiveSubscriptions;

SELECT u.UserName, p.PlanName, p.VideoQuality, p.MaxStreams,
       s.Status, s.StartDate, s.EndDate,
       dbo.fn_DaysUntilExpiry(u.UserID) AS DaysLeft
FROM Users u
JOIN Subscriptions s ON s.UserID = u.UserID
JOIN Plans         p ON p.PlanID = s.PlanID
WHERE u.UserID = 'U001';


SELECT ContentID, Title, Genre, ContentType, ReleaseYear,
       AvgRating, TotalWatches
FROM vw_ContentStats
ORDER BY AvgRating DESC;


SELECT TOP 5 Title, ContentType, Genre,
       dbo.fn_AvgContentRating(ContentID) AS AvgRating
FROM Content
ORDER BY dbo.fn_AvgContentRating(ContentID) DESC;


SELECT * FROM vw_Top10MostWatched;


SELECT * FROM dbo.fn_ContentByType('Movie') ORDER BY AvgRating DESC;


SELECT * FROM dbo.fn_ContentByType('Series') ORDER BY AvgRating DESC;


SELECT * FROM vw_EpisodeDetails WHERE SeriesTitle = 'Breaking Bad' ORDER BY SeasonNumber, EpisodeNumber;


SELECT c.Title, c.ContentType, e.EpisodeTitle,
       wh.WatchDateTime, wh.MinutesWatched,
       dbo.fn_WatchCompletionPct(wh.WatchID) AS CompletionPct
FROM WatchHistory wh
JOIN Content c ON c.ContentID = wh.ContentID
LEFT JOIN Episodes e ON e.EpisodeID = wh.EpisodeID
WHERE wh.UserID = 'U001'
ORDER BY wh.WatchDateTime DESC;


SELECT * FROM vw_RecentWatchHistory WHERE UserName = 'Alice Johnson';


EXEC sp_UserDashboard @UserID = 'U001';


EXEC sp_GetWatchList @UserID = 'U001';


SELECT UserID, dbo.fn_WatchListCount(UserID) AS UnwatchedInList
FROM Users;


EXEC sp_GetRecommendations @UserID = 'U001';


EXEC sp_SearchContent @SearchTerm = 'Sci-Fi', @UserID = 'U002';


EXEC sp_PlatformStats;


SELECT * FROM vw_RevenueByPlan;


SELECT u.UserName, u.Email, s.EndDate, s.Status
FROM Subscriptions s
JOIN Users u ON u.UserID = s.UserID
WHERE s.Status = 'Expired';


SELECT c.Title, c.ContentType, c.Genre
FROM Content c
WHERE c.ContentID NOT IN (SELECT DISTINCT ContentID FROM WatchHistory);


SELECT TOP 5 UserID, UserName, TotalMinutesWatched
FROM vw_UserWatchSummary
ORDER BY TotalMinutesWatched DESC;


SELECT u.UserName, r.RatingValue, r.Feedback, r.RatedAt
FROM Ratings r
JOIN Users u ON u.UserID = r.UserID
WHERE r.ContentID = 1
ORDER BY r.RatedAt DESC;


SELECT Genre, WatchCount, TotalMinutes
FROM vw_UserGenreBreakdown
WHERE UserID = 'U001'
ORDER BY TotalMinutes DESC;


SELECT * FROM vw_ExpiringSubscriptions;


SELECT UserName, Title, Genre, AddedDate FROM vw_WatchList ORDER BY UserName, AddedDate DESC;


SELECT c.Title, COUNT(wl.WatchListID) AS TimesWatchlisted
FROM WatchList wl
JOIN Content c ON c.ContentID = wl.ContentID
GROUP BY c.Title
ORDER BY TimesWatchlisted DESC;


SELECT c.Title, r.RatingValue, r.Feedback, r.RatedAt
FROM Ratings r
JOIN Content c ON c.ContentID = r.ContentID
WHERE r.UserID = 'U001'
ORDER BY r.RatedAt DESC;


SELECT dbo.fn_IsSubscriptionActive('U001') AS IsActive;


SELECT c.Title, c.Genre, c.ContentType,
       dbo.fn_AvgContentRating(c.ContentID) AS AvgRating
FROM Content c
JOIN Categories cat ON cat.CategoryID = c.CategoryID
WHERE cat.CategoryName = 'Sci-Fi'
ORDER BY AvgRating DESC;


SELECT c.Title, sh.SearchTime
FROM SearchHistory sh
JOIN Content c ON c.ContentID = sh.ContentID
WHERE sh.UserID = 'U001'
ORDER BY sh.SearchTime DESC;


SELECT TOP 10 ContentID, Title, Genre, ContentType, ReleaseYear
FROM Content
ORDER BY ReleaseYear DESC;


SELECT c.ContentID, c.Title, c.Genre, c.ContentType, c.Duration,
       c.ReleaseYear, cat.CategoryName,
       dbo.fn_AvgContentRating(c.ContentID) AS AvgRating,
       dbo.fn_IsInWatchList('U001', c.ContentID) AS InMyWatchlist
FROM Content c
LEFT JOIN Categories cat ON cat.CategoryID = c.CategoryID
WHERE c.ContentID = 1;



UPDATE Users
SET UserName = 'Alice Smith',
    Email    = 'alicesmith@gmail.com'
WHERE UserID = 'U001';


EXEC sp_RateContent @UserID = 'U001', @ContentID = 1, @RatingValue = 4.5, @Feedback = 'Even better on rewatch!';


EXEC sp_ChangePlan @UserID = 'U001', @NewPlanID = 3;


EXEC sp_CancelSubscription @UserID = 'U006';


EXEC sp_RenewSubscription @UserID = 'U004', @Months = 12;


UPDATE Subscriptions
SET Status = 'Expired'
WHERE UserID = 'U004' AND Status = 'Active';


UPDATE Subscriptions
SET Status = 'Expired'
WHERE Status = 'Active'
  AND EndDate IS NOT NULL
  AND EndDate < CAST(GETDATE() AS DATE);


UPDATE Episodes
SET EpisodeTitle = 'Pilot (Director''s Cut)',
    Duration     = 62
WHERE EpisodeID = 1;


UPDATE Content
SET Title       = 'Inception (2010)',
    Genre       = 'Sci-Fi / Thriller',
    ReleaseYear = 2010
WHERE ContentID = 1;


UPDATE WatchHistory
SET MinutesWatched = 90
WHERE WatchID = 'W001' AND UserID = 'U001';



EXEC sp_RemoveFromWatchList @UserID = 'U001', @ContentID = 4;

DELETE FROM WatchList WHERE UserID = 'U001';

DELETE FROM Ratings WHERE UserID = 'U001' AND ContentID = 3;


EXEC sp_DeleteUser @UserID = 'U008';

DELETE FROM Recommendations
WHERE UserID = 'U001' AND ContentID = 9;


DELETE FROM SearchHistory WHERE UserID = 'U001';

DELETE FROM Content WHERE ContentID = 20;


DELETE FROM WatchHistory
WHERE WatchDateTime < DATEADD(YEAR, -2, GETDATE());


DELETE FROM Subscriptions
WHERE Status = 'Expired'
  AND EndDate < DATEADD(YEAR, -1, CAST(GETDATE() AS DATE));



SELECT * FROM vw_RevenueByPlan;


SELECT c.Title, c.ContentType, c.Genre
FROM Content c
LEFT JOIN Ratings r ON r.ContentID = c.ContentID
WHERE r.RatingID IS NULL;

SELECT u.UserID, u.UserName, u.Email
FROM Users u
LEFT JOIN WatchHistory wh ON wh.UserID = u.UserID
WHERE wh.WatchID IS NULL;


SELECT c.Genre,
       AVG(r.RatingValue) AS AvgRating,
       COUNT(r.RatingID)  AS TotalRatings
FROM Ratings r
JOIN Content c ON c.ContentID = r.ContentID
GROUP BY c.Genre
ORDER BY AvgRating DESC;


SELECT DATEPART(HOUR, WatchDateTime) AS HourOfDay,
       COUNT(*) AS WatchCount
FROM WatchHistory
GROUP BY DATEPART(HOUR, WatchDateTime)
ORDER BY WatchCount DESC;


SELECT u.UserName, COUNT(wl.WatchListID) AS WatchlistSize
FROM WatchList wl
JOIN Users u ON u.UserID = wl.UserID
GROUP BY u.UserName
ORDER BY WatchlistSize DESC;


SELECT wh.UserID, c.Title,
       CAST(wh.WatchDateTime AS DATE) AS BingeDate,
       COUNT(wh.WatchID)              AS EpisodesWatched
FROM WatchHistory wh
JOIN Content c ON c.ContentID = wh.ContentID
WHERE c.ContentType = 'Series'
GROUP BY wh.UserID, c.Title, CAST(wh.WatchDateTime AS DATE)
HAVING COUNT(wh.WatchID) >= 3;


SELECT c.Title,
       AVG(CAST(wh.MinutesWatched AS DECIMAL) / c.Duration * 100) AS AvgCompletionPct
FROM WatchHistory wh
JOIN Content c ON c.ContentID = wh.ContentID
WHERE c.ContentType = 'Movie' AND c.Duration > 0
GROUP BY c.Title
ORDER BY AvgCompletionPct DESC;


SELECT
    p.PlanName,
    COUNT(CASE WHEN s.Status = 'Cancelled' THEN 1 END) AS Cancellations,
    COUNT(CASE WHEN s.Status = 'Expired'   THEN 1 END) AS Expired,
    COUNT(CASE WHEN s.Status = 'Active'    THEN 1 END) AS Active
FROM Subscriptions s
JOIN Plans p ON p.PlanID = s.PlanID
GROUP BY p.PlanName;


SELECT r.UserID, c.Title, r.Reason, wh.WatchDateTime
FROM Recommendations r
JOIN WatchHistory wh ON wh.UserID    = r.UserID
                     AND wh.ContentID = r.ContentID
JOIN Content c ON c.ContentID = r.ContentID;



