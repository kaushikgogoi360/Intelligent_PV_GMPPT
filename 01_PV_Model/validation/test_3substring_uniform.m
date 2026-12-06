
%% THREE-SUBSTRING MODULE: UNIFORM IRRADIANCE TEST

clear;
clc;
close all;

%% 1. PROJECT PATHS

projectRoot = 'C:\Users\ASUS\Documents\Intelligent_PV_GMPPT';

addpath(fullfile(projectRoot,'01_PV_Model','matlab'));

%% 2. LOAD FITTED PARAMETERS

load(fullfile(projectRoot, ...
    '01_PV_Model','parameters', ...
    'two_diode_fitted_parameters.mat'));

%% 3. UNIFORM IRRADIANCE

G = [1000 1000 1000];

%% 4. CURRENT SWEEP

I_test = linspace(0, 0.995*params.Iph, 150);

%% 5. CALCULATE MODULE VOLTAGE

[V_test, bypass_status] = ...
    pv_module_3substring(I_test, G, params, PV);

%% 6. CALCULATE POWER

P_test = V_test .* I_test;

[Pmax, idx] = max(P_test);

Vmp = V_test(idx);
Imp = I_test(idx);

%% 7. DISPLAY RESULTS

fprintf('\n====================================\n');
fprintf('THREE-SUBSTRING MODULE TEST\n');
fprintf('====================================\n');

fprintf('Irradiance: [%g %g %g] W/m^2\n', G);

fprintf('Maximum power : %.4f W\n', Pmax);
fprintf('Voltage at MPP: %.4f V\n', Vmp);
fprintf('Current at MPP: %.4f A\n', Imp);

fprintf('Bypass events : %d\n', sum(bypass_status(:)));

%% 8. PLOT I-V CURVE

figure;

plot(V_test, I_test, 'LineWidth', 1.6);

grid on;
xlabel('Module Voltage (V)');
ylabel('Module Current (A)');
title('Three-Substring Module: I-V Curve');

%% 9. PLOT P-V CURVE

figure;

plot(V_test, P_test, 'LineWidth', 1.6);

grid on;
xlabel('Module Voltage (V)');
ylabel('Module Power (W)');
title('Three-Substring Module: P-V Curve');
