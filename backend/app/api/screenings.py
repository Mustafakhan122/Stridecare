from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from datetime import datetime
from sqlalchemy.orm import Session
from app.database.connection import get_db
from app.database.models import (
    User, PatientScreening, GaitKinematics, RiskAssessment, HealthCamp, RiskLevel
)
from app.schemas.schemas import (
    PatientScreeningCreate, PatientScreeningOut, NutritionPlanOut
)
from app.services.risk_fusion_engine import risk_fusion_engine
from app.services.nutrition_engine import nutrition_engine
from app.utils.security import get_current_user

router = APIRouter(prefix="/screenings", tags=["Patient Screenings"])

@router.post("", response_model=PatientScreeningOut)
def record_screening(
    data: PatientScreeningCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Idempotency check via client_screening_id
    existing = db.query(PatientScreening).filter(
        PatientScreening.client_screening_id == data.client_screening_id
    ).first()
    if existing:
        return existing

    # BMI calculation: weight (kg) / [height (m)]^2
    height_m = data.height_cm / 100.0
    bmi = round(data.weight_kg / (height_m * height_m), 1) if height_m > 0 else 24.0

    # Execute Multimodal Feature Fusion Engine
    assessment = risk_fusion_engine.assess_risk(
        age=data.age,
        bmi=bmi,
        womac_pain_score=data.womac_pain_score,
        occupation=data.occupation.value,
        stride_length_cm=data.kinematics.stride_length_cm,
        gait_velocity_mps=data.kinematics.gait_velocity_mps,
        knee_rom_deg=data.kinematics.knee_range_of_motion_deg,
        gait_symmetry_index=data.kinematics.gait_symmetry_index
    )

    screening = PatientScreening(
        client_screening_id=data.client_screening_id,
        camp_id=data.camp_id,
        examiner_id=current_user.id,
        anonymous_patient_code=data.anonymous_patient_code,
        hashed_contact=data.hashed_contact,
        patient_initials=data.patient_initials,
        age=data.age,
        gender=data.gender,
        occupation=data.occupation.value,
        height_cm=data.height_cm,
        weight_kg=data.weight_kg,
        bmi=bmi,
        womac_pain_score=data.womac_pain_score,
        primary_pain_joint=data.primary_pain_joint.value,
        aruco_detected=data.aruco_detected,
        calibration_scale_pixels_per_meter=data.calibration_scale_pixels_per_meter,
        marker_size_cm=data.marker_size_cm,
        device_model=data.device_model or "Android Device"
    )
    db.add(screening)
    db.flush()

    kinematics = GaitKinematics(
        screening_id=screening.id,
        stride_length_cm=data.kinematics.stride_length_cm,
        cadence_steps_per_min=data.kinematics.cadence_steps_per_min,
        gait_velocity_mps=data.kinematics.gait_velocity_mps,
        stance_phase_percentage=data.kinematics.stance_phase_percentage,
        max_knee_flexion_deg=data.kinematics.max_knee_flexion_deg,
        min_knee_extension_deg=data.kinematics.min_knee_extension_deg,
        knee_range_of_motion_deg=data.kinematics.knee_range_of_motion_deg,
        hip_tilt_angle_deg=data.kinematics.hip_tilt_angle_deg or 12.0,
        gait_symmetry_index=data.kinematics.gait_symmetry_index,
        frames_analyzed=data.kinematics.frames_analyzed,
        average_fps=data.kinematics.average_fps,
        thermal_throttled=data.kinematics.thermal_throttled
    )
    db.add(kinematics)

    risk_record = RiskAssessment(
        screening_id=screening.id,
        risk_category=assessment["risk_category"],
        risk_score_percentage=assessment["risk_score_percentage"],
        confidence_score=assessment["confidence_score"],
        occupational_multiplier=assessment["occupational_multiplier"],
        biomechanical_subscore=assessment["biomechanical_subscore"],
        clinical_subscore=assessment["clinical_subscore"],
        feature_contributions=assessment["feature_contributions"],
        clinical_flags=assessment["clinical_flags"]
    )
    db.add(risk_record)
    db.commit()
    db.refresh(screening)

    return screening

@router.get("", response_model=List[PatientScreeningOut])
def get_screenings(
    camp_id: Optional[str] = None,
    risk_category: Optional[str] = None,
    occupation: Optional[str] = None,
    search: Optional[str] = None,
    limit: int = Query(100, ge=1, le=1000),
    db: Session = Depends(get_db)
):
    query = db.query(PatientScreening)
    if camp_id:
        query = query.filter(PatientScreening.camp_id == camp_id)
    if occupation:
        query = query.filter(PatientScreening.occupation == occupation)
    if search:
        query = query.filter(PatientScreening.anonymous_patient_code.contains(search))
        
    screenings = query.order_by(PatientScreening.screening_timestamp.desc()).limit(limit).all()
    
    if risk_category:
        screenings = [s for s in screenings if s.risk_assessment and s.risk_assessment.risk_category == risk_category.upper()]

    return screenings

@router.get("/{screening_id}", response_model=PatientScreeningOut)
def get_screening_by_id(screening_id: str, db: Session = Depends(get_db)):
    screening = db.query(PatientScreening).filter(PatientScreening.id == screening_id).first()
    if not screening:
        raise HTTPException(status_code=404, detail="Screening record not found")
    return screening

@router.get("/{screening_id}/guidance")
def get_screening_nutrition_and_exercises(screening_id: str, db: Session = Depends(get_db)):
    screening = db.query(PatientScreening).filter(PatientScreening.id == screening_id).first()
    if not screening or not screening.risk_assessment:
        raise HTTPException(status_code=404, detail="Screening or risk assessment not found")
        
    plan = nutrition_engine.get_plan_for_risk(screening.risk_assessment.risk_category)
    return {
        "screening_id": screening.id,
        "patient_code": screening.anonymous_patient_code,
        "risk_category": screening.risk_assessment.risk_category,
        "guidance_plan": plan
    }
