"""
StrideCare Localized Nutrition & Physical Therapy Guidance Engine
Maps assessed Osteoarthritis risk category to indigenous North Eastern Region (NER)
anti-inflammatory dietary resources and tailored knee strengthening exercises.
"""
from typing import Dict, Any, List
from app.database.models import RiskLevel

NUTRITION_PLANS = {
    RiskLevel.LOW.value: {
        "risk_level": "LOW",
        "diet_title": "Preventive Joint Health & Cartilage Maintenance",
        "local_herbs_recommendation": (
            "1. Lakadong Turmeric (Meghalaya): 1/2 tsp in warm water/milk daily (rich in ~7-9% curcumin).\n"
            "2. Local Green Tea (Assam/Tripura): 1-2 cups daily for polyphenol cartilage protection.\n"
            "3. Fresh ginger (Karbi Anglong): Brewed in morning tea to prevent inflammatory buildup."
        ),
        "dietary_tips": (
            "Maintain optimal hydration (8-10 glasses). Incorporate locally available freshwater fish "
            "rich in natural Omega-3 fatty acids twice a week. Consume seasonal indigenous greens like Dhekia (fiddlehead fern)."
        ),
        "exercises_recommended": [
            {
                "name": "Quadriceps Isometric Sets",
                "instructions": "Place rolled towel under knee while seated. Press knee firmly downward for 5 seconds.",
                "reps": "10 repetitions, twice daily",
                "target": "Vastus Medialis Strengthening"
            },
            {
                "name": "Bilateral Heel-Toe Rocks",
                "instructions": "Stand holding chair. Gently rock onto heels, then onto toes to maintain ankle and knee balance.",
                "reps": "15 rocks, morning & evening",
                "target": "Gait Stability & Proprioception"
            }
        ]
    },
    RiskLevel.MODERATE.value: {
        "risk_level": "MODERATE",
        "diet_title": "Active Anti-Inflammatory & Cartilage Support Protocol",
        "local_herbs_recommendation": (
            "1. Lakadong Turmeric + Black Pepper: 1 tsp daily (piperine enhances curcumin absorption by 2000%).\n"
            "2. Centella asiatica (Manimuni in Assamese / Peruk in Manipuri): Fresh leaf soup twice weekly for joint tissue synthesis.\n"
            "3. Paederia foetida (Bhedailata): Traditional NER gastro-protective & anti-arthritic herbal broth.\n"
            "4. Local wild ginger extract for natural COX-2 inhibition."
        ),
        "dietary_tips": (
            "Limit high-purine and inflammatory processed oils. Replace with cold-pressed local mustard oil. "
            "Incorporate tender bamboo shoot shoots (rich in potassium & dietary fiber for systemic inflammation reduction). "
            "Engage in joint load-reduction techniques during field work."
        ),
        "exercises_recommended": [
            {
                "name": "Seated Terminal Knee Extension",
                "instructions": "Sit upright. Slowly straighten knee until horizontal. Hold for 5 seconds, slowly lower.",
                "reps": "3 sets of 10 repetitions per leg",
                "target": "Patellofemoral Tracking & Extension"
            },
            {
                "name": "Straight Leg Raise (SLR)",
                "instructions": "Lie flat, bend one knee. Keep target leg straight and lift 30-45 cm off floor. Hold 3 seconds.",
                "reps": "10 repetitions per leg, twice daily",
                "target": "Hip Flexor & Core Quadriceps Stability"
            },
            {
                "name": "Supported Hamstring Stretch",
                "instructions": "Seated on edge of chair, extend heel forward with toes up. Lean gently forward from hips.",
                "reps": "3 holds of 20 seconds each",
                "target": "Posterior Chain Decompression"
            }
        ]
    },
    RiskLevel.HIGH.value: {
        "risk_level": "HIGH",
        "diet_title": "Intensive Joint Offloading & Clinical Orthopedic Care Plan",
        "local_herbs_recommendation": (
            "1. High-Curcumin Lakadong Golden Milk: 1 full tsp boiled with pinch of black pepper twice daily.\n"
            "2. Traditional Medicinal Manimuni / Centella leaf extract boiled decoction.\n"
            "3. Topical ginger and mustard seed compress for warm evening joint soothing.\n"
            "4. Immediate Consultation: Prompt clinical evaluation by an Orthopedic Specialist at District Hospital."
        ),
        "dietary_tips": (
            "Weight offloading dietary plan: Reduce caloric intake to minimize mechanical load on knee compartments. "
            "Strictly avoid refined sugars and deep-fried roadside snacks. Emphasize calcium-rich indigenous small fish and sprouted pulses."
        ),
        "exercises_recommended": [
            {
                "name": "Non-Weight Bearing Passive Knee Bends",
                "instructions": "Seated on high chair, let legs swing gently back and forth without touching floor to circulate synovial fluid.",
                "reps": "5 minutes continuous, 3 times daily",
                "target": "Synovial Fluid Circulation & Lubrication"
            },
            {
                "name": "Isometric Quad Pillow Squeeze",
                "instructions": "Lie down, place soft pillow between knees. Squeeze gently for 5 seconds and release without twisting joints.",
                "reps": "12 repetitions, morning and night",
                "target": "Adductor & Knee Joint Centration"
            },
            {
                "name": "Calibrated Walking Cane Guidance",
                "instructions": "Use a walking stick in the hand contralateral to the painful knee to reduce joint reaction force by up to 30%.",
                "reps": "During all field and slope walking",
                "target": "Unilateral Compartment Offloading"
            }
        ]
    }
}

class NutritionEngine:
    @staticmethod
    def get_plan_for_risk(risk_level: str) -> Dict[str, Any]:
        level = risk_level.upper() if risk_level.upper() in NUTRITION_PLANS else RiskLevel.LOW.value
        return NUTRITION_PLANS[level]

nutrition_engine = NutritionEngine()
