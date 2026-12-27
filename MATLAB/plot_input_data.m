clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

%% Plot Solar Generation
figure;

plot(solarData.Hour, solarData.PV_Power_kW, ...
    '-o', 'LineWidth', 2);

xlabel('Hour of Day');
ylabel('Solar Power (kW)');
title('Hourly Solar PV Generation');
grid on;
xlim([0 23]);

%% Plot Building Load
figure;

plot(loadData.Hour, loadData.Load_Power_kW, ...
    '-o', 'LineWidth', 2);

xlabel('Hour of Day');
ylabel('Load Power (kW)');
title('Hourly Building Electricity Demand');
grid on;
xlim([0 23]);