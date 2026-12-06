% --- Grid Parameters ---
f0 = 50;                       % Frequency in Hz
w = 2 * pi * f0;                % Angular frequency (rad/s)
V_peak = 11000 * sqrt(2/3);     % 11kV line-to-line -> phase-to-ground peak (~8981.5 V)

% --- Feeder Parameters (LTI Plant) ---
R = 1.2;                        % Line Resistance (Ohms)
L = 0.015;                      % Line Inductance (Henries)

% --- Fault Enable (NEW) ---
% 0 = arc branch fully disabled (clean healthy-line test, no threshold-hunting needed)
% 1 = arc branch active, using whichever surface parameters are loaded below
fault_enable = 1;

% --- Arc Model Parameters: Type-1, three surface conditions ---
% Struct array so you can switch surfaces by index without hunting through
% block menus - exactly the reason the original doc gave for using a script.
surface(1).name = 'Dry Asphalt'; surface(1).Vp=3500; surface(1).Vn=3200; surface(1).Rp=250; surface(1).Rn=280;
surface(2).name = 'Wet Soil';    surface(2).Vp=1800; surface(2).Vn=1500; surface(2).Rp=145; surface(2).Rn=125;
surface(3).name = 'Wet Cement';  surface(3).Vp=1300; surface(3).Vn=1500; surface(3).Rp=100; surface(3).Rn=120;

active_surface = 1;   % 1=Dry Asphalt, 2=Wet Soil, 3=Wet Cement — change this to switch
Vp = surface(active_surface).Vp;
Vn = surface(active_surface).Vn;
Rp = surface(active_surface).Rp;
Rn = surface(active_surface).Rn;

% --- System Parameters ---
R_load = 30;                        % New parallel load resistance

% --- Phase 2: Observer Design (Updated for Parallel Load) ---
% New Plant pole: A = -(R + R_load)/L
lambda_sys = -(R + R_load) / L;     % open-loop plant pole (-2080 rad/s)
lambda_obs = 5 * lambda_sys;        % target observer pole (-10400 rad/s)

% Solve A - K*C = lambda_obs for K, with C=1:
% -(R + R_load)/L - K = 5 * (-(R + R_load)/L)
K = 4 * (R + R_load) / L;           % K = 8320 (for R=1.2, R_load=30, L=0.015)


% --- Phase 3: SDFT DSP parameters ---
fs = 10000;          % sampling frequency (Hz)
Ts = 1 / fs;         % sample time (s) = 1e-4
N  = fs / f0;        % samples per 50 Hz cycle = 200 (must be a whole number)

% --- Phase 4: relay decision logic ---
Th_mag        = 0.10;   % threshold on d3+d5+d7   (weakest fault = 0.150)
Th_energy     = 2.5;    % threshold on residual energy, A^2 (weakest fault = 5.35)
cycles_energy = 1;      % energy averaging window (cycles)
cycles_hold   = 4;      % condition must hold this long before tripping (4 cycles = 80 ms)
N_energy = cycles_energy * fs / f0;    % 200 samples
N_hold   = cycles_hold   * fs / f0;    % 800 samples

% --- Event sources for the tests (Part 3) ---
t_event     = 0.1;      % time of the fault / disturbance (s). Use 0 for "arc from the start"
fault_final = 1;        % 1 = arc ignites at t_event, 0 = never
dR_load     = 0;        % plant-only load change at t_event (ohm); observer is NOT told
I0_cap      = 0;        % capacitor-ring peak current (A); 0 = no ring
tau_cap     = 0.006;    % ring decay time constant (s)
f_cap       = 733;      % ring frequency (Hz)
