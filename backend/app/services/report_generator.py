"""
StrideCare Clinical Summary & PDF Report Generator
Generates exportable clinical gait analysis and risk stratification reports
for field-level sharing via Bluetooth, WhatsApp, or physical printing.
"""
from typing import Dict, Any

class ReportGenerator:
    @staticmethod
    def generate_patient_summary(screening_data: Dict[str, Any]) -> Dict[str, Any]:
        patient_code = screening_data.get("anonymous_patient_code", "NER-PATIENT")
        age = screening_data.get("age", 50)
        gender = screening_data.get("gender", "Unknown")
        occ = screening_data.get("occupation", "GENERAL_RURAL_WORKER").replace("_", " ").title()
        bmi = screening_data.get("bmi", 24.0)
        womac = screening_data.get("womac_pain_score", 0.0)
        
        kinematics = screening_data.get("kinematics", {})
        risk = screening_data.get("risk_assessment", {})
        risk_level = risk.get("risk_category", "LOW")
        risk_score = risk.get("risk_score_percentage", 0.0)

        summary_text = f"""
===========================================================
  STRIDECARE: EARLY OSTEOARTHRITIS GAIT SCREENING REPORT
  North Eastern Region Rural Health Camp Screening System
===========================================================
Patient Code: {patient_code}
Demographics: {age} yrs | {gender} | BMI: {bmi:.1f}
Occupation:   {occ} (NER Occupational Multiplier: {risk.get('occupational_multiplier', 1.0)}x)
Pain Score:   WOMAC {womac:.1f} / 10.0 (Joint: {screening_data.get('primary_pain_joint', 'Knees')})

-----------------------------------------------------------
1. GAIT KINEMATICS (Edge CV & ArUco Calibrated)
-----------------------------------------------------------
• Stride Length:       {kinematics.get('stride_length_cm', 0.0):.1f} cm
• Walking Velocity:    {kinematics.get('gait_velocity_mps', 0.0):.2f} m/s
• Cadence:             {kinematics.get('cadence_steps_per_min', 0.0):.1f} steps/min
• Knee Range of Motion:{kinematics.get('knee_range_of_motion_deg', 0.0):.1f}° (Swing Flex: {kinematics.get('max_knee_flexion_deg', 0.0):.1f}°, Ext: {kinematics.get('min_knee_extension_deg', 0.0):.1f}°)
• Stance Phase:        {kinematics.get('stance_phase_percentage', 0.0):.1f}%
• Gait Symmetry Index: {kinematics.get('gait_symmetry_index', 0.0):.2f} (1.0 = Perfect symmetry)

-----------------------------------------------------------
2. PRELIMINARY MULTI-MODAL RISK INDEX
-----------------------------------------------------------
Result Category: [{risk_level}] ({risk_score:.1f}% Risk Score)
Confidence:      {risk.get('confidence_score', 0.85) * 100:.0f}%
Clinical Flags:  {', '.join(risk.get('clinical_flags', ['None identified']))}

-----------------------------------------------------------
3. REGIONAL ANTI-INFLAMMATORY & PHYSIOTHERAPY GUIDANCE
-----------------------------------------------------------
• Local Herbal Support: Lakadong Turmeric (~7-9% Curcumin) + Black Pepper daily.
• Traditional Herbs: Centella asiatica (Manimuni) / Wild ginger tea.
• Core Knee Exercises: Isometric Quad Sets, Straight Leg Raises (SLR), Terminal Knee Extensions.

-----------------------------------------------------------
NOTICE: Preliminary non-invasive screening tool for early field triage.
For confirmatory diagnosis, consult a certified Orthopedic Clinician.
===========================================================
        """.strip()

        return {
            "patient_code": patient_code,
            "report_text": summary_text,
            "risk_category": risk_level,
            "risk_score_percentage": risk_score,
            "share_payload": {
                "title": f"StrideCare Report - {patient_code}",
                "text": summary_text
            }
        }

report_generator = ReportGenerator()
