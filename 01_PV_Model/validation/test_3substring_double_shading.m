
%% DOUBLE SUBSTRING SHADING TEST
% Project: Intelligent Global MPPT under Partial Shading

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

%% 3. IRRADIANCE CONDITION

G = [1000 400 400];

%% 4. CURRENT SWEEP

I_test = linspace(0, 0.995*params.Iph, 300);

%% 5. MODULE VOLTAGE AND BYPASS STATUS

[V_test, bypass_status] = ...
    pv_module_3substring(I_test, G, params, PV);

%% 6. POWER CALCULATION

P_test = V_test .* I_test;

[Pmax, idx] = max(P_test);

Vmp = V_test(idx);
Imp = I_test(idx);

%% 7. DISPLAY RESULTS

fprintf('\n====================================\n');
fprintf('DOUBLE SUBSTRING SHADING TEST\n');
fprintf('====================================\n');

fprintf('Irradiance: [%g %g %g] W/m^2\n', G);

fprintf('Maximum power : %.4f W\n', Pmax);
fprintf('Voltage at MPP: %.4f V\n', Vmp);
fprintf('Current at MPP: %.4f A\n', Imp);

fprintf('\nBYPASS DIODE STATUS\n');

for s = 1:3
    fprintf('Substring %d: %d bypass events\n', ...
        s, sum(bypass_status(:,s)));
end

%% 8. I-V CURVE

figure;

plot(V_test, I_test, 'LineWidth', 1.6);

grid on;
xlabel('Module Voltage (V)');
ylabel('Module Current (A)');
title('Double Shading: I-V Curve');

%% 9. P-V CURVE

figure;

plot(V_test, P_test, 'LineWidth', 1.6);

grid on;
xlabel('Module Voltage (V)');
ylabel('Module Power (W)');
title('Double Shading: P-V Curve');

%% 10. SAVE RESULTS

results.G = G;
results.current = I_test;
results.voltage = V_test;
results.power = P_test;
results.bypass_status = bypass_status;
results.Pmax = Pmax;
results.Vmp = Vmp;
results.Imp = Imp;

save(fullfile(projectRoot, ...
    '05_Results','data', ...
    'double_shading_module_results.mat'), ...
    'results');

fprintf('\nResults saved successfully.\n');
