from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.database.connection import get_db
from app.database.models import User, UserRole
from app.schemas.schemas import UserRegister, UserLogin, Token, UserOut
from app.utils.security import verify_password, get_password_hash, create_access_token, get_current_user, log_audit

router = APIRouter(prefix="/auth", tags=["Authentication"])

@router.post("/register", response_model=Token)
def register(user_data: UserRegister, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.phone == user_data.phone).first()
    if existing:
        raise HTTPException(status_code=400, detail="Phone number already registered")

    user = User(
        phone=user_data.phone,
        email=user_data.email,
        hashed_password=get_password_hash(user_data.password),
        full_name=user_data.full_name,
        role=user_data.role.value,
        district=user_data.district,
        state=user_data.state,
        organization=user_data.organization,
        preferred_language=user_data.preferred_language,
        is_active=True
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    log_audit(db, user.id, "REGISTER", "User", f"Registered role {user.role} in {user.district}")

    token = create_access_token(data={"sub": user.id, "role": user.role})
    return Token(
        access_token=token,
        user_id=user.id,
        role=user.role,
        full_name=user.full_name,
        district=user.district,
        state=user.state,
        preferred_language=user.preferred_language
    )

@router.post("/login", response_model=Token)
def login(credentials: UserLogin, db: Session = Depends(get_db)):
    user = (
        db.query(User)
        .filter((User.phone == credentials.identifier) | (User.email == credentials.identifier))
        .first()
    )
    if not user or not verify_password(credentials.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect phone/email or password"
        )

    token = create_access_token(data={"sub": user.id, "role": user.role})
    log_audit(db, user.id, "LOGIN", "User", "Successful login")
    
    return Token(
        access_token=token,
        user_id=user.id,
        role=user.role,
        full_name=user.full_name,
        district=user.district,
        state=user.state,
        preferred_language=user.preferred_language
    )

@router.get("/me", response_model=UserOut)
def get_current_user_profile(current_user: User = Depends(get_current_user)):
    return current_user
