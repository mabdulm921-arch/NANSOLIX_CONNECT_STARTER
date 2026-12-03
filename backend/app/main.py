import os
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from sqlalchemy import select
from .database import Base, engine, get_db, SessionLocal
from .models import User
from .schemas import RegisterIn, LoginIn, UserOut
from .security import hash_password, verify_password, create_token, decode_token

app = FastAPI(title="NANSOLIX CONNECT API", version="0.1.0",
              description="Phase 1: member registration and admin approval.")
bearer = HTTPBearer(auto_error=False)

@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)
    username = os.getenv("ADMIN_USERNAME", "admin")
    password = os.getenv("ADMIN_PASSWORD")
    if not password:
        print("WARNING: ADMIN_PASSWORD is not set. No initial admin created.")
        return
    db = SessionLocal()
    try:
        existing = db.scalar(select(User).where(User.username == username))
        if not existing:
            db.add(User(username=username, email="admin@localhost", password_hash=hash_password(password),
                        role="admin", status="approved"))
            db.commit()
    finally:
        db.close()

def current_user(creds: HTTPAuthorizationCredentials = Depends(bearer), db: Session = Depends(get_db)):
    if not creds:
        raise HTTPException(status_code=401, detail="Silakan login.")
    payload = decode_token(creds.credentials)
    if not payload:
        raise HTTPException(status_code=401, detail="Token tidak valid atau kedaluwarsa.")
    user = db.get(User, int(payload["sub"]))
    if not user or not user.is_active:
        raise HTTPException(status_code=401, detail="Akun tidak aktif.")
    return user

def approved_member(user: User = Depends(current_user)):
    if user.status != "approved":
        raise HTTPException(status_code=403, detail="Akun masih menunggu persetujuan admin.")
    return user

def admin_only(user: User = Depends(current_user)):
    if user.role != "admin" or user.status != "approved":
        raise HTTPException(status_code=403, detail="Khusus administrator.")
    return user

@app.get("/")
def health():
    return {"app": "NANSOLIX CONNECT", "status": "online", "phase": 1}

@app.post("/auth/register", status_code=201)
def register(data: RegisterIn, db: Session = Depends(get_db)):
    username = data.username.strip()
    email = str(data.email).lower()
    if db.scalar(select(User).where(User.username == username)):
        raise HTTPException(409, "Username sudah digunakan.")
    if db.scalar(select(User).where(User.email == email)):
        raise HTTPException(409, "Email sudah terdaftar.")
    user = User(username=username, email=email, password_hash=hash_password(data.password),
                role="member", status="pending")
    db.add(user)
    db.commit()
    db.refresh(user)
    return {"message": "Pendaftaran berhasil. Tunggu persetujuan admin.", "status": user.status}

@app.post("/auth/login")
def login(data: LoginIn, db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.username == data.username))
    if not user or not verify_password(data.password, user.password_hash):
        raise HTTPException(401, "Username atau password salah.")
    if user.status == "rejected":
        raise HTTPException(403, "Pendaftaran ditolak. Hubungi administrator.")
    token = create_token(user.id, user.role)
    return {"access_token": token, "token_type": "bearer", "status": user.status,
            "role": user.role, "username": user.username}

@app.get("/me", response_model=UserOut)
def me(user: User = Depends(current_user)):
    return user

@app.get("/community")
def community(user: User = Depends(approved_member)):
    return {"message": "Selamat datang di NANSOLIX CONNECT.", "features": ["chat", "groups", "events"]}

@app.get("/admin/members", response_model=list[UserOut])
def members(status_filter: str = "pending", admin: User = Depends(admin_only), db: Session = Depends(get_db)):
    if status_filter not in ("pending", "approved", "rejected", "all"):
        raise HTTPException(400, "Filter status tidak dikenal.")
    stmt = select(User).where(User.role == "member")
    if status_filter != "all":
        stmt = stmt.where(User.status == status_filter)
    return list(db.scalars(stmt.order_by(User.id.desc())).all())

@app.post("/admin/members/{user_id}/approve")
def approve(user_id: int, admin: User = Depends(admin_only), db: Session = Depends(get_db)):
    user = db.get(User, user_id)
    if not user or user.role != "member":
        raise HTTPException(404, "Member tidak ditemukan.")
    user.status = "approved"
    db.commit()
    return {"message": f"Member {user.username} disetujui."}

@app.post("/admin/members/{user_id}/reject")
def reject(user_id: int, admin: User = Depends(admin_only), db: Session = Depends(get_db)):
    user = db.get(User, user_id)
    if not user or user.role != "member":
        raise HTTPException(404, "Member tidak ditemukan.")
    user.status = "rejected"
    db.commit()
    return {"message": f"Pendaftaran {user.username} ditolak."}
