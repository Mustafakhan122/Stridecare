from fastapi import APIRouter, Depends, HTTPException, Response
from typing import Optional
import csv
import io
from datetime import datetime
from sqlalchemy.orm import Session
from app.database.connection import get_db
from app.database.models import PatientScreening, HealthCamp
from app.services.report_generator import report_generator

router = APIRouter(prefix="/reports", tags=["Clinical Reports & Export"])

@router.get("/patient/{screening_id}")
def get_patient_report(screening_id: str, db: Session = Depends(get_db)):
    screening = db.query(PatientScreening).filter(PatientScreening.id == screening_id).first()
    if not screening:
        raise HTTPException(status_code=404, detail="Screening record not found")

    kinematics_dict = {
        "stride_length_cm": screening.kinematics.stride_length_cm if screening.kinematics else 0.0,
        "gait_velocity_mps": screening.kinematics.gait_velocity_mps if screening.kinematics else 0.0,
        "cadence_steps_per_min": screening.kinematics.cadence_steps_per_min if screening.kinematics else 0.0,
        "knee_range_of_motion_deg": screening.kinematics.knee_range_of_motion_deg if screening.kinematics else 0.0,
        "max_knee_flexion_deg": screening.kinematics.max_knee_flexion_deg if screening.kinematics else 0.0,
        "min_knee_extension_deg": screening.kinematics.min_knee_extension_deg if screening.kinematics else 0.0,
        "stance_phase_percentage": screening.kinematics.stance_phase_percentage if screening.kinematics else 0.0,
        "gait_symmetry_index": screening.kinematics.gait_symmetry_index if screening.kinematics else 0.0,
    }

    risk_dict = {
        "risk_category": screening.risk_assessment.risk_category if screening.risk_assessment else "LOW",
        "risk_score_percentage": screening.risk_assessment.risk_score_percentage if screening.risk_assessment else 0.0,
        "confidence_score": screening.risk_assessment.confidence_score if screening.risk_assessment else 0.85,
        "occupational_multiplier": screening.risk_assessment.occupational_multiplier if screening.risk_assessment else 1.0,
        "clinical_flags": screening.risk_assessment.clinical_flags if screening.risk_assessment else []
    }

    summary_payload = report_generator.generate_patient_summary({
        "anonymous_patient_code": screening.anonymous_patient_code,
        "age": screening.age,
        "gender": screening.gender,
        "occupation": screening.occupation,
        "bmi": screening.bmi,
        "womac_pain_score": screening.womac_pain_score,
        "primary_pain_joint": screening.primary_pain_joint,
        "kinematics": kinematics_dict,
        "risk_assessment": risk_dict
    })

    return summary_payload

@router.get("/camp/{camp_id}/csv")
def export_camp_screenings_csv(camp_id: str, db: Session = Depends(get_db)):
    camp = db.query(HealthCamp).filter(HealthCamp.id == camp_id).first()
    if not camp:
        raise HTTPException(status_code=404, detail="Health camp not found")

    screenings = db.query(PatientScreening).filter(PatientScreening.camp_id == camp_id).all()

    output = io.StringIO()
    fieldnames = [
        "anonymous_patient_code", "age", "gender", "occupation",
        "bmi", "womac_pain_score", "primary_pain_joint",
        "stride_length_cm", "gait_velocity_mps", "knee_rom_deg",
        "gait_symmetry_index", "risk_category", "risk_score_percentage", "screening_timestamp"
    ]
    writer = csv.DictWriter(output, fieldnames=fieldnames)
    writer.writeheader()

    for s in screenings:
        writer.writerow({
            "anonymous_patient_code": s.anonymous_patient_code,
            "age": s.age,
            "gender": s.gender,
            "occupation": s.occupation,
            "bmi": s.bmi,
            "womac_pain_score": s.womac_pain_score,
            "primary_pain_joint": s.primary_pain_joint,
            "stride_length_cm": s.kinematics.stride_length_cm if s.kinematics else "",
            "gait_velocity_mps": s.kinematics.gait_velocity_mps if s.kinematics else "",
            "knee_rom_deg": s.kinematics.knee_range_of_motion_deg if s.kinematics else "",
            "gait_symmetry_index": s.kinematics.gait_symmetry_index if s.kinematics else "",
            "risk_category": s.risk_assessment.risk_category if s.risk_assessment else "",
            "risk_score_percentage": s.risk_assessment.risk_score_percentage if s.risk_assessment else "",
            "screening_timestamp": s.screening_timestamp.isoformat()
        })

    return Response(
        content=output.getvalue(),
        media_type="text/csv",
        headers={"Content-Disposition": f"attachment; filename=stridecare_{camp.district}_{datetime.utcnow().strftime('%Y%m%d')}.csv"}
    )
