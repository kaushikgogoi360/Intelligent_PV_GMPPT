
%% 2S2P PV ARRAY MODEL
% Project: Intelligent Global MPPT under Partial Shading
% Configuration: 2 Series x 2 Parallel
% Condition: Uniform irradiance, uniform temperature
% Model: Fitted two-diode PV module model

clear;
clc;
close all;

%% 1. LOAD FITTED MODULE PARAMETERS

load('two_diode_fitted_parameters.mat', 'params', 'PV');

% Compatibility with pv_module_model.m
% The model function expects temperature at PV.model.T.

if ~isfield(PV, 'model')
    PV.model = struct();
end

PV.model.T = PV.T;

% Add the module model function to MATLAB path
addpath(fullfile(pwd, '..', 'matlab'));

%% 2. ARRAY CONFIGURATION

N_series = 2;
N_parallel = 2;

N_modules = N_series * N_parallel;

fprintf('\n====================================\n');
fprintf('2S2P PV ARRAY SIMULATION\n');
fprintf('====================================\n');

fprintf('Series modules       : %d\n', N_series);
fprintf('Parallel strings     : %d\n', N_parallel);
fprintf('Total modules        : %d\n', N_modules);

%% 3. CALCULATE MODULE OPEN-CIRCUIT VOLTAGE

Vt_module = PV.N_cells * PV.k * PV.T / PV.q;

voc_equation = @(V) ...
    params.Iph ...
    - params.I01 * expm1(V / (params.n1 * Vt_module)) ...
    - params.I02 * expm1(V / (params.n2 * Vt_module)) ...
    - V / params.Rsh;

% Estimate Voc from the fitted model
Voc_upper = 50;  % Safe upper search bound in volts

Voc_module = fzero(voc_equation, [0, Voc_upper]);

%% 4. GENERATE ARRAY VOLTAGE POINTS

Voc_array = N_series * Voc_module;

V_array = linspace(0, Voc_array, 400);

I_array = zeros(size(V_array));

%% 5. CALCULATE ARRAY CURRENT

for k = 1:length(V_array)

    % Voltage across one module in a series string
    V_module = V_array(k) / N_series;

    % Current through one module
    I_module = pv_module_model(V_module, PV, params);

    % Parallel strings add their currents
    I_array(k) = N_parallel * I_module;

end

%% 6. CALCULATE ARRAY POWER

P_array = V_array .* I_array;

[Pmax_array, idx] = max(P_array);

Vmp_array = V_array(idx);
Imp_array = I_array(idx);

Isc_array = I_array(1);

%% 7. DISPLAY RESULTS

fprintf('\nARRAY ELECTRICAL PARAMETERS\n');
fprintf('------------------------------------\n');

fprintf('Open circuit voltage : %.3f V\n', Voc_array);
fprintf('Short circuit current: %.3f A\n', Isc_array);

fprintf('\nMAXIMUM POWER POINT\n');
fprintf('------------------------------------\n');

fprintf('Maximum power        : %.3f W\n', Pmax_array);
fprintf('Voltage at MPP       : %.3f V\n', Vmp_array);
fprintf('Current at MPP       : %.3f A\n', Imp_array);

fprintf('\n====================================\n');

%% 8. PLOT ARRAY I-V CHARACTERISTIC

figure;

plot(V_array, I_array, 'b', 'LineWidth', 2);

grid on;
xlabel('Array Voltage (V)');
ylabel('Array Current (A)');
title('2S2P PV Array I-V Characteristic');

%% 9. PLOT ARRAY P-V CHARACTERISTIC

figure;

plot(V_array, P_array, 'r', 'LineWidth', 2);
hold on;

plot(Vmp_array, Pmax_array, 'ko', ...
    'MarkerFaceColor', 'g', 'MarkerSize', 8);

grid on;
xlabel('Array Voltage (V)');
ylabel('Array Power (W)');
title('2S2P PV Array P-V Characteristic');

legend('Array P-V Curve', 'Maximum Power Point', ...
    'Location', 'best');

%% 10. SAVE RESULTS

array_results.N_series = N_series;
array_results.N_parallel = N_parallel;
array_results.V_array = V_array;
array_results.I_array = I_array;
array_results.P_array = P_array;

array_results.Voc = Voc_array;
array_results.Isc = Isc_array;
array_results.Pmax = Pmax_array;
array_results.Vmp = Vmp_array;
array_results.Imp = Imp_array;

save('2s2p_array_results.mat', 'array_results');

fprintf('\nArray results saved successfully.\n');
