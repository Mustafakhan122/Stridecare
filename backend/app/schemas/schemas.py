from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from app.database.models import UserRole, OccupationType, PainJoint, RiskLevel

# Auth
class UserRegister(BaseModel):
    phone: str = Field(..., min_length=10)
    email: Optional[str] = None
    password: str = Field(..., min_length=4)
    full_name: str = Field(..., min_length=2)
    role: UserRole = UserRole.ASHA_WORKER
    district: str = "East Khasi Hills"
    state: str = "Meghalaya"
    organization: Optional[str] = None
    preferred_language: str = "en"

class UserLogin(BaseModel):
    identifier: str # phone or email
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    role: str
    full_name: str
    district: str
    state: str
    preferred_language: str

class UserOut(BaseModel):
    id: str
    phone: str
    email: Optional[str]
    full_name: str
    role: str
    district: str
    state: str
    created_at: datetime

    class Config:
        from_attributes = True

# Health Camps
class HealthCampCreate(BaseModel):
    camp_name: str
    location_village: str
    district: str
    state: str
    camp_date: str
    target_population_desc: Optional[str] = None

class HealthCampOut(BaseModel):
    id: str
    camp_name: str
    location_village: str
    district: str
    state: str
    camp_date: str
    created_at: datetime

    class Config:
        from_attributes = True

# Kinematics
class GaitKinematicsInput(BaseModel):
    stride_length_cm: float
    cadence_steps_per_min: float
    gait_velocity_mps: float
    stance_phase_percentage: float
    max_knee_flexion_deg: float
    min_knee_extension_deg: float
    knee_range_of_motion_deg: float
    hip_tilt_angle_deg: Optional[float] = 12.0
    gait_symmetry_index: float
    frames_analyzed: int = 120
    average_fps: float = 30.0
    thermal_throttled: bool = False

class GaitKinematicsOut(GaitKinematicsInput):
    id: str
    screening_id: str

    class Config:
        from_attributes = True

# Screening Intake & Assessment
class PatientScreeningCreate(BaseModel):
    client_screening_id: str
    camp_id: Optional[str] = None
    anonymous_patient_code: str
    hashed_contact: Optional[str] = None
    patient_initials: Optional[str] = None
    age: int
    gender: str
    occupation: OccupationType = OccupationType.HILL_TERRAIN_FARMER
    height_cm: float
    weight_kg: float
    womac_pain_score: float = 0.0
    primary_pain_joint: PainJoint = PainJoint.BOTH_KNEES
    
    # ArUco calibration
    aruco_detected: bool = True
    calibration_scale_pixels_per_meter: float = 142.5
    marker_size_cm: float = 15.0
    
    # Nested Kinematics data
    kinematics: GaitKinematicsInput
    device_model: Optional[str] = "Android Mobile"

class RiskAssessmentOut(BaseModel):
    id: str
    risk_category: str
    risk_score_percentage: float
    confidence_score: float
    occupational_multiplier: float
    biomechanical_subscore: float
    clinical_subscore: float
    feature_contributions: Optional[Dict[str, Any]]
    clinical_flags: Optional[List[str]]
    created_at: datetime

    class Config:
        from_attributes = True

class PatientScreeningOut(BaseModel):
    id: str
    client_screening_id: str
    camp_id: Optional[str]
    anonymous_patient_code: str
    age: int
    gender: str
    occupation: str
    height_cm: float
    weight_kg: float
    bmi: float
    womac_pain_score: float
    primary_pain_joint: str
    aruco_detected: bool
    screening_timestamp: datetime
    kinematics: Optional[GaitKinematicsOut] = None
    risk_assessment: Optional[RiskAssessmentOut] = None

    class Config:
        from_attributes = True

# Nutrition & Guidance
class NutritionPlanOut(BaseModel):
    id: str
    risk_level: str
    diet_title: str
    local_herbs_recommendation: str
    dietary_tips: str
    exercises_recommended: List[Dict[str, Any]]

# Batch Sync
class SyncRecordItem(BaseModel):
    client_id: str
    type: str # "screening", "camp_note"
    timestamp: datetime
    payload: Dict[str, Any]

class BatchSyncRequest(BaseModel):
    device_id: str
    records: List[SyncRecordItem]

class BatchSyncResult(BaseModel):
    client_id: str
    status: str
    server_id: Optional[str] = None
    error: Optional[str] = None

class BatchSyncResponse(BaseModel):
    device_id: str
    processed_count: int
    success_count: int
    duplicate_count: int
    failed_count: int
    results: List[BatchSyncResult]

# Epidemiological Analytics
class EpidemiologicalSummaryOut(BaseModel):
    total_screenings: int
    low_risk_count: int
    moderate_risk_count: int
    high_risk_count: int
    high_risk_percentage: float
    average_womac_score: float
    average_knee_rom_deg: float
    occupation_breakdown: List[Dict[str, Any]]
    district_breakdown: List[Dict[str, Any]]
