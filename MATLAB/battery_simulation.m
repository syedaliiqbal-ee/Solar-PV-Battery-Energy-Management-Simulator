
clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

hour = solarData.Hour;
solarPower = solarData.PV_Power_kW;
loadPower = loadData.Load_Power_kW;

%% Battery Parameters
batteryCapacity = 10;       % kWh
initialSOC = 20;            % %
minSOC = 20;                % %
maxSOC = 90;                % %

maxChargePower = 2;         % kW
maxDischargePower = 2;      % kW

chargeEfficiency = 0.95;
dischargeEfficiency = 0.95;

dt = 1;                     % Hourly interval

%% Calculate Battery Energy Limits
maxBatteryEnergy = batteryCapacity * maxSOC / 100;
minBatteryEnergy = batteryCapacity * minSOC / 100;

batteryEnergy = batteryCapacity * initialSOC / 100;

%% Initialize Variables
n = length(hour);

batteryCharge = zeros(n,1);
batteryDischarge = zeros(n,1);
SOC = zeros(n,1);

gridImport = zeros(n,1);
gridExport = zeros(n,1);

%% Battery Energy Management
for k = 1:n

    surplus = max(solarPower(k) - loadPower(k), 0);
    deficit = max(loadPower(k) - solarPower(k), 0);

    % Battery Charging
    if surplus > 0

        availableCapacity = ...
            (maxBatteryEnergy - batteryEnergy) ...
            / (chargeEfficiency * dt);

        batteryCharge(k) = min([surplus, ...
            maxChargePower, availableCapacity]);

        batteryEnergy = batteryEnergy + ...
            batteryCharge(k) * chargeEfficiency * dt;

        gridExport(k) = surplus - batteryCharge(k);

    % Battery Discharging
    elseif deficit > 0

        availableEnergy = ...
            (batteryEnergy - minBatteryEnergy) ...
            * dischargeEfficiency / dt;

        batteryDischarge(k) = min([deficit, ...
            maxDischargePower, availableEnergy]);

        batteryEnergy = batteryEnergy - ...
            batteryDischarge(k) / dischargeEfficiency * dt;

        gridImport(k) = deficit - batteryDischarge(k);

    end

    % Calculate State of Charge
    SOC(k) = batteryEnergy / batteryCapacity * 100;

end

%% Display Simulation Results
results = table(hour, solarPower, loadPower, ...
    batteryCharge, batteryDischarge, SOC, ...
    gridImport, gridExport);

disp(results);

%% Plot Battery SOC
timeSOC = [0; hour + dt];
SOCplot = [initialSOC; SOC];

figure;

plot(timeSOC, SOCplot, '-o', 'LineWidth', 2);

xlabel('Hour of Day');
ylabel('Battery SOC (%)');
title('Battery State of Charge Throughout the Day');

grid on;
xlim([0 24]);
ylim([0 100]);
xticks(0:2:24);
%% Plot Grid Interaction
figure;

bar(hour, [gridImport, -gridExport]);

xlabel('Hour of Day');
ylabel('Power (kW)');
title('Grid Import and Export');

legend('Grid Import', 'Grid Export');
grid on;

%% Energy Summary
fprintf('\n--- Battery Simulation Summary ---\n');

fprintf('Final Battery SOC: %.2f %%\n', SOC(end));

fprintf('Total Battery Charging: %.2f kWh\n', ...
    sum(batteryCharge) * dt);

fprintf('Total Battery Discharging: %.2f kWh\n', ...
    sum(batteryDischarge) * dt);

fprintf('Total Grid Import: %.2f kWh\n', ...
    sum(gridImport) * dt);

fprintf('Total Grid Export: %.2f kWh\n', ...
    sum(gridExport) * dt);
%% Energy Balance Validation

powerBalanceError = solarPower + batteryDischarge + gridImport ...
    - loadPower - batteryCharge - gridExport;

initialBatteryEnergy = batteryCapacity * initialSOC / 100;

actualFinalBatteryEnergy = SOC(end) / 100 * batteryCapacity;

calculatedFinalBatteryEnergy = initialBatteryEnergy ...
    + sum(batteryCharge) * chargeEfficiency * dt ...
    - sum(batteryDischarge) / dischargeEfficiency * dt;

fprintf('\n--- Energy Balance Validation ---\n');

fprintf('Maximum hourly balance error: %.8f kW\n', ...
    max(abs(powerBalanceError)));

fprintf('Calculated final battery energy: %.4f kWh\n', ...
    calculatedFinalBatteryEnergy);

fprintf('Actual final battery energy: %.4f kWh\n', ...
    actualFinalBatteryEnergy);

fprintf('Battery energy balance error: %.8f kWh\n', ...
    actualFinalBatteryEnergy - calculatedFinalBatteryEnergy);
%% System Performance Indicators

% Direct Solar Energy Used by Building
directPVToLoad = min(solarPower, loadPower);
directPVEnergy = sum(directPVToLoad) * dt;

% Total Daily Energy
totalSolarEnergy = sum(solarPower) * dt;
totalLoadEnergy = sum(loadPower) * dt;

% Battery and Grid Energy
totalBatteryCharge = sum(batteryCharge) * dt;
totalBatteryDischarge = sum(batteryDischarge) * dt;

totalGridImport = sum(gridImport) * dt;
totalGridExport = sum(gridExport) * dt;

% Solar Self-Consumption
solarSelfConsumed = directPVEnergy + totalBatteryCharge;

solarSelfConsumptionRatio = ...
    (solarSelfConsumed / totalSolarEnergy) * 100;

% Building Energy Supply
PVandBatterySupply = directPVEnergy + totalBatteryDischarge;

localSupplyShare = ...
    (PVandBatterySupply / totalLoadEnergy) * 100;

gridDependency = ...
    (totalGridImport / totalLoadEnergy) * 100;

%% Display Performance Indicators

fprintf('\n--- System Performance Indicators ---\n');

fprintf('Direct Solar Energy Used: %.2f kWh\n', directPVEnergy);

fprintf('Solar Self-Consumption Ratio: %.2f %%\n', ...
    solarSelfConsumptionRatio);

fprintf('Load Served by PV and Battery: %.2f %%\n', ...
    localSupplyShare);

fprintf('Grid Dependency: %.2f %%\n', gridDependency);

fprintf('Total Solar Generation: %.2f kWh\n', totalSolarEnergy);

fprintf('Total Building Demand: %.2f kWh\n', totalLoadEnergy);


%% Complete System Energy Balance

% Battery Conversion Losses
chargingLoss = totalBatteryCharge * (1 - chargeEfficiency);

dischargingLoss = totalBatteryDischarge * ...
    (1 / dischargeEfficiency - 1);

totalBatteryLoss = chargingLoss + dischargingLoss;

% Total Energy Entering the System
totalEnergyInput = totalSolarEnergy + totalGridImport ...
    + initialBatteryEnergy;

% Total Energy Accounted For
totalEnergyOutput = totalLoadEnergy + totalGridExport ...
    + actualFinalBatteryEnergy + totalBatteryLoss;

% Energy Balance Error
systemBalanceError = totalEnergyInput - totalEnergyOutput;

%% Display Results

fprintf('\n--- Complete System Energy Balance ---\n');

fprintf('Total Energy Input: %.4f kWh\n', totalEnergyInput);

fprintf('Building Energy Consumption: %.4f kWh\n', ...
    totalLoadEnergy);

fprintf('Grid Energy Export: %.4f kWh\n', totalGridExport);

fprintf('Final Battery Stored Energy: %.4f kWh\n', ...
    actualFinalBatteryEnergy);

fprintf('Total Battery Conversion Losses: %.4f kWh\n', ...
    totalBatteryLoss);

fprintf('Total Energy Accounted For: %.4f kWh\n', ...
    totalEnergyOutput);

fprintf('System Energy Balance Error: %.8f kWh\n', ...
    systemBalanceError);


%% Scenario Comparison: With vs Without Battery

% Scenario 1: Without Battery
gridImportNoBattery = max(loadPower - solarPower, 0);
gridExportNoBattery = max(solarPower - loadPower, 0);

totalImportNoBattery = sum(gridImportNoBattery) * dt;
totalExportNoBattery = sum(gridExportNoBattery) * dt;

% Scenario 2: With Battery
totalImportWithBattery = sum(gridImport) * dt;
totalExportWithBattery = sum(gridExport) * dt;

% Grid Import Reduction
importReduction = totalImportNoBattery ...
    - totalImportWithBattery;

importReductionPercentage = ...
    (importReduction / totalImportNoBattery) * 100;

%% Display Comparison

scenarioNames = ["Without Battery"; "With Battery"];

gridImportComparison = ...
    [totalImportNoBattery; totalImportWithBattery];

gridExportComparison = ...
    [totalExportNoBattery; totalExportWithBattery];

comparisonTable = table(scenarioNames, ...
    gridImportComparison, gridExportComparison);

disp('--- Scenario Comparison ---');
disp(comparisonTable);

fprintf('Grid Import Reduction: %.2f kWh\n', ...
    importReduction);

fprintf('Grid Import Reduction: %.2f %%\n', ...
    importReductionPercentage);

%% Plot Comparison

figure;

bar([gridImportComparison, gridExportComparison]);

xticklabels(scenarioNames);

ylabel('Daily Energy (kWh)');
title('Grid Energy Comparison: With vs Without Battery');

legend('Grid Import', 'Grid Export', ...
    'Location', 'best');

grid on;


%% Export Final Simulation Results

% Save Hourly Simulation Data
writetable(results, ...
    '../data/final_hourly_simulation_results.csv');

% Prepare Performance Summary
metric = [
    "Total Solar Generation"
    "Total Building Demand"
    "Battery Charging"
    "Battery Discharging"
    "Grid Import"
    "Grid Export"
    "Initial Battery SOC"
    "Final Battery SOC"
    "Solar Self-Consumption Ratio"
    "Load Served by PV and Battery"
    "Grid Dependency"
    "Battery Conversion Losses"
    "System Energy Balance Error"
    ];

value = [
    totalSolarEnergy
    totalLoadEnergy
    totalBatteryCharge
    totalBatteryDischarge
    totalGridImport
    totalGridExport
    initialSOC
    SOC(end)
    solarSelfConsumptionRatio
    localSupplyShare
    gridDependency
    totalBatteryLoss
    systemBalanceError
    ];

unit = [
    "kWh"
    "kWh"
    "kWh"
    "kWh"
    "kWh"
    "kWh"
    "%"
    "%"
    "%"
    "%"
    "%"
    "kWh"
    "kWh"
    ];

summaryTable = table(metric, value, unit);

% Save Performance Summary
writetable(summaryTable, ...
    '../data/final_performance_summary.csv');

%% Confirmation
fprintf('\n--- Export Completed ---\n');

disp('Hourly simulation results saved.');
disp('Performance summary saved.');

disp(summaryTable);

