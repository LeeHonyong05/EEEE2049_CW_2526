clc; clear;
%% Group 31
% Jonas Chan Yong Ann (20714873)	
% Lee Honyong (20687121)		
% Huang Yi Cheng (20702696)	

%% ================= INPUT DATA =================
% ---- PV MODULE ----
Pmax = 310;             % W (module power at STC)
Voc_stc = 45.4;         % V
Vmp_stc = 36.3;         % V
beta_Voc = -0.301;      % per °C (or V/°C if given)
beta_Vmp = -0.398;      % per °C
V_module_max = 1500;    % max system voltage
I_sc_stc = 8.96;        % short circuit current

% ---- TEMPERATURE ----
T_stc = 25;              % °C
T_min = 23;              % lowest temperature
T_max = 70;              % highest temperature

% ---- INVERTER ----
Pnom_inv = 18000;        % W
Vdc_max = 1000;          % absolute max DC input voltage
Vmppt_min = 200;         % MPPT min voltage
Vmppt_max = 850;         % MPPT max voltage
I_mppt_max = 32;         % max current per MPPT (A)
I_sc_mppt_max = 48;      % max current per MPPT (A)
num_MPPT = 2;            % number of MPPTs

% ---- DESIGN ----
DC_AC_ratio = 1.24;

%% ================= TEMPERATURE ADJUSTED VOLTAGES =================
Voc_Tmin = Voc_stc * (1 + beta_Voc * (T_min - T_stc)/ 100);
Vmp_Tmin = Vmp_stc * (1 + beta_Vmp * (T_min - T_stc)/ 100);
Voc_Tmax = Voc_stc * (1 + beta_Voc * (T_max - T_stc)/ 100);
Vmp_Tmax = Vmp_stc * (1 + beta_Vmp * (T_max - T_stc)/ 100);


%% ================= (a) TOTAL MODULES =================
P_array = DC_AC_ratio * Pnom_inv;
N_total = floor(P_array / Pmax);
modules_per_MPPT = floor(N_total / num_MPPT);

%% ================= (b) MAX SERIES (INVERTER DAMAGE) =================
Nmax_inv = floor(Vdc_max / Voc_Tmin);

%% ================= (c) MAX SERIES (MPPT @ Tmin) =================
Nmax_mppt = floor(Vmppt_max / Vmp_Tmin);

%% ================= (d) MAX SERIES (PV MODULE LIMIT) =================
Nmax_module = floor(V_module_max / Voc_Tmin);

%% ================= (e) FINAL MAX SERIES =================
Nmax_final = min([Nmax_inv, Nmax_mppt, Nmax_module]);

%% ================= (f) MIN SERIES (INVERTER STARTUP) =================
Nmin_start = ceil(Vmppt_min / Vmp_Tmax);

%% ================= (g) MIN SERIES (MPPT @ Tmax) =================
Nmin_mppt = ceil(Vmppt_min / Vmp_Tmax);

%% ================= (h) FINAL MIN SERIES =================
Nmin_final = max([Nmin_start, Nmin_mppt]);

%% ================= (i) RECOMMENDED SERIES =================
V_target = 0.8 * Vmppt_max;
N_recommended = round(V_target / Vmp_stc);

%% ================= (j) MAX STRINGS PER MPPT =================
F_s = 1.25;       % Factor of safety
strings_per_MPPT = floor(I_sc_mppt_max / I_sc_stc / F_s);

%% ================= (k) ARRAY CONFIGURATION =================
Ns_range = Nmin_final:Nmax_final;
Np_range = 1:strings_per_MPPT;
target = modules_per_MPPT;

% Pre-allocate results table
results = [];

for Ns = Ns_range
    for Np = Np_range
        total = Ns * Np;
        diff = abs(total - target);
        % Store: Ns, Np, Total, Difference
        results = [results; Ns, Np, total, diff];
    end
end

results = sortrows(results, 4);

%% ================= OUTPUT =================
fprintf("Total modules required: %d\n", N_total);
fprintf("Modules per MPPT: %d\n\n", modules_per_MPPT);

fprintf("Nmax (inverter limit): %d\n", Nmax_inv);
fprintf("Nmax (MPPT limit): %d\n", Nmax_mppt);
fprintf("Nmax (module limit): %d\n", Nmax_module);
fprintf("Final Nmax: %d\n\n", Nmax_final);

fprintf("Nmin (startup): %d\n", Nmin_start);
fprintf("Nmin (MPPT): %d\n", Nmin_mppt);
fprintf("Final Nmin: %d\n\n", Nmin_final);

fprintf("Recommended N: %d\n\n", N_recommended);

fprintf("Max strings per MPPT: %d\n", strings_per_MPPT);

fprintf("\nPossible configuration:\n");
fprintf('N_s   | N_p   | N_total         | Diff\n');
for i = 1:4
    fprintf('%-5d | %-5d | %-15d | %-10d\n', ...
        results(i,1), results(i,2), results(i,3), results(i,4));
end