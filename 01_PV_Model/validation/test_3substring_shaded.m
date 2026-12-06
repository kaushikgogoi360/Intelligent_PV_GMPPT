
%% THREE-SUBSTRING MODULE: PARTIAL SHADING TEST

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

%% 3. PARTIAL SHADING CONDITION

G = [1000 1000 400];

%% 4. CURRENT SWEEP

I_test = linspace(0, 0.995*params.Iph, 300);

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
fprintf('PARTIALLY SHADED MODULE TEST\n');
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
title('I-V Curve Under Partial Shading');

%% 9. P-V CURVE

figure;

plot(V_test, P_test, 'LineWidth', 1.6);

grid on;
xlabel('Module Voltage (V)');
ylabel('Module Power (W)');
title('P-V Curve Under Partial Shading');

%% 10. BYPASS DIODE STATUS

figure;

stairs(I_test, double(bypass_status), 'LineWidth', 1.5);

grid on;
xlabel('Module Current (A)');
ylabel('Bypass State (0 = OFF, 1 = ON)');
title('Substring Bypass Diode Activation');

legend('Substring 1', 'Substring 2', 'Substring 3', ...
    'Location', 'best');

ylim([-0.1 1.1]);
