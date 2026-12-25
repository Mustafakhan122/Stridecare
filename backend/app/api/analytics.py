from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
from app.database.connection import get_db
from app.database.models import PatientScreening, RiskAssessment, GaitKinematics, RiskLevel, HealthCamp
from app.schemas.schemas import EpidemiologicalSummaryOut

router = APIRouter(prefix="/analytics", tags=["Epidemiological Analytics"])

@router.get("/overview", response_model=EpidemiologicalSummaryOut)
def get_epidemiological_overview(db: Session = Depends(get_db)):
    total = db.query(PatientScreening).count()
    if total == 0:
        return EpidemiologicalSummaryOut(
            total_screenings=0,
            low_risk_count=0,
            moderate_risk_count=0,
            high_risk_count=0,
            high_risk_percentage=0.0,
            average_womac_score=0.0,
            average_knee_rom_deg=0.0,
            occupation_breakdown=[],
            district_breakdown=[]
        )

    low_count = db.query(RiskAssessment).filter(RiskAssessment.risk_category == RiskLevel.LOW.value).count()
    mod_count = db.query(RiskAssessment).filter(RiskAssessment.risk_category == RiskLevel.MODERATE.value).count()
    high_count = db.query(RiskAssessment).filter(RiskAssessment.risk_category == RiskLevel.HIGH.value).count()

    avg_womac = db.query(func.avg(PatientScreening.womac_pain_score)).scalar() or 0.0
    avg_rom = db.query(func.avg(GaitKinematics.knee_range_of_motion_deg)).scalar() or 0.0

    # Occupation breakdown
    occ_counts = (
        db.query(PatientScreening.occupation, func.count(PatientScreening.id))
        .group_by(PatientScreening.occupation)
        .all()
    )
    occ_breakdown = [
        {"occupation": o[0].replace("_", " ").title(), "count": o[1], "percentage": round((o[1] / total) * 100, 1)}
        for o in occ_counts
    ]

    # District breakdown
    camps = db.query(HealthCamp).all()
    camp_dict = {c.id: c.district for c in camps}
    
    district_map = {}
    for s in db.query(PatientScreening).all():
        dist = camp_dict.get(s.camp_id, "East Khasi Hills")
        district_map[dist] = district_map.get(dist, 0) + 1

    district_breakdown = [
        {"district": dist, "count": count, "percentage": round((count / total) * 100, 1)}
        for dist, count in district_map.items()
    ]

    return EpidemiologicalSummaryOut(
        total_screenings=total,
        low_risk_count=low_count,
        moderate_risk_count=mod_count,
        high_risk_count=high_count,
        high_risk_percentage=round((high_count / total) * 100, 1),
        average_womac_score=round(float(avg_womac), 1),
        average_knee_rom_deg=round(float(avg_rom), 1),
        occupation_breakdown=occ_breakdown,
        district_breakdown=district_breakdown
    )
