
function I = pv_module_model(V, PV, params)
% PV_MODULE_MODEL
%
% Description:
% Calculates the output current of a photovoltaic module
% using the two-diode equivalent circuit model.
%
% Project:
% Intelligent Global MPPT for Solar PV Systems
% Under Dynamic Partial Shading
%
% Reference module:
% Canadian Solar CS6P-250P (250 W)
%
% INPUTS:
% V      - Terminal voltage of PV module (V)
%          Can be a scalar or vector.
%
% PV     - PV module configuration structure.
%          Generated using pv_parameters.m
%
% params - Two-diode model parameter structure containing:
%          Iph, I01, I02, Rs, Rsh, n1, n2
%
% OUTPUT:
% I      - Corresponding PV output current (A)
%
% NOTE:
% Model parameters must be extracted before simulation.

%% =========================================================
%  1. CHECK INPUTS
% ==========================================================

if nargin ~= 3
    error('Three inputs required: V, PV, params.');
end

if ~isnumeric(V) || ~isreal(V) || any(~isfinite(V(:)))
    error('Voltage must contain finite real numeric values.');
end

if any(V(:) < 0)
    error('This implementation accepts nonnegative terminal voltage.');
end

requiredFields = {'Iph','I01','I02','Rs','Rsh','n1','n2'};

for k = 1:numel(requiredFields)

    field = requiredFields{k};

    if ~isfield(params, field)
        error('Missing parameter: %s', field);
    end

    if ~isscalar(params.(field)) || ...
            ~isfinite(params.(field))
        error('Parameter %s must be a finite scalar.', field);
    end

end

if params.Iph <= 0 || ...
   params.I01 <= 0 || ...
   params.I02 <= 0 || ...
   params.Rs < 0 || ...
   params.Rsh <= 0 || ...
   params.n1 <= 0 || ...
   params.n2 <= 0

    error('Invalid physical model parameters.');

end

if ~isfield(PV,'N_cells') || ...
   ~isfield(PV,'k') || ...
   ~isfield(PV,'q') || ...
   ~isfield(PV,'model') || ...
   ~isfield(PV.model,'T')

    error('PV structure is missing required fields.');

end

%% =========================================================
%  2. CALCULATE THERMAL VOLTAGE
% ==========================================================

T = PV.model.T;

% Boltzmann constant (J/K)
kB = PV.k;

% Electron charge (C)
q = PV.q;

% Number of series-connected cells
Ns = PV.N_cells;

% Thermal voltage of one cell
Vt_cell = (kB * T) / q;

% Thermal voltage of entire module
Vt_module = Ns * Vt_cell;

%% =========================================================
%  3. PREPARE VOLTAGE INPUT
% ==========================================================

originalSize = size(V);

V = V(:);

I = zeros(size(V));

% Upper current limit for numerical solution
I_upper = max(1.5 * params.Iph, 1);

%% =========================================================
%  4. SOLVE TWO-DIODE EQUATION
% ==========================================================

for idx = 1:numel(V)

    Vk = V(idx);

    % Nonlinear current equation:
    %
    % Iph - diode currents - shunt current - I = 0

    residual = @(current) ...
        params.Iph ...
        - params.I01 * ...
        (exp((Vk + current * params.Rs) / ...
        (params.n1 * Vt_module)) - 1) ...
        - params.I02 * ...
        (exp((Vk + current * params.Rs) / ...
        (params.n2 * Vt_module)) - 1) ...
        - (Vk + current * params.Rs) / params.Rsh ...
        - current;

    % Evaluate the equation at the lower and upper bounds
    f_lower = residual(0);

    f_upper = residual(I_upper);

    % Numerical root finding

    if abs(f_lower) < 1e-12

        I(idx) = 0;

    elseif f_lower * f_upper < 0

        I(idx) = fzero(residual, [0, I_upper]);

    else

        error(['No physical current root found at voltage %.4f V. ' ...
               'Check model parameters or voltage range.'], Vk);

    end

end

%% =========================================================
%  5. RESTORE ORIGINAL INPUT DIMENSIONS
% ==========================================================

I = reshape(I, originalSize);

end
