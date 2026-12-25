from fastapi import APIRouter, Depends, HTTPException
from typing import List
from sqlalchemy.orm import Session
from app.database.connection import get_db
from app.database.models import User, HealthCamp, PatientScreening
from app.schemas.schemas import HealthCampCreate, HealthCampOut
from app.utils.security import get_current_user

router = APIRouter(prefix="/camps", tags=["Health Camps"])

@router.get("", response_model=List[HealthCampOut])
def get_health_camps(db: Session = Depends(get_db)):
    return db.query(HealthCamp).filter(HealthCamp.is_active == True).order_by(HealthCamp.camp_date.desc()).all()

@router.post("", response_model=HealthCampOut)
def create_health_camp(
    camp_data: HealthCampCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    camp = HealthCamp(
        camp_name=camp_data.camp_name,
        location_village=camp_data.location_village,
        district=camp_data.district,
        state=camp_data.state,
        camp_date=camp_data.camp_date,
        target_population_desc=camp_data.target_population_desc
    )
    db.add(camp)
    db.commit()
    db.refresh(camp)
    return camp

@router.get("/{camp_id}")
def get_camp_details(camp_id: str, db: Session = Depends(get_db)):
    camp = db.query(HealthCamp).filter(HealthCamp.id == camp_id).first()
    if not camp:
        raise HTTPException(status_code=404, detail="Health camp not found")
        
    screening_count = db.query(PatientScreening).filter(PatientScreening.camp_id == camp_id).count()
    return {
        "camp": camp,
        "total_screenings": screening_count
    }
