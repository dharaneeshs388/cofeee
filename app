import sqlite3
from flask import Flask, render_template, jsonify

app = Flask(__name__)
DB_NAME = "coffee.db"

def get_db_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.row_factory = sqlite3.Row
    return conn

def init_db():
    conn = get_db_connection()
    conn.execute("""
        CREATE TABLE IF NOT EXISTS coffees (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            votes INTEGER NOT NULL DEFAULT 0
        )
    """)
    
    # Seed initial coffee items if the table is empty
    count = conn.execute("SELECT COUNT(*) FROM coffees").fetchone()[0]
    if count == 0:
        initial_coffees = [
            ("Ethiopian Yirgacheffe", "Floral aroma with bright citrus and berry notes.", 125),
            ("Sumatra Mandheling", "Full-bodied, earthy flavor with low acidity.", 150),
            ("Cold Brew Nitro", "Velvety smooth, rich coffee infused with nitrogen.", 120),
            ("Vanilla Latte", "Espresso with steamed milk and sweet vanilla.", 125),
            ("Mexican Chiapas", "Balanced roast with hints of chocolate and nuts.", 120),
            ("Classic Cold Brew", "Slow-steeped for 18 hours for a smooth finish.", 50)
        ]
        conn.executemany(
            "INSERT INTO coffees (name, description, votes) VALUES (?, ?, ?)",
            initial_coffees
        )
    conn.commit()
    conn.close()

@app.route("/")
def index():
    conn = get_db_connection()
    coffees = conn.execute("SELECT * FROM coffees").fetchall()
    conn.close()
    return render_template("index.html", coffees=coffees)

@app.route("/vote/<int:coffee_id>", methods=["POST"])
def vote(coffee_id):
    conn = get_db_connection()
    conn.execute("UPDATE coffees SET votes = votes + 1 WHERE id = ?", (coffee_id,))
    conn.commit()
    
    updated = conn.execute("SELECT votes FROM coffees WHERE id = ?", (coffee_id,)).fetchone()
    conn.close()
    
    if updated:
        return jsonify({"success": True, "votes": updated["votes"]})
    return jsonify({"success": False}), 404

if __name__ == "__main__":
    init_db()
    app.run(debug=True)
