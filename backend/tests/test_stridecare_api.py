import os
import sys

# Ensure backend root is in python path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.main import app
from app.database.connection import Base, get_db
from app.services.kinematics_engine import kinematics_engine
from app.services.risk_fusion_engine import risk_fusion_engine
from app.services.nutrition_engine import nutrition_engine

TEST_DATABASE_URL = "sqlite:///./test_stridecare.db"
engine = create_engine(TEST_DATABASE_URL, connect_args={"check_same_thread": False})
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

def override_get_db():
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = override_get_db

@pytest.fixture(scope="session", autouse=True)
def setup_database():
    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)

client = TestClient(app)

def test_healthcheck():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "healthy"

def test_asha_worker_registration_and_login():
    reg_payload = {
        "phone": "+919863000001",
        "email": "asha.meghalaya@stridecare.org",
        "password": "Password123!",
        "full_name": "Ibanrilin Kharbhih",
        "role": "ASHA_WORKER",
        "district": "East Khasi Hills",
        "state": "Meghalaya",
        "organization": "Smit Sub-center"
    }
    reg_res = client.post("/api/auth/register", json=reg_payload)
    assert reg_res.status_code == 200
    data = reg_res.json()
    assert data["role"] == "ASHA_WORKER"
    assert "access_token" in data

    # Login
    login_res = client.post("/api/auth/login", json={
        "identifier": "+919863000001",
        "password": "Password123!"
    })
    assert login_res.status_code == 200
    assert "access_token" in login_res.json()

def test_health_camp_creation_and_listing():
    token = client.post("/api/auth/login", json={
        "identifier": "+919863000001",
        "password": "Password123!"
    }).json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    camp_payload = {
        "camp_name": "Mawphlang Osteoarthritis Field Camp",
        "location_village": "Mawphlang Sacred Grove",
        "district": "East Khasi Hills",
        "state": "Meghalaya",
        "camp_date": "2026-09-25",
        "target_population_desc": "Highland agriculturalists"
    }
    camp_res = client.post("/api/camps", json=camp_payload, headers=headers)
    assert camp_res.status_code == 200
    assert camp_res.json()["camp_name"] == "Mawphlang Osteoarthritis Field Camp"

    list_res = client.get("/api/camps")
    assert list_res.status_code == 200
    assert len(list_res.json()) >= 1

def test_kinematics_and_aruco_math():
    # 1. ArUco scaling (15cm marker)
    corners = [[100, 100], [250, 100], [250, 250], [100, 250]] # 150px square
    scale = kinematics_engine.calculate_aruco_scale(corners, real_marker_size_cm=15.0)
    assert scale == 1000.0 # 1000 px / meter

    # 2. Joint angle calculation: 90 degree angle
    hip = (0.0, 1.0)
    knee = (0.0, 0.0)
    ankle = (1.0, 0.0)
    angle = kinematics_engine.calculate_joint_angle_deg(hip, knee, ankle)
    assert abs(angle - 90.0) < 1.0

def test_risk_fusion_engine_occupational_multipliers():
    # Case A: Tea Plucker with high WOMAC pain & reduced knee ROM
    high_risk = risk_fusion_engine.assess_risk(
        age=58,
        bmi=27.5,
        womac_pain_score=7.0,
        occupation="TEA_ESTATE_PLUCKER",
        stride_length_cm=95.0,
        gait_velocity_mps=0.82,
        knee_rom_deg=38.0,
        gait_symmetry_index=0.78
    )
    assert high_risk["risk_category"] == "HIGH"
    assert high_risk["occupational_multiplier"] == 1.40
    assert high_risk["risk_score_percentage"] >= 65.0

    # Case B: Young Sedentary Worker with normal gait
    low_risk = risk_fusion_engine.assess_risk(
        age=32,
        bmi=21.5,
        womac_pain_score=0.5,
        occupation="SEDENTARY",
        stride_length_cm=130.0,
        gait_velocity_mps=1.25,
        knee_rom_deg=58.0,
        gait_symmetry_index=0.96
    )
    assert low_risk["risk_category"] == "LOW"
    assert low_risk["occupational_multiplier"] == 1.00
    assert low_risk["risk_score_percentage"] < 35.0

def test_patient_screening_intake_and_guidance():
    token = client.post("/api/auth/login", json={
        "identifier": "+919863000001",
        "password": "Password123!"
    }).json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    screening_payload = {
        "client_screening_id": "client-uuid-stride-001",
        "anonymous_patient_code": "NER-TEST-001",
        "patient_initials": "K.S.",
        "age": 62,
        "gender": "Female",
        "occupation": "JHUM_STEP_CULTIVATOR",
        "height_cm": 152.0,
        "weight_kg": 64.0,
        "womac_pain_score": 6.8,
        "primary_pain_joint": "BOTH_KNEES",
        "aruco_detected": True,
        "calibration_scale_pixels_per_meter": 142.5,
        "marker_size_cm": 15.0,
        "kinematics": {
            "stride_length_cm": 98.0,
            "cadence_steps_per_min": 92.0,
            "gait_velocity_mps": 0.88,
            "stance_phase_percentage": 64.0,
            "max_knee_flexion_deg": 46.0,
            "min_knee_extension_deg": 8.0,
            "knee_range_of_motion_deg": 38.0,
            "hip_tilt_angle_deg": 13.5,
            "gait_symmetry_index": 0.82,
            "frames_analyzed": 120,
            "average_fps": 29.2,
            "thermal_throttled": False
        }
    }

    res = client.post("/api/screenings", json=screening_payload, headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert data["anonymous_patient_code"] == "NER-TEST-001"
    screening_id = data["id"]

    # Verify localized nutrition plan
    guidance_res = client.get(f"/api/screenings/{screening_id}/guidance")
    assert guidance_res.status_code == 200
    plan = guidance_res.json()["guidance_plan"]
    assert "Lakadong" in plan["local_herbs_recommendation"]

    # Verify report generation
    rep_res = client.get(f"/api/reports/patient/{screening_id}")
    assert rep_res.status_code == 200
    assert "STRIDECARE" in rep_res.json()["report_text"]

def test_batch_sync_and_idempotency():
    token = client.post("/api/auth/login", json={
        "identifier": "+919863000001",
        "password": "Password123!"
    }).json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    batch_payload = {
        "device_id": "stridecare-field-tab-01",
        "records": [
            {
                "client_id": "client-offline-uuid-999",
                "type": "screening",
                "timestamp": "2026-09-25T12:00:00Z",
                "payload": {
                    "anonymous_patient_code": "NER-OFFLINE-999",
                    "age": 55,
                    "gender": "Male",
                    "occupation": "HILL_TERRAIN_FARMER",
                    "height_cm": 165.0,
                    "weight_kg": 62.0,
                    "womac_pain_score": 5.0,
                    "kinematics": {
                        "stride_length_cm": 105.0,
                        "cadence_steps_per_min": 100.0,
                        "gait_velocity_mps": 1.02,
                        "stance_phase_percentage": 61.0,
                        "max_knee_flexion_deg": 52.0,
                        "min_knee_extension_deg": 5.0,
                        "knee_range_of_motion_deg": 47.0,
                        "gait_symmetry_index": 0.89
                    }
                }
            }
        ]
    }

    # 1. First sync -> SUCCESS
    sync1 = client.post("/api/sync/batch", json=batch_payload, headers=headers)
    assert sync1.status_code == 200
    assert sync1.json()["success_count"] == 1

    # 2. Duplicate sync -> DUPLICATE_SKIPPED
    sync2 = client.post("/api/sync/batch", json=batch_payload, headers=headers)
    assert sync2.status_code == 200
    assert sync2.json()["duplicate_count"] == 1
    assert sync2.json()["results"][0]["status"] == "DUPLICATE_SKIPPED"

def test_epidemiological_analytics():
    res = client.get("/api/analytics/overview")
    assert res.status_code == 200
    data = res.json()
    assert data["total_screenings"] >= 1
    assert "low_risk_count" in data
    assert "occupation_breakdown" in data
