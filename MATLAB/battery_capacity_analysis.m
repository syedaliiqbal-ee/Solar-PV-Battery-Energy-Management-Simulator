
clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

hour = solarData.Hour;
solarPower = solarData.PV_Power_kW;
loadPower = loadData.Load_Power_kW;

dt = 1;

%% Common Battery Parameters
initialSOC = 20;
minSOC = 20;
maxSOC = 90;

maxChargePower = 2;
maxDischargePower = 2;

chargeEfficiency = 0.95;
dischargeEfficiency = 0.95;

%% Battery Capacity Scenarios
batteryCapacities = [5; 10; 15];

numberOfScenarios = length(batteryCapacities);

gridImportResults = zeros(numberOfScenarios,1);
gridExportResults = zeros(numberOfScenarios,1);
finalSOCResults = zeros(numberOfScenarios,1);
importReductionResults = zeros(numberOfScenarios,1);

%% Grid Import Without Battery
gridImportNoBattery = ...
    sum(max(loadPower - solarPower, 0)) * dt;

%% Run Each Battery Scenario
for scenario = 1:numberOfScenarios

    batteryCapacity = batteryCapacities(scenario);

    maxBatteryEnergy = batteryCapacity * maxSOC / 100;
    minBatteryEnergy = batteryCapacity * minSOC / 100;

    batteryEnergy = batteryCapacity * initialSOC / 100;

    gridImport = zeros(length(hour),1);
    gridExport = zeros(length(hour),1);

    SOC = zeros(length(hour),1);

    for k = 1:length(hour)

        surplus = max(solarPower(k) - loadPower(k), 0);
        deficit = max(loadPower(k) - solarPower(k), 0);

        % Charging
        if surplus > 0

            availableCapacity = ...
                (maxBatteryEnergy - batteryEnergy) ...
                / (chargeEfficiency * dt);

            batteryCharge = min([surplus, ...
                maxChargePower, availableCapacity]);

            batteryEnergy = batteryEnergy + ...
                batteryCharge * chargeEfficiency * dt;

            gridExport(k) = surplus - batteryCharge;

        % Discharging
        elseif deficit > 0

            availableEnergy = ...
                (batteryEnergy - minBatteryEnergy) ...
                * dischargeEfficiency / dt;

            batteryDischarge = min([deficit, ...
                maxDischargePower, availableEnergy]);

            batteryEnergy = batteryEnergy - ...
                batteryDischarge / dischargeEfficiency * dt;

            gridImport(k) = deficit - batteryDischarge;

        end

        SOC(k) = batteryEnergy / batteryCapacity * 100;

    end

    %% Store Scenario Results

    gridImportResults(scenario) = sum(gridImport) * dt;

    gridExportResults(scenario) = sum(gridExport) * dt;

    finalSOCResults(scenario) = SOC(end);

    importReductionResults(scenario) = ...
        (gridImportNoBattery - gridImportResults(scenario)) ...
        / gridImportNoBattery * 100;

end

%% Display Results

comparisonTable = table( ...
    batteryCapacities, ...
    gridImportResults, ...
    gridExportResults, ...
    finalSOCResults, ...
    importReductionResults, ...
    'VariableNames', {'BatteryCapacity_kWh', ...
    'GridImport_kWh', 'GridExport_kWh', ...
    'FinalSOC_Percent', 'ImportReduction_Percent'});

disp('--- Battery Capacity Analysis ---');
disp(comparisonTable);

%% Plot Grid Import Comparison

figure;

bar(batteryCapacities, gridImportResults);

hold on;
yline(gridImportNoBattery, '--', 'Without Battery');

xlabel('Battery Capacity (kWh)');
ylabel('Daily Grid Import (kWh)');
title('Effect of Battery Capacity on Grid Import');

xticks(batteryCapacities);
grid on;

hold off;
