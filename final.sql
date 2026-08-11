CREATE DATABASE IF NOT EXISTS final_db;
USE final_db;

-- =================
-- PHẦN 1
-- =================

-- bài 1: Tạo bảng football_teams
CREATE TABLE IF NOT EXISTS football_teams(
	team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    team_code VARCHAR(20) NOT NULL UNIQUE,
    home_area VARCHAR(100) NOT NULL,
    founded_date DATE NOT NULL
);

-- bài 2: Tạo bảng players
CREATE TABLE IF NOT EXISTS players(
	player_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    preferred_position ENUM('Thủ môn', 'Hậu vệ', 'Tiền vệ', 'Tiền đạo'),
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    skill_rating DECIMAL(3, 1) DEFAULT 5.0 CHECK(skill_rating >= 0 AND skill_rating <= 10)
);

-- bài 3: bảng matches
CREATE TABLE IF NOT EXISTS matches(
	match_id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT,
    opponent_name VARCHAR(100) NOT NULL,
    venue VARCHAR(150) NOT NULL,
    match_time DATETIME NOT NULL,
    pitch_fee DECIMAL(10, 2) check(pitch_fee >= 0),
    `status` VARCHAR(30) check( `status` = 'Scheduled' OR `status` = 'Completed' OR `status` = 'Cancelled'),
    FOREIGN KEY (team_id) REFERENCES football_teams(team_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- bài 4: bảng match_registrations
CREATE TABLE IF NOT EXISTS match_registrations(
	registration_id INT PRIMARY KEY AUTO_INCREMENT,
    match_id INT,
    player_id INT,
	attendance_status VARCHAR(30) CHECK(attendance_status = 'Registered' OR attendance_status = 'Played' OR attendance_status = 'Absent'),
    goals INT DEFAULT 0 CHECK(goals >= 0),
    registered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (match_id) REFERENCES matches(match_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (player_id) REFERENCES players(player_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- bài 5: bảng team_logs
CREATE TABLE IF NOT EXISTS team_logs(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    registration_id INT,
    player_id INT,
    log_time DATETIME NOT NULL,
    note TEXT NOT NULL,
    FOREIGN KEY (registration_id) REFERENCES match_registrations(registration_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (player_id) REFERENCES players(player_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =========================
-- PHẦN 2
-- =========================

-- bài 1: INSERT

INSERT INTO football_teams(team_name, team_code, home_area, founded_date)
VALUES
	('Sài Gòn Strikers', 'SGS', 'Quận 1', '2018-03-10'),
    ('Thunder FC', 'TFC', 'TP Thủ Đức', '2021-06-15'),
    ('Brothers United', 'BRU', 'Bình Thạnh', '2016-09-20'),
    ('Weekend Warriors', 'Wkw', 'Quận 7', '2022-01-08'),
    ('Office Eleven', 'O11', 'Gò Vấp', '2019-11-30');
    
INSERT INTO players(full_name, preferred_position, phone_number, skill_rating)
VALUES
	('Nguyễn Minh Khang', 'Tiền đạo', '901112233', 8.2),
    ('Trần Hoàng Nam', 'Tiền vệ', '902223344', 7.5),
    ('Lê Quốc Huy', 'Hậu vệ', '903334455', 7.8),
    ('Phạm Gia Bảo', 'Thủ môn', '904445566', 8.2),
    ('Võ Thành Công', 'Tiền vệ', '905556677', 7);
    
INSERT INTO matches(match_id, team_id, opponent_name, venue, match_time, pitch_fee, `status`)
VALUES
	(7001, 1, 'Black Cats', 'Sân Tao Đàn', '2026-05-20 18:00', 1200000, 'Scheduled'),
    (7002, 3, 'Blue Shanks', 'Sân Gia Định', '2026-05-21 19:30', 1500000, 'Completed'),
    (7003, 2, 'Bình Minh FC', 'Sân Linh Trung', '2026-05-22 18:30', 1000000, 'Completed'),
    (7004, 5, 'Red Bulls', 'Sân Kỳ Hòa', '2026-05-23 20:00', 1300000, 'Cancelled'),
    (7005, 4, 'Young Boys', 'Sân Hoàng Văn Thụ', '2026-05-24 17:30', 1100000, 'Scheduled');
    
INSERT INTO match_registrations(registration_id, match_id, player_id, attendance_status, goals, registered_at)
VALUES
	(8001, 7002, 1, 'Played', 2, '2026-05-19 09:00'),
    (8002, 7002, 3, 'Played', 0, '2026-05-19 09:15'),
    (8003, 7001, 2, 'Registered', 0, '2026-05-18 20:00'),
    (8004, 7003, 5, 'Played', 1, '2026-05-20 08:30'),
    (8005, 7004, 4, 'Absent', 0, '2026-05-21 10:00');
    
INSERT INTO team_logs(registration_id, player_id, log_time, note)
VALUES
	(8003, 2, '2026-05-18 20:05', 'Xác nhận tham gia trận'),
    (8001, 1, '2026-05-19 09:05', 'Đăng ký đá chính'),
    (8002, 3, '2026-05-19 09:20', 'Xác nhận tham gia'),
    (8004, 5, '2026-05-20 08:35', 'Đã có mặt tại sân'),
    (8005, 4, '2026-03-25 20:05', 'Vắng mặt không báo trước');
    
-- bài 2:

-- P1
SET SQL_SAFE_UPDATES = 0;
UPDATE matches
SET pitch_fee = pitch_fee + 100000
WHERE `status` = 'Completed';

-- P2:
DELETE FROM team_logs
WHERE log_time < '2026-05-20 00:00';

SET SQL_SAFE_UPDATES = 1;

-- ============================
-- PHẦN 3: TRUY VẤN CƠ BẢN
-- ============================

-- câu 1:
SELECT full_name, preferred_position, skill_rating
FROM players
WHERE skill_rating > 7.8 OR preferred_position = 'Tiền vệ';

-- câu 2:
SELECT opponent_name, venue, match_time
FROM matches
WHERE match_time BETWEEN '2026-05-20 00:00' AND '2026-05-22 23:59' AND opponent_name LIKE 'B%';

SELECT opponent_name, venue, match_time
FROM matches
WHERE opponent_name LIKE 'B%';

-- câu 3:
SELECT registration_id, goals, registered_at
FROM match_registrations
ORDER BY goals DESC;

SELECT registration_id, goals, registered_at
FROM match_registrations
ORDER BY goals DESC, registration_id ASC;

SELECT registration_id, goals, registered_at
FROM match_registrations
ORDER BY goals DESC, registration_id ASC
LIMIT 2;

SELECT registration_id, goals, registered_at
FROM match_registrations
ORDER BY goals DESC, registration_id ASC
LIMIT 2 OFFSET 2;

-- ========================
-- PHẦN 4: TRUY VẤN NÂNG CAO
-- ========================
-- câu 1:
SELECT f.team_name, m.opponent_name
FROM football_teams f
JOIN matches m
WHERE f.team_id = m.team_id;

SELECT p.full_name, p.preferred_position, m.goals
FROM players p
JOIN match_registrations m
WHERE p.player_id = m.player_id;

-- bài 2:
SELECT p.full_name, SUM(m.goals) AS 'Total_goals'
FROM players p
JOIN match_registrations m
ON p.player_id = m.player_id
WHERE attendance_status = 'Played'
GROUP BY p.player_id
HAVING SUM(m.goals) > 1;

-- bài 3:
SELECT player_id, full_name, skill_rating
FROM players
WHERE skill_rating = (
	SELECT MAX(skill_rating)
    FROM players
    );
    
-- ======================
-- PHẦN 5: INDEX VÀ VIEW

-- bài 1:
CREATE INDEX id_status_goal_match_registrations
ON match_registrations(attendance_status, goals);

-- bài 2:
CREATE VIEW player_info AS
SELECT p.player_id, p.full_name, SUM(m.player_id) AS 'total_matches', SUM(m.goals) AS 'total_goals'
FROM players p
JOIN match_registrations m
ON p.player_id = m.player_id
WHERE m.attendance_status <> 'Absent'
GROUP BY p.player_id;


-- ======================
-- PHẦN 6: TRIGGER
-- ======================

-- bài 1:
DELIMITER //
CREATE TRIGGER after_update_match_registrations
AFTER UPDATE
ON match_registrations
FOR EACH ROW
BEGIN
	IF OLD.attendance_status <> 'Played' AND NEW.attendance_status = 'Played' THEN
		INSERT INTO team_logs(registration_id, player_id, note, log_time)
        VALUES(NEW.registration_id, NEW.player_id, 'Player confirmed as played', CURRENT_TIMESTAMP());
	END IF;
END //
DELIMITER ;

-- bài 2:
DELIMITER //
CREATE TRIGGER after_insert_match_registrations
AFTER INSERT
ON match_registrations
FOR EACH ROW
BEGIN
	DECLARE curr_skill_rating DECIMAL(3, 1);
    
    SELECT skill_rating 
    INTO curr_skill_rating
    FROM players
    WHERE player_id = NEW.player_id;
    
	IF NEW.attendance_status = 'Played' AND curr_skill_rating <= 9.9 THEN
		UPDATE players
        SET skill_rating = skill_rating + 0.1
        WHERE player_id = NEW.player_id;
	END IF;
END //
DELIMITER ;

-- ===========================
-- PHẦN 7: STORED PROCEDURE
-- ===========================

-- bài 1:
DELIMITER //
CREATE PROCEDURE player_info(IN in_player_id INT)
BEGIN
	DECLARE total_goal INT;
    
    SELECT SUM(goals)
    INTO total_goal
    FROM match_registrations
    WHERE player_id = in_player_id
    GROUP BY player_id;
    
    IF total_goal > 3 THEN
		SELECT 'Top scorer' AS 'message';
	ELSEIF total_goal = 3 THEN
		SELECT 'Target met' AS 'message';
	ELSE
		SELECT 'Keep training' AS 'message';
	END IF;
END //
DELIMITER ;


-- bài 2:
