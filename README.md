# StrideCare: Edge-AI Knee Osteoarthritis Tele-Triage Platform
### Built for Rural Health Camps in the North Eastern Region (NER) of India

StrideCare is an offline-first, edge-optimized tele-triage system for early risk detection of Knee Osteoarthritis (OA). Engineered for low-resource environments with intermittent or zero internet connectivity, it empowers frontline ASHA workers using budget Android smartphones to perform calibrated computer-vision gait analysis and multimodal triage.

---

## 🚀 Key Modules & Capabilities

1. **Client-Side Computer Vision & Kinematics**:
   - **On-Device Pose Estimation**: Lightweight MoveNet / MediaPipe Pose Lite running in local memory at 30+ FPS.
   - **Dynamic Thermal Throttling**: Automatically drops processing from 30 FPS to 15 FPS under thermal/CPU load to prevent app crashes on budget phones.
   - **Floor ArUco Calibration**: Floor marker detection (ArUco 4×4_50, 15cm) translates 2D pixel coordinates into absolute real-world metrics (cm/meters).
   - **Angular & Spatiotemporal Kinematics**: Frame-by-frame Hip-Knee-Ankle ROM, knee flexion/extension deficit, stride length, cadence, velocity, and gait symmetry index.

2. **Multimodal Risk Classification & Scoring**:
   - **Feature Fusion Model**: Merges kinematics with Age, BMI, and 0–10 WOMAC pain score.
   - **NER Occupational Multipliers**: Baseline weighting for high-strain occupations:
     - Jhum Step Cultivator: **1.45×**
     - Tea Garden Plucker: **1.40×**
     - Hill Terrain Porter: **1.30×**
     - Terrace Paddy Farmer: **1.25×**
     - Handloom Artisan: **1.15×**
   - **Color-Coded Output**: Low (Green), Moderate (Amber), High (Red) with confidence score.

3. **Offline-First SQLite Layer & Localized Sync**:
   - Encrypted local database with SHA-256 patient ID hashing (`NER-PT-XXXXXXXX`).
   - Idempotent background synchronization service with automatic retry.
   - Regional localization across **7 languages**: English, Assamese, Bengali, Manipuri, Khasi, Mizo, and Nagamese.

4. **Actionable Guidance & Reporting**:
   - Indigenous anti-inflammatory nutrition featuring **Lakadong Turmeric** (7–9% curcumin) with piperine and **Centella Asiatica** (*Manimuni* / *Thankuni*).
   - Targeted knee isometric physical therapy exercises.
   - Digital summary reports exportable via Bluetooth, WhatsApp, or printable PDF.

5. **Field UX & Hackathon Demo Mode**:
   - Zero-typing anatomical pain silhouette selector.
   - 1-Touch Demo Mode pre-loaded with realistic field patient cases for live presentations.

---

## 📂 Project Structure

```
├── backend/                  # FastAPI Tele-Triage Backend & Analytics
│   ├── app/
│   │   ├── api/              # Auth, Camps, Screenings, Sync, Reports, Analytics
│   │   ├── database/         # SQLAlchemy Models & Connection
│   │   ├── schemas/          # Pydantic Validation Schemas
│   │   ├── services/         # Kinematics Math, Risk Fusion, Nutrition Engine
│   │   ├── utils/            # Bcrypt Security & Logging
│   │   ├── config.py         # App Configuration
│   │   └── main.py           # FastAPI Entrypoint
│   ├── tests/                # Pytest Test Suite (8/8 Passing)
│   └── requirements.txt      # Python Dependencies
├── dashboard/                # Clinician & Coordinator React + Vite Web Portal
│   ├── src/
│   │   ├── components/       # Header, Sidebar, RiskBadge, GaitKinematicsCard, ArUcoLab
│   │   ├── pages/            # CampOverview, PatientRoster, ScreeningDetail, Epidemiology
│   │   ├── services/         # API Client
│   │   └── types/            # TypeScript Interfaces
│   └── package.json          # Vite + React Dependencies
├── mobile/                   # StrideCare Flutter Android/iOS App
│   ├── lib/
│   │   ├── core/             # ArUco Calibrator, Kinematics Math, MoveNet, Risk Engine, DB, Sync, Vernacular
│   │   ├── features/         # Intake (Zero-Typing), Walk Test (AR Overlay), Risk Result, Care Plan, Demo Mode
│   │   └── main.dart         # Flutter Application Entrypoint
│   ├── test/                 # Kinematics & ArUco Dart Unit Tests
│   └── pubspec.yaml          # Flutter Dependencies
├── docs/                     # Architectural & Clinical Specifications
│   ├── STRIDECARE_ARCHITECTURE.md
│   ├── ARUCO_KINEMATICS_MATH.md
│   └── NER_OCCUPATIONAL_MODEL.md
└── scripts/
    └── seed_data.py          # Seeds 4 NER health camps & 28 realistic patient screenings
```

---

## 🛠️ Quickstart Instructions

### 1. Run the Backend API
```powershell
cd backend
.\venv\Scripts\Activate.ps1
python -m uvicorn app.main:app --reload --port 8000
```
- API Docs: `http://localhost:8000/docs`
- Run Tests: `pytest -v`

### 2. Run the Clinician Web Portal
```powershell
cd dashboard
npm run build     # Verify TypeScript build
npm run dev       # Start Vite dev server on http://localhost:3000
```

### 3. Seed Mock Field Data
```powershell
cd backend
.\venv\Scripts\python.exe ..\scripts\seed_data.py
```
Populates East Khasi Hills (Meghalaya), Jorhat (Assam), Aizawl (Mizoram), and Imphal West (Manipur) health camps with 28 realistic patient gait profiles.
