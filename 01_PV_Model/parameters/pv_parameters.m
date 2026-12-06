
%% INTELLIGENT GLOBAL MPPT UNDER PARTIAL SHADING
% File: pv_parameters.m
% Reference PV module: Canadian Solar CS6P-250P
% Environment: MATLAB R2024a
%
% Purpose:
% Store module specifications, physical constants,
% environmental conditions and validation targets.
%
% IMPORTANT:
% Datasheet values are reference specifications.
% Diode model parameters will be extracted separately.

clear;
clc;

%% 1. MODULE IDENTIFICATION

PV.name = 'Canadian Solar CS6P-250P';
PV.manufacturer = 'Canadian Solar';
PV.technology = 'Polycrystalline Silicon';

%% 2. ELECTRICAL SPECIFICATIONS AT STC

PV.Pmax = 250;              % Maximum power (W)
PV.Vmp  = 30.1;             % Voltage at maximum power (V)
PV.Imp  = 8.30;             % Current at maximum power (A)

PV.Voc  = 37.2;             % Open-circuit voltage (V)
PV.Isc  = 8.87;             % Short-circuit current (A)

%% 3. STANDARD TEST CONDITIONS

PV.G_STC = 1000;            % Irradiance (W/m^2)
PV.T_STC_C = 25;            % Cell temperature (deg C)
PV.T_STC_K = 298.15;        % Cell temperature (K)
PV.AM = 1.5;                % Air mass

%% 4. TEMPERATURE COEFFICIENTS

% Fractional change per degree Celsius

PV.alpha_Isc = 0.00065;     % Isc: +0.065 %/deg C
PV.beta_Voc = -0.0034;      % Voc: -0.34 %/deg C
PV.gamma_Pmax = -0.0043;    % Pmax: -0.43 %/deg C

PV.NOCT_C = 45;             % Nominal operating cell temperature (deg C)

%% 5. PHYSICAL MODULE CONFIGURATION

PV.N_cells = 60;            % Total number of cells
PV.N_bypass_diodes = 3;     % Bypass diodes per module
PV.cells_per_substring = 20;

%% 6. PHYSICAL CONSTANTS

PV.q = 1.602176634e-19;     % Electron charge (C)
PV.k = 1.380649e-23;        % Boltzmann constant (J/K)

%% 7. INITIAL PV ARRAY CONFIGURATION

% Two modules in series per string.
% Two strings connected in parallel.

PV.array.N_series = 2;
PV.array.N_parallel = 2;

PV.array.N_modules = ...
    PV.array.N_series * PV.array.N_parallel;

PV.array.P_rated = ...
    PV.Pmax * PV.array.N_modules;

%% 8. INITIAL ENVIRONMENTAL CONDITIONS

PV.environment.irradiance = PV.G_STC;
PV.environment.temperature_C = PV.T_STC_C;

%% 9. MODEL PARAMETERS - TO BE IDENTIFIED

% These values must be obtained through parameter extraction.
% Do not assign arbitrary values.

PV.model.Rs = NaN;          % Series resistance (ohm)
PV.model.Rsh = NaN;         % Shunt resistance (ohm)
PV.model.Iph = NaN;         % Photocurrent (A)
PV.model.I01 = NaN;         % First diode saturation current (A)
PV.model.I02 = NaN;         % Second diode saturation current (A)
PV.model.n1 = NaN;          % First diode ideality factor
PV.model.n2 = NaN;          % Second diode ideality factor

PV.model.parameter_status = ...
    'Pending parameter extraction';

%% 10. VALIDATION TARGETS

PV.validation.max_Isc_error_percent = 1;
PV.validation.max_Voc_error_percent = 1;
PV.validation.max_Pmax_error_percent = 2;

%% 11. DISPLAY CONFIGURATION

fprintf('\n========================================\n');
fprintf('PV MODULE PARAMETERS LOADED\n');
fprintf('========================================\n');

fprintf('Module       : %s\n', PV.name);
fprintf('Rated Power  : %.2f W\n', PV.Pmax);
fprintf('Vmp          : %.2f V\n', PV.Vmp);
fprintf('Imp          : %.2f A\n', PV.Imp);
fprintf('Voc          : %.2f V\n', PV.Voc);
fprintf('Isc          : %.2f A\n', PV.Isc);

fprintf('\nArray Configuration: %dS%dP\n', ...
    PV.array.N_series, PV.array.N_parallel);

fprintf('Total Modules: %d\n', PV.array.N_modules);
fprintf('Array Rating : %.2f W\n', PV.array.P_rated);

fprintf('\nModel parameters: Pending extraction\n');
fprintf('========================================\n');
