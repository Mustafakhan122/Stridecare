# Mathematical Formulations: ArUco Floor Calibration & Lower-Limb Kinematics

## 1. ArUco Marker Floor Calibration Engine

In low-resource field camps without expensive stereoscopic motion-capture systems, StrideCare utilizes a single 2D camera calibrated with an **ArUco floor marker** (standard size: $L_{real} = 15.0\text{ cm} = 0.15\text{ m}$).

### 1.1 Pixel Edge & Perimeter Calculation
Let the 4 detected corners of the ArUco marker in the image frame be:
$$C = \{(x_0, y_0), (x_1, y_1), (x_2, y_2), (x_3, y_3)\}$$

The Euclidean length of each edge in pixel space is:
$$d_i = \sqrt{(x_{(i+1)\%4} - x_i)^2 + (y_{(i+1)\%4} - y_i)^2}, \quad i \in \{0, 1, 2, 3\}$$

The total perimeter of the marker in pixels:
$$P_{px} = \sum_{i=0}^3 d_i$$

The average side length in pixels:
$$\bar{L}_{px} = \frac{P_{px}}{4}$$

### 1.2 Scaling Ratio & Floor Foreshortening Correction
When the smartphone camera is positioned at angle $\theta_{pitch}$ (standard tripod height $0.8\text{m} - 1.0\text{m}$, tilted downward toward the walking lane):
$$S_{floor} = \frac{L_{real}}{\bar{L}_{px}} \times \frac{1}{\cos(\theta_{pitch})} \quad [\text{meters/pixel}]$$

This factor $S_{floor}$ converts any coordinate displacement $\Delta x_{px}$ along the walking track into real-world SI meters:
$$\Delta X_{real} = \Delta x_{px} \times S_{floor}$$

---

## 2. Lower-Limb Angular Kinematics

### 2.1 Planar Joint Angle (Hip-Knee-Ankle)
Let keypoints from the pose estimator be:
- Hip: $A = (x_h, y_h)$
- Knee: $B = (x_k, y_k)$
- Ankle: $C = (x_a, y_a)$

The joint vectors originating from the knee joint $B$ are:
$$\vec{u} = A - B = (x_h - x_k, y_h - y_k)$$
$$\vec{v} = C - B = (x_a - x_k, y_a - y_k)$$

The interior angle at the knee $\theta_{knee}$ is determined by the vector dot product:
$$\cos(\theta_{knee}) = \frac{\vec{u} \cdot \vec{v}}{\|\vec{u}\| \|\vec{v}\|} = \frac{u_x v_x + u_y v_y}{\sqrt{u_x^2 + u_y^2} \sqrt{v_x^2 + v_y^2}}$$

$$\theta_{knee} = \arccos\left(\text{clamp}\left(\frac{\vec{u} \cdot \vec{v}}{\|\vec{u}\| \|\vec{v}\|}, -1.0, 1.0\right)\right) \times \frac{180}{\pi} \quad [\text{degrees}]$$

- **Full Anatomical Extension**: $\theta_{knee} \approx 175^\circ - 180^\circ$
- **Peak Swing Flexion**: $\theta_{knee} \approx 115^\circ - 125^\circ$

### 2.2 Knee Flexion Range of Motion (ROM)
Across all frames $f \in \{1, \dots, N\}$ of a complete gait cycle:
$$\text{ROM}_{knee} = \max_{f}(\theta_{knee}^{(f)}) - \min_{f}(\theta_{knee}^{(f)})$$

- **Healthy Baseline**: $\text{ROM}_{knee} \ge 55^\circ$
- **Osteoarthritis Impairment**: $\text{ROM}_{knee} < 48^\circ$ (restricted joint excursion)

### 2.3 Fixed Knee Extension Deficit
$$\Delta_{ext} = \max\left(0, 180^\circ - \max_{f}(\theta_{knee}^{(f)})\right)$$
A deficit $> 8^\circ$ signals joint capsule contracture or osteophyte blockage.

---

## 3. Spatiotemporal Gait Parameters

### 3.1 Step Length and Stride Length
Let the horizontal ankle displacement during swing-to-strike be $\Delta x_{ankle, px}$:
$$\text{Step Length} = \Delta x_{ankle, px} \times S_{floor} \times 100 \quad [\text{cm}]$$
$$\text{Stride Length} \approx 2 \times \text{Step Length} \quad [\text{cm}]$$

### 3.2 Cadence and Walking Velocity
Given elapsed walk test time $\Delta t$ and total steps $N_{steps}$ over a 5-meter course:
$$\text{Cadence} = \frac{N_{steps}}{\Delta t} \times 60 \quad [\text{steps/min}]$$
$$\text{Walking Velocity} = \frac{\text{Stride Length}}{100} \times \frac{\text{Cadence}}{120} \quad [\text{m/s}]$$

### 3.3 Gait Symmetry Index ($SI$)
Comparing Left ($L$) and Right ($R$) joint parameters (e.g. Flexion ROM):
$$SI = 1.0 - \frac{|L - R|}{0.5 \times (L + R)}$$
- **Symmetrical Gait**: $SI \ge 0.88$
- **Asymmetric Antalgic Limp**: $SI < 0.82$

---

## 4. Multi-Modal Feature Fusion Algorithm

The composite Osteoarthritis risk score combines clinical factors and biomechanical telemetry:

$$\text{ClinicalScore} = \left(\frac{\text{Age} - 35}{45} \times 30\right) + \left(\frac{\text{BMI} - 22}{18} \times 30\right) + \left(\frac{\text{WOMAC}}{10} \times 40\right)$$

$$\text{KinematicScore} = w_{stride} \cdot \Delta_{stride} + w_{vel} \cdot \Delta_{vel} + w_{rom} \cdot \Delta_{rom} + w_{sym} \cdot \Delta_{sym}$$

$$\text{CompositeScore} = \left(0.45 \times \text{KinematicScore} + 0.55 \times \text{ClinicalScore}\right) \times M_{occupational}$$

Where $M_{occupational} \in [1.00, 1.45]$ accounts for terrain exposure in the North Eastern Region.
