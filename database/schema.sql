IF OBJECT_ID('dbo.UserTbl') IS NULL
CREATE TABLE dbo.UserTbl (
    UserId       VARCHAR(50) NOT NULL PRIMARY KEY,
    UserPassword VARCHAR(50) NOT NULL,
    UserRole     VARCHAR(20) NOT NULL
);
GO
IF OBJECT_ID('dbo.FlightTbl') IS NULL
CREATE TABLE dbo.FlightTbl (
    Fcode VARCHAR(20) NOT NULL PRIMARY KEY,
    Fsrc  VARCHAR(20) NOT NULL,
    FDest VARCHAR(20) NOT NULL,
    FDate VARCHAR(50) NOT NULL,
    FCap  INT         NOT NULL
);
GO
IF OBJECT_ID('dbo.PassengerTbl') IS NULL
CREATE TABLE dbo.PassengerTbl (
    PassId    INT         NOT NULL PRIMARY KEY,
    PassName  VARCHAR(20) NOT NULL,
    Passport  VARCHAR(20) NOT NULL,
    PassAd    VARCHAR(50) NOT NULL,
    PassNat   VARCHAR(50) NOT NULL,
    PassGend  VARCHAR(10) NOT NULL,
    PassPhone VARCHAR(20) NOT NULL
);
GO
IF OBJECT_ID('dbo.TicketTbl') IS NULL
CREATE TABLE dbo.TicketTbl (
    Tid     INT         NOT NULL PRIMARY KEY,
    Fcode   VARCHAR(50) NOT NULL,
    Pid     INT         NOT NULL,
    PName   VARCHAR(50) NOT NULL,
    PPass   VARCHAR(50) NOT NULL,
    PNation VARCHAR(50) NOT NULL,
    Amt     INT         NOT NULL
);
GO
IF OBJECT_ID('dbo.CancelTbl') IS NULL
CREATE TABLE dbo.CancelTbl (
    CancId   INT         NOT NULL PRIMARY KEY,
    TicId    INT         NOT NULL,
    FlCode   VARCHAR(50) NOT NULL,
    CancDate VARCHAR(50) NOT NULL
);
GO
