# StrideCare: Edge-AI Osteoarthritis Tele-Triage Platform

## Executive Summary
**StrideCare** is an offline-first, edge-optimized mobile and tele-triage platform designed specifically for early detection and triage of Knee Osteoarthritis (OA) in rural health camps across the North Eastern Region (NER) of India. Deployable on budget Android smartphones ($< \$100$), StrideCare enables frontline ASHA workers to conduct quantitative 5-meter gait kinematic tests without requiring specialized laboratory hardware.

---

## High-Level System Architecture

```mermaid
graph TD
    subgraph "Edge Mobile Device (Frontline ASHA Worker)"
        Camera[Smartphone Camera 30 FPS] --> ArUcoEngine[ArUco Floor Calibrator Engine]
        Camera --> PoseEngine[MoveNet / MediaPipe Pose Lite]
        ArUcoEngine --> |Pixel-to-Meter Scale| Kinematics[Kinematic Extraction Calculator]
        PoseEngine --> |Hip-Knee-Ankle Keypoints| Kinematics
        Kinematics --> |Stride, Velocity, ROM, Symmetry| Fusion[Multimodal Risk Fusion Engine]
        Intake[ASHA Intake: Age, BMI, WOMAC, NER Occupation] --> Fusion
        Fusion --> RiskScore[Color-Coded Risk Index: Low / Mod / High]
        RiskScore --> Nutrition[NER Nutrition & Knee PT Plan]
        RiskScore --> EncryptedDB[(Local Encrypted SQLite DB)]
        Nutrition --> EncryptedDB
    end

    subgraph "Asynchronous Sync Layer"
        EncryptedDB --> SyncService[Background Idempotent Batch Sync Service]
        SyncService -.-> |When Internet Available| CloudAPI[FastAPI Central Gateway]
    end

    subgraph "Central Cloud & Tele-Triage Portal"
        CloudAPI --> CentralDB[(PostgreSQL / SQLite Central Store)]
        CloudAPI --> Dashboard[Clinician & Camp Coordinator Web Portal]
        Dashboard --> Roster[Patient Screening Roster]
        Dashboard --> KinematicsViewer[Gait Kinematics & ArUco Inspector]
        Dashboard --> EpiAnalytics[NER Regional Epidemiology Map]
    end
```

---

## Core System Modules

### 1. Computer Vision & Kinematics Module (Client-Side)
- **Pose Estimation**: Runs MoveNet Lightning / MediaPipe Pose Lite on-device using local CPU/NNAPI acceleration.
- **Dynamic Frame Dropping**: Automatically steps down processing from 30 FPS to 15 FPS if device thermal throttling occurs, avoiding UI freezes or OOM crashes.
- **Floor ArUco Calibration**: Detects an ArUco marker (DICT_4X4_50, 15cm physical side) placed on the walk-track floor to calibrate real-world distance per pixel ($m/px$).
- **Kinematic Extraction**: Computes joint angles (Hip-Knee-Ankle), Knee Flexion ROM ($\Delta\theta$), Extension Deficits, Stride Length (cm), Walking Velocity (m/s), and Gait Symmetry Index ($SI$).

### 2. Multi-Modal Classification & Risk Scoring Engine
- **Multimodal Feature Fusion**: Combines:
  1. Extracted biomechanical telemetry (ROM restriction, antalgic asymmetry, stride length).
  2. Clinical inputs (Age, BMI, 0–10 WOMAC pain score).
  3. **NER Occupational Multipliers**: Specialized calibration factors for high-strain terrain occupations (e.g. Jhum step-cultivators 1.45×, Tea garden pluckers 1.40×, Hill porters 1.30×).
- **Risk Index**: Outputs color-coded risk (Low: Green, Moderate: Amber, High: Red) with confidence metrics and biomechanical warning flags.

### 3. Vernacular Voice & Localized Database Layer (Offline-First)
- **Local Database**: Secure SQLite database caching patient screenings, kinematics, and care plans.
- **Privacy & Anonymization**: Frontline identifiers (phone numbers/names) are hashed with SHA-256 into pseudo-anonymous IDs (`NER-PT-XXXXXXXX`).
- **Asynchronous Sync**: Idempotent background synchronization pushes cached records to `/api/sync/batch` with automatic retry and backoff when cellular data or Wi-Fi reconnects.
- **NER Localization**: Fully localized in English, Assamese, Bengali, Manipuri, Khasi, Mizo, and Nagamese.

### 4. Actionable Guidance & Reporting Module
- **Localized Nutrition**: Recommends anti-inflammatory regimens featuring indigenous North Eastern resources:
  - High-curcumin Lakadong Turmeric (7–9% curcumin from Jaintia Hills, Meghalaya).
  - Centella asiatica (*Manimuni* in Assam / *Thankuni* in Bengal / *Peruk* in Manipur) for joint synovial support.
- **Targeted Knee Physical Therapy**: Daily isometric quadriceps sets, seated straight leg raises, and ergonomics.
- **Digital Summary Report**: Exportable summary reports shareable via Bluetooth, WhatsApp, or printable PDF.

### 5. Field UX & Hackathon Demo Mode
- **Zero-Typing Philosophy**: Interactive visual anatomical pain silhouette and continuous WOMAC sliders.
- **One-Touch Demo Mode**: Pre-loaded with realistic field patient cases (Tea Plucker and Jhum Cultivator) for instantaneous hackathon demonstrations without requiring live camera tracking.
