# NANSOLIX CONNECT — Social Edition (Starter)

Starter project for an invite-free registration / admin-approval community app.

## Included
- FastAPI backend with registration, login, admin approval/rejection, member listing.
- SQLite for local testing; can be switched to PostgreSQL with `DATABASE_URL`.
- Flutter Android starter UI with login/register screens and approval status.
- GitHub Actions workflow to build an Android APK from the Flutter app.

## Important
This is Phase 1, not a production-ready social network yet. Chat, media uploads, push notifications,
voice rooms, moderation tools, and payments are planned for later phases. Before public launch,
configure HTTPS, a strong `SECRET_KEY`, secure admin credentials, backups, rate limits, and privacy terms.

## Backend local setup
```bash
cd backend
python -m venv .venv
# activate the virtual environment
pip install -r requirements.txt
```

Set environment variables (example):
```bash
export SECRET_KEY="replace-with-a-long-random-secret"
export ADMIN_USERNAME="admin"
export ADMIN_PASSWORD="ChangeThisAdminPassword!"
export DATABASE_URL="sqlite:///./nansolix.db"
uvicorn app.main:app --host 0.0.0.0 --port 8000
```
On Windows use `set` instead of `export`. On Android/Pydroid, install packages from requirements
if supported, then run the same uvicorn command. For cloud deployment, use a persistent database
and set environment variables in the hosting dashboard.

API docs: `http://127.0.0.1:8000/docs`

## Flutter APK
Install Flutter SDK on a computer or use GitHub Actions:
1. Create a GitHub repository and upload this project.
2. Push to the `main` branch.
3. Open **Actions** → **Build Android APK**.
4. Download the `nansolix-connect-debug-apk` artifact when the workflow finishes.

Set the backend URL in `mobile/lib/config.dart`. Use your deployed HTTPS URL, not localhost,
when testing from a phone.

## Initial admin
The first admin is created from `ADMIN_USERNAME` and `ADMIN_PASSWORD` when the backend starts.
Never publish those credentials or commit them to GitHub.
