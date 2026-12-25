from fastapi import APIRouter, Depends, HTTPException
from typing import List
from datetime import datetime
from sqlalchemy.orm import Session
from app.database.connection import get_db
from app.database.models import (
    User, PatientScreening, GaitKinematics, RiskAssessment, SyncRecord
)
from app.schemas.schemas import BatchSyncRequest, BatchSyncResponse, BatchSyncResult
from app.services.risk_fusion_engine import risk_fusion_engine
from app.utils.security import get_current_user

router = APIRouter(prefix="/sync", tags=["Offline Batch Sync"])

@router.post("/batch", response_model=BatchSyncResponse)
def sync_batch_screenings(
    request: BatchSyncRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    results: List[BatchSyncResult] = []
    success_count = 0
    duplicate_count = 0
    failed_count = 0

    for item in request.records:
        client_id = item.client_id
        record_type = item.type
        payload = item.payload

        try:
            # 1. Idempotency Check via SyncRecord
            existing_sync = db.query(SyncRecord).filter(SyncRecord.client_record_id == client_id).first()
            if existing_sync:
                results.append(BatchSyncResult(
                    client_id=client_id,
                    status="DUPLICATE_SKIPPED",
                    server_id=existing_sync.id
                ))
                duplicate_count += 1
                continue

            if record_type == "screening":
                # Check if already saved in patient_screenings
                existing_screening = db.query(PatientScreening).filter(
                    PatientScreening.client_screening_id == client_id
                ).first()
                if existing_screening:
                    results.append(BatchSyncResult(
                        client_id=client_id,
                        status="DUPLICATE_SKIPPED",
                        server_id=existing_screening.id
                    ))
                    duplicate_count += 1
                    continue

                # Compute BMI
                height_cm = float(payload.get("height_cm", 160.0))
                weight_kg = float(payload.get("weight_kg", 60.0))
                height_m = height_cm / 100.0
                bmi = round(weight_kg / (height_m * height_m), 1) if height_m > 0 else 23.4

                kinematics_data = payload.get("kinematics", {})
                stride_cm = float(kinematics_data.get("stride_length_cm", 110.0))
                velocity = float(kinematics_data.get("gait_velocity_mps", 1.05))
                knee_rom = float(kinematics_data.get("knee_range_of_motion_deg", 48.0))
                symmetry = float(kinematics_data.get("gait_symmetry_index", 0.90))

                assessment = risk_fusion_engine.assess_risk(
                    age=int(payload.get("age", 50)),
                    bmi=bmi,
                    womac_pain_score=float(payload.get("womac_pain_score", 0.0)),
                    occupation=payload.get("occupation", "GENERAL_RURAL_WORKER"),
                    stride_length_cm=stride_cm,
                    gait_velocity_mps=velocity,
                    knee_rom_deg=knee_rom,
                    gait_symmetry_index=symmetry
                )

                screening = PatientScreening(
                    client_screening_id=client_id,
                    camp_id=payload.get("camp_id"),
                    examiner_id=current_user.id,
                    anonymous_patient_code=payload.get("anonymous_patient_code", "NER-SYNC-01"),
                    hashed_contact=payload.get("hashed_contact"),
                    patient_initials=payload.get("patient_initials"),
                    age=int(payload.get("age", 50)),
                    gender=payload.get("gender", "Female"),
                    occupation=payload.get("occupation", "HILL_TERRAIN_FARMER"),
                    height_cm=height_cm,
                    weight_kg=weight_kg,
                    bmi=bmi,
                    womac_pain_score=float(payload.get("womac_pain_score", 0.0)),
                    primary_pain_joint=payload.get("primary_pain_joint", "BOTH_KNEES"),
                    aruco_detected=payload.get("aruco_detected", True),
                    calibration_scale_pixels_per_meter=float(payload.get("calibration_scale_pixels_per_meter", 142.5)),
                    marker_size_cm=float(payload.get("marker_size_cm", 15.0)),
                    device_model=payload.get("device_model", "Android Mobile")
                )
                db.add(screening)
                db.flush()

                kinematics = GaitKinematics(
                    screening_id=screening.id,
                    stride_length_cm=stride_cm,
                    cadence_steps_per_min=float(kinematics_data.get("cadence_steps_per_min", 98.0)),
                    gait_velocity_mps=velocity,
                    stance_phase_percentage=float(kinematics_data.get("stance_phase_percentage", 62.0)),
                    max_knee_flexion_deg=float(kinematics_data.get("max_knee_flexion_deg", 54.0)),
                    min_knee_extension_deg=float(kinematics_data.get("min_knee_extension_deg", 6.0)),
                    knee_range_of_motion_deg=knee_rom,
                    hip_tilt_angle_deg=float(kinematics_data.get("hip_tilt_angle_deg", 12.0)),
                    gait_symmetry_index=symmetry,
                    frames_analyzed=int(kinematics_data.get("frames_analyzed", 120)),
                    average_fps=float(kinematics_data.get("average_fps", 30.0)),
                    thermal_throttled=bool(kinematics_data.get("thermal_throttled", False))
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

                sync_log = SyncRecord(
                    client_record_id=client_id,
                    device_id=request.device_id,
                    entity_type="screening",
                    status="SUCCESS"
                )
                db.add(sync_log)
                db.commit()

                results.append(BatchSyncResult(
                    client_id=client_id,
                    status="SUCCESS",
                    server_id=screening.id
                ))
                success_count += 1
            else:
                results.append(BatchSyncResult(
                    client_id=client_id,
                    status="FAILED",
                    error=f"Unsupported entity type {record_type}"
                ))
                failed_count += 1

        except Exception as e:
            db.rollback()
            results.append(BatchSyncResult(
                client_id=client_id,
                status="FAILED",
                error=str(e)
            ))
            failed_count += 1

    return BatchSyncResponse(
        device_id=request.device_id,
        processed_count=len(request.records),
        success_count=success_count,
        duplicate_count=duplicate_count,
        failed_count=failed_count,
        results=results
    )
