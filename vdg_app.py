#!/usr/bin/env python3
"""
CSE 111 Fall 2026: VDG Manager Interactive Application Layer, CLI & Flask Blueprint
Project Title: VDG Manager: Video Game Development Studio Management System
Team Members: Sharvin Manjrekar, Aulissa Beasley
File: vdg_app.py

Description:
Interactive command-line application layer and Flask Blueprint that connects to
the SQLite3 database (Checkpoint2-dbase.sqlite3), presents a numbered operation
menu (or web interface at /demo-queries), accepts user input arguments, and
executes parameterized SQL queries using bound placeholders (?).
"""

import os
from pathlib import Path
import sqlite3
import sys
from typing import Any, List, Sequence, Tuple

DEFAULT_DB_PATH = str(Path(__file__).with_name("Checkpoint2-dbase.sqlite3"))

TASK_STATUS_OPTIONS = ["To Do", "In Progress", "In Review", "Blocked", "Completed"]
PRODUCTION_STATUS_OPTIONS = [
    "Pre-Production",
    "In Development",
    "Alpha",
    "Beta",
    "Released",
    "Cancelled",
]


# ============================================================================
# APPLICATION DATA ACCESS LAYER
# ============================================================================
class VDGDatabaseLayer:
    """Data access layer encapsulating parameterized SQLite3 operations."""

    def __init__(self, db_path: str = DEFAULT_DB_PATH) -> None:
        if not os.path.exists(db_path):
            raise FileNotFoundError(
                f"Database file '{db_path}' not found. Run 'python3 generate_sample_data.py' first."
            )
        self.db_path = db_path
        self.conn = sqlite3.connect(self.db_path)
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON;")
        self._ensure_dashboard_view()

    def _ensure_dashboard_view(self) -> None:
        """Ensure View_StudioProductionDashboard is available via a session TEMP view if not present."""
        cur = self.conn.execute(
            "SELECT 1 FROM sqlite_master WHERE type = 'view' AND name = 'View_StudioProductionDashboard';"
        )
        if cur.fetchone() is None:
            self.conn.execute(
                """
                CREATE TEMP VIEW IF NOT EXISTS View_StudioProductionDashboard AS
                SELECT 
                    G.game_id,
                    G.title AS game_title,
                    G.genre,
                    G.status AS production_status,
                    COUNT(DISTINCT GE.employee_id) AS assigned_staff_count,
                    COUNT(DISTINCT F.feature_id) AS total_features,
                    COUNT(DISTINCT TK.task_id) AS total_tasks,
                    COUNT(DISTINCT GP.platform_id) AS target_platforms,
                    MIN(GP.release_date) AS first_platform_launch
                FROM Games G
                LEFT JOIN GamesEmployees GE ON G.game_id = GE.game_id
                LEFT JOIN Features F ON G.game_id = F.game_id
                LEFT JOIN Tasks TK ON F.feature_id = TK.feature_id
                LEFT JOIN GamePlatforms GP ON G.game_id = GP.game_id
                GROUP BY G.game_id, G.title, G.genre, G.status;
                """
            )

    def close(self) -> None:
        if self.conn:
            self.conn.close()

    def execute_query(
        self, sql: str, params: Sequence[Any] = ()
    ) -> Tuple[List[str], List[Tuple[Any, ...]]]:
        """Execute a parameterized SELECT query and return (headers, rows)."""
        cursor = self.conn.cursor()
        cursor.execute(sql, tuple(params))
        rows = cursor.fetchall()
        headers = [col[0] for col in cursor.description] if cursor.description else []
        tuple_rows = [tuple(r) for r in rows]
        return headers, tuple_rows

    def list_games(self) -> Tuple[List[str], List[Tuple[Any, ...]]]:
        """Retrieve a summary list of games to help users pick a game_id."""
        sql = """
        SELECT game_id, title, genre, status
        FROM Games
        ORDER BY game_id ASC;
        """
        return self.execute_query(sql)

    # ------------------------------------------------------------------------
    # Demo Query 1: Active Game Tasks & Cross-Functional Staffing Breakdown
    # ------------------------------------------------------------------------
    def get_game_active_tasks_and_staff(
        self, game_id: int, excluded_status: str = "Completed"
    ) -> Tuple[str, Tuple[Any, ...], List[str], List[Tuple[Any, ...]]]:
        sql = """SELECT
    G.title AS game_title, F.feature_name,
    TK.task_id, TK.task_name, TK.status AS task_status,
    TK.priority, TK.due_date, E.name AS assigned_staff,
    GE.role AS project_role, TM.department
FROM Tasks TK
JOIN Features F ON TK.feature_id = F.feature_id
JOIN Games G ON F.game_id = G.game_id
JOIN GamesEmployees GE ON G.game_id = GE.game_id
JOIN Employees E ON GE.employee_id = E.employee_id
LEFT JOIN Teams TM ON E.team_id = TM.team_id
WHERE G.game_id = ? AND TK.status != ?
ORDER BY TK.due_date ASC, TK.priority DESC;"""
        params = (game_id, excluded_status)
        headers, rows = self.execute_query(sql, params)
        return sql, params, headers, rows

    # ------------------------------------------------------------------------
    # Demo Query 2: Department Open Task Workload & Bottleneck Aggregation
    # ------------------------------------------------------------------------
    def get_department_task_workload(
        self, statuses: List[str], min_open_tasks: int = 1
    ) -> Tuple[str, Tuple[Any, ...], List[str], List[Tuple[Any, ...]]]:
        placeholders = ", ".join(["?"] * len(statuses))
        sql = f"""SELECT
    G.title AS game_title, TM.department,
    TK.status AS task_status,
    COUNT(DISTINCT TK.task_id) AS open_task_count,
    MIN(TK.due_date) AS earliest_due_date
FROM Tasks TK
JOIN Features F ON TK.feature_id = F.feature_id
JOIN Games G ON F.game_id = G.game_id
JOIN GamesEmployees GE ON G.game_id = GE.game_id
JOIN Employees E ON GE.employee_id = E.employee_id
JOIN Teams TM ON E.team_id = TM.team_id
WHERE TK.status IN ({placeholders})
GROUP BY G.game_id, G.title, TM.department, TK.status
HAVING COUNT(DISTINCT TK.task_id) >= ?
ORDER BY open_task_count DESC, earliest_due_date ASC;"""
        params = tuple(statuses) + (min_open_tasks,)
        headers, rows = self.execute_query(sql, params)
        return sql, params, headers, rows

    # ------------------------------------------------------------------------
    # Demo Query 3: Studio Production Dashboard KPI View Filter
    # ------------------------------------------------------------------------
    def get_production_dashboard_by_status(
        self, production_statuses: List[str]
    ) -> Tuple[str, Tuple[Any, ...], List[str], List[Tuple[Any, ...]]]:
        placeholders = ", ".join(["?"] * len(production_statuses))
        sql = f"""SELECT
    game_id, game_title, genre,
    production_status, assigned_staff_count,
    total_features, total_tasks,
    target_platforms, first_platform_launch
FROM View_StudioProductionDashboard
WHERE production_status IN (
    {placeholders}
)
ORDER BY first_platform_launch ASC;"""
        params = tuple(production_statuses)
        headers, rows = self.execute_query(sql, params)
        return sql, params, headers, rows

    # ------------------------------------------------------------------------
    # Additional Interactive Query 4: High-Priority Feature & Task Search
    # ------------------------------------------------------------------------
    def search_tasks_by_priority_and_status(
        self, min_priority: int, status_filter: str
    ) -> Tuple[str, Tuple[Any, ...], List[str], List[Tuple[Any, ...]]]:
        sql = """SELECT
    TK.task_id, G.title AS game_title, F.feature_name,
    TK.task_name, TK.status, TK.priority, TK.due_date
FROM Tasks TK
JOIN Features F ON TK.feature_id = F.feature_id
JOIN Games G ON F.game_id = G.game_id
WHERE TK.priority >= ? AND TK.status LIKE ?
ORDER BY TK.priority DESC, TK.due_date ASC;"""
        params = (min_priority, status_filter)
        headers, rows = self.execute_query(sql, params)
        return sql, params, headers, rows

    # ------------------------------------------------------------------------
    # Additional Interactive Query 5: Game Release & Platform Launch Timeline
    # ------------------------------------------------------------------------
    def get_game_milestone_timeline(
        self, game_id: int
    ) -> Tuple[str, Tuple[Any, ...], List[str], List[Tuple[Any, ...]]]:
        sql = """SELECT
    G.title AS game_title,
    'VERSION BUILD: ' || R.version AS milestone_event,
    R.release_date AS event_date,
    R.status AS milestone_status
FROM Releases R
JOIN Games G ON R.game_id = G.game_id
WHERE G.game_id = ?
UNION ALL
SELECT
    G.title AS game_title,
    'PLATFORM LAUNCH: ' || P.name AS milestone_event,
    GP.release_date AS event_date,
    G.status AS milestone_status
FROM GamePlatforms GP
JOIN Games G ON GP.game_id = G.game_id
JOIN Platforms P ON GP.platform_id = P.platform_id
WHERE G.game_id = ?
ORDER BY event_date ASC;"""
        params = (game_id, game_id)
        headers, rows = self.execute_query(sql, params)
        return sql, params, headers, rows


# ============================================================================
# FLASK BLUEPRINT (NON-INVASIVE INTEGRATION INTO PARTNER FLASK APP)
# ============================================================================
try:
    from flask import Blueprint, render_template, request

    demo_bp = Blueprint("demo_bp", __name__)

    @demo_bp.route("/demo-queries", methods=["GET", "POST"])
    def demo_queries():
        db = VDGDatabaseLayer(DEFAULT_DB_PATH)
        try:
            _, game_rows = db.list_games()
            games = [
                {"id": r[0], "title": r[1], "genre": r[2], "status": r[3]}
                for r in game_rows
            ]

            selected_op = request.values.get("operation", "1")

            # Demo Query 1 parameters
            q1_game_id = int(request.values.get("q1_game_id", 1))
            q1_excluded_status = request.values.get("q1_excluded_status", "Completed")

            # Demo Query 2 parameters
            if request.values.get("operation") == "2":
                q2_statuses = request.values.getlist("q2_statuses")
                if not q2_statuses:
                    raw_csv = request.values.get("q2_statuses_csv", "")
                    q2_statuses = [s.strip() for s in raw_csv.split(",") if s.strip()]
                if not q2_statuses:
                    q2_statuses = ["In Progress", "Blocked", "In Review"]
            else:
                q2_statuses = ["In Progress", "Blocked", "In Review"]
            q2_min_tasks = int(request.values.get("q2_min_tasks", 1))

            # Demo Query 3 parameters
            if request.values.get("operation") == "3":
                q3_statuses = request.values.getlist("q3_statuses")
                if not q3_statuses:
                    raw_csv = request.values.get("q3_statuses_csv", "")
                    q3_statuses = [s.strip() for s in raw_csv.split(",") if s.strip()]
                if not q3_statuses:
                    q3_statuses = ["In Development", "Alpha", "Beta"]
            else:
                q3_statuses = ["In Development", "Alpha", "Beta"]

            # Operation 4 parameters
            q4_min_priority = int(request.values.get("q4_min_priority", 4))
            q4_status_pattern = request.values.get("q4_status_pattern", "%")

            # Operation 5 parameters
            q5_game_id = int(request.values.get("q5_game_id", 1))

            if selected_op == "1":
                op_title = f"Demo Query 1: Active Game Tasks & Staffing Breakdown (Game ID={q1_game_id}, Status != '{q1_excluded_status}')"
                sql, params, headers, rows = db.get_game_active_tasks_and_staff(
                    q1_game_id, q1_excluded_status
                )
            elif selected_op == "2":
                op_title = f"Demo Query 2: Department Open Task Workload (Statuses={q2_statuses}, HAVING >= {q2_min_tasks})"
                sql, params, headers, rows = db.get_department_task_workload(
                    q2_statuses, q2_min_tasks
                )
            elif selected_op == "3":
                op_title = f"Demo Query 3: Studio Production Dashboard KPI View (Statuses={q3_statuses})"
                sql, params, headers, rows = db.get_production_dashboard_by_status(
                    q3_statuses
                )
            elif selected_op == "4":
                op_title = f"Operation 4: Search Tasks by Priority >= {q4_min_priority} & Status LIKE '{q4_status_pattern}'"
                sql, params, headers, rows = db.search_tasks_by_priority_and_status(
                    q4_min_priority, q4_status_pattern
                )
            elif selected_op == "5":
                op_title = f"Operation 5: Unified Version & Platform Launch Timeline (Game ID={q5_game_id})"
                sql, params, headers, rows = db.get_game_milestone_timeline(q5_game_id)
            else:
                selected_op = "1"
                op_title = f"Demo Query 1: Active Game Tasks & Staffing Breakdown (Game ID={q1_game_id}, Status != '{q1_excluded_status}')"
                sql, params, headers, rows = db.get_game_active_tasks_and_staff(
                    q1_game_id, q1_excluded_status
                )

            return render_template(
                "demo_queries.html",
                games=games,
                task_status_options=TASK_STATUS_OPTIONS,
                production_status_options=PRODUCTION_STATUS_OPTIONS,
                selected_op=selected_op,
                q1_game_id=q1_game_id,
                q1_excluded_status=q1_excluded_status,
                q2_statuses=q2_statuses,
                q2_min_tasks=q2_min_tasks,
                q3_statuses=q3_statuses,
                q4_min_priority=q4_min_priority,
                q4_status_pattern=q4_status_pattern,
                q5_game_id=q5_game_id,
                op_title=op_title,
                sql=sql,
                params=params,
                headers=headers,
                rows=rows,
            )
        finally:
            db.close()

except ImportError:
    demo_bp = None


# ============================================================================
# CLI PRESENTATION LAYER & FORMATTING UTILITIES
# ============================================================================
def format_table(headers: List[str], rows: List[Tuple[Any, ...]]) -> str:
    """Format query results into an aligned ASCII table."""
    if not headers:
        return "(No columns returned)"

    str_rows = [
        ["" if cell is None else str(cell) for cell in row]
        for row in rows
    ]
    col_widths = [len(h) for h in headers]
    for row in str_rows:
        for i, val in enumerate(row):
            if len(val) > col_widths[i]:
                col_widths[i] = len(val)

    border = "+-" + "-+-".join("-" * w for w in col_widths) + "-+"
    header_line = "| " + " | ".join(h.ljust(col_widths[i]) for i, h in enumerate(headers)) + " |"

    lines = [border, header_line, border]
    if not str_rows:
        empty_msg = "(0 rows returned)"
        total_inner = sum(col_widths) + 3 * (len(col_widths) - 1)
        lines.append("| " + empty_msg.ljust(total_inner) + " |")
    else:
        for row in str_rows:
            line = (
                "| "
                + " | ".join(
                    val.rjust(col_widths[i])
                    if isinstance(rows[0][i], (int, float))
                    else val.ljust(col_widths[i])
                    for i, val in enumerate(row)
                )
                + " |"
            )
            lines.append(line)
    lines.append(border)
    lines.append(f"Total Rows: {len(str_rows)}")
    return "\n".join(lines)


def display_execution_result(
    title: str,
    sql: str,
    params: Sequence[Any],
    headers: List[str],
    rows: List[Tuple[Any, ...]],
) -> None:
    """Display the parameterized SQL statement, bound parameters, and result table."""
    print("\n" + "=" * 100)
    print(f"OPERATION: {title}")
    print("-" * 100)
    print("PARAMETERIZED SQL:")
    print(sql)
    print("-" * 100)
    print(f"BOUND PARAMETERS: {tuple(params)}")
    print("=" * 100)
    print(format_table(headers, rows))
    print("=" * 100)


def prompt_with_default(prompt_text: str, default_value: str) -> str:
    """Prompt the user for input and return default_value if Enter is pressed."""
    try:
        raw = input(f"{prompt_text} [default: {default_value}]: ").strip()
    except EOFError:
        raw = ""
    return raw if raw else default_value


def run_demo_query_1(db: VDGDatabaseLayer, use_defaults: bool = False) -> None:
    print("\n--- [Demo Query 1] Active Game Task & Staffing Breakdown ---")
    if not use_defaults:
        g_headers, g_rows = db.list_games()
        print("\nAvailable Games in Studio Catalog:")
        print(format_table(g_headers, g_rows))
        game_id_str = prompt_with_default("Enter Game ID", "1")
        try:
            game_id = int(game_id_str)
        except ValueError:
            print("Invalid integer; falling back to default Game ID = 1.")
            game_id = 1
        excluded_status = prompt_with_default(
            "Enter Task Status to exclude (To Do / In Progress / In Review / Blocked / Completed)",
            "Completed",
        )
    else:
        game_id = 1
        excluded_status = "Completed"

    sql, params, headers, rows = db.get_game_active_tasks_and_staff(
        game_id, excluded_status
    )
    display_execution_result(
        f"Demo Query 1: Tasks & Assigned Staff for Game ID={game_id} (Status != '{excluded_status}')",
        sql,
        params,
        headers,
        rows,
    )


def run_demo_query_2(db: VDGDatabaseLayer, use_defaults: bool = False) -> None:
    print("\n--- [Demo Query 2] Department Open Task Workload & Bottleneck Summary ---")
    default_statuses = "In Progress, Blocked, In Review"
    if not use_defaults:
        print("Valid Task Statuses: To Do, In Progress, In Review, Blocked, Completed")
        raw_statuses = prompt_with_default(
            "Enter comma-separated Task Statuses", default_statuses
        )
        statuses = [s.strip() for s in raw_statuses.split(",") if s.strip()]
        if not statuses:
            statuses = ["In Progress", "Blocked", "In Review"]

        min_count_str = prompt_with_default(
            "Enter minimum open task count (HAVING COUNT >= N)", "1"
        )
        try:
            min_count = int(min_count_str)
        except ValueError:
            print("Invalid integer; falling back to default min_open_tasks = 1.")
            min_count = 1
    else:
        statuses = ["In Progress", "Blocked", "In Review"]
        min_count = 1

    sql, params, headers, rows = db.get_department_task_workload(statuses, min_count)
    display_execution_result(
        f"Demo Query 2: Department Task Workload for Statuses={statuses} (HAVING >= {min_count})",
        sql,
        params,
        headers,
        rows,
    )


def run_demo_query_3(db: VDGDatabaseLayer, use_defaults: bool = False) -> None:
    print("\n--- [Demo Query 3] Studio Production Dashboard KPI View ---")
    default_statuses = "In Development, Alpha, Beta"
    if not use_defaults:
        print(
            "Valid Production Statuses: Pre-Production, In Development, Alpha, Beta, Released, Cancelled"
        )
        raw_statuses = prompt_with_default(
            "Enter comma-separated Game Production Statuses", default_statuses
        )
        statuses = [s.strip() for s in raw_statuses.split(",") if s.strip()]
        if not statuses:
            statuses = ["In Development", "Alpha", "Beta"]
    else:
        statuses = ["In Development", "Alpha", "Beta"]

    sql, params, headers, rows = db.get_production_dashboard_by_status(statuses)
    display_execution_result(
        f"Demo Query 3: Studio Production Dashboard for Statuses={statuses}",
        sql,
        params,
        headers,
        rows,
    )


def run_query_4(db: VDGDatabaseLayer) -> None:
    print("\n--- [Operation 4] Search Tasks by Minimum Priority & Status Pattern ---")
    min_prio_str = prompt_with_default("Enter Minimum Task Priority (1-5)", "4")
    try:
        min_prio = int(min_prio_str)
    except ValueError:
        min_prio = 4
    status_pattern = prompt_with_default(
        "Enter Task Status filter (or '%' for all statuses)", "%"
    )
    sql, params, headers, rows = db.search_tasks_by_priority_and_status(
        min_prio, status_pattern
    )
    display_execution_result(
        f"Operation 4: Tasks with Priority >= {min_prio} and Status LIKE '{status_pattern}'",
        sql,
        params,
        headers,
        rows,
    )


def run_query_5(db: VDGDatabaseLayer) -> None:
    print("\n--- [Operation 5] Game Release & Platform Launch Timeline ---")
    g_headers, g_rows = db.list_games()
    print("\nAvailable Games in Studio Catalog:")
    print(format_table(g_headers, g_rows))
    game_id_str = prompt_with_default("Enter Game ID", "1")
    try:
        game_id = int(game_id_str)
    except ValueError:
        game_id = 1
    sql, params, headers, rows = db.get_game_milestone_timeline(game_id)
    display_execution_result(
        f"Operation 5: Unified Milestone Timeline for Game ID={game_id}",
        sql,
        params,
        headers,
        rows,
    )


def print_menu() -> None:
    print("\n" + "=" * 78)
    print("   VDG MANAGER: VIDEO GAME DEVELOPMENT STUDIO MANAGEMENT SYSTEM (CLI)")
    print("   Connected Database: Checkpoint2-dbase.sqlite3")
    print("=" * 78)
    print("  [1] Demo Query 1: Active Game Tasks & Cross-Functional Staffing Breakdown")
    print("      (Parameterized by: game_id, excluded task_status)")
    print("  [2] Demo Query 2: Department Open Task Workload & Bottleneck Aggregation")
    print("      (Parameterized by: task_status list, HAVING min_open_tasks)")
    print("  [3] Demo Query 3: Studio Production Dashboard KPI View Filter")
    print("      (Parameterized by: production_status list on View_StudioProductionDashboard)")
    print("-" * 78)
    print("  [4] Search Tasks by Minimum Priority & Status Pattern")
    print("  [5] View Unified Game Version & Hardware Platform Launch Timeline")
    print("  [6] Run All 3 Demo Queries Sequentially (Quick Demo Showcase)")
    print("  [0] Exit Application")
    print("=" * 78)


def main() -> None:
    db = VDGDatabaseLayer(DEFAULT_DB_PATH)
    try:
        if "--demo" in sys.argv:
            run_demo_query_1(db, use_defaults=True)
            run_demo_query_2(db, use_defaults=True)
            run_demo_query_3(db, use_defaults=True)
            return

        while True:
            print_menu()
            try:
                choice = input("Select an operation (0-6): ").strip()
            except EOFError:
                print("\nExiting VDG Manager CLI.")
                break

            if choice == "1":
                run_demo_query_1(db)
            elif choice == "2":
                run_demo_query_2(db)
            elif choice == "3":
                run_demo_query_3(db)
            elif choice == "4":
                run_query_4(db)
            elif choice == "5":
                run_query_5(db)
            elif choice == "6":
                run_demo_query_1(db, use_defaults=True)
                run_demo_query_2(db, use_defaults=True)
                run_demo_query_3(db, use_defaults=True)
            elif choice in ("0", "q", "Q", "exit"):
                print("Closing database connection. Goodbye!")
                break
            else:
                print(f"Invalid selection '{choice}'. Please enter a number from 0 to 6.")
    finally:
        db.close()


if __name__ == "__main__":
    main()
