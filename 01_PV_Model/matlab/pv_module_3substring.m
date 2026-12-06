
function [V_module, bypassed] = pv_module_3substring(I, G, params, PV)
% PV_MODULE_3SUBSTRING
% Three 20-cell substrings connected in series.
% Each substring has an antiparallel bypass diode.
%
% I      : Module current (A), scalar or vector
% G      : [G1 G2 G3], substring irradiances (W/m^2)
% params : Fitted 60-cell two-diode parameters
% PV     : Structure containing T, k, q
%
% V_module : Module terminal voltage (V)
% bypassed : Logical array indicating bypass conduction
%
% Bypass diode approximation: fixed forward voltage of 0.5 V.
% Reverse breakdown of PV cells is not modelled.

%% 1. INPUT VALIDATION

if nargin ~= 4
    error('Four inputs required: I, G, params, PV.');
end

if ~isnumeric(I) || ~isreal(I) || ...
        any(~isfinite(I(:))) || any(I(:) < 0)
    error('I must contain finite, nonnegative current values.');
end

if ~isnumeric(G) || numel(G) ~= 3 || ...
        any(~isfinite(G(:))) || any(G(:) < 0) || ...
        any(G(:) > 1200)
    error('G must contain three irradiances between 0 and 1200 W/m^2.');
end

required = {'Iph','I01','I02','Rs','Rsh','n1','n2'};

for j = 1:numel(required)
    if ~isfield(params, required{j})
        error('Missing parameter: %s', required{j});
    end
end

if ~isfield(PV,'T') || ~isfield(PV,'k') || ~isfield(PV,'q')
    error('PV must contain T, k and q.');
end

if PV.T <= 0 || PV.k <= 0 || PV.q <= 0
    error('Temperature and physical constants must be positive.');
end

%% 2. SUBSTRING PARAMETERS

N_cells_sub = 20;

% Approximate bypass diode forward voltage
Vf_bypass = 0.5;

% Thermal voltage of 20 cells in series
Vt_sub = N_cells_sub * PV.k * PV.T / PV.q;

% Resistance scaling for one-third of the module
Rs_sub = params.Rs / 3;
Rsh_sub = params.Rsh / 3;

% Preserve input dimensions
I_original = I;
I = I(:);
G = G(:).';

N = numel(I);

V_module = zeros(N,1);
bypassed = false(N,3);

%% 3. CALCULATE EACH SUBSTRING VOLTAGE

for s = 1:3

    % Photocurrent scales approximately linearly with irradiance
    Iph_sub = params.Iph * G(s) / 1000;

    for j = 1:N

        I_required = I(j);

        % Internal junction voltage U
        %
        % U = V_sub + I*Rs_sub

        current_equation = @(U) ...
            Iph_sub ...
            - params.I01 * expm1(U/(params.n1*Vt_sub)) ...
            - params.I02 * expm1(U/(params.n2*Vt_sub)) ...
            - U/Rsh_sub ...
            - I_required;

        % Internal junction voltage at the bypass clamp
        U_clamp = -Vf_bypass + I_required*Rs_sub;

        f_clamp = current_equation(U_clamp);

        % If the PV substring cannot supply the required
        % current above the clamp voltage, bypass conduction occurs.

        if f_clamp < 0

            V_sub = -Vf_bypass;
            bypassed(j,s) = true;

        else

            % Open-circuit side of the voltage search interval
            U_upper = 20;

            f_upper = current_equation(U_upper);

            if f_upper > 0
                error('Could not bracket substring voltage root.');
            end

            if abs(f_clamp) < 1e-12
                U = U_clamp;
            else
                U = fzero(current_equation, ...
                    [U_clamp, U_upper]);
            end

            % Convert internal voltage to terminal voltage
            V_sub = U - I_required*Rs_sub;

        end

        % Three substrings are connected in series
        V_module(j) = V_module(j) + V_sub;

    end
end

%% 4. RESTORE ORIGINAL DIMENSIONS

V_module = reshape(V_module, size(I_original));

end
