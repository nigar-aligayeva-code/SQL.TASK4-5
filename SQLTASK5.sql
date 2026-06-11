CREATE DATABASE Procedure302
USE Procedure302


CREATE TABLE Users(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(50) NOT NULL,
Surname NVARCHAR(50) DEFAULT 'XXX',
Username VARCHAR(100) NOT NULL UNIQUE,
Password VARCHAR(100) NOT NULL UNIQUE,
Gender VARCHAR(50) NOT NULL
)
ALTER TABLE Users
ADD CONSTRAINT chk_Gender CHECK (Gender IN ('Male', 'Female'))
ALTER TABLE Users
ADD IsDeleted BIT DEFAULT 0,
    DeletedAt DATETIME
INSERT INTO Users ([Name], Surname, Username, [Password], Gender) VALUES 
('Ali', 'Aliyev', 'ali123', 'pass123', 'Male'),
('Aysel', 'Mammadova', 'aysel77', 'secret77', 'Female')
	
CREATE TABLE Artists(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(50) NOT NULL,
Surname NVARCHAR(50) DEFAULT 'XXX',
Birthday VARCHAR(100) NOT NULL,
Gender VARCHAR(50) NOT NULL
)
ALTER TABLE Artists
ADD CONSTRAINT chk_ArtistGender CHECK (Gender IN ('Male', 'Female'))

INSERT INTO Artists ([Name], Surname, Birthday, Gender) VALUES 
('Eminem', 'XXX', '1972-10-17', 'Male'),
('Rihanna', 'Fenty', '1988-02-20', 'Female')
 CREATE TABLE Categories(
 Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(50) NOT NULL
 )
INSERT INTO Categories ([Name]) VALUES 
('Rok'), 
('Pop'), 
('Rep')

 
  CREATE TABLE Musics(
 Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(50) NOT NULL,
Duration INT NOT NULL
 ) 
 ALTER TABLE Musics
ADD CategoryId INT FOREIGN KEY REFERENCES Categories(Id)
INSERT INTO Musics ([Name], Duration, CategoryId) VALUES 
('Lose Yourself', 326, 3), 
('Diamonds', 225, 2)

CREATE TABLE Playlist(
Id INT PRIMARY KEY IDENTITY,
UserId INT FOREIGN KEY REFERENCES Users(Id),
MusicId INT FOREIGN KEY REFERENCES Musics(Id)
)
INSERT INTO Playlist (UserId, MusicId) VALUES 
(1, 1),
(2, 2)


CREATE TABLE ArtistMusics(
Id INT PRIMARY KEY IDENTITY,
ArtistId INT FOREIGN KEY REFERENCES Artists(Id),
MusicId INT FOREIGN KEY REFERENCES Musics(Id)
)
INSERT INTO ArtistMusics (ArtistId, MusicId) VALUES 
(1, 1),
(2, 2)

--2ci ve 3cu tapsiriq
CREATE VIEW Procedure3022
AS
SELECT
m.Name AS [Music Name],m.Duration,c.Name AS[Category Name] ,a.Name AS[Artist Name] FROM ArtistMusics AS am
JOIN Musics AS m
ON m.Id=am.MusicId
JOIN Categories AS c 
ON c.Id = m.CategoryId
JOIN Artists AS a
ON a.Id=am.ArtistId

SELECT * FROM Procedure3022

 
CREATE PROCEDURE usp_GetUserPlaylist @UserId INT
AS
BEGIN
SELECT u.Name AS[User Name],m.Name AS [Music Name] FROM Playlist AS p
JOIN Musics AS m
ON m.Id=p.MusicId
JOIN Users AS u
ON u.Id=p.UserId
WHERE UserId=@UserId
END

EXEC usp_GetUserPlaylist 3


CREATE PROCEDURE usp_CreateMusic
@Name NVARCHAR(50),
@Duration INT,
@CategoryId INT
AS
BEGIN
INSERT INTO Musics 
VALUES(@Name, @Duration, @CategoryId)
END



CREATE PROCEDURE usp_CreateUser
@Name NVARCHAR(50),
@Surname NVARCHAR(50),
@Username VARCHAR(50),
@Password VARCHAR(100),
@Gender VARCHAR(50)
AS
BEGIN
INSERT INTO Users
VALUES(@Name,@Surname,@Username,@Password,@Gender)
END


CREATE PROCEDURE usp_CreateCategory
@Name NVARCHAR(50)
AS
BEGIN
INSERT INTO Categories 
VALUES(@Name)
END


EXEC usp_GetUserPlaylist 1

EXEC usp_CreateMusic 'Rap God',300,3
SELECT * FROM Musics

EXEC usp_CreateCategory 'Jazz'
SELECT * FROM Categories

--4cu tapsiriq

CREATE FUNCTION dbo.GetArtistCount (@UserId INT)
RETURNS INT
AS
BEGIN
DECLARE @Count INT
SET @Count = (SELECT COUNT(DISTINCT am.ArtistId) 
              FROM Playlist p
              JOIN ArtistMusics am ON am.MusicId = p.MusicId
              WHERE p.UserId = @UserId)
RETURN @Count
END


SELECT dbo.GetArtistCount(1) AS [Artist Count]


--5ci tapsiriq
SELECT m.Name, m.Duration FROM Musics AS m
ORDER BY Duration DESC

--6ci tapsiriq
SELECT TOP 1 WITH TIES a.Name, COUNT(am.MusicId) AS MusicCount
FROM ArtistMusics AS am
JOIN Artists AS a
ON a.Id=am.ArtistId
GROUP BY a.Name
ORDER BY MusicCount DESC

--7ci tapsiriq
DROP TRIGGER TriggerOnUsersDelete

CREATE TRIGGER TriggerOnUsersDelete
ON Users
INSTEAD OF DELETE 
AS
BEGIN
UPDATE Users
SET IsDeleted = 1, DeletedAt = GETDATE()
WHERE Id IN (SELECT Id FROM deleted)
END

DELETE FROM Users WHERE Id = 1
SELECT * FROM Users