-- Phase 1: Case Study and Database Requirement Analysis
-- Phase 2: ER Modelling and Relational Database Design
-- Phase 3: Normalization and SQL Implementation
-- Phase 4: MySQL Stored Programs

CREATE DATABASE IF NOT EXISTS pingly_db;
USE pingly_db;


CREATE TABLE `User` (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(10) NOT NULL,
    profile_photo VARCHAR(500),
    verification_status BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_user_role CHECK (role IN ('Student', 'Alumni'))
) ENGINE=InnoDB;

CREATE TABLE StudentProfile (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    course VARCHAR(100),
    branch VARCHAR(100),
    semester TINYINT,
    graduation_year SMALLINT,
    bio VARCHAR(500),
    CONSTRAINT fk_profile_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Skill (
    skill_id INT AUTO_INCREMENT PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    skill_category VARCHAR(80)
) ENGINE=InnoDB;

CREATE TABLE Community (
    community_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    category VARCHAR(80),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE UserSkill (
    user_skill_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    skill_id INT NOT NULL,
    proficiency_level VARCHAR(30),
    CONSTRAINT uq_user_skill UNIQUE (user_id, skill_id),
    CONSTRAINT fk_userskill_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE,
    CONSTRAINT fk_userskill_skill FOREIGN KEY (skill_id)
        REFERENCES Skill (skill_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE CommunityMember (
    membership_id INT AUTO_INCREMENT PRIMARY KEY,
    community_id INT NOT NULL,
    user_id INT NOT NULL,
    joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    member_role VARCHAR(30) NOT NULL DEFAULT 'Member',
    CONSTRAINT uq_community_member UNIQUE (community_id, user_id),
    CONSTRAINT fk_member_community FOREIGN KEY (community_id)
        REFERENCES Community (community_id) ON DELETE CASCADE,
    CONSTRAINT fk_member_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Post (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    community_id INT NULL,
    title VARCHAR(200),
    content TEXT NOT NULL,
    category VARCHAR(80),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_anonymous BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_post_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE,
    CONSTRAINT fk_post_community FOREIGN KEY (community_id)
        REFERENCES Community (community_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE Comment (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    comment_text TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id)
        REFERENCES Post (post_id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PostVote (
    vote_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    vote_type VARCHAR(10) NOT NULL,
    voted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_post_vote UNIQUE (post_id, user_id),
    CONSTRAINT chk_vote_type CHECK (vote_type IN ('UPVOTE', 'DOWNVOTE')),
    CONSTRAINT fk_vote_post FOREIGN KEY (post_id)
        REFERENCES Post (post_id) ON DELETE CASCADE,
    CONSTRAINT fk_vote_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE SavedItem (
    saved_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content_type VARCHAR(20) NOT NULL,
    content_id INT NOT NULL,
    saved_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_saved_item UNIQUE (user_id, content_type, content_id),
    CONSTRAINT chk_saved_type CHECK (content_type IN ('POST', 'NOTE', 'INTERNSHIP', 'EVENT')),
    CONSTRAINT fk_saved_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Note (
    note_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    subject VARCHAR(100) NOT NULL,
    semester TINYINT,
    course VARCHAR(100),
    description TEXT,
    file_url VARCHAR(500) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_note_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Internship (
    internship_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    role VARCHAR(120) NOT NULL,
    location VARCHAR(150),
    stipend DECIMAL(10,2),
    deadline DATE NOT NULL,
    description TEXT,
    posted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_internship_stipend CHECK (stipend IS NULL OR stipend >= 0),
    CONSTRAINT chk_internship_deadline CHECK (deadline >= DATE(posted_at))
) ENGINE=InnoDB;

CREATE TABLE Application (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    internship_id INT NOT NULL,
    applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Applied',
    CONSTRAINT uq_user_internship UNIQUE (user_id, internship_id),
    CONSTRAINT chk_application_status CHECK (status IN ('Applied', 'Shortlisted', 'Rejected', 'Selected')),
    CONSTRAINT fk_application_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE,
    CONSTRAINT fk_application_internship FOREIGN KEY (internship_id)
        REFERENCES Internship (internship_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Event (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    event_date DATE NOT NULL,
    event_time TIME,
    location VARCHAR(200) NOT NULL,
    event_type VARCHAR(80),
    description TEXT,
    created_by INT NOT NULL,
    CONSTRAINT fk_event_creator FOREIGN KEY (created_by)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE LostFoundReport (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    status VARCHAR(5) NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    category VARCHAR(80),
    location VARCHAR(200) NOT NULL,
    report_date DATE NOT NULL,
    description TEXT,
    image_url VARCHAR(500),
    CONSTRAINT chk_lostfound_status CHECK (status IN ('LOST', 'FOUND')),
    CONSTRAINT fk_report_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Meme (
    meme_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(200),
    caption TEXT,
    category VARCHAR(80),
    image_url VARCHAR(500) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_meme_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Notification (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type VARCHAR(50) NOT NULL,
    message VARCHAR(500) NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notification_user FOREIGN KEY (user_id)
        REFERENCES `User` (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;


INSERT INTO `User` (user_id, name, email, password, role, verification_status) VALUES
    (1, 'Aarav Sharma', 'aarav@example.com', 'demo_hash_1', 'Student', TRUE),
    (2, 'Meera Kaur', 'meera@example.com', 'demo_hash_2', 'Alumni', TRUE);

INSERT INTO StudentProfile (profile_id, user_id, course, branch, semester, graduation_year, bio) VALUES
    (1, 1, 'B.E.', 'AI & ML', 3, 2028, 'Interested in machine learning and design');

INSERT INTO Skill (skill_id, skill_name, skill_category) VALUES
    (1, 'Python', 'Programming'),
    (2, 'React', 'Web Development');

INSERT INTO Community (community_id, name, description, category) VALUES
    (1, 'Coding Circle', 'A space for students who enjoy coding.', 'Technology');

INSERT INTO UserSkill (user_skill_id, user_id, skill_id, proficiency_level) VALUES
    (1, 1, 1, 'Intermediate'),
    (2, 1, 2, 'Beginner');

INSERT INTO CommunityMember (membership_id, community_id, user_id, member_role) VALUES
    (1, 1, 1, 'Member'),
    (2, 1, 2, 'Moderator');

INSERT INTO Post (post_id, user_id, community_id, title, content, category) VALUES
    (1, 1, 1, 'Python Practice', 'Sharing a few useful Python practice resources.', 'Study');

INSERT INTO Comment (comment_id, post_id, user_id, comment_text) VALUES
    (1, 1, 2, 'Thanks for sharing these resources!');

INSERT INTO PostVote (vote_id, post_id, user_id, vote_type) VALUES
    (1, 1, 2, 'UPVOTE');

INSERT INTO SavedItem (saved_id, user_id, content_type, content_id) VALUES
    (1, 2, 'POST', 1);

INSERT INTO Note (note_id, user_id, title, subject, semester, course, file_url) VALUES
    (1, 1, 'DBMS Normalization Notes', 'DBMS', 3, 'B.E. AI & ML',
     'https://example.com/dbms-notes.pdf');

INSERT INTO Internship (internship_id, company_name, role, location, stipend, deadline, description, posted_at) VALUES
    (1, 'TechNova', 'Frontend Intern', 'Remote', 12000.00, '2026-12-20',
     'Internship for students interested in frontend development.', '2026-11-01 10:00:00');

INSERT INTO Application (application_id, user_id, internship_id, status) VALUES
    (1, 1, 1, 'Applied');

INSERT INTO Event (event_id, title, event_date, event_time, location, event_type, description, created_by) VALUES
    (1, 'Campus Coding Meetup', '2026-12-05', '15:00:00', 'Main Auditorium',
     'Workshop', 'A student meetup for coding and project discussions.', 1);

INSERT INTO LostFoundReport (report_id, user_id, status, item_name, category, location, report_date, description) VALUES
    (1, 2, 'FOUND', 'Blue Water Bottle', 'Accessories', 'Library',
     '2026-11-10', 'A blue bottle was found near the reading area.');

INSERT INTO Meme (meme_id, user_id, title, caption, category, image_url) VALUES
    (1, 1, 'Exam Week', 'When the syllabus looks longer every time you open it.',
     'College Life', 'https://example.com/exam-meme.jpg');

INSERT INTO Notification (notification_id, user_id, type, message) VALUES
    (1, 1, 'COMMENT', 'Meera commented on your post.');


SHOW TABLES;

SELECT u.user_id, u.name, u.email, sp.course, sp.branch, sp.semester
FROM `User` AS u
LEFT JOIN StudentProfile AS sp ON sp.user_id = u.user_id;

SELECT u.name, s.skill_name, us.proficiency_level
FROM UserSkill AS us
JOIN `User` AS u ON u.user_id = us.user_id
JOIN Skill AS s ON s.skill_id = us.skill_id;

SELECT c.name AS community_name, u.name AS member_name,
       cm.member_role, cm.joined_at
FROM CommunityMember AS cm
JOIN Community AS c ON c.community_id = cm.community_id
JOIN `User` AS u ON u.user_id = cm.user_id;

SELECT p.post_id, p.title, u.name AS creator,
       c.name AS community_name, p.created_at
FROM Post AS p
JOIN `User` AS u ON u.user_id = p.user_id
LEFT JOIN Community AS c ON c.community_id = p.community_id;

SELECT cm.comment_id, p.title, u.name AS comment_author, cm.comment_text
FROM Comment AS cm
JOIN Post AS p ON p.post_id = cm.post_id
JOIN `User` AS u ON u.user_id = cm.user_id;

SELECT p.post_id, p.title,
       SUM(CASE WHEN v.vote_type = 'UPVOTE' THEN 1 ELSE 0 END) AS upvotes,
       SUM(CASE WHEN v.vote_type = 'DOWNVOTE' THEN 1 ELSE 0 END) AS downvotes
FROM Post AS p
LEFT JOIN PostVote AS v ON v.post_id = p.post_id
GROUP BY p.post_id, p.title;

SELECT a.application_id, u.name, i.company_name, i.role, a.applied_at, a.status
FROM Application AS a
JOIN `User` AS u ON u.user_id = a.user_id
JOIN Internship AS i ON i.internship_id = a.internship_id;

SELECT e.event_id, e.title, e.event_date, e.location, u.name AS created_by
FROM Event AS e
JOIN `User` AS u ON u.user_id = e.created_by;

SELECT r.report_id, r.status, r.item_name, r.location,
       u.name AS reporter, r.report_date
FROM LostFoundReport AS r
JOIN `User` AS u ON u.user_id = r.user_id;

SELECT n.note_id, n.title, n.subject, u.name AS uploaded_by, n.file_url
FROM Note AS n
JOIN `User` AS u ON u.user_id = n.user_id;

SELECT s.saved_id, u.name, s.content_type, s.content_id, s.saved_at
FROM SavedItem AS s
JOIN `User` AS u ON u.user_id = s.user_id;


DELIMITER $$

CREATE PROCEDURE sp_community_member_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_member_name VARCHAR(100);
    DECLARE v_community_name VARCHAR(120);
    DECLARE v_member_role VARCHAR(30);

    DECLARE cur_members CURSOR FOR
        SELECT u.name, c.name, cm.member_role
        FROM CommunityMember AS cm
        JOIN `User` AS u ON u.user_id = cm.user_id
        JOIN Community AS c ON c.community_id = cm.community_id
        ORDER BY c.name, u.name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE cur_members;
        RESIGNAL;
    END;

    OPEN cur_members;
    member_loop: LOOP
        FETCH cur_members INTO v_member_name, v_community_name, v_member_role;
        IF v_done THEN
            LEAVE member_loop;
        END IF;

        SELECT v_community_name AS community_name,
               v_member_name AS member_name,
               v_member_role AS member_role;
    END LOOP;
    CLOSE cur_members;
END$$

CREATE PROCEDURE sp_application_review()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_applicant VARCHAR(100);
    DECLARE v_company VARCHAR(150);
    DECLARE v_role VARCHAR(120);
    DECLARE v_status VARCHAR(30);

    DECLARE cur_apps CURSOR FOR
        SELECT u.name, i.company_name, i.role, a.status
        FROM Application AS a
        JOIN `User` AS u ON u.user_id = a.user_id
        JOIN Internship AS i ON i.internship_id = a.internship_id
        ORDER BY a.applied_at;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        CLOSE cur_apps;
        RESIGNAL;
    END;

    OPEN cur_apps;
    application_loop: LOOP
        FETCH cur_apps INTO v_applicant, v_company, v_role, v_status;
        IF v_done THEN
            LEAVE application_loop;
        END IF;

        SELECT v_applicant AS applicant,
               v_company AS company,
               v_role AS internship_role,
               v_status AS application_status;
    END LOOP;
    CLOSE cur_apps;
END$$

CREATE PROCEDURE sp_join_community(
    IN p_user_id INT,
    IN p_community_id INT,
    IN p_member_role VARCHAR(30)
)
BEGIN
    DECLARE v_user_exists INT DEFAULT 0;
    DECLARE v_community_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT COUNT(*) INTO v_user_exists
    FROM `User` WHERE user_id = p_user_id;
    SELECT COUNT(*) INTO v_community_exists
    FROM Community WHERE community_id = p_community_id;

    IF v_user_exists = 0 OR v_community_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'User or community does not exist';
    END IF;

    INSERT INTO CommunityMember (community_id, user_id, member_role)
    VALUES (p_community_id, p_user_id, COALESCE(p_member_role, 'Member'));
    COMMIT;

    SELECT 'Membership added successfully.' AS message;
END$$

CREATE PROCEDURE sp_update_application_status(
    IN p_application_id INT,
    IN p_new_status VARCHAR(30)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    IF p_new_status NOT IN ('Applied', 'Shortlisted', 'Rejected', 'Selected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid application status';
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM Application WHERE application_id = p_application_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Application ID not found';
    END IF;

    UPDATE Application
    SET status = p_new_status
    WHERE application_id = p_application_id;
    COMMIT;

    SELECT 'Application status updated.' AS message;
END$$

CREATE FUNCTION fn_community_member_count(p_community_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_count
    FROM CommunityMember WHERE community_id = p_community_id;
    RETURN v_count;
END$$

CREATE FUNCTION fn_user_application_count(p_user_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_count
    FROM Application WHERE user_id = p_user_id;
    RETURN v_count;
END$$

CREATE TRIGGER trg_validate_community_member
BEFORE INSERT ON CommunityMember
FOR EACH ROW
BEGIN
    DECLARE v_user_count INT DEFAULT 0;
    DECLARE v_community_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_user_count
    FROM `User` WHERE user_id = NEW.user_id;
    SELECT COUNT(*) INTO v_community_count
    FROM Community WHERE community_id = NEW.community_id;

    IF v_user_count = 0 OR v_community_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid user_id or community_id';
    END IF;
END$$

CREATE TRIGGER trg_validate_application_status
BEFORE UPDATE ON Application
FOR EACH ROW
BEGIN
    IF NEW.status NOT IN ('Applied', 'Shortlisted', 'Rejected', 'Selected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Status must be Applied, Shortlisted, Rejected, or Selected';
    END IF;
END$$

DELIMITER ;


CALL sp_community_member_report();
CALL sp_application_review();


CALL sp_update_application_status(1, 'Shortlisted');
SELECT fn_community_member_count(1) AS member_count;
SELECT fn_user_application_count(1) AS application_count;

