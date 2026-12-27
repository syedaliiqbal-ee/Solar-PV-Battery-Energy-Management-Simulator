clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

%% Compare Solar Generation and Load Demand
figure;

plot(solarData.Hour, solarData.PV_Power_kW, ...
    '-o', 'LineWidth', 2);

hold on;

plot(loadData.Hour, loadData.Load_Power_kW, ...
    '-s', 'LineWidth', 2);

xlabel('Hour of Day');
ylabel('Power (kW)');
title('Solar Generation vs Building Load');

legend('Solar Generation', 'Building Load', ...
    'Location', 'best');

grid on;
xlim([0 23]);

hold off;

%% Calculate Daily Energy
solarEnergy = sum(solarData.PV_Power_kW);
loadEnergy = sum(loadData.Load_Power_kW);

fprintf('Daily Solar Energy: %.2f kWh\n', solarEnergy);
fprintf('Daily Building Demand: %.2f kWh\n', loadEnergy);
fprintf('Energy Difference: %.2f kWh\n', ...
    solarEnergy - loadEnergy);