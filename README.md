# Siksha Sarathi

**Siksha Sarathi** is a smart education support system developed as a Final Year Project.  
It helps secondary-level students track their academic performance using Machine Learning, access learning notes, take quizzes, and get help from an AI assistant. Teachers can upload notes and monitor student progress.

---

## Features

### For Students
- Student Dashboard
- View Learning Notes
- Take Quizzes
- ML-based Performance Prediction
- AI Study Assistant

### For Teachers

- Teacher Dashboard
- Upload and Manage Notes
- View Student Performance Overview

### For Admin
- System Overview Dashboard

---

## Tech Stack

**Frontend**
- React.js (Vite)
- React Router
- Axios

**Backend**
- Python
- Flask
- Flask-CORS
- MySQL

**Machine Learning**
- Scikit-learn
- Joblib

---

## Project Structure

Siksha-Sarathi/
├── frontend/                 # React Frontend
├── ml/                       # Machine Learning models
├── models/
├── routes/
├── app.py                    # Main Flask application
├── assistant.py              # AI Assistant
├── config.py
├── db_helper.py
├── requirements.txt
├── setup_db.sql
├── .env
└── README.md


---

## Prerequisites

- Python 3.10+
- Node.js & npm
- MySQL

---

## Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/mohanbudha07/Siksha-Sarathi.git
cd Siksha-Sarathi

###2. Backend Setup###

# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows
venv\Scripts\activate
# Linux / Mac
source venv/bin/activate

# Install Python packages
pip install -r requirements.txt

###3. Database Setup###

mysql -u root -p < setup_db.sql

###4. Run Backend###

python app.py

###Backend will start at:
http://127.0.0.1:5000

###5. Frontend Setup###

##cd frontend
npm install
npm run dev

##Frontend will start at:
http://localhost:5173

## How to UseOpen http://localhost:5173 in your browser.
Register as Student or Teacher.
Login with your credentials.
Explore the dashboard and available features.

###Developer###
Mahendra Bahadur Budha
Final Year Project – 2026





