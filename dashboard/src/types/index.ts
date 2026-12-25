export type RiskLevel = 'low' | 'moderate' | 'high';

export interface User {
  id: string;
  email: string;
  name: string;
  role: 'asha_worker' | 'clinician' | 'camp_coordinator' | 'admin';
  assigned_district?: string;
  assigned_state?: string;
}

export interface HealthCamp {
  id: string;
  camp_name: string;
  state: string;
  district: string;
  village_block: string;
  start_date: string;
  end_date?: string;
  is_active: boolean;
  coordinator_name?: string;
  contact_phone?: string;
  total_screened?: number;
}

export interface GaitKinematics {
  id?: string;
  screening_id?: string;
  aruco_marker_id: number;
  pixel_to_meter_scale: number;
  stride_length_cm: number;
  step_length_cm: number;
  cadence_steps_min: number;
  walking_velocity_mps: number;
  stance_phase_percent: number;
  swing_phase_percent: number;
  symmetry_index: number;
  left_knee_flexion_rom_deg: number;
  right_knee_flexion_rom_deg: number;
  left_knee_extension_deg: number;
  right_knee_extension_deg: number;
  pelvic_tilt_range_deg: number;
  fps_recorded: number;
  frames_dropped: number;
  calibration_confidence: number;
}

export interface RiskAssessment {
  id?: string;
  screening_id?: string;
  risk_index: RiskLevel;
  confidence_score: number;
  kinematic_risk_score: number;
  clinical_risk_score: number;
  occupational_multiplier_applied: number;
  composite_score: number;
  biomechanical_flags: string[];
  clinical_summary: string;
  referral_recommended: boolean;
  urgency_level: 'routine' | 'priority' | 'urgent';
}

export interface NutritionPlan {
  id?: string;
  screening_id?: string;
  lakadong_turmeric_dosage_daily_mg: number;
  centella_asiatica_manimuni_rx?: string;
  regional_herbs_prescribed: string[];
  foods_to_increase: string[];
  foods_to_avoid: string[];
  hydration_guidance_liters: number;
  targeted_knee_exercises: {
    name: string;
    description: string;
    frequency: string;
    repetitions: string;
    target_area: string;
  }[];
  notes?: string;
}

export interface PatientScreening {
  id: string;
  patient_id_hash: string;
  camp_id: string;
  asha_worker_id: string;
  age: number;
  gender: string;
  height_cm: number;
  weight_kg: number;
  bmi: number;
  primary_occupation: string;
  years_in_occupation: number;
  terrain_exposure: string;
  daily_walking_hours: number;
  womac_pain_score: number;
  womac_stiffness_score: number;
  womac_function_score: number;
  womac_total_score: number;
  pain_location_tags: string[];
  screening_timestamp: string;
  is_synced: boolean;
  kinematics?: GaitKinematics;
  risk?: RiskAssessment;
  nutrition?: NutritionPlan;
}

export interface CampAnalytics {
  total_screenings: number;
  active_camps: number;
  risk_distribution: {
    low: number;
    moderate: number;
    high: number;
  };
  occupational_breakdown: Record<string, number>;
  average_bmi: number;
  average_womac: number;
  high_risk_percentage: number;
  priority_referrals_count: number;
}
