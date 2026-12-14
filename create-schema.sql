-- ============================================================================
-- VDG Manager - Revised Database Schema
-- CSE 111 Project
--
-- Creates the nine tables used by the revised VDG Manager application.
-- Run this file once against a new or empty SQLite database.
-- ============================================================================

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS Studio (
    StudioID INTEGER PRIMARY KEY AUTOINCREMENT,
    Name TEXT NOT NULL UNIQUE,
    Location TEXT,
    FoundedYear INTEGER,
    CHECK (FoundedYear IS NULL OR FoundedYear >= 1800)
);

CREATE TABLE IF NOT EXISTS Teams (
    TeamID INTEGER PRIMARY KEY AUTOINCREMENT,
    TeamName TEXT NOT NULL UNIQUE,
    Department TEXT NOT NULL,
    StudioID INTEGER NOT NULL,
    FOREIGN KEY (StudioID) REFERENCES Studio(StudioID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS Employee (
    EmployeeID INTEGER PRIMARY KEY AUTOINCREMENT,
    FullName TEXT NOT NULL,
    Role TEXT NOT NULL,
    Email TEXT NOT NULL UNIQUE,
    Salary REAL,
    StudioID INTEGER NOT NULL,
    TeamID INTEGER NOT NULL,
    FOREIGN KEY (StudioID) REFERENCES Studio(StudioID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (TeamID) REFERENCES Teams(TeamID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CHECK (Salary IS NULL OR Salary >= 0)
);

CREATE TABLE IF NOT EXISTS Project (
    ProjectID INTEGER PRIMARY KEY AUTOINCREMENT,
    Title TEXT NOT NULL UNIQUE,
    Genre TEXT,
    TargetReleaseDate TEXT,
    Budget REAL,
    StudioID INTEGER NOT NULL,
    Status TEXT NOT NULL DEFAULT 'Planning',
    FOREIGN KEY (StudioID) REFERENCES Studio(StudioID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CHECK (Budget IS NULL OR Budget >= 0)
);

CREATE TABLE IF NOT EXISTS ProjectAssignment (
    EmployeeID INTEGER NOT NULL,
    ProjectID INTEGER NOT NULL,
    RoleInProject TEXT NOT NULL,
    AssignedDate TEXT,
    PRIMARY KEY (EmployeeID, ProjectID),
    FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Task (
    TaskID INTEGER PRIMARY KEY AUTOINCREMENT,
    Title TEXT NOT NULL,
    Status TEXT NOT NULL DEFAULT 'To Do',
    Priority INTEGER NOT NULL DEFAULT 3,
    Deadline TEXT,
    ProjectID INTEGER NOT NULL,
    AssignedEmployeeID INTEGER,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (AssignedEmployeeID) REFERENCES Employee(EmployeeID)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CHECK (Priority BETWEEN 1 AND 5)
);

CREATE TABLE IF NOT EXISTS Bug (
    BugID INTEGER PRIMARY KEY AUTOINCREMENT,
    Title TEXT NOT NULL,
    Severity TEXT NOT NULL,
    Status TEXT NOT NULL DEFAULT 'Open',
    ReportedDate TEXT,
    TaskID INTEGER,
    ReporterEmployeeID INTEGER,
    FOREIGN KEY (TaskID) REFERENCES Task(TaskID)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    FOREIGN KEY (ReporterEmployeeID) REFERENCES Employee(EmployeeID)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS Platforms (
    PlatformID INTEGER PRIMARY KEY AUTOINCREMENT,
    Name TEXT NOT NULL UNIQUE,
    Maker TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ProjectPlatforms (
    ProjectID INTEGER NOT NULL,
    PlatformID INTEGER NOT NULL,
    ReleaseDate TEXT,
    PRIMARY KEY (ProjectID, PlatformID),
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (PlatformID) REFERENCES Platforms(PlatformID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Helpful indexes for common joins and filters.
CREATE INDEX IF NOT EXISTS Employee_idx_TeamID
    ON Employee(TeamID);
CREATE INDEX IF NOT EXISTS Project_idx_StudioID
    ON Project(StudioID);
CREATE INDEX IF NOT EXISTS Task_idx_ProjectID_Status
    ON Task(ProjectID, Status);
CREATE INDEX IF NOT EXISTS Bug_idx_TaskID_Status
    ON Bug(TaskID, Status);
CREATE INDEX IF NOT EXISTS ProjectPlatforms_idx_PlatformID
    ON ProjectPlatforms(PlatformID);
