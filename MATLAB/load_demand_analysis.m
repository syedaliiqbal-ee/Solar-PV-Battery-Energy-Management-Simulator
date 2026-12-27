
clc;
clear;
close all;

%% Import Data
solarData = readtable('../data/solar_profile.csv');
loadData = readtable('../data/load_profile.csv');

solarPower = solarData.PV_Power_kW;
loadPower = loadData.Load_Power_kW;

dt = 1;

%% Battery Parameters
batteryCapacity = 10;

initialSOC = 20;
minSOC = 20;
maxSOC = 90;

maxChargePower = 2;
maxDischargePower = 2;

chargeEfficiency = 0.95;
dischargeEfficiency = 0.95;

%% Building Demand Scenarios
loadScales = [0.8; 1.0; 1.2];

nScenarios = length(loadScales);
nHours = length(solarPower);

%% Initialize Results
gridImportNoBattery = zeros(nScenarios,1);
gridImportWithBattery = zeros(nScenarios,1);
gridExportWithBattery = zeros(nScenarios,1);
finalSOCResults = zeros(nScenarios,1);

%% Run Each Demand Scenario
for scenario = 1:nScenarios

    scenarioLoad = loadPower * loadScales(scenario);

    % Grid import without battery
    gridImportNoBattery(scenario) = ...
        sum(max(scenarioLoad - solarPower, 0)) * dt;

    % Initialize battery
    maxBatteryEnergy = batteryCapacity * maxSOC / 100;
    minBatteryEnergy = batteryCapacity * minSOC / 100;

    batteryEnergy = batteryCapacity * initialSOC / 100;

    gridImport = zeros(nHours,1);
    gridExport = zeros(nHours,1);

    %% Energy Management
    for k = 1:nHours

        surplus = max(solarPower(k) - scenarioLoad(k), 0);
        deficit = max(scenarioLoad(k) - solarPower(k), 0);

        % Battery Charging
        if surplus > 0

            availableCapacity = ...
                (maxBatteryEnergy - batteryEnergy) ...
                / (chargeEfficiency * dt);

            batteryCharge = min([surplus, ...
                maxChargePower, availableCapacity]);

            batteryEnergy = batteryEnergy + ...
                batteryCharge * chargeEfficiency * dt;

            gridExport(k) = surplus - batteryCharge;

        % Battery Discharging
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

    end

    %% Store Results
    gridImportWithBattery(scenario) = sum(gridImport) * dt;

    gridExportWithBattery(scenario) = sum(gridExport) * dt;

    finalSOCResults(scenario) = ...
        batteryEnergy / batteryCapacity * 100;

end

%% Calculate Grid Import Reduction
importReduction = ...
    (gridImportNoBattery - gridImportWithBattery) ...
    ./ gridImportNoBattery * 100;

%% Display Results
loadPercentage = loadScales * 100;
dailyLoadEnergy = sum(loadPower) * loadScales * dt;

resultsTable = table(loadPercentage, dailyLoadEnergy, ...
    gridImportNoBattery, gridImportWithBattery, ...
    gridExportWithBattery, finalSOCResults, ...
    importReduction, ...
    'VariableNames', {'LoadLevel_Percent', ...
    'DailyLoad_kWh', 'ImportWithoutBattery_kWh', ...
    'ImportWithBattery_kWh', 'ExportWithBattery_kWh', ...
    'FinalSOC_Percent', 'ImportReduction_Percent'});

disp('--- Building Demand Analysis ---');
disp(resultsTable);

%% Plot Comparison
figure;

bar(loadPercentage, ...
    [gridImportNoBattery, gridImportWithBattery], ...
    'grouped');

xlabel('Building Demand (%)');
ylabel('Daily Grid Import (kWh)');
title('Effect of Building Demand on Grid Import');

legend('Without Battery', 'With Battery', ...
    'Location', 'best');

xticks(loadPercentage);
grid on;
