# North Eastern Region (NER) Occupational Multiplier & Nutrition Pharmacology

## 1. Rationale for Occupational Multipliers in NER India

Traditional clinical Osteoarthritis risk calculators (e.g., standard Western WOMAC / Framingham models) fail to account for the unique mechanical stressors encountered by indigenous rural populations in the North Eastern Region of India.

Frontline rural health workers in Assam, Meghalaya, Mizoram, and Manipur routinely observe early-onset knee osteoarthritis in individuals aged 35–50 due to severe cumulative biomechanical load.

### Occupational Risk Matrix:
| Occupation | Terrain & Topography | Biomechanical Stressor | Multiplier ($M$) |
|---|---|---|---|
| **Jhum Step Cultivator** | 30°–45° steep hill slopes (Meghalaya, Mizoram) | Repetitive eccentric knee hyper-flexion under downhill load; high patellofemoral shear forces | **1.45×** |
| **Tea Garden Plucker** | Sloped tea garden contours (Upper Assam) | Sustained static standing on uneven muddy inclines; 12–18 kg woven bamboo back-basket (*Dokhona/Thurung*) | **1.40×** |
| **Hill Terrain Porter** | Graded mountain trails & stone steps | Axial compressive tibiofemoral joint loading with tumpline (*Namda/Thurung*) headstrap | **1.30×** |
| **Terrace Paddy Farmer** | Waterlogged graded clay terraces | Prolonged deep squatting (*kukri*) and ankle-sink drag resistance | **1.25×** |
| **Handloom Weaver / Artisan** | Intermontane valleys (Manipur) | Static seated knee flexion with cyclic ankle-knee pedal treadling | **1.15×** |
| **Sedentary / Office Worker** | Urban district headquarters | Minimal occupational mechanical impact | **1.00×** |

---

## 2. Indigenous Anti-Inflammatory Nutrition Pharmacology

### 2.1 Lakadong Turmeric (*Curcuma longa*)
- **Origin**: Jaintia Hills district, Meghalaya.
- **Biochemical Profile**: Contains **7.5% – 9.0% active curcuminoids** by dry weight (compared to 2.0% – 3.0% in standard commercial varieties).
- **Mechanism of Action**:
  - Downregulates Nuclear Factor-kappa B ($\text{NF-}\kappa\text{B}$) inflammatory signaling in synovial chondrocytes.
  - Inhibits Cyclooxygenase-2 ($\text{COX-2}$) and inducible Nitric Oxide Synthase ($\text{iNOS}$).
  - Reduces Cartilage Oligomeric Matrix Protein ($\text{COMP}$) joint breakdown.
- **Bioavailability Optimization**: Curcumin has notoriously low intestinal absorption. StrideCare protocols mandate co-administration with **Piperine** (found in locally grown black pepper, *Piper nigrum*), which inhibits hepatic glucuronidation and increases serum curcumin bioavailability by up to **2,000%**.
- **Dosage Tiers**:
  - *Low Risk*: 500 mg daily in morning warm beverage.
  - *Moderate Risk*: 800 mg daily with piperine and healthy fats (milk/ghee).
  - *High Risk*: 1,200 mg daily in divided doses.

### 2.2 Centella Asiatica (*Manimuni* / *Thankuni* / *Peruk*)
- **Regional Nomenclature**: *Manimuni* (Assam), *Thankuni* (Bengali), *Peruk* (Manipuri), *Khasi* (*Khynria*).
- **Active Constituents**: Asiaticoside, madecassoside, and triterpene saponins.
- **Pharmacological Effect**:
  - Stimulates Type I and Type II collagen synthesis in periarticular tendons and connective tissues.
  - Improves microcirculation in subchondral bone beds.
  - Acts as a mild peripheral analgesic without nonsteroidal anti-inflammatory drug (NSAID) gastrointestinal toxicity.

---

## 3. Standard Field Camp Deployment Protocol for ASHA Workers

```
[Step 1: Intake]
    │── Enter patient phone/token (Auto-hashed to NER-PT-XXXXXXXX)
    │── Select Occupation & tap body pain locations (Zero-typing)
    │── Move WOMAC pain slider (0 to 10)
    ▼
[Step 2: Track Setup & ArUco Calibration]
    │── Place laminated 15cm ArUco marker on center floor of 5m track
    │── Position smartphone horizontally at knee level (0.8m - 1.0m)
    │── System auto-validates room lighting (>45 lux) & framing
    ▼
[Step 3: 5-Meter Gait Capture]
    │── Patient walks along 5m line at natural cadence
    │── MoveNet captures lower-limb keypoints at 30 FPS (drops to 15 FPS if hot)
    │── OpenCV math calculates real stride length & knee ROM
    ▼
[Step 4: Multimodal Feature Fusion]
    │── Local engine outputs Color-Coded Risk: Low / Moderate / High
    │── Applies regional occupational multiplier (e.g. 1.40x)
    │── Saves screening to encrypted local SQLite
    ▼
[Step 5: Actionable Guidance & Triage]
    │── Dispense Lakadong turmeric dosage card & demonstrate knee PT exercises
    │── If High Risk: Issue priority referral to District Orthopedic Hospital
    ▼
[Step 6: Cloud Synchronization]
    │── Automatically pushes cached records to cloud when internet is available
```
