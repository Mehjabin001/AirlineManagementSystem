IF NOT EXISTS (SELECT 1 FROM dbo.UserTbl)
INSERT INTO dbo.UserTbl VALUES ('admin','admin123','Admin'), ('emp1','1234','Employee');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.FlightTbl)
INSERT INTO dbo.FlightTbl VALUES ('AI101','Mumbai','Chennai','2026-12-25',180), ('AI202','Chennai','Bangalore','2026-12-28',150);
GO
IF NOT EXISTS (SELECT 1 FROM dbo.PassengerTbl)
INSERT INTO dbo.PassengerTbl VALUES (1,'Demo Passenger','X0000001','Dhaka','BANGLADESHI','Male','01000000000');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.TicketTbl)
INSERT INTO dbo.TicketTbl VALUES (1,'AI101',1,'Demo Passenger','X0000001','BANGLADESHI',5000);
GO
