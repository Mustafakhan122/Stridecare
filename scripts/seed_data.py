"""
StrideCare Rural Health Camp Seed Data Pipeline
Seeds authentic North Eastern Region (NER) health camps, ASHA workers,
and 25+ patient gait screenings across agricultural and occupational risk categories.
"""
import os
import sys
import uuid
import random
from datetime import datetime, timedelta
current_dir = os.path.dirname(os.path.abspath(__file__))
backend_dir = os.path.abspath(os.path.join(current_dir, "..", "backend"))
sys.path.insert(0, backend_dir)


from app.database.connection import SessionLocal, Base, engine
from app.database.models import (
    User, HealthCamp, PatientScreening, GaitKinematics, RiskAssessment,
    UserRole, OccupationType, PainJoint, RiskLevel
)
from app.utils.security import get_password_hash
from app.services.risk_fusion_engine import risk_fusion_engine

def seed_stridecare():
    db = SessionLocal()
    print("Initializing StrideCare database schema...")
    Base.metadata.create_all(bind=engine)

    # Clean existing
    db.query(RiskAssessment).delete()
    db.query(GaitKinematics).delete()
    db.query(PatientScreening).delete()
    db.query(HealthCamp).delete()
    db.query(User).delete()
    db.commit()

    print("Seeding ASHA Workers & Clinicians...")
    health_workers = [
        {
            "phone": "+919863012345",
            "name": "Sister Ibalari Lyngdoh",
            "role": UserRole.ASHA_WORKER.value,
            "district": "East Khasi Hills",
            "state": "Meghalaya",
            "org": "Mawphlang Primary Health Centre",
            "lang": "kha"
        },
        {
            "phone": "+919435012345",
            "name": "Rupa Saikia",
            "role": UserRole.ASHA_WORKER.value,
            "district": "Jorhat",
            "state": "Assam",
            "org": "Titabor Sub-divisional Health Center",
            "lang": "as"
        },
        {
            "phone": "+919862012345",
            "name": "Dr. Lalhmingmawia Ralte",
            "role": UserRole.CLINICIAN.value,
            "district": "Aizawl",
            "state": "Mizoram",
            "org": "Civil Hospital Aizawl - Orthopedics",
            "lang": "lus"
        },
        {
            "phone": "+919861012345",
            "name": "Dr. Thoiba Meitei",
            "role": UserRole.CAMP_COORDINATOR.value,
            "district": "Imphal West",
            "state": "Manipur",
            "org": "Regional Institute of Medical Sciences (RIMS)",
            "lang": "mni"
        }
    ]

    users = []
    for hw in health_workers:
        u = User(
            phone=hw["phone"],
            email=f"{hw['name'].lower().replace(' ', '.')}@stridecare.org",
            hashed_password=get_password_hash("StrideCare123!"),
            full_name=hw["name"],
            role=hw["role"],
            district=hw["district"],
            state=hw["state"],
            organization=hw["org"],
            preferred_language=hw["lang"]
        )
        db.add(u)
        db.flush()
        users.append(u)

    print("Seeding Rural Health Camps in NER...")
    camps_data = [
        {
            "name": "Mawphlang Sacred Grove Screening Camp",
            "village": "Mawphlang Village",
            "district": "East Khasi Hills",
            "state": "Meghalaya",
            "date": "2026-09-20",
            "desc": "Targeting hilly potato farmers and traditional forest foragers"
        },
        {
            "name": "Titabor Tea Garden Musculoskeletal Camp",
            "village": "Hoolungooree Tea Estate",
            "district": "Jorhat",
            "state": "Assam",
            "date": "2026-09-22",
            "desc": "Screening female tea leaf pluckers carrying daily head baskets"
        },
        {
            "name": "Champhai Jhum Cultivator Mobile Clinic",
            "village": "Zokhawthar Border Hamlet",
            "district": "Champhai",
            "state": "Mizoram",
            "date": "2026-09-23",
            "desc": "Steep slope step-farming community health drive"
        },
        {
            "name": "Ukhrul Hill Tribe Joint Camp",
            "village": "Hunphun",
            "district": "Ukhrul",
            "state": "Manipur",
            "date": "2026-09-24",
            "desc": "Highland agriculturalists and heavy manual woodcutters"
        }
    ]

    camps = []
    for c in camps_data:
        camp = HealthCamp(
            camp_name=c["name"],
            location_village=c["village"],
            district=c["district"],
            state=c["state"],
            camp_date=c["date"],
            target_population_desc=c["desc"]
        )
        db.add(camp)
        db.flush()
        camps.append(camp)

    print("Seeding 28 Detailed Patient Gait Screenings with Kinematics & ArUco Data...")
    occupations = [
        OccupationType.TEA_ESTATE_PLUCKER.value,
        OccupationType.HILL_TERRAIN_FARMER.value,
        OccupationType.JHUM_STEP_CULTIVATOR.value,
        OccupationType.HEAVY_MANUAL_PORTER.value,
        OccupationType.SEDENTARY.value,
        OccupationType.GENERAL_RURAL_WORKER.value
    ]

    pain_joints = [
        PainJoint.BOTH_KNEES.value,
        PainJoint.RIGHT_KNEE.value,
        PainJoint.LEFT_KNEE.value,
        PainJoint.HIP.value,
        PainJoint.NONE.value
    ]

    sample_patients = [
        {"code": "NER-MEGH-001", "age": 58, "gender": "Female", "occ": OccupationType.TEA_ESTATE_PLUCKER.value, "womac": 7.5, "bmi": 27.8, "camp_idx": 1},
        {"code": "NER-MEGH-002", "age": 64, "gender": "Male", "occ": OccupationType.HILL_TERRAIN_FARMER.value, "womac": 8.0, "bmi": 26.2, "camp_idx": 0},
        {"code": "NER-MIZO-003", "age": 52, "gender": "Female", "occ": OccupationType.JHUM_STEP_CULTIVATOR.value, "womac": 6.8, "bmi": 25.4, "camp_idx": 2},
        {"code": "NER-MANI-004", "age": 46, "gender": "Male", "occ": OccupationType.HEAVY_MANUAL_PORTER.value, "womac": 5.5, "bmi": 28.5, "camp_idx": 3},
        {"code": "NER-ASSA-005", "age": 38, "gender": "Female", "occ": OccupationType.SEDENTARY.value, "womac": 1.0, "bmi": 22.1, "camp_idx": 1},
        {"code": "NER-MEGH-006", "age": 61, "gender": "Female", "occ": OccupationType.HILL_TERRAIN_FARMER.value, "womac": 7.2, "bmi": 29.0, "camp_idx": 0},
        {"code": "NER-ASSA-007", "age": 54, "gender": "Female", "occ": OccupationType.TEA_ESTATE_PLUCKER.value, "womac": 6.5, "bmi": 24.8, "camp_idx": 1},
        {"code": "NER-MIZO-008", "age": 68, "gender": "Male", "occ": OccupationType.JHUM_STEP_CULTIVATOR.value, "womac": 8.5, "bmi": 25.1, "camp_idx": 2},
        {"code": "NER-ASSA-009", "age": 34, "gender": "Male", "occ": OccupationType.GENERAL_RURAL_WORKER.value, "womac": 1.5, "bmi": 21.8, "camp_idx": 1},
        {"code": "NER-MANI-010", "age": 57, "gender": "Female", "occ": OccupationType.HILL_TERRAIN_FARMER.value, "womac": 7.0, "bmi": 27.2, "camp_idx": 3}
    ]

    # Expand to 28 realistic screenings
    for i in range(11, 29):
        sample_patients.append({
            "code": f"NER-FIELD-{i:03d}",
            "age": random.randint(35, 75),
            "gender": random.choice(["Female", "Male", "Female"]),
            "occ": random.choice(occupations),
            "womac": round(random.uniform(0.5, 9.0), 1),
            "bmi": round(random.uniform(19.5, 32.0), 1),
            "camp_idx": random.randint(0, 3)
        })

    for p in sample_patients:
        camp = camps[p["camp_idx"]]
        examiner = users[0]

        # Calculate correlated kinematics based on pain & age
        is_severe = p["womac"] > 6.0
        stride_cm = round(random.uniform(88.0, 102.0) if is_severe else random.uniform(115.0, 138.0), 1)
        velocity = round(random.uniform(0.72, 0.88) if is_severe else random.uniform(1.10, 1.35), 2)
        knee_rom = round(random.uniform(32.0, 42.0) if is_severe else random.uniform(50.0, 62.0), 1)
        max_flex = round(knee_rom + random.uniform(4.0, 10.0), 1)
        min_ext = round(max_flex - knee_rom, 1)
        symmetry = round(random.uniform(0.76, 0.84) if is_severe else random.uniform(0.92, 0.98), 2)

        height_cm = round(random.uniform(148.0, 172.0), 1)
        weight_kg = round(p["bmi"] * ((height_cm / 100.0) ** 2), 1)

        screening = PatientScreening(
            client_screening_id=str(uuid.uuid4()),
            camp_id=camp.id,
            examiner_id=examiner.id,
            anonymous_patient_code=p["code"],
            hashed_contact=f"hash_{uuid.uuid4().hex[:12]}",
            patient_initials=f"{chr(random.randint(65, 90))}.{chr(random.randint(65, 90))}.",
            age=p["age"],
            gender=p["gender"],
            occupation=p["occ"],
            height_cm=height_cm,
            weight_kg=weight_kg,
            bmi=p["bmi"],
            womac_pain_score=p["womac"],
            primary_pain_joint=PainJoint.BOTH_KNEES.value if is_severe else PainJoint.NONE.value,
            aruco_detected=True,
            calibration_scale_pixels_per_meter=round(random.uniform(138.0, 148.0), 1),
            marker_size_cm=15.0,
            screening_timestamp=datetime.utcnow() - timedelta(days=random.randint(0, 14), hours=random.randint(1, 8)),
            device_model="Samsung Galaxy A14 (NER Camp Mobile)"
        )
        db.add(screening)
        db.flush()

        kinematics = GaitKinematics(
            screening_id=screening.id,
            stride_length_cm=stride_cm,
            cadence_steps_per_min=round(random.uniform(85.0, 115.0), 1),
            gait_velocity_mps=velocity,
            stance_phase_percentage=round(random.uniform(62.0, 68.0) if is_severe else 60.5, 1),
            max_knee_flexion_deg=max_flex,
            min_knee_extension_deg=min_ext,
            knee_range_of_motion_deg=knee_rom,
            hip_tilt_angle_deg=round(random.uniform(10.0, 15.0), 1),
            gait_symmetry_index=symmetry,
            frames_analyzed=120,
            average_fps=round(random.uniform(27.0, 30.5), 1),
            thermal_throttled=random.choice([False, False, True])
        )
        db.add(kinematics)

        # Run feature fusion
        assessment = risk_fusion_engine.assess_risk(
            age=p["age"],
            bmi=p["bmi"],
            womac_pain_score=p["womac"],
            occupation=p["occ"],
            stride_length_cm=stride_cm,
            gait_velocity_mps=velocity,
            knee_rom_deg=knee_rom,
            gait_symmetry_index=symmetry
        )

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
    db.close()
    print("StrideCare seed data pipeline executed successfully!")
    print("Demo Health Worker Login: +919863012345 / StrideCare123! (Sister Ibalari Lyngdoh, Meghalaya)")
    print("Demo Clinician Login: +919862012345 / StrideCare123! (Dr. Lalhmingmawia Ralte, Mizoram)")

if __name__ == "__main__":
    seed_stridecare()
