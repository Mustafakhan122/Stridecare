import uuid
import enum
from datetime import datetime
from sqlalchemy import (
    Column, String, Integer, Float, Boolean, DateTime, ForeignKey, Text, JSON
)
from sqlalchemy.orm import relationship as sa_relationship
from app.database.connection import Base

def generate_uuid():
    return str(uuid.uuid4())

class UserRole(str, enum.Enum):
    ASHA_WORKER = "ASHA_WORKER"
    CLINICIAN = "CLINICIAN"
    CAMP_COORDINATOR = "CAMP_COORDINATOR"
    ADMIN = "ADMIN"

class OccupationType(str, enum.Enum):
    HILL_TERRAIN_FARMER = "HILL_TERRAIN_FARMER"          # High vertical load & descent shearing
    TEA_ESTATE_PLUCKER = "TEA_ESTATE_PLUCKER"            # Heavy head-basket loads + sloped ground
    JHUM_STEP_CULTIVATOR = "JHUM_STEP_CULTIVATOR"        # Steep slope farming & knee hyperflexion
    HEAVY_MANUAL_PORTER = "HEAVY_MANUAL_PORTER"          # High axial load on lower extremities
    SEDENTARY = "SEDENTARY"                              # Baseline load
    GENERAL_RURAL_WORKER = "GENERAL_RURAL_WORKER"        # Moderate load

class PainJoint(str, enum.Enum):
    LEFT_KNEE = "LEFT_KNEE"
    RIGHT_KNEE = "RIGHT_KNEE"
    BOTH_KNEES = "BOTH_KNEES"
    HIP = "HIP"
    NONE = "NONE"

class RiskLevel(str, enum.Enum):
    LOW = "LOW"             # Green
    MODERATE = "MODERATE"   # Yellow
    HIGH = "HIGH"           # Red

class User(Base):
    __tablename__ = "users"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    email = Column(String(255), unique=True, index=True, nullable=True)
    phone = Column(String(50), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    full_name = Column(String(255), nullable=False)
    role = Column(String(50), default=UserRole.ASHA_WORKER.value, nullable=False)
    district = Column(String(100), default="East Khasi Hills")
    state = Column(String(100), default="Meghalaya")
    organization = Column(String(255), nullable=True)
    preferred_language = Column(String(20), default="en", nullable=False)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    screenings_conducted = sa_relationship("PatientScreening", back_populates="examiner")

class HealthCamp(Base):
    __tablename__ = "health_camps"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    camp_name = Column(String(255), nullable=False)
    location_village = Column(String(200), nullable=False)
    district = Column(String(100), nullable=False)
    state = Column(String(100), nullable=False)  # Assam, Meghalaya, Mizoram, Manipur, Nagaland, Arunachal, Tripura
    camp_date = Column(String(50), nullable=False)
    target_population_desc = Column(Text, nullable=True)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    screenings = sa_relationship("PatientScreening", back_populates="camp")

class PatientScreening(Base):
    __tablename__ = "patient_screenings"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    client_screening_id = Column(String(100), unique=True, index=True, nullable=False) # Offline SQLite UUID
    camp_id = Column(String(36), ForeignKey("health_camps.id"), nullable=True)
    examiner_id = Column(String(36), ForeignKey("users.id"), nullable=True)
    
    # Pseudo-Anonymized Identifiers
    anonymous_patient_code = Column(String(50), index=True, nullable=False) # e.g. "NER-MEGH-2026-042"
    hashed_contact = Column(String(255), nullable=True) # SHA-256 for privacy
    patient_initials = Column(String(50), nullable=True)
    
    # Demographics & Clinical Inputs
    age = Column(Integer, nullable=False)
    gender = Column(String(20), nullable=False)
    occupation = Column(String(50), default=OccupationType.HILL_TERRAIN_FARMER.value)
    height_cm = Column(Float, nullable=False)
    weight_kg = Column(Float, nullable=False)
    bmi = Column(Float, nullable=False)
    womac_pain_score = Column(Float, default=0.0) # 0 to 10 visual analog / WOMAC pain index
    primary_pain_joint = Column(String(50), default=PainJoint.BOTH_KNEES.value)
    
    # ArUco Real-World Calibration Metrics
    aruco_detected = Column(Boolean, default=True)
    calibration_scale_pixels_per_meter = Column(Float, default=142.5)
    marker_size_cm = Column(Float, default=15.0)

    # Session Metadata
    screening_timestamp = Column(DateTime, default=datetime.utcnow)
    device_model = Column(String(100), default="Android Mobile")
    synced_at = Column(DateTime, default=datetime.utcnow)

    camp = sa_relationship("HealthCamp", back_populates="screenings")
    examiner = sa_relationship("User", back_populates="screenings_conducted")
    kinematics = sa_relationship("GaitKinematics", back_populates="screening", uselist=False, cascade="all, delete-orphan")
    risk_assessment = sa_relationship("RiskAssessment", back_populates="screening", uselist=False, cascade="all, delete-orphan")

class GaitKinematics(Base):
    __tablename__ = "gait_kinematics"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    screening_id = Column(String(36), ForeignKey("patient_screenings.id"), unique=True, nullable=False)

    # Spatiotemporal Metrics (Calculated via ArUco Metric Calibration)
    stride_length_cm = Column(Float, nullable=False)       # Normal: ~120-140 cm, OA: shortened <105 cm
    cadence_steps_per_min = Column(Float, nullable=False)  # Normal: ~100-115, OA: reduced
    gait_velocity_mps = Column(Float, nullable=False)      # Normal: 1.1-1.3 m/s, OA: <0.9 m/s
    stance_phase_percentage = Column(Float, nullable=False)# Normal: ~60%, OA: prolonged >65% on unaffected or shortened on painful

    # Angular Kinematics (Computed from lower limb 2D vectors: Hip-Knee-Ankle)
    max_knee_flexion_deg = Column(Float, nullable=False)   # Peak swing flexion (Normal: ~55-65 deg, OA: reduced <45 deg)
    min_knee_extension_deg = Column(Float, nullable=False) # Stance extension (Normal: ~0-5 deg, OA: flexion contracture >10 deg)
    knee_range_of_motion_deg = Column(Float, nullable=False) # Flexion minus Extension
    hip_tilt_angle_deg = Column(Float, default=12.0)
    gait_symmetry_index = Column(Float, nullable=False)    # Left vs Right limb ratio (1.0 = perfect symmetry, <0.85 = asymmetric antalgic gait)

    # Edge Performance Diagnostics
    frames_analyzed = Column(Integer, default=120)
    average_fps = Column(Float, default=28.5)
    thermal_throttled = Column(Boolean, default=False)

    screening = sa_relationship("PatientScreening", back_populates="kinematics")

class RiskAssessment(Base):
    __tablename__ = "risk_assessments"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    screening_id = Column(String(36), ForeignKey("patient_screenings.id"), unique=True, nullable=False)

    # Multi-Modal Classification Output
    risk_category = Column(String(20), default=RiskLevel.LOW.value) # LOW (Green), MODERATE (Yellow), HIGH (Red)
    risk_score_percentage = Column(Float, nullable=False) # 0 to 100%
    confidence_score = Column(Float, nullable=False)       # 0.0 to 1.0

    # Risk Multipliers & Sub-scores
    occupational_multiplier = Column(Float, default=1.0)  # e.g., 1.45x for Jhum farmer / Tea plucker
    biomechanical_subscore = Column(Float, nullable=False)
    clinical_subscore = Column(Float, nullable=False)
    
    # Explainable Features Contribution
    feature_contributions = Column(JSON, nullable=True)
    clinical_flags = Column(JSON, nullable=True) # e.g. ["Reduced Knee ROM", "High Mechanical Occupational Load"]

    created_at = Column(DateTime, default=datetime.utcnow)

    screening = sa_relationship("PatientScreening", back_populates="risk_assessment")

class NutritionPlan(Base):
    __tablename__ = "nutrition_plans"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    risk_level = Column(String(20), nullable=False)
    diet_title = Column(String(200), nullable=False)
    local_herbs_recommendation = Column(Text, nullable=False) # Lakadong turmeric, Manimuni (Centella asiatica), ginger
    dietary_tips = Column(Text, nullable=False)
    exercises_recommended = Column(JSON, nullable=False) # Quadriceps sets, straight leg raise, seated heel-toe raise
    vernacular_audio_url = Column(String(500), nullable=True)

class SyncRecord(Base):
    __tablename__ = "sync_records"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    client_record_id = Column(String(100), index=True, nullable=False)
    device_id = Column(String(100), nullable=False)
    entity_type = Column(String(50), nullable=False)
    server_timestamp = Column(DateTime, default=datetime.utcnow)
    status = Column(String(20), default="SUCCESS")
    error_message = Column(Text, nullable=True)

class AuditLog(Base):
    __tablename__ = "audit_logs"

    id = Column(String(36), primary_key=True, default=generate_uuid)
    user_id = Column(String(36), nullable=True)
    action = Column(String(100), nullable=False)
    resource = Column(String(100), nullable=False)
    details = Column(Text, nullable=True)
    timestamp = Column(DateTime, default=datetime.utcnow)
