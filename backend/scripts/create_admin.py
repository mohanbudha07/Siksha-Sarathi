"""Create the first administrator interactively without storing a default password.

Run from the repository root: python -m backend.scripts.create_admin
"""

from getpass import getpass
from pathlib import Path
import os

from dotenv import load_dotenv
from werkzeug.security import generate_password_hash


def create_first_admin(cursor, name, email, password):
    """Insert the first admin; refuse to overwrite any existing account."""
    name = name.strip()
    email = email.strip().lower()
    if not name or len(name) > 100:
        raise ValueError("Enter an administrator name of 1–100 characters.")
    if not email or len(email) > 100 or email.count("@") != 1 or not all(email.split("@")):
        raise ValueError("Enter a valid email address (up to 100 characters).")
    if len(password) < 8 or not password.strip():
        raise ValueError("Password must contain at least 8 characters.")
    cursor.execute("SELECT id FROM users WHERE role = 'admin' LIMIT 1")
    if cursor.fetchone():
        raise ValueError("An administrator already exists; manage accounts through the admin portal.")
    cursor.execute("SELECT id FROM users WHERE email = %s LIMIT 1", (email,))
    if cursor.fetchone():
        raise ValueError("This email already belongs to an account.")
    cursor.execute(
        """INSERT INTO users (username, email, password, role, must_change_password, is_active)
           VALUES (%s, %s, %s, 'admin', FALSE, TRUE)""",
        (name, email, generate_password_hash(password)),
    )


def main():
    import MySQLdb

    load_dotenv(Path(__file__).resolve().parents[2] / ".env")
    name = input("Administrator name: ")
    email = input("Administrator email: ")
    password = getpass("Choose a password (at least 8 characters): ")
    if password != getpass("Confirm password: "):
        raise SystemExit("Passwords do not match. Nothing was saved.")

    connection = MySQLdb.connect(
        host=os.getenv("MYSQL_HOST", "localhost"),
        user=os.getenv("MYSQL_USER", "siksha_user"),
        passwd=os.getenv("MYSQL_PASSWORD", ""),
        db=os.getenv("MYSQL_DB", "siksha_sarathi"),
        charset="utf8mb4",
    )
    try:
        with connection.cursor() as cursor:
            create_first_admin(cursor, name, email, password)
        connection.commit()
        print("Administrator created. Sign in at /admin/login.")
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


if __name__ == "__main__":
    main()
