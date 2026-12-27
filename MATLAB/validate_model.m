

clc;
close all;

%% Run Main Simulation
run('battery_simulation.m');

%% Set Validation Tolerance AFTER running simulation
tol = 1e-9;

%% Perform Validation Checks

checkNames = [
    "24 hourly records available"
    "Solar and load data are non-negative"
    "Battery SOC stays within limits"
    "Battery charging power stays within limit"
    "Battery discharging power stays within limit"
    "No simultaneous charging and discharging"
    "Grid import and export are non-negative"
    "Hourly power balance is satisfied"
    "Battery energy balance is satisfied"
    "Initial and final SOC are equal"
    ];

checkResults = [
    n == 24
    all(solarPower >= 0) && all(loadPower >= 0)
    all(SOC >= minSOC-tol & SOC <= maxSOC+tol)
    all(batteryCharge >= -tol & ...
    batteryCharge <= maxChargePower+tol)
    all(batteryDischarge >= -tol & ...
    batteryDischarge <= maxDischargePower+tol)
    all(~(batteryCharge > tol & batteryDischarge > tol))
    all(gridImport >= -tol & gridExport >= -tol)
    max(abs(powerBalanceError)) <= tol
    abs(systemBalanceError) <= tol
    abs(SOC(end)-initialSOC) <= tol
    ];

%% Display Results

validationResults = table( ...
    checkNames, checkResults, ...
    'VariableNames', {'ValidationCheck','Passed'});

disp('--- AUTOMATED MODEL VALIDATION ---');
disp(validationResults);

if all(checkResults)
    disp('ALL VALIDATION CHECKS PASSED.');
else
    disp('SOME VALIDATION CHECKS FAILED.');
end
%% Export Validation Report

writetable(validationResults, ...
    '../data/model_validation_results.csv');

disp('Validation report saved successfully.');