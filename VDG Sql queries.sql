-- ============================================================================
-- CSE 111 Fall 2026: Project Checkpoint 2 Script
-- Project Title: VDG Manager: Video Game Development Studio Management System
-- Team Members: Sharvin Manjrekar, Aulissa Beasley
-- File: Checkpoint2-script.sql
-- ============================================================================

-- ============================================================================
-- SCHEMA MODIFICATIONS SINCE CHECKPOINT 1
-- ============================================================================
-- 1. Schema Expansion & Database Design:
--    Updated the database to a 9-table relational schema consisting of
--    Studio, Teams, Employee, Project, ProjectAssignment, Task, Bug,
--    Platforms, and ProjectPlatforms. The schema supports studio management,
--    employee organization, project development, task tracking, bug
--    reporting, and platform distribution.

-- 2. Relationships & Referential Integrity:
--    Established relationships between studios, teams, employees, and
--    projects. Added two many-to-many relationships through the
--    ProjectAssignment and ProjectPlatforms junction tables, allowing
--    employees to work on multiple projects and projects to support multiple
--    gaming platforms. Added foreign key constraints with appropriate
--    ON UPDATE and ON DELETE actions to maintain referential integrity.

-- 3. Domain & Integrity Constraints:
--    Added CHECK constraints to enforce valid budget and salary values,
--    priority values between 1 and 5, and valid studio founding years.
--    Added NOT NULL and UNIQUE constraints to required fields, including
--    studio names, project titles, employee emails, and platform names.
--    Added default values for project, task, and bug statuses.

-- 4. Query, View & Trigger Integration:
--    Incorporated SQL queries for project management, employee assignments,
--    task tracking, platform coverage, and production statistics. Added a
--    studio production dashboard view and triggers to automatically update
--    project statuses when tasks are completed or platform releases occur.
-- ============================================================================

-- ============================================================================
-- MEMBER CONTRIBUTIONS SUMMARY (GROUPED AT THE TOP)
-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS
-- Statement 01: Sharvin Manjrekar: 100%, Aulissa Beasley: 0%
-- Statement 02: Aulissa Beasley: 100%, Sharvin Manjrekar: 0%
-- Statement 03: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- Statement 04: Aulissa Beasley: 70%, Sharvin Manjrekar: 30%
-- Statement 05: Sharvin Manjrekar: 60%, Aulissa Beasley: 40%
-- Statement 06: Aulissa Beasley: 100%, Sharvin Manjrekar: 0%
-- Statement 07: Sharvin Manjrekar: 100%, Aulissa Beasley: 0%
-- Statement 08: Aulissa Beasley: 50%, Sharvin Manjrekar: 50%
-- Statement 09: Sharvin Manjrekar: 80%, Aulissa Beasley: 20%
-- Statement 10: Aulissa Beasley: 60%, Sharvin Manjrekar: 40%
--
-- SECTION 2: INTERMEDIATE STATEMENTS
-- Statement 11: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- Statement 12: Aulissa Beasley: 70%, Sharvin Manjrekar: 30%
-- Statement 13: Sharvin Manjrekar: 60%, Aulissa Beasley: 40%
-- Statement 14: Aulissa Beasley: 50%, Sharvin Manjrekar: 50%
-- Statement 15: Sharvin Manjrekar: 70%, Aulissa Beasley: 30%
-- Statement 16: Aulissa Beasley: 60%, Sharvin Manjrekar: 40%
-- Statement 17: Sharvin Manjrekar: 80%, Aulissa Beasley: 20%
-- Statement 18: Aulissa Beasley: 50%, Sharvin Manjrekar: 50%
-- Statement 19: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- Statement 20: Aulissa Beasley: 100%, Sharvin Manjrekar: 0%
-- Statement 21: Sharvin Manjrekar: 60%, Aulissa Beasley: 40%
--
-- SECTION 3: COMPLEX STATEMENTS
-- Statement 22: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- Statement 23: Aulissa Beasley: 70%, Sharvin Manjrekar: 30%
-- Statement 24: Sharvin Manjrekar: 70%, Aulissa Beasley: 30%
-- Statement 25: Aulissa Beasley: 50%, Sharvin Manjrekar: 50%
-- Statement 26: Sharvin Manjrekar: 60%, Aulissa Beasley: 40%
-- Statement 27: Aulissa Beasley: 80%, Sharvin Manjrekar: 20%
-- Statement 28: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- Statement 29: Aulissa Beasley: 50%, Sharvin Manjrekar: 50%
-- Statement 30: Sharvin Manjrekar: 70%, Aulissa Beasley: 30%
-- Statement 31: Aulissa Beasley: 60%, Sharvin Manjrekar: 40%
-- Statement 32: Sharvin Manjrekar: 50%, Aulissa Beasley: 50%
-- ============================================================================

PRAGMA foreign_keys = ON;

-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS (1-10)
-- ============================================================================

-- Statement 01: Projects Currently in Development
-- Shows projects that are in development, alpha, or beta.
SELECT ProjectID, Title, Genre, TargetReleaseDate, Status
FROM Project
WHERE Status IN ('In Development', 'Alpha', 'Beta')
ORDER BY TargetReleaseDate ASC;

-- Statement 02: High-Priority Task Backlog
-- Finds tasks with a priority of 4 or higher.
SELECT TaskID, Title, Status, Priority, Deadline
FROM Task
WHERE Priority >= 4
ORDER BY Priority DESC, Title ASC;

-- Statement 03: Distinct Project Genres and Statuses
-- Lists the different genre and status combinations.
SELECT DISTINCT Genre, Status
FROM Project
ORDER BY Genre ASC, Status ASC;

-- Statement 04: Senior and Lead Employee Directory
-- Finds employees whose roles contain Lead or Senior.
-- The revised Employee schema does not include HireDate, so that
-- part of the original filter has been removed.
SELECT EmployeeID, FullName, Email, Role
FROM Employee
WHERE Role LIKE '%Lead%'
   OR Role LIKE '%Senior%'
ORDER BY FullName ASC;

-- Statement 05: Aggregate Task Priority and Deadline Metrics
-- Calculates task count, earliest/latest deadlines, and average priority.
SELECT
    COUNT(*) AS total_tasks,
    MIN(Deadline) AS earliest_deadline,
    MAX(Deadline) AS latest_deadline,
    ROUND(AVG(Priority), 2) AS average_task_priority
FROM Task;

-- Statement 06: Insert a New Hardware Platform
-- Example platform insertion. Make sure PlatformID 8 is not already used.
INSERT INTO Platforms (PlatformID, Name, Maker)
VALUES (8, 'Switch 2', 'Nintendo');

-- Statement 07: Insert a New Studio Employee
-- TeamID 1 and StudioID 1 must already exist.
-- Change EmployeeID if 116 is already in use.
INSERT INTO Employee
    (EmployeeID, FullName, Email, Role, Salary, StudioID, TeamID)
VALUES
    (116, 'Jin Sakai', 'jsakai@vdgstudio.com',
     'Gameplay Programmer', 75000, 1, 1);

-- Statement 08: Update an Employee's Role
-- Changes employee 104's role.
UPDATE Employee
SET Role = 'Principal Technical Artist'
WHERE EmployeeID = 104;

-- Statement 09: Increase Priority for Near-Term Incomplete Tasks
-- Increases priority by 1 for tasks due before June 1, 2026,
-- as long as the task is not completed and priority is below 5.
UPDATE Task
SET Priority = Priority + 1
WHERE Status != 'Completed'
  AND Deadline < '2026-06-01'
  AND Priority < 5;

-- Statement 10: Delete Old Closed Bug Reports
-- Replaces the original cancelled-release deletion because Releases
-- is not part of the revised schema.
DELETE FROM Bug
WHERE Status = 'Closed'
  AND ReportedDate < date('now', '-1 year');


-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS (11-21)
-- ============================================================================

-- Statement 11: Employees with Team and Department Details
-- Two-table INNER JOIN.
SELECT
    E.EmployeeID,
    E.FullName AS employee_name,
    E.Role AS employee_role,
    T.TeamName,
    T.Department
FROM Employee E
JOIN Teams T ON E.TeamID = T.TeamID
ORDER BY T.Department ASC, E.FullName ASC;

-- Statement 12: Project and Task Breakdown
-- Shows each project's tasks, including the assigned employee when available.
-- Replaces the old Games-Features-Tasks relationship.
SELECT
    P.Title AS project_title,
    TK.Title AS task_title,
    TK.Status AS task_status,
    TK.Priority AS task_priority,
    TK.Deadline,
    E.FullName AS assigned_employee
FROM Task TK
JOIN Project P ON TK.ProjectID = P.ProjectID
LEFT JOIN Employee E ON TK.AssignedEmployeeID = E.EmployeeID
ORDER BY P.Title ASC, TK.Priority DESC, TK.Deadline ASC;

-- Statement 13: Task Summary per Project
-- Counts tasks and calculates average task priority for each project.
SELECT
    P.ProjectID,
    P.Title AS project_title,
    P.Status AS project_status,
    COUNT(TK.TaskID) AS total_tasks,
    ROUND(AVG(TK.Priority), 2) AS avg_task_priority
FROM Project P
LEFT JOIN Task TK ON P.ProjectID = TK.ProjectID
GROUP BY P.ProjectID, P.Title, P.Status
ORDER BY total_tasks DESC;

-- Statement 14: Teams with at Least Three Employees
-- Uses GROUP BY and HAVING.
SELECT
    T.TeamID,
    T.TeamName,
    T.Department,
    COUNT(E.EmployeeID) AS staff_count
FROM Teams T
JOIN Employee E ON T.TeamID = E.TeamID
GROUP BY T.TeamID, T.TeamName, T.Department
HAVING COUNT(E.EmployeeID) >= 3
ORDER BY staff_count DESC;

-- Statement 15: Projects Distributed Across Multiple Platforms
-- Counts the number of platforms assigned to each project.
SELECT
    P.ProjectID,
    P.Title,
    P.Genre,
    COUNT(PP.PlatformID) AS target_platforms_count,
    MIN(PP.ReleaseDate) AS initial_launch_date,
    MAX(PP.ReleaseDate) AS final_launch_date
FROM Project P
JOIN ProjectPlatforms PP ON P.ProjectID = PP.ProjectID
GROUP BY P.ProjectID, P.Title, P.Genre
HAVING COUNT(PP.PlatformID) >= 3
ORDER BY target_platforms_count DESC;

-- Statement 16: Employees Not Assigned to Any Project
-- Uses LEFT JOIN to find employees without a project assignment.
SELECT
    E.EmployeeID,
    E.FullName,
    E.Role,
    E.Email
FROM Employee E
LEFT JOIN ProjectAssignment PA
    ON E.EmployeeID = PA.EmployeeID
WHERE PA.ProjectID IS NULL;

-- Statement 17: Tasks with Priority Above Their Project's Average
-- Uses a correlated scalar subquery.
SELECT
    T1.TaskID,
    T1.Title,
    T1.ProjectID,
    T1.Priority,
    T1.Status
FROM Task T1
WHERE T1.Priority > (
    SELECT AVG(T2.Priority)
    FROM Task T2
    WHERE T2.ProjectID = T1.ProjectID
)
ORDER BY T1.ProjectID ASC, T1.Priority DESC;

-- Statement 18: Employee and Department Staffing per Project
-- Counts assigned employees and departments contributing to each project.
SELECT
    P.ProjectID,
    P.Title,
    COUNT(DISTINCT PA.EmployeeID) AS assigned_employees,
    COUNT(DISTINCT T.Department) AS departments_involved
FROM Project P
JOIN ProjectAssignment PA ON P.ProjectID = PA.ProjectID
JOIN Employee E ON PA.EmployeeID = E.EmployeeID
JOIN Teams T ON E.TeamID = T.TeamID
GROUP BY P.ProjectID, P.Title
ORDER BY assigned_employees DESC;

-- Statement 19: Platform Coverage by Manufacturer
-- Includes platforms even when no projects are assigned to them.
SELECT
    PL.PlatformID,
    PL.Name AS platform_name,
    PL.Maker,
    COUNT(PP.ProjectID) AS scheduled_projects_count,
    COALESCE(MIN(PP.ReleaseDate), 'No Launch Scheduled') AS earliest_release
FROM Platforms PL
LEFT JOIN ProjectPlatforms PP ON PL.PlatformID = PP.PlatformID
GROUP BY PL.PlatformID, PL.Name, PL.Maker
ORDER BY scheduled_projects_count DESC, PL.Name ASC;

-- Statement 20: Update Tasks to In Progress
-- Moves assigned tasks from To Do to In Progress.
-- Replaces the old feature-status update because Features was removed.
UPDATE Task
SET Status = 'In Progress'
WHERE Status = 'To Do'
  AND AssignedEmployeeID IS NOT NULL;

-- Statement 21: Projects Not Scheduled for Mobile Platforms
-- Finds projects not assigned to iOS or Android.
SELECT ProjectID, Title, Genre, Status
FROM Project
WHERE ProjectID NOT IN (
    SELECT PP.ProjectID
    FROM ProjectPlatforms PP
    JOIN Platforms PL ON PP.PlatformID = PL.PlatformID
    WHERE PL.Name IN ('iOS', 'Android')
)
ORDER BY ProjectID ASC;


-- ============================================================================
-- SECTION 3: COMPLEX STATEMENTS (22-32)
-- ============================================================================

-- Statement 22: Projects with High-Priority Blocked Tasks
-- Uses a correlated EXISTS subquery.
SELECT P.ProjectID, P.Title, P.Status
FROM Project P
WHERE EXISTS (
    SELECT 1
    FROM Task TK
    WHERE TK.ProjectID = P.ProjectID
      AND TK.Status = 'Blocked'
      AND TK.Priority >= 4
);

-- Statement 23: Projects on PC (Steam) but Not PlayStation 5
-- Uses EXCEPT. Assumes PlatformID 1 is PC (Steam) and PlatformID 2 is PS5.
SELECT P.ProjectID, P.Title
FROM Project P
JOIN ProjectPlatforms PP ON P.ProjectID = PP.ProjectID
WHERE PP.PlatformID = 1
EXCEPT
SELECT P.ProjectID, P.Title
FROM Project P
JOIN ProjectPlatforms PP ON P.ProjectID = PP.ProjectID
WHERE PP.PlatformID = 2;

-- Statement 24: Employees Assigned to Both Project 1 and Project 2
-- Uses INTERSECT.
SELECT E.EmployeeID, E.FullName, E.Role
FROM Employee E
JOIN ProjectAssignment PA ON E.EmployeeID = PA.EmployeeID
WHERE PA.ProjectID = 1
INTERSECT
SELECT E.EmployeeID, E.FullName, E.Role
FROM Employee E
JOIN ProjectAssignment PA ON E.EmployeeID = PA.EmployeeID
WHERE PA.ProjectID = 2;

-- Statement 25: Combined Project and Platform Release Calendar
-- Uses UNION ALL to combine project target dates and platform launch dates.
SELECT
    P.Title AS project_title,
    'PROJECT TARGET RELEASE' AS milestone_event,
    P.TargetReleaseDate AS event_date
FROM Project P
WHERE P.TargetReleaseDate IS NOT NULL
UNION ALL
SELECT
    P.Title AS project_title,
    'PLATFORM LAUNCH: ' || PL.Name AS milestone_event,
    PP.ReleaseDate AS event_date
FROM ProjectPlatforms PP
JOIN Project P ON PP.ProjectID = P.ProjectID
JOIN Platforms PL ON PP.PlatformID = PL.PlatformID
WHERE PP.ReleaseDate IS NOT NULL
ORDER BY event_date ASC, project_title ASC;

-- Statement 26: Project Task Completion Rate
-- Uses a CTE to calculate completed tasks and total tasks per project.
WITH ProjectTaskMetrics AS (
    SELECT
        P.ProjectID,
        P.Title,
        P.Status,
        COUNT(TK.TaskID) AS total_tasks,
        SUM(CASE WHEN TK.Status = 'Completed' THEN 1 ELSE 0 END)
            AS completed_tasks
    FROM Project P
    LEFT JOIN Task TK ON P.ProjectID = TK.ProjectID
    GROUP BY P.ProjectID, P.Title, P.Status
)
SELECT
    ProjectID,
    Title,
    Status,
    completed_tasks,
    total_tasks,
    CASE
        WHEN total_tasks > 0
        THEN ROUND((completed_tasks * 100.0) / total_tasks, 2)
        ELSE 0.0
    END AS completion_percentage
FROM ProjectTaskMetrics
ORDER BY completion_percentage DESC;

-- Statement 27: Task Priority Ranking Within Each Project
-- Uses the DENSE_RANK window function to rank tasks by priority.
SELECT
    P.Title AS project_title,
    TK.Title AS task_title,
    TK.Priority,
    TK.Status,
    DENSE_RANK() OVER (
        PARTITION BY P.ProjectID
        ORDER BY TK.Priority DESC
    ) AS priority_rank_in_project
FROM Task TK
JOIN Project P ON TK.ProjectID = P.ProjectID
ORDER BY P.Title ASC, priority_rank_in_project ASC;

-- Statement 28: Create a Project Management Dashboard View
-- Uses separate subqueries for counts to avoid multiplying rows
-- when joining multiple one-to-many relationships.
DROP VIEW IF EXISTS View_StudioProductionDashboard;

CREATE VIEW View_StudioProductionDashboard AS
SELECT
    P.ProjectID,
    P.Title AS project_title,
    P.Genre,
    P.Status AS project_status,
    (
        SELECT COUNT(*)
        FROM ProjectAssignment PA
        WHERE PA.ProjectID = P.ProjectID
    ) AS assigned_staff_count,
    (
        SELECT COUNT(*)
        FROM Task TK
        WHERE TK.ProjectID = P.ProjectID
    ) AS total_tasks,
    (
        SELECT COUNT(*)
        FROM Bug B
        JOIN Task TK ON B.TaskID = TK.TaskID
        WHERE TK.ProjectID = P.ProjectID
    ) AS total_bugs,
    (
        SELECT COUNT(*)
        FROM ProjectPlatforms PP
        WHERE PP.ProjectID = P.ProjectID
    ) AS target_platforms,
    (
        SELECT MIN(PP.ReleaseDate)
        FROM ProjectPlatforms PP
        WHERE PP.ProjectID = P.ProjectID
    ) AS first_platform_launch
FROM Project P;

-- Statement 29: Query the Project Management Dashboard View
-- Shows projects with at least three assigned employees.
SELECT
    project_title,
    Genre,
    project_status,
    assigned_staff_count,
    total_tasks,
    total_bugs,
    target_platforms,
    first_platform_launch
FROM View_StudioProductionDashboard
WHERE assigned_staff_count >= 3
ORDER BY total_tasks DESC;

-- Statement 30: Automatically Mark a Project Completed
-- Requires Project.Status to exist.
-- When all tasks for a project are completed, the project is marked Completed.
DROP TRIGGER IF EXISTS trg_AutoCompleteProjectOnTaskUpdate;

CREATE TRIGGER trg_AutoCompleteProjectOnTaskUpdate
AFTER UPDATE OF Status ON Task
FOR EACH ROW
WHEN NEW.Status = 'Completed'
BEGIN
    UPDATE Project
    SET Status = 'Completed'
    WHERE ProjectID = NEW.ProjectID
      AND EXISTS (
          SELECT 1
          FROM Task
          WHERE ProjectID = NEW.ProjectID
      )
      AND NOT EXISTS (
          SELECT 1
          FROM Task
          WHERE ProjectID = NEW.ProjectID
            AND Status != 'Completed'
      );
END;

-- Statement 31: Automatically Mark a Project Released
-- Requires Project.Status to exist.
-- When a platform release date is inserted as today or earlier,
-- the related project is marked Released.
DROP TRIGGER IF EXISTS trg_PromoteProjectStatusOnPlatformRelease;

CREATE TRIGGER trg_PromoteProjectStatusOnPlatformRelease
AFTER INSERT ON ProjectPlatforms
FOR EACH ROW
WHEN NEW.ReleaseDate IS NOT NULL
     AND NEW.ReleaseDate <= date('now')
BEGIN
    UPDATE Project
    SET Status = 'Released'
    WHERE ProjectID = NEW.ProjectID
      AND Status != 'Released';
END;

-- Statement 32: Task Status Summary per Project
-- Uses CASE expressions to count tasks in each workflow status.
SELECT
    P.ProjectID,
    P.Title AS project_title,
    COUNT(CASE WHEN TK.Status = 'To Do' THEN 1 END) AS todo_tasks,
    COUNT(CASE WHEN TK.Status = 'In Progress' THEN 1 END) AS in_progress_tasks,
    COUNT(CASE WHEN TK.Status = 'In Review' THEN 1 END) AS in_review_tasks,
    COUNT(CASE WHEN TK.Status = 'Blocked' THEN 1 END) AS blocked_tasks,
    COUNT(CASE WHEN TK.Status = 'Completed' THEN 1 END) AS completed_tasks,
    COUNT(TK.TaskID) AS total_tasks
FROM Project P
LEFT JOIN Task TK ON P.ProjectID = TK.ProjectID
GROUP BY P.ProjectID, P.Title
ORDER BY total_tasks DESC;
