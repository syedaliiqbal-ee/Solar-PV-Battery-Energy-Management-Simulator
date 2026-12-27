
clc;
clear;
close all;

%% Import Solar Generation Data

solarData = readtable('../data/solar_profile.csv');

%% Import Building Load Data

loadData = readtable('../data/load_profile.csv');

%% Display Imported Data

disp('Solar Generation Data:');
disp(solarData);

disp('Building Load Data:');
disp(loadData);

%% Check Number of Data Points

if height(solarData) == 24 && height(loadData) == 24
    disp('Both datasets contain 24 hourly records.');
else
    disp('Error: Check the number of records in your CSV files.');
end

%% Check Hour Alignment

if isequal(solarData.Hour, loadData.Hour)
    disp('Both datasets have matching hourly values.');
else
    disp('Error: The hour values do not match.');
end

%% Check for Negative Power Values

if any(solarData.PV_Power_kW < 0)
    disp('Error: Negative solar power detected.');
else
    disp('Solar power data is valid.');
end

if any(loadData.Load_Power_kW < 0)
    disp('Error: Negative building load detected.');
else
    disp('Building load data is valid.');
end

%% Calculate Daily Energy

solarEnergy = sum(solarData.PV_Power_kW);
loadEnergy = sum(loadData.Load_Power_kW);

fprintf('\n--- Daily Energy Summary ---\n');
fprintf('Total solar energy = %.2f kWh\n', solarEnergy);
fprintf('Total building energy demand = %.2f kWh\n', loadEnergy);
