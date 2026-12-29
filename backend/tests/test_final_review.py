"""Regression tests for the final-review startup and administrator bootstrap."""

import importlib
import importlib.util
import types
import runpy
import sqlite3
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

from werkzeug.security import check_password_hash
from backend.scripts.create_admin import create_first_admin

try:
    fixture = importlib.import_module("test_quiz_statistics")
except ModuleNotFoundError:
    fixture = importlib.import_module("backend.tests.test_quiz_statistics")


class StartupTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        fixture.QuizStatisticsTests.setUpClass()
        cls.backend = fixture.QuizStatisticsTests.backend

    def setUp(self):
        fixture.QuizStatisticsTests.setUp(self)

    def tearDown(self):
        fixture.QuizStatisticsTests.tearDown(self)

    def login(self, role):
        fixture.QuizStatisticsTests.login(self, role)

    def test_root_health_does_not_require_database(self):
        with patch.object(self.backend.mysql, "connection", None):
            response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json["status"], "success")

    def test_api_health_reports_database_connection(self):
        response = self.client.get("/api/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, {"status": "ready", "database": "connected"})

    def test_api_health_returns_503_without_leaking_error(self):
        connection = Mock()
        connection.cursor.side_effect = RuntimeError("sensitive DB failure")
        with patch.object(self.backend.mysql, "connection", connection):
            response = self.client.get("/api/health")
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.json, {"status": "unavailable", "database": "unavailable"})
        self.assertNotIn("sensitive", response.get_data(as_text=True))

    def test_root_entry_point_invokes_real_backend_main(self):
        root = Path(__file__).resolve().parents[2]
        launcher = Mock()
        with patch.dict("sys.modules", {"backend.app": launcher}):
            runpy.run_path(str(root / "app.py"), run_name="__main__")
        launcher.main.assert_called_once_with()

    def test_production_requires_secure_cookies_even_with_development_env(self):
        fake_mysql = types.ModuleType("flask_mysqldb")
        fake_mysql.MySQL = lambda app: types.SimpleNamespace(connection=None)
        fake_dotenv = types.ModuleType("dotenv")
        fake_dotenv.load_dotenv = lambda *args, **kwargs: None
        root = Path(__file__).resolve().parents[2]
        spec = importlib.util.spec_from_file_location("siksha_production_config_test", root / "backend" / "app.py")
        module = importlib.util.module_from_spec(spec)
        with patch.dict("sys.modules", {"flask_mysqldb": fake_mysql, "dotenv": fake_dotenv}), \
             patch.dict("os.environ", {
                 "APP_ENV": "production", "SECRET_KEY": "test-only-production-secret",
                 "SESSION_COOKIE_SECURE": "false"
             }):
            spec.loader.exec_module(module)
        self.assertTrue(module.app.config["SESSION_COOKIE_SECURE"])

    def test_production_never_enables_flask_debug(self):
        with patch.object(self.backend, "is_production", True), \
             patch.dict("os.environ", {"FLASK_DEBUG": "true"}), \
             patch.object(self.backend.app, "run") as run:
            self.backend.main()
        self.assertFalse(run.call_args.kwargs["debug"])


class FirstAdminTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.row_factory = sqlite3.Row
        self.db.execute("""CREATE TABLE users (
            id INTEGER PRIMARY KEY, username TEXT, email TEXT UNIQUE,
            password TEXT, role TEXT, must_change_password INTEGER, is_active INTEGER
        )""")
        self.cursor = fixture.CursorAdapter(self.db)

    def tearDown(self):
        self.cursor.close()
        self.db.close()

    def test_bootstrap_hashes_password_and_normalizes_email(self):
        create_first_admin(self.cursor, "  School Admin ", " ADMIN@EXAMPLE.TEST ", "ValidPassword123")
        row = self.db.execute("SELECT * FROM users").fetchone()
        self.assertEqual(row["email"], "admin@example.test")
        self.assertEqual(row["username"], "School Admin")
        self.assertEqual(row["role"], "admin")
        self.assertEqual(row["is_active"], 1)
        self.assertEqual(row["must_change_password"], 0)
        self.assertNotEqual(row["password"], "ValidPassword123")
        self.assertTrue(check_password_hash(row["password"], "ValidPassword123"))

    def test_existing_admin_is_not_overwritten_or_duplicated(self):
        create_first_admin(self.cursor, "First", "first@example.test", "ValidPassword123")
        with self.assertRaises(ValueError):
            create_first_admin(self.cursor, "Second", "second@example.test", "ValidPassword123")
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM users").fetchone()[0], 1)

    def test_duplicate_email_does_not_change_student_account(self):
        self.db.execute("INSERT INTO users (username,email,role) VALUES ('Student','user@example.test','student')")
        with self.assertRaises(ValueError):
            create_first_admin(self.cursor, "Admin", "user@example.test", "ValidPassword123")
        self.assertEqual(self.db.execute("SELECT role FROM users").fetchone()[0], "student")

    def test_invalid_inputs_create_no_account(self):
        for name, email, password in [
            ("", "admin@example.test", "ValidPassword123"),
            ("Admin", "invalid-email", "ValidPassword123"),
            ("Admin", "admin@example.test", "short"),
            ("Admin", "admin@example.test", "        "),
        ]:
            with self.subTest(name=name, email=email):
                with self.assertRaises(ValueError):
                    create_first_admin(self.cursor, name, email, password)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM users").fetchone()[0], 0)
