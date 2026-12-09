-- Sample data for VDG Manager


PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

-- 1. Studios
INSERT INTO Studio (StudioID, Name, Location, FoundedYear) VALUES
(1, 'Pixel Forge Studios', 'San Francisco, CA', 2012),
(2, 'Northstar Interactive', 'Seattle, WA', 2016);

-- 2. Teams
INSERT INTO Teams (TeamID, TeamName, Department, StudioID) VALUES
(1, 'Pixel Forge Design', 'Design', 1),
(2, 'Pixel Forge Engineering', 'Engineering', 1),
(3, 'Northstar Art', 'Art', 2),
(4, 'Northstar Development', 'Development', 2);

-- 3. Employees
INSERT INTO Employee
(EmployeeID, FullName, Role, Email, Salary, StudioID, TeamID) VALUES
(1, 'Maya Chen', 'Game Designer', 'maya.chen@pixelforge.example', 82000, 1, 1),
(2, 'Ethan Brooks', 'Software Engineer', 'ethan.brooks@pixelforge.example', 95000, 1, 2),
(3, 'Olivia Patel', '3D Artist', 'olivia.patel@pixelforge.example', 78000, 1, 1),
(4, 'Noah Rivera', 'QA Tester', 'noah.rivera@pixelforge.example', 68000, 1, 2),
(5, 'Ava Thompson', 'Art Director', 'ava.thompson@northstar.example', 98000, 2, 3),
(6, 'Liam Wilson', 'Game Developer', 'liam.wilson@northstar.example', 92000, 2, 4),
(7, 'Sophia Kim', 'Level Designer', 'sophia.kim@northstar.example', 84000, 2, 3),
(8, 'Lucas Martinez', 'QA Tester', 'lucas.martinez@northstar.example', 70000, 2, 4);

-- 4. Projects
INSERT INTO Project
(ProjectID, Title, Genre, TargetReleaseDate, Budget, StudioID, Status) VALUES
(1, 'Echoes of Eternity', 'Adventure', '2027-06-15', 750000, 1, 'In Development'),
(2, 'Neon Drift', 'Racing', '2027-10-01', 420000, 1, 'Planning'),
(3, 'Frostbound', 'Role-Playing', '2027-08-20', 900000, 2, 'In Development'),
(4, 'Skyline Tactics', 'Strategy', '2028-02-10', 560000, 2, 'Testing');

-- 5. Employees assigned to projects
INSERT INTO ProjectAssignment
(EmployeeID, ProjectID, RoleInProject, AssignedDate) VALUES
(1, 1, 'Lead Designer', '2026-09-01'),
(2, 1, 'Gameplay Programmer', '2026-09-05'),
(3, 1, 'Environment Artist', '2026-09-08'),
(4, 1, 'QA Tester', '2026-10-01'),
(1, 2, 'Game Designer', '2026-11-01'),
(2, 2, 'Racing Systems Programmer', '2026-11-03'),
(5, 3, 'Art Director', '2026-08-15'),
(6, 3, 'Lead Developer', '2026-08-18'),
(7, 3, 'Level Designer', '2026-08-20'),
(8, 3, 'QA Tester', '2026-10-10'),
(5, 4, 'Visual Lead', '2026-10-01'),
(6, 4, 'Gameplay Programmer', '2026-10-02'),
(7, 4, 'Level Designer', '2026-10-05');

-- 6. Tasks
INSERT INTO Task
(TaskID, Title, Status, Priority, Deadline, ProjectID, AssignedEmployeeID) VALUES
(1, 'Create the opening level', 'In Progress', 2, '2027-01-15', 1, 1),
(2, 'Implement player movement', 'Completed', 1, '2026-12-01', 1, 2),
(3, 'Model the main environment', 'To Do', 3, '2027-02-10', 1, 3),
(4, 'Test the inventory system', 'To Do', 2, '2027-02-20', 1, 4),
(5, 'Design racing track layouts', 'In Progress', 2, '2027-03-01', 2, 1),
(6, 'Build vehicle handling system', 'To Do', 1, '2027-03-15', 2, 2),
(7, 'Create character concept art', 'Completed', 2, '2026-11-20', 3, 5),
(8, 'Implement quest tracking', 'In Progress', 1, '2027-01-30', 3, 6),
(9, 'Design the frozen village level', 'To Do', 3, '2027-02-05', 3, 7),
(10, 'Run combat system tests', 'In Progress', 2, '2027-02-18', 3, 8),
(11, 'Create strategy game UI', 'Completed', 2, '2026-12-05', 4, 5),
(12, 'Fix unit selection behavior', 'To Do', 1, '2027-01-25', 4, 6);

-- 7. Bugs
INSERT INTO Bug
(BugID, Title, Severity, Status, ReportedDate, TaskID, ReporterEmployeeID) VALUES
(1, 'Player clips through a wall', 'High', 'Open', '2026-11-28', 1, 4),
(2, 'Inventory count does not refresh', 'Medium', 'In Progress', '2026-11-30', 4, 4),
(3, 'Vehicle turns too sharply', 'Low', 'Open', '2026-12-02', 6, 1),
(4, 'Quest marker disappears', 'High', 'Open', '2026-11-25', 8, 8),
(5, 'Character texture flickers', 'Medium', 'Resolved', '2026-11-18', 7, 5),
(6, 'Unit selection is delayed', 'Medium', 'Open', '2026-12-03', 12, 8);

-- 8. Platforms
INSERT INTO Platforms (PlatformID, Name, Maker) VALUES
(1, 'PC', 'Multiple'),
(2, 'PlayStation 5', 'Sony'),
(3, 'Xbox Series X', 'Microsoft'),
(4, 'Nintendo Switch', 'Nintendo'),
(5, 'Mobile', 'Multiple');

-- 9. Platforms supported by each project
INSERT INTO ProjectPlatforms (ProjectID, PlatformID, ReleaseDate) VALUES
(1, 1, '2027-06-15'),
(1, 2, '2027-06-15'),
(1, 3, '2027-06-15'),
(2, 1, '2027-10-01'),
(2, 2, '2027-10-01'),
(3, 1, '2027-08-20'),
(3, 4, '2027-08-20'),
(4, 1, '2028-02-10'),
(4, 3, '2028-02-10');

COMMIT;
