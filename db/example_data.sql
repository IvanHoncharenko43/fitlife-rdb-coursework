-- 1. Insert Users
INSERT INTO users (login, email, password_users, last_name, first_name, gender, birthday) VALUES 
('iron_mike', 'mike@example.com', 'pass_1', 'Smith', 'Michael', 'M', '1995-05-15'),
('yoga_jane', 'jane@example.com', 'pass_2', 'Doe', 'Jane', 'F', '1992-11-22'),
('v_kravchenko', 'v.krav@example.com', 'pass_3', 'Kravchenko', 'Volodymyr', 'M', '1988-03-10'),
('james1', 'james@example.com', 'pass_4', 'Pitt', 'James', 'M', '2000-05-25');

-- Add coaches after users are added
-- 2. Insert Coaches
INSERT INTO coaches (specialisation, biography, user_id) VALUES 
('Weightlifting', 'Certified coach with 10 years of experience in powerlifting.', 1),
('Yoga & Mobility', 'Focuses on flexibility, breathing, and injury prevention.', 2);

-- Add data below after coaches & users are added
-- 3. Link Users to Coaches (users_coaches)
INSERT INTO users_coaches (user_id, coach_id) VALUES 
(3, 1),
(4, 2),
(4, 1);

-- 4. Insert Progress Logs
INSERT INTO progress (user_id, progress_date, weight, height, body_fat_percentage, notes) VALUES 
(3, '2026-01-01', 90, 185, 20, 'Starting point'),
(4, '2026-02-01', 88, 185, 18, 'Lost fat, gained strength'),
(4, '2026-02-15', 60, 168, 22, 'Feeling more flexible');

-- 5. Insert Exercises
INSERT INTO exercises (exercise_name, description) VALUES 
('Squat', 'Lower body compound exercise.'),
('Bench Press', 'Upper body pushing exercise.'),
('Downward Dog', 'Yoga pose for stretching the posterior chain.');

-- 6. Insert Workouts
INSERT INTO workouts (workout_date, duration_minutes, user_id, coach_id) VALUES 
('2026-02-27', 60, 3, 1),
('2026-02-28', 45, 4, 2);

-- 7. Insert Exercise Reports (Linking exercises to workouts)
INSERT INTO exercise_report (workout_id, exercise_id, exercise_sets, exercise_reps, duration_seconds) VALUES 
(1, 1, 5, 5, 300),
(1, 2, 3, 10, 240);