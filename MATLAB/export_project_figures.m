
clc;
clear;
close all;

%% Import Project Data

solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

simData = readtable( ...
    '../data/final_hourly_simulation_results.csv');

hour = simData.hour;

%% Figure 1: Solar Generation vs Building Load

figure('Color','w');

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
set(gcf, 'Color', 'w');

set(gca, 'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'GridColor', [0.7 0.7 0.7]);

set(findall(gcf, 'Type', 'text'), 'Color', 'k');

exportgraphics(gcf, ...
    '../figures/01_solar_vs_load.png', ...
    'Resolution', 300);

%% Figure 2: Battery State of Charge

timeSOC = [0; hour + 1];
SOCplot = [20; simData.SOC];

figure('Color','w');

plot(timeSOC, SOCplot, '-o', 'LineWidth', 2);

xlabel('Hour of Day');
ylabel('Battery SOC (%)');
title('Battery State of Charge');

grid on;
xlim([0 24]);
ylim([0 100]);
set(gcf, 'Color', 'w');

set(gca, 'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'GridColor', [0.7 0.7 0.7]);

set(findall(gcf, 'Type', 'text'), 'Color', 'k');
exportgraphics(gcf, ...
    '../figures/02_battery_SOC.png', ...
    'Resolution', 300);

%% Figure 3: Grid Import and Export

figure('Color','w');

bar(hour, [simData.gridImport, -simData.gridExport]);

xlabel('Hour of Day');
ylabel('Power (kW)');
title('Grid Import and Export');

legend('Grid Import', 'Grid Export');

grid on;
xlim([-0.5 23.5]);
set(gcf, 'Color', 'w');

set(gca, 'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'GridColor', [0.7 0.7 0.7]);

set(findall(gcf, 'Type', 'text'), 'Color', 'k');
exportgraphics(gcf, ...
    '../figures/03_grid_interaction.png', ...
    'Resolution', 300);

%% Figure 4: Grid Comparison

gridImportNoBattery = ...
    sum(max(loadData.Load_Power_kW ...
    - solarData.PV_Power_kW, 0));

gridExportNoBattery = ...
    sum(max(solarData.PV_Power_kW ...
    - loadData.Load_Power_kW, 0));

gridImportWithBattery = sum(simData.gridImport);
gridExportWithBattery = sum(simData.gridExport);

figure('Color','w');

bar([gridImportNoBattery, gridExportNoBattery; ...
    gridImportWithBattery, gridExportWithBattery]);

xticklabels({'Without Battery', 'With Battery'});

ylabel('Daily Energy (kWh)');
title('Grid Energy Comparison');

legend('Grid Import', 'Grid Export', ...
    'Location', 'best');

grid on;
set(gcf, 'Color', 'w');

set(gca, 'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'GridColor', [0.7 0.7 0.7]);

set(findall(gcf, 'Type', 'text'), 'Color', 'k');

exportgraphics(gcf, ...
    '../figures/04_grid_comparison.png', ...
    'Resolution', 300);

%% Confirmation

disp('All four project graphs exported successfully.');
disp('Check the figures folder.');
