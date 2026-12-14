from flask import Flask, render_template, request, redirect, url_for
import sqlite3
from pathlib import Path


app = Flask(__name__)

def get_db_connect():
    db_path = Path(__file__).with_name("database.db")
    conn = sqlite3.connect(db_path, timeout=10)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA busy_timeout = 10000")
    return conn


@app.route("/")

def home():
    return render_template("index.html")

@app.route("/projects")
def projects():
    conn = get_db_connect()

    projects = conn.execute("""
    SELECT Project.Title, Project.Genre,
    Project.Status, Studio.Name As StudioName
    FROM Project
    JOIN Studio ON Project.StudioID = Studio.StudioID


    """).fetchall()

    conn.close()

    return render_template("Projects.html", projects=projects)

@app.route("/studio")
def studios():
    conn = get_db_connect()

    studios = conn.execute("""
        SELECT *
        FROM Studio
        ORDER BY StudioID
    """).fetchall()

    total_studios = conn.execute("""
        SELECT COUNT(*)
        FROM Studio
    """).fetchone()[0]

    conn.close()

    return render_template(
        "studio.html",
        studios=studios,
        total_studios=total_studios
    )

@app.route("/studio/add", methods=["GET", "POST"])
def add_studio():
    error = None

    if request.method == "POST":
        name = request.form["Name"].strip()
        location = request.form["Location"].strip()
        founded_year = request.form["FoundedYear"]

        conn = get_db_connect()

        existing = conn.execute(
            "SELECT * FROM Studio WHERE Name = ?",
            (name,)
        ).fetchone()

        if existing:
            error = "A studio with this name already exists."
            conn.close()
        else:
            conn.execute(
                """
                INSERT INTO Studio (Name, Location, FoundedYear)
                VALUES (?, ?, ?)
                """,
                (name, location, founded_year if founded_year else None)
            )

            conn.commit()
            conn.close()

            return redirect(url_for("studios"))

    return render_template(
        "add-edit.html",
        entity_type="studio",
        action="Add",
        form_action=url_for("add_studio"),
        record=None,
        error=error
    )

@app.route("/studio/<int:studio_id>")
def view_studio(studio_id):
    conn = get_db_connect()

    studio = conn.execute("""
        SELECT *
        FROM Studio
        WHERE StudioID = ?
    """, (studio_id,)).fetchone()

    conn.close()

    if studio is None:
        return "Studio not found", 404

    return render_template(
        "details.html",
        entity_type="studio",
        record=studio,
        edit_url=url_for("edit_studio", studio_id=studio_id),
        back_url=url_for("studios")
    )

@app.route("/studio/edit/<int:studio_id>", methods=["GET", "POST"])
def edit_studio(studio_id):

    conn = get_db_connect()

    studio = conn.execute("""
        SELECT *
        FROM Studio
        WHERE StudioID = ?
    """, (studio_id,)).fetchone()

    if studio is None:
        conn.close()
        return "Studio not found", 404

    if request.method == "POST":

        name = request.form["Name"].strip()
        location = request.form["Location"].strip()
        founded_year = request.form["FoundedYear"]

        conn.execute("""
            UPDATE Studio
            SET Name = ?, Location = ?, FoundedYear = ?
            WHERE StudioID = ?
        """, (
            name,
            location,
            founded_year if founded_year else None,
            studio_id
        ))

        conn.commit()
        conn.close()

        return redirect(url_for("view_studio", studio_id=studio_id))

    conn.close()

    return render_template(
        "add-edit.html",
        entity_type="studio",
        action="Edit",
        form_action=url_for("edit_studio", studio_id=studio_id),
        record=studio
    )

@app.route("/studio/delete/<int:studio_id>", methods=["POST"])
def delete_studio(studio_id):
    conn = get_db_connect()

    try:
        conn.execute("""
            DELETE FROM Studio
            WHERE StudioID = ?
        """, (studio_id,))

        conn.commit()

    except sqlite3.IntegrityError:
        conn.rollback()
        conn.close()
        return "Cannot delete this studio because it is still being used by teams, employees, or projects.", 400

    conn.close()

    return redirect(url_for("studios"))



@app.route("/employees")
def employees():
    return render_template("Employees.html")






@app.route("/tasks")
def tasks():
    return render_template("Tasks.html")


@app.route("/bugs")
def bugs():
    return render_template("bugs.html")


@app.route("/platforms")
def platforms():
    return render_template("platforms.html")



from vdg_app import demo_bp
app.register_blueprint(demo_bp)

if __name__ == "__main__":
    app.run(debug=True)