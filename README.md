# HIF Detection and Isolation with a Luenberger Observer and Sliding-DFT Features
 
A MATLAB/Simulink simulation of a **high-impedance fault (HIF)** protection scheme for an 11 kV distribution feeder.
 
A state observer predicts the current a *healthy* line should carry. The difference between that prediction and the measured current (the **residual**) is analysed with a recursive sliding DFT, and a two-condition decision with a persistence requirement issues a latched trip command. The trip fires for sustained, harmonic-rich arcing and **does not fire for load changes**.

## Simulink System Model

![Simulink System Model](System%20Design/SIMULINK_Diagram.jpg)

## How to run the 8 test cases
 
For each case: edit the four variables, **run `HIF_Init.m`** (this reloads the arc parameters for the chosen surface), then run the model. Do not change `R_load` itself. The load-step cases change only the plant's copy through `dR_load`; the observer is deliberately not told.
 
| # | Case | `active_surface` | `fault_final` | `dR_load` |
|---|---|---|---|---|
| 1 | Baseline (healthy) | any | 0 | 0 |
| 2 | Dry Asphalt fault | 1 | 1 | 0 |
| 3 | Wet Soil fault | 2 | 1 | 0 |
| 4 | Wet Cement fault | 3 | 1 | 0 |
| 5 | Load step +3 Ω (+10 %) | any | 0 | 3 |
| 6 | Load step -3 Ω (-10 %) | any | 0 | -3 |
| 7 | Load step +9 Ω (+30 %) | any | 0 | 9 |
| 8 | Load step -15 Ω (-50 %) | any | 0 | -15 |
 
All cases use `t_event = 0.1` s.
 
---
 ## Output Waveforms — Dry Asphalt Fault (ONLY)

| Line Current & Residual | Fault Current (i_f) |
| :---: | :---: |
| ![Line Current & Residual](<Outputs/2. Dry Asphalt fault/Line Current & Residual.png>) | ![Fault Current](<Outputs/2. Dry Asphalt fault/I_f.png>) |

| Harmonic Ratios (d3, d5, d7) | Residual Energy |
| :---: | :---: |
| ![Harmonic Ratios](<Outputs/2. Dry Asphalt fault/Harmonic ratios.png>) | ![Residual Energy](<Outputs/2. Dry Asphalt fault/Energy.png>) |

| Trip Decision Logic |
| :---: |
| ![Decision](<Outputs/2. Dry Asphalt fault/Decision.png>) |

## Results
 
Values observed in Simulink.
 
| Case | Line current peak and residual | Fault current `i_f` | Steady residual energy (A²) | Steady ratios d3, d5, d7 | Decision |
|---|---|---|---|---|---|
| 1. Baseline | ~285 A, residual ~0 A | 0 A | ~0.034 | 0 after the 0-0.02 s startup | no trip |
| 2. Dry Asphalt | 285 → ~303 A, residual ~±4 A | +20 / -19 A | ~5.38 | 0.250, 0.088, 0.017 (sum 0.355) | `cond` high at ~0.107 s, **trips ~0.187 s** |
| 3. Wet Soil | 285 → +328 / -337 A, residual ~±9.5 A | +46 / -55 A | ~42.7 | 0.100, 0.052, 0.031 (sum 0.183) | `cond` high at ~0.1045 s, **trips ~0.184 s** |
| 4. Wet Cement | 285 → +352 / -339 A, residual ~±13 A | +71 / -58 A | ~70.5 | 0.080, 0.043, 0.027 (sum 0.150) | `cond` high at ~0.103 s (dips ~0.112 s), **trips ~0.192 s** |
| 5. Load +3 Ω | 285 → ~261 A, residual ~±5 A | 0 A | ~12.5 | transient 0.10-0.12 s, then 0 | `cond` pulses within 0.105-0.119 s, **no trip** |
| 6. Load -3 Ω | 285 → ~316 A, residual ~±6 A | 0 A | ~18.3 | transient 0.10-0.12 s, then 0 | `cond` pulses within 0.104-0.119 s, **no trip** |
| 7. Load +9 Ω | 285 → ~222 A, residual ~±13 A | 0 A | ~82 | transient (largest ratio trace ~3.7), then 0 | `cond` pulses within 0.103-0.119 s, **no trip** |
| 8. Load -15 Ω | 285 → ~532 A, residual ~±51 A | 0 A | ~1310 | transient (largest ratio trace ~0.88), then 0 | `cond` pulses within 0.101-0.119 s, **no trip** |
 
**Summary:** all three faults trip 84-92 ms after onset; all four load changes are rejected; the healthy run never trips.

## Explanation of the outputs
 
**Line current (`i_meas`).** The measured plant current. A healthy line gives a clean 285 A sine. A fault changes its peak and distorts it (for example +303 / -302 A on Dry Asphalt). A load step changes its amplitude (261 A for +3 Ω, 532 A for -15 Ω) but leaves it a clean sine.
 
**Residual `r(t)`.** Near zero on a healthy line (the ~0.26 A numerical floor comes from the one-step Memory block in the feedback path). During a fault it is a distorted waveform, a scaled copy (~0.19×) of the arc current. After a load change it is a *pure 50 Hz sine*, large but undistorted.
 
**Fault-branch current (`i_f`).** Zero except while the arc conducts. The flat segments near the zero crossings are arc extinction.
 
**Harmonic ratios (`Harmonic Ratios` scope).** d3, d5, d7 start near 1 during the first ~20 ms. That is the empty-window startup spike of the sliding DFT. After one full cycle they are flat: a fault settles to non-zero values (sum 0.150-0.355); a healthy line or a settled load change settles to zero. The weaker the distortion, the smaller the sum: Dry Asphalt (most distorted) is 0.355, Wet Cement (arc conducts most of the cycle) only 0.150.
 
**Residual energy (`Energy` scope).** A 1-cycle moving average of r². Faults settle at 5-70 A², a healthy line at ~0.03 A². Load changes give 12.5-1310 A², larger than the fault values in cases 7 and 8. **Energy alone cannot detect HIFs; the harmonic ratios do the discriminating.**
 
**Decision scope.**
- `cond`: harmonic check AND energy check at this instant. Fault runs may flicker early on. Each load step produces two short pulses of 7-8 ms each, separated by a ~2 ms gap.
- `confirmed`: goes high only after `cond` has been true for 80 ms continuously.
- `trip`: latched; stays 1 once set.
 
**`trip_signal`.** The logged trip command. Trip time is when it first becomes 1: 0.187 s (Dry Asphalt), 0.184 s (Wet Soil), 0.192 s (Wet Cement), i.e. 84-92 ms after onset.
 
**`feature_vector`.** The logged [d3 d5 d7] time series.
 
**Case-by-case reading.**
- *Baseline:* nothing happens. No trip, even during the startup spike, because the energy check and the 80 ms hold both block it.
- *Faults:* distortion and energy both appear within 3-8 ms of onset. The trip comes ~80 ms later because of the deliberate persistence. Wet Cement is the weakest signature (sum 0.150) and the slowest to trip.
- *Load steps:* a short transient, then the harmonic ratios return to zero. `cond` never stays true long enough to reach `confirmed`.
 
---

## Key design decisions
 
| Decision | Choice | Reason |
|---|---|---|
| Load in parallel with the arc | parallel | Fault current adds to load current; a series model makes the residual a huge 50 Hz sine that suppresses all harmonic ratios |
| Persistence | 4 cycles (80 ms) | Load changes keep the AND true for 7-8 ms; a numerical study of capacitor-ring currents (not reproduced in Simulink) showed shorter holds fail on large rings |
| Energy window | 1 cycle | A 3-cycle window prolonged transient pulses and slowed detection |
| `Th_mag` | 0.10 | Weakest fault has 0.150, giving 1.5× margin; 0.15 still trips but ~9 ms later with no margin |
| `Th_energy` | 2.5 A² | Weakest fault is 5.4 A² (2× margin); healthy run is ~0.03 A² |
| Nuisance tests | plant-side load changes | A disturbance injected on the source voltage `u` cancels in the residual, because plant and observer both see it, so it tests nothing |
 
---
