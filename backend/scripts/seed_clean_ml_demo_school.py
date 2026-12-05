"""Seed a clean Siksha Sarathi demo school with enough historical evidence
to exercise the production ML readiness/training pipeline.

IMPORTANT:
- Run only against a FRESH development database created from backend/setup_db.sql.
- The script refuses to run when the users table is non-empty.
- Seeded student/academic records are synthetic DEMO data, not real school evidence.
"""

from __future__ import annotations

import getpass
import json
import os
from datetime import datetime, timedelta
from pathlib import Path

import MySQLdb
import MySQLdb.cursors
from dotenv import load_dotenv
from werkzeug.security import generate_password_hash


ACADEMIC_YEAR = "2083/84"
CLASS_NAME = "Grade 10 - A"
GRADE = "10"
SECTION = "A"

TEACHERS = [
    ("Suman Adhikari", "suman.adhikari@siksha.demo", "Science", "SCI"),
    ("Prakash Karki", "prakash.karki@siksha.demo", "Mathematics", "MATH"),
    ("Nirmala Bista", "nirmala.bista@siksha.demo", "English", "ENG"),
    ("Ramesh Khadka", "ramesh.khadka@siksha.demo", "Nepali", "NEP"),
    ("Sabina Thapa", "sabina.thapa@siksha.demo", "Social Studies", "SOC"),
]

STUDENTS = [
    "Aarav Karki",
    "Aayush Bhandari",
    "Abhishek Thapa",
    "Anish Rawal",
    "Ashish Bohara",
    "Bikash Khatri",
    "Bishal Saud",
    "Deepak Bista",
    "Dipesh Kunwar",
    "Gaurav Khadka",
    "Kiran Chand",
    "Krishna Joshi",
    "Manish Rokaya",
    "Nabin Budha",
    "Nirajan Shahi",
    "Prabin Karki",
    "Prakash Bhandari",
    "Rajendra Thapa",
    "Ritesh Bista",
    "Roshan Rawal",
    "Sagar Bohara",
    "Samir Khatri",
    "Sandesh Saud",
    "Sanjay Kunwar",
    "Santosh Khadka",
    "Sujal Chand",
    "Suman Joshi",
    "Suraj Rokaya",
    "Ujjwal Shahi",
    "Yubraj Budha",
]

PAPER_SCHEDULE = [
    ("Unit Test 1", "unit_test", datetime(2026, 5, 15, 10, 0, 0), "First Term"),
    ("Unit Test 2", "unit_test", datetime(2026, 6, 15, 10, 0, 0), "First Term"),
    ("Mid Term", "mid_term", datetime(2026, 7, 15, 10, 0, 0), "Mid Term"),
    ("Unit Test 3", "unit_test", datetime(2026, 8, 15, 10, 0, 0), "Second Term"),
]

ATTENDANCE_MONTHS = [
    datetime(2026, 4, 1),
    datetime(2026, 5, 1),
    datetime(2026, 6, 1),
    datetime(2026, 7, 1),
]


def repo_root() -> Path:
    candidates = [Path.cwd().resolve(), *Path(__file__).resolve().parents]
    for candidate in candidates:
        if (candidate / "backend" / "setup_db.sql").exists():
            return candidate
    raise RuntimeError(
        "Run this script from the Siksha-Sarathi repository root "
        "or copy it to backend/scripts/ first."
    )


def connect():
    root = repo_root()
    load_dotenv(root / ".env")
    return MySQLdb.connect(
        host=os.getenv("MYSQL_HOST", "localhost"),
        user=os.getenv("MYSQL_USER", "siksha_user"),
        passwd=os.getenv("MYSQL_PASSWORD", ""),
        db=os.getenv("MYSQL_DB", "siksha_sarathi"),
        charset="utf8mb4",
        cursorclass=MySQLdb.cursors.DictCursor,
    )


def build_questions():
    topics = ["Force", "Energy", "Electricity", "Light", "Environment"]
    questions = []
    for i in range(20):
        questions.append(
            {
                "question": f"Demo Science Question {i + 1}",
                "options": ["A", "B", "C", "D"],
                "answer": "A",
                "topic": topics[i % len(topics)],
                "difficulty": "medium",
            }
        )
    return questions


def student_ability(index: int) -> int:
    # Deterministic spread from lower-performing to high-performing learners.
    return 47 + ((index * 7) % 43)  # 47..89


def paper_mark(index: int, exam_number: int) -> int:
    ability = student_ability(index)
    student_pattern = (index % 5) - 2
    progress = exam_number * 2
    return max(35, min(96, ability + student_pattern + progress))


def quiz_score(index: int) -> int:
    ability = student_ability(index)
    return max(7, min(19, round(ability / 5)))


def present_days(index: int, month_number: int) -> int:
    ability = student_ability(index)
    base = 14 + round((ability - 47) / 8)
    variation = ((index + month_number) % 3) - 1
    return max(12, min(20, base + variation))


def ensure_empty(cur):
    cur.execute("SELECT COUNT(*) AS total FROM users")
    total = int(cur.fetchone()["total"] or 0)
    if total:
        raise RuntimeError(
            f"Refusing to seed: users table already contains {total} row(s). "
            "Create a fresh development database first."
        )


def main():
    print("Siksha Sarathi clean ML demo seed")
    print("This creates synthetic DEMO accounts and academic evidence.")
    print()

    admin_email = input("Admin email [admin@siksha.com]: ").strip() or "admin@siksha.com"
    admin_password = getpass.getpass("Admin password: ").strip()
    temp_password = getpass.getpass(
        "Temporary password for demo teachers/students [Demo@12345]: "
    ).strip() or "Demo@12345"

    if len(admin_password) < 8:
        raise RuntimeError("Admin password must be at least 8 characters.")
    if len(temp_password) < 8:
        raise RuntimeError("Temporary password must be at least 8 characters.")

    connection = connect()
    try:
        with connection.cursor() as cur:
            ensure_empty(cur)

            # 1. Admin
            cur.execute(
                """INSERT INTO users
                   (username, email, password, role, must_change_password, is_active)
                   VALUES (%s, %s, %s, 'admin', FALSE, TRUE)""",
                ("School Admin", admin_email.lower(), generate_password_hash(admin_password)),
            )
            admin_user_id = cur.lastrowid

            # 2. Class
            cur.execute(
                """INSERT INTO classes (name, grade, section)
                   VALUES (%s, %s, %s)""",
                (CLASS_NAME, GRADE, SECTION),
            )
            class_id = cur.lastrowid

            # 3. Subjects + teachers
            subject_ids = {}
            teacher_ids = {}
            for teacher_name, teacher_email, subject_name, subject_code in TEACHERS:
                cur.execute(
                    """INSERT INTO subjects (name, code)
                       VALUES (%s, %s)""",
                    (subject_name, subject_code),
                )
                subject_id = cur.lastrowid
                subject_ids[subject_name] = subject_id

                cur.execute(
                    """INSERT INTO users
                       (username, email, password, role, must_change_password, is_active)
                       VALUES (%s, %s, %s, 'teacher', TRUE, TRUE)""",
                    (
                        teacher_name,
                        teacher_email,
                        generate_password_hash(temp_password),
                    ),
                )
                teacher_id = cur.lastrowid
                teacher_ids[subject_name] = teacher_id

                cur.execute(
                    """INSERT INTO teacher_class_subjects
                       (teacher_user_id, class_id, subject_id)
                       VALUES (%s, %s, %s)""",
                    (teacher_id, class_id, subject_id),
                )

            science_teacher_id = teacher_ids["Science"]

            cur.execute(
                """INSERT INTO class_teacher_assignments
                   (teacher_user_id, class_id, academic_year, started_at)
                   VALUES (%s, %s, %s, %s)""",
                (
                    science_teacher_id,
                    class_id,
                    ACADEMIC_YEAR,
                    datetime(2026, 4, 1, 8, 0, 0),
                ),
            )

            # 4. Students + current enrollment
            student_ids = []
            enrollment_start = datetime(2026, 4, 1, 8, 0, 0)
            for index, full_name in enumerate(STUDENTS, start=1):
                email = f"stu10a{index:03d}@siksha.demo"
                cur.execute(
                    """INSERT INTO users
                       (username, email, password, role, must_change_password, is_active)
                       VALUES (%s, %s, %s, 'student', TRUE, TRUE)""",
                    (
                        full_name,
                        email,
                        generate_password_hash(temp_password),
                    ),
                )
                user_id = cur.lastrowid

                cur.execute(
                    """INSERT INTO students (user_id, full_name, grade)
                       VALUES (%s, %s, %s)""",
                    (user_id, full_name, GRADE),
                )
                student_id = cur.lastrowid
                student_ids.append(student_id)

                cur.execute(
                    """INSERT INTO student_class_enrollments
                       (student_id, class_id, academic_year, started_at)
                       VALUES (%s, %s, %s, %s)""",
                    (student_id, class_id, ACADEMIC_YEAR, enrollment_start),
                )

            # 5. A prior Science quiz before the first paper target.
            quiz_created = datetime(2026, 4, 15, 9, 0, 0)
            quiz_start = datetime(2026, 4, 20, 10, 0, 0)
            quiz_end = datetime(2026, 4, 20, 10, 45, 0)
            cur.execute(
                """INSERT INTO quizzes
                   (title, subject, questions, created_by, is_published,
                    requires_session, created_at)
                   VALUES (%s, %s, %s, %s, TRUE, TRUE, %s)""",
                (
                    "Science Baseline Quiz",
                    "Science",
                    json.dumps(build_questions()),
                    science_teacher_id,
                    quiz_created,
                ),
            )
            quiz_id = cur.lastrowid

            cur.execute(
                """INSERT INTO quiz_sessions
                   (quiz_id, class_id, created_by, access_code_hash,
                    starts_at, ends_at, is_closed, created_at)
                   VALUES (%s, %s, %s, %s, %s, %s, TRUE, %s)""",
                (
                    quiz_id,
                    class_id,
                    science_teacher_id,
                    generate_password_hash("SCI10A"),
                    quiz_start,
                    quiz_end,
                    quiz_created,
                ),
            )
            quiz_session_id = cur.lastrowid

            topics = ["Force", "Energy", "Electricity", "Light", "Environment"]
            for index, student_id in enumerate(student_ids, start=1):
                score = quiz_score(index)
                result_time = quiz_start + timedelta(minutes=30)
                cur.execute(
                    """INSERT INTO quiz_results
                       (student_id, quiz_id, score, total_questions,
                        quiz_session_id, created_at)
                       VALUES (%s, %s, %s, 20, %s, %s)""",
                    (student_id, quiz_id, score, quiz_session_id, result_time),
                )
                quiz_result_id = cur.lastrowid

                for q_index in range(20):
                    correct = q_index < score
                    cur.execute(
                        """INSERT INTO quiz_answer_results
                           (quiz_result_id, question_index, question_text, topic,
                            difficulty, curriculum_code, cognitive_level,
                            selected_answer, correct_answer, is_correct,
                            is_skipped, created_at)
                           VALUES (%s, %s, %s, %s, 'medium', 'GRADE10-SCI',
                                   'understanding', %s, 'A', %s, FALSE, %s)""",
                        (
                            quiz_result_id,
                            q_index,
                            f"Demo Science Question {q_index + 1}",
                            topics[q_index % len(topics)],
                            "A" if correct else "B",
                            correct,
                            result_time,
                        ),
                    )

            # 6. Monthly attendance evidence.
            for month_number, month_start in enumerate(ATTENDANCE_MONTHS, start=1):
                record_time = (
                    datetime(month_start.year, month_start.month, 28, 16, 0, 0)
                    if month_start.month == 2
                    else datetime(month_start.year, month_start.month, 30, 16, 0, 0)
                )
                cur.execute(
                    """INSERT INTO monthly_attendance_summaries
                       (teacher_user_id, class_id, attendance_month,
                        total_school_days, created_at, updated_at)
                       VALUES (%s, %s, %s, 20, %s, %s)""",
                    (
                        science_teacher_id,
                        class_id,
                        month_start.date(),
                        record_time,
                        record_time,
                    ),
                )
                summary_id = cur.lastrowid

                for index, student_id in enumerate(student_ids, start=1):
                    cur.execute(
                        """INSERT INTO monthly_attendance_records
                           (summary_id, student_id, present_days, note,
                            created_at, updated_at)
                           VALUES (%s, %s, %s, '', %s, %s)""",
                        (
                            summary_id,
                            student_id,
                            present_days(index, month_number),
                            record_time,
                            record_time,
                        ),
                    )

            # 7. Four published Science paper assessments.
            for exam_number, (title, assessment_type, exam_time, term) in enumerate(
                PAPER_SCHEDULE, start=1
            ):
                assessment_created = exam_time - timedelta(days=7)
                score_recorded = exam_time + timedelta(days=1)

                cur.execute(
                    """INSERT INTO paper_assessments
                       (teacher_user_id, class_id, subject, title,
                        assessment_type, assessment_date, max_marks,
                        academic_year, term, is_published, created_at)
                       VALUES (%s, %s, 'Science', %s, %s, %s, 100,
                               %s, %s, TRUE, %s)""",
                    (
                        science_teacher_id,
                        class_id,
                        title,
                        assessment_type,
                        exam_time.date(),
                        ACADEMIC_YEAR,
                        term,
                        assessment_created,
                    ),
                )
                assessment_id = cur.lastrowid

                for index, student_id in enumerate(student_ids, start=1):
                    cur.execute(
                        """INSERT INTO paper_assessment_scores
                           (assessment_id, student_id, marks_obtained,
                            is_absent, remarks, created_at, updated_at)
                           VALUES (%s, %s, %s, FALSE, 'Demo seeded score',
                                   %s, %s)""",
                        (
                            assessment_id,
                            student_id,
                            paper_mark(index, exam_number),
                            score_recorded,
                            score_recorded,
                        ),
                    )

            connection.commit()

            cur.execute("SELECT COUNT(*) AS n FROM users")
            users = int(cur.fetchone()["n"])
            cur.execute("SELECT COUNT(*) AS n FROM students")
            students = int(cur.fetchone()["n"])
            cur.execute("SELECT COUNT(*) AS n FROM quiz_results")
            quiz_results = int(cur.fetchone()["n"])
            cur.execute("SELECT COUNT(*) AS n FROM paper_assessment_scores")
            paper_scores = int(cur.fetchone()["n"])
            cur.execute("SELECT COUNT(*) AS n FROM monthly_attendance_records")
            attendance_rows = int(cur.fetchone()["n"])

            print()
            print("Seed complete.")
            print(f"Admin user id: {admin_user_id}")
            print(f"Users: {users}")
            print(f"Students: {students}")
            print(f"Quiz attempts: {quiz_results}")
            print(f"Paper score rows: {paper_scores}")
            print(f"Attendance rows: {attendance_rows}")
            print()
            print("Expected ML target structure:")
            print("  30 students x 4 paper dates = 120 target snapshots")
            print("  Each student has earlier Science quiz evidence")
            print("  Later targets also have prior paper evidence")
            print()
            print("Next commands:")
            print("  python -m ai.ml.production.evaluate_local_training")
            print("  python -m ai.ml.production.train_local_model --dry-run")

    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


if __name__ == "__main__":
    main()
