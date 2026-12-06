
%% VALIDATE TWO-DIODE MODEL AGAINST DIGITIZED DATA

clear;
clc;
close all;

%% 1. LOAD DATA AND FITTED PARAMETERS

data = readmatrix('Default Dataset.csv');

valid = isfinite(data(:,1)) & isfinite(data(:,2)) & ...
        data(:,1) >= 0 & data(:,2) >= 0;

V_data = data(valid,1);
I_data = data(valid,2);

[V_data, order] = sort(V_data);
I_data = I_data(order);

load('two_diode_fitted_parameters.mat','params','PV');

Vt = PV.N_cells * PV.k * PV.T / PV.q;

%% 2. CALCULATE MODEL OPEN-CIRCUIT VOLTAGE

voc_function = @(V) params.Iph ...
    - params.I01*expm1(V/(params.n1*Vt)) ...
    - params.I02*expm1(V/(params.n2*Vt)) ...
    - V/params.Rsh;

Voc_model = fzero(voc_function,[0,45]);

fprintf('Model open-circuit voltage: %.4f V\n',Voc_model);

%% 3. GENERATE MODEL I-V CURVE

V_fit = linspace(0,Voc_model,300);
I_fit = zeros(size(V_fit));

for k = 1:length(V_fit)-1

    V = V_fit(k);

    current_function = @(I) params.Iph ...
        - params.I01*expm1((V+I*params.Rs)/(params.n1*Vt)) ...
        - params.I02*expm1((V+I*params.Rs)/(params.n2*Vt)) ...
        - (V+I*params.Rs)/params.Rsh ...
        - I;

    I_fit(k) = fzero(current_function,[0,params.Iph]);

end

I_fit(end) = 0;

%% 4. CALCULATE MODEL MAXIMUM POWER

P_fit = V_fit .* I_fit;

[Pmax_model, idx] = max(P_fit);

Vmp_model = V_fit(idx);
Imp_model = I_fit(idx);

fprintf('\nMODEL PERFORMANCE\n');
fprintf('Maximum power: %.4f W\n',Pmax_model);
fprintf('Voltage at MPP: %.4f V\n',Vmp_model);
fprintf('Current at MPP: %.4f A\n',Imp_model);

%% 5. CALCULATE CURRENT PREDICTION ERROR

inside = V_data < Voc_model;

I_prediction = interp1(V_fit,I_fit,V_data(inside),'linear');

RMSE = sqrt(mean((I_prediction-I_data(inside)).^2));

fprintf('\nCurrent prediction RMSE: %.5f A\n',RMSE);
fprintf('Data points within model Voc: %d of %d\n', ...
    sum(inside),length(V_data));

%% 6. PLOT COMPARISON

figure;

plot(V_data,I_data,'bo','MarkerSize',5);
hold on;

plot(V_fit,I_fit,'r-','LineWidth',2);

grid on;
xlabel('Voltage (V)');
ylabel('Current (A)');
title('Two-Diode Model Validation');

legend('Digitized data','Two-diode model', ...
       'Location','southwest');

%% 7. PLOT POWER CURVE

figure;

plot(V_fit,P_fit,'LineWidth',2);
grid on;

xlabel('Voltage (V)');
ylabel('Power (W)');
title('PV Module Power-Voltage Curve');

