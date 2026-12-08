## Simulink & RK4 Numerical Validation Results

Values observed in Simulink.

| Case | Line Current Peak & Residual | Fault Current (<i>i</i><sub>f</sub>) | Steady Residual Energy (A²) | Steady Ratios (<i>d</i><sub>3</sub>, <i>d</i><sub>5</sub>, <i>d</i><sub>7</sub>) | Decision |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. Baseline** | ~285 A, residual ~0 A | 0 A | ~0.034 | 0 after the 0–0.02 s startup | No trip |
| **2. Dry Asphalt** | 285 → ~303 A, residual ~±4 A | +20 / −19 A | ~5.38 | 0.250, 0.088, 0.017 (sum 0.355) | `cond` high at ~0.107 s, trips ~0.187 s |
| **3. Wet Soil** | 285 → +328 / −337 A, residual ~±9.5 A | +46 / −55 A | ~42.7 | 0.100, 0.052, 0.031 (sum 0.183) | `cond` high at ~0.1045 s, trips ~0.184 s |
| **4. Wet Cement** | 285 → +352 / −339 A, residual ~±13 A | +71 / −58 A | ~70.5 | 0.080, 0.043, 0.027 (sum 0.150) | `cond` high at ~0.103 s (dips ~0.112 s), trips ~0.192 s |
| **5. Load +3 Ω** | 285 → ~261 A, residual ~±5 A | 0 A | ~12.5 | Transient 0.10–0.12 s, then 0 | `cond` pulses within 0.105–0.119 s, no trip |
| **6. Load −3 Ω** | 285 → ~316 A, residual ~±6 A | 0 A | ~18.3 | Transient 0.10–0.12 s, then 0 | `cond` pulses within 0.104–0.119 s, no trip |
| **7. Load +9 Ω** | 285 → ~222 A, residual ~±13 A | 0 A | ~82 | Transient (largest ratio trace ~3.7), then 0 | `cond` pulses within 0.103–0.119 s, no trip |
| **8. Load −15 Ω** | 285 → ~532 A, residual ~±51 A | 0 A | ~1310 | Transient (largest ratio trace ~0.88), then 0 | `cond` pulses within 0.101–0.119 s, no trip |

>  All three high-impedance faults trip within **84–92 ms** after onset; all four step load changes are rejected; the healthy baseline run never trips.
