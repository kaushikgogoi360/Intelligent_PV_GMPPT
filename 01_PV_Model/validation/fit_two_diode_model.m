
%% TWO-DIODE PV MODEL PARAMETER ESTIMATION
% Project: Intelligent Global MPPT under Partial Shading
% Reference: Digitized CS6P-250P I-V curve
% Method: Nonlinear least squares

clear;
clc;
close all;

%% 1. LOAD DIGITIZED DATA

data = readmatrix('Default Dataset.csv');

V_data = data(:,1);
I_data = data(:,2);

% Retain physically meaningful operating points
valid = isfinite(V_data) & isfinite(I_data) & ...
        V_data >= 0 & I_data >= 0;

V_data = V_data(valid);
I_data = I_data(valid);

% Sort in increasing voltage
[V_data, order] = sort(V_data);
I_data = I_data(order);

fprintf('Number of usable data points: %d\n', length(V_data));

%% 2. PV MODULE CONSTANTS

PV.N_cells = 60;
PV.k = 1.380649e-23;
PV.q = 1.602176634e-19;
PV.T = 298.15;

Vt = PV.N_cells * PV.k * PV.T / PV.q;

fprintf('Module thermal voltage: %.5f V\n', Vt);

%% 3. INITIAL PARAMETER ESTIMATES
% Optimization variables:
% p(1) = Iph
% p(2) = log10(I01)
% p(3) = log10(I02)
% p(4) = Rs
% p(5) = log10(Rsh)
% p(6) = n1
% p(7) = n2

p0 = [8.2, -9, -7, 0.2, 2.7, 1.2, 2.0];

%% 4. PARAMETER BOUNDS

lb = [7.5, -14, -14, 0, 1, 0.8, 1.5];
ub = [9.0,  -5,  -3, 1, 5, 1.8, 3.5];

%% 5. DEFINE MODEL RESIDUAL

residual = @(p) two_diode_residual( ...
    p, V_data, I_data, Vt);

%% 6. RUN NONLINEAR LEAST-SQUARES OPTIMIZATION

options = optimoptions('lsqnonlin', ...
    'Display','iter', ...
    'MaxIterations',3000, ...
    'MaxFunctionEvaluations',50000, ...
    'FunctionTolerance',1e-12, ...
    'StepTolerance',1e-12);

[p_fit,resnorm,residual_vector,exitflag,output] = ...
    lsqnonlin(residual,p0,lb,ub,options);

%% 7. CONVERT OPTIMIZED VARIABLES TO PHYSICAL PARAMETERS

params.Iph = p_fit(1);
params.I01 = 10^p_fit(2);
params.I02 = 10^p_fit(3);
params.Rs  = p_fit(4);
params.Rsh = 10^p_fit(5);
params.n1  = p_fit(6);
params.n2  = p_fit(7);

%% 8. DISPLAY RESULTS

fprintf('\n====================================\n');
fprintf('TWO-DIODE MODEL PARAMETER ESTIMATION\n');
fprintf('====================================\n');

fprintf('Photocurrent Iph : %.8f A\n',params.Iph);
fprintf('Diode current I01: %.8e A\n',params.I01);
fprintf('Diode current I02: %.8e A\n',params.I02);
fprintf('Series resistance: %.8f Ohm\n',params.Rs);
fprintf('Shunt resistance : %.8f Ohm\n',params.Rsh);
fprintf('Ideality factor n1: %.6f\n',params.n1);
fprintf('Ideality factor n2: %.6f\n',params.n2);

fprintf('\nResidual norm: %.8e\n',resnorm);
fprintf('Residual RMS: %.8e A\n', ...
    sqrt(mean(residual_vector.^2)));

fprintf('Exit flag: %d\n',exitflag);
fprintf('Iterations: %d\n',output.iterations);

%% 9. SAVE ESTIMATED PARAMETERS

save('two_diode_fitted_parameters.mat', ...
    'params','PV','p_fit','resnorm','exitflag');

fprintf('\nParameters saved successfully.\n');

%% 10. PLOT DIGITIZED DATA

figure;

plot(V_data,I_data,'bo','MarkerSize',5);
grid on;

xlabel('Voltage (V)');
ylabel('Current (A)');
title('Digitized PV Module I-V Data');

legend('Extracted data','Location','southwest');


%% LOCAL FUNCTION: TWO-DIODE EQUATION RESIDUAL

function r = two_diode_residual(p,V,I,Vt)

    Iph = p(1);
    I01 = 10^p(2);
    I02 = 10^p(3);
    Rs  = p(4);
    Rsh = 10^p(5);
    n1  = p(6);
    n2  = p(7);

    Vd = V + I.*Rs;

    diode1 = I01 .* expm1(Vd./(n1*Vt));
    diode2 = I02 .* expm1(Vd./(n2*Vt));

    I_model_balance = Iph - diode1 - diode2 - Vd./Rsh;

    r = I_model_balance - I;

end
