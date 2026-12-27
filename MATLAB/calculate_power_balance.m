clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

hour = solarData.Hour;
solarPower = solarData.PV_Power_kW;
loadPower = loadData.Load_Power_kW;

%% Calculate Power Balance
powerBalance = solarPower - loadPower;

surplusPower = max(powerBalance, 0);
deficitPower = max(-powerBalance, 0);

%% Display Results
results = table(hour, solarPower, loadPower, ...
    powerBalance, surplusPower, deficitPower);

disp(results);

%% Plot Surplus and Deficit
figure;

bar(hour, [surplusPower, -deficitPower]);

xlabel('Hour of Day');
ylabel('Power (kW)');
title('Hourly Solar Power Surplus and Deficit');

legend('Surplus Power', 'Power Deficit');
grid on;
xlim([-0.5 23.5]);

%% Calculate Total Energy
surplusEnergy = sum(surplusPower);
deficitEnergy = sum(deficitPower);

fprintf('\n--- Power Balance Summary ---\n');
fprintf('Total Surplus Energy: %.2f kWh\n', surplusEnergy);
fprintf('Total Deficit Energy: %.2f kWh\n', deficitEnergy);