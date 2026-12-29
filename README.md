# Siksha Sarathi

Siksha Sarathi is a school education support platform and final-year project.
It connects students, teachers, and administrators with learning resources,
assessment records, evidence-based learning guidance, and school management.

## Main features

- **Students:** dashboard; assigned learning materials; practice and timed lab
  quizzes; attempt history; attendance; notices and class/subject messages;
  personalized practice recommendations and support plans; AI study assistant.
- **Teachers:** class/subject dashboards; notes and attachments; question bank;
  quiz and lab-session management; paper assessments and marks; monthly
  attendance; scoped student analytics and intervention tracking; notices/chat.
- **Administrators:** account lifecycle, first-login passwords, class and subject
  setup, teaching assignments and enrollment history, attendance, notices/chat,
  CSV workflows, ML readiness and monitoring.
- **Machine learning:** grouped, repeatable external UCI research evaluation;
  a separate local next-assessment forecasting pipeline with readiness checks,
  temporal validation, candidate staging, versioned artifacts and monitoring.
  Without an approved compatible model, runtime forecasting reports unavailable
  rather than inventing a prediction. Practice recommendations use observed
  academic evidence independently of a forecast.

## Technology

React + Vite, React Router, Axios and Material UI; Python 3.12, Flask,
Flask-MySQLdb, MySQL 8, scikit-learn, pandas, and joblib. The optional online
study assistant uses Gemini; without an API key it uses a limited offline helper.

## Repository structure

```text
Siksha-Sarathi/
├── app.py                    # Repository-root Flask launcher
├── backend/
│   ├── app.py                # Flask application, auth and dashboard APIs
│   ├── routes/               # Feature-specific API blueprints
│   ├── setup_db.sql          # Complete schema for a fresh database
│   ├── migrations/           # Numbered upgrades for existing installations
│   ├── scripts/              # First administrator and demo-data tools
│   └── tests/                # Regression and integration tests
├── frontend/                 # React application and Vite configuration
├── ai/
│   ├── grounded_tutor.py     # Study assistant
│   └── ml/
│       ├── production/       # Local feature, readiness and model pipeline
│       ├── research/results/ # External research reports
│       ├── xapi/             # Optional external xAPI research
│       └── student-*.csv     # Bundled UCI research datasets
├── requirements.txt
└── .env.example
```

## Local setup (Linux / VS Code)

Run the following commands from the repository root unless indicated otherwise.
Use Python 3.12 and Node.js 22.12+ (or Node 24), with MySQL 8 installed and running.
The exact dependency versions are pinned in the requirements and npm lockfile.

### 1. Clone and install

```bash
git clone https://github.com/mohanbudha07/Siksha-Sarathi.git
cd Siksha-Sarathi
sudo apt install python3-dev python3-venv build-essential default-libmysqlclient-dev pkg-config
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

On Windows, activate the environment with `.venv\\Scripts\\activate` and install
the required native MySQL client/build dependencies if your Python version needs
them. On macOS, use the equivalent MySQL client and pkg-config packages.

### 2. Configure the backend

```bash
cp .env.example .env
python -c "import secrets; print(secrets.token_hex(32))"
```

Edit `.env` and paste the generated value into `SECRET_KEY`. Set
`MYSQL_HOST`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DB` to your local
database settings. Keep secrets private. The default database name is
`siksha_sarathi`. For the default frontend proxy use Flask port 5000.
Leave `GEMINI_API_KEY` blank to use the limited offline helper.

### 3. Database setup — fresh installation only

```bash
mysql -u root -p < backend/setup_db.sql
```

On machines using local socket authentication for MySQL root, use
`sudo mysql < backend/setup_db.sql` instead. If you do not already have a local
application database user, create one as a MySQL administrator:

```sql
CREATE USER 'siksha_user'@'localhost' IDENTIFIED BY 'REPLACE_WITH_A_PRIVATE_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON siksha_sarathi.* TO 'siksha_user'@'localhost';
```

Use a real private password in MySQL and in your local `.env`.
Do not run these creation commands over an existing database account.

**Existing database:** do not delete or recreate it. Stop the backend, make a
private backup outside the repository, and apply only the missing numbered
migrations in order using a database account authorized to modify the schema.
See [backend/migrations/README.md](backend/migrations/README.md).
Never import a public backup dump as a fresh installation.

### 4. Create the first administrator

```bash
python -m backend.scripts.create_admin
```

Enter a name, email and private password when prompted. This command refuses to
create a second administrator or overwrite an existing email. Use the admin
portal to create students and teachers, set up classes/subjects, and link
enrollments and teaching assignments. There is no public self-registration.

For a completely separate, empty **demo-only** database, the optional command
`python -m backend.scripts.seed_clean_ml_demo_school` creates synthetic school
records and demo accounts; it refuses a non-empty users table. Run this
**instead of** the first-administrator command, never against real school data.
Do not describe the demo data as genuine school evidence.

### 5. Start the backend

```bash
python app.py
# Equivalent: python -m backend.app
```

Open `http://127.0.0.1:5000/` for API liveness. The JSON endpoint
`http://127.0.0.1:5000/api/health` checks connectivity to MySQL (HTTP 200
when reachable, 503 when not). It does not prove that all migrations are applied.

### 6. Start the frontend in a second VS Code terminal

```bash
cd frontend
npm ci
npm run dev
```

Open the Vite URL shown in the terminal (normally `http://localhost:5173`).
Use the portal/login page for students and teachers, or
`http://localhost:5173/admin/login` for an administrator.

## Test and build

From the repository root with the virtual environment active:

```bash
python -m compileall -q backend ai models app.py
python -m unittest discover -s backend/tests -v
cd frontend
npm ci
npm run lint
npm run build
```

The automated backend tests use a Flask test client and a controlled SQLite
adapter/model stubs. They do not replace a live MySQL acceptance test.
The frontend lint/build checks are not full browser workflow tests.

## ML evaluation

From the repository root:

```bash
python -m ai.ml.evaluate_uci_research
python -m ai.ml.production.train_local_model --dry-run
```

The first command evaluates models on bundled external UCI student data and
writes aggregate reports. The second checks the local MySQL dataset against
the production readiness and temporal-validation gates. No approved production
artifact is created by either command. See [production ML documentation](ai/ml/production/README.md)
for the staged training/promotion workflow and [xAPI research](ai/ml/xapi/README.md)
for the optional external dataset. Treat all research and synthetic-demo
measurements as distinct from real Nepalese school validation.

## Security and deployment

Never commit `.env`, API keys, school database dumps, student exports, uploaded
files or generated model bundles. Keep backups in a private location outside the
source tree. If sensitive data was previously committed, removing it from the
latest commit does not remove it from Git history: review history and rotate
affected credentials as appropriate.

The Vite and Flask development servers are for local development. For a real
deployment use HTTPS, a private stable signing key, secure cookies, restricted
origins, a production WSGI server and reverse proxy, a private managed database,
persistent rate-limit storage, backups and an appropriate school data-privacy
policy. Do not expose the debug server to the Internet.

**Developer:** Mahendra Bahadur Budha — Final Year Project (2026)
