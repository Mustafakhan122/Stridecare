"""
StrideCare Multimodal Classification & Osteoarthritis Risk Fusion Engine
Integrates extracted gait kinematics, clinical biomarkers, and specialized
North Eastern Region (NER) occupational exposure multipliers.
"""
from typing import Dict, Any, List
from app.database.models import OccupationType, RiskLevel

OCCUPATIONAL_RISK_MULTIPLIERS = {
    OccupationType.JHUM_STEP_CULTIVATOR.value: 1.45,    # Severe steep slope load & repetitive deep flexion
    OccupationType.TEA_ESTATE_PLUCKER.value: 1.40,      # Head basket burden (15-25kg) + slippery slope gait
    OccupationType.HILL_TERRAIN_FARMER.value: 1.35,     # Downhill shearing on patellofemoral cartilage
    OccupationType.HEAVY_MANUAL_PORTER.value: 1.30,     # High axial load on knees
    OccupationType.GENERAL_RURAL_WORKER.value: 1.15,   # Moderate daily load
    OccupationType.SEDENTARY.value: 1.00                # Baseline occupational risk
}

class RiskFusionEngine:
    @staticmethod
    def assess_risk(
        age: int,
        bmi: float,
        womac_pain_score: float, # 0.0 to 10.0
        occupation: str,
        stride_length_cm: float,
        gait_velocity_mps: float,
        knee_rom_deg: float,
        gait_symmetry_index: float
    ) -> Dict[str, Any]:
        """
        Multimodal feature fusion combining:
        S_clinical = 0.35 * (normalized Age + BMI + WOMAC)
        S_biomechanical = 0.45 * (reduced ROM + reduced velocity + shortened stride + asymmetry)
        Occupational Multiplier = applied to combined mechanical score
        """
        flags: List[str] = []

        # 1. Clinical Subscore (0 - 100)
        # Age contribution: baseline risk rises sharply past 50 yrs
        age_score = min(35.0, max(0.0, (age - 35) * 1.0))
        if age >= 55:
            flags.append("Age >= 55 (Elevated Joint Wear Risk)")

        # BMI contribution: Normal 18.5-24.9, Overweight 25-29.9, Obese >30
        bmi_score = min(35.0, max(0.0, (bmi - 22.0) * 3.0))
        if bmi >= 28.0:
            flags.append("Elevated Mechanical Adiposity Load (BMI >= 28)")

        # WOMAC pain index contribution (0-10)
        pain_score = min(30.0, womac_pain_score * 3.0)
        if womac_pain_score >= 6.0:
            flags.append("Significant Reported Knee Pain (WOMAC >= 6)")

        clinical_subscore = age_score + bmi_score + pain_score

        # 2. Biomechanical Kinematics Subscore (0 - 100)
        # Knee Range of Motion: Normal ~50-60 deg; Restricted OA <40 deg
        rom_deficit = max(0.0, 50.0 - knee_rom_deg) * 1.8
        if knee_rom_deg < 42.0:
            flags.append(f"Restricted Knee Range of Motion ({knee_rom_deg:.1f} deg < 42 deg)")

        # Gait Velocity: Normal ~1.1-1.3 m/s; Slower antalgic < 0.9 m/s
        velocity_deficit = max(0.0, 1.15 - gait_velocity_mps) * 50.0
        if gait_velocity_mps < 0.85:
            flags.append(f"Reduced Walking Velocity ({gait_velocity_mps:.2f} m/s)")

        # Stride Length: Normal ~115-135 cm; Shortened < 100 cm
        stride_deficit = max(0.0, 115.0 - stride_length_cm) * 0.8
        if stride_length_cm < 98.0:
            flags.append(f"Shortened Stride Length ({stride_length_cm:.1f} cm)")

        # Asymmetry: Normal > 0.92; Asymmetric < 0.85
        asymmetry_score = max(0.0, 0.92 - gait_symmetry_index) * 120.0
        if gait_symmetry_index < 0.85:
            flags.append(f"Antalgic Gait Asymmetry Detected ({gait_symmetry_index:.2f})")

        biomechanical_subscore = min(100.0, rom_deficit + velocity_deficit + stride_deficit + asymmetry_score)

        # 3. Occupational Multiplier
        occ_mult = OCCUPATIONAL_RISK_MULTIPLIERS.get(occupation, 1.15)
        if occ_mult >= 1.35:
            flags.append(f"High-Risk NER Terrain / Agricultural Occupation ({occ_mult}x multiplier)")

        # 4. Fused Composite Risk Score
        base_fused = (clinical_subscore * 0.40) + (biomechanical_subscore * 0.60)
        final_risk_score = min(100.0, base_fused * occ_mult)

        # 5. Risk Category Categorization
        if final_risk_score < 35.0:
            category = RiskLevel.LOW.value
        elif final_risk_score < 65.0:
            category = RiskLevel.MODERATE.value
        else:
            category = RiskLevel.HIGH.value

        confidence = round(min(0.96, 0.78 + (len(flags) * 0.04)), 2)

        feature_contributions = {
            "clinical_subscore": round(clinical_subscore, 1),
            "biomechanical_subscore": round(biomechanical_subscore, 1),
            "occupational_multiplier": occ_mult,
            "rom_deficit_points": round(rom_deficit, 1),
            "velocity_deficit_points": round(velocity_deficit, 1),
            "stride_deficit_points": round(stride_deficit, 1),
            "asymmetry_points": round(asymmetry_score, 1),
            "pain_points": round(pain_score, 1),
        }

        return {
            "risk_category": category,
            "risk_score_percentage": round(final_risk_score, 1),
            "confidence_score": confidence,
            "occupational_multiplier": occ_mult,
            "biomechanical_subscore": round(biomechanical_subscore, 1),
            "clinical_subscore": round(clinical_subscore, 1),
            "feature_contributions": feature_contributions,
            "clinical_flags": flags,
        }

risk_fusion_engine = RiskFusionEngine()
