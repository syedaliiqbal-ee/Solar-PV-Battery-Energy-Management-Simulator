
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

%% Battery Parameters
batteryCapacity = 10;

initialSOC = 20;
minSOC = 20;
maxSOC = 90;

chargeEfficiency = 0.95;
dischargeEfficiency = 0.95;

%% Power Limit Scenarios
powerLimits = [0.5; 1; 1.5; 2; 3];

nScenarios = length(powerLimits);
nHours = length(hour);

%% Initialize Results
gridImportResults = zeros(nScenarios,1);
gridExportResults = zeros(nScenarios,1);
finalSOCResults = zeros(nScenarios,1);

%% No Battery Reference
gridImportNoBattery = ...
    sum(max(loadPower - solarPower, 0)) * dt;

%% Run Simulation for Each Power Limit
for scenario = 1:nScenarios

    maxChargePower = powerLimits(scenario);
    maxDischargePower = powerLimits(scenario);

    maxBatteryEnergy = batteryCapacity * maxSOC / 100;
    minBatteryEnergy = batteryCapacity * minSOC / 100;

    batteryEnergy = batteryCapacity * initialSOC / 100;

    batteryCharge = zeros(nHours,1);
    batteryDischarge = zeros(nHours,1);

    gridImport = zeros(nHours,1);
    gridExport = zeros(nHours,1);

    SOC = zeros(nHours,1);

    for k = 1:nHours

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

        SOC(k) = batteryEnergy / batteryCapacity * 100;

    end

    %% Save Results
    gridImportResults(scenario) = sum(gridImport) * dt;
    gridExportResults(scenario) = sum(gridExport) * dt;
    finalSOCResults(scenario) = SOC(end);

end

%% Calculate Grid Import Reduction
importReduction = ...
    (gridImportNoBattery - gridImportResults) ...
    / gridImportNoBattery * 100;

%% Display Results
resultsTable = table(powerLimits, ...
    gridImportResults, gridExportResults, ...
    finalSOCResults, importReduction, ...
    'VariableNames', {'PowerLimit_kW', ...
    'GridImport_kWh', 'GridExport_kWh', ...
    'FinalSOC_Percent', 'ImportReduction_Percent'});

disp('--- Battery Power Analysis ---');
disp(resultsTable);

%% Plot Results
figure;

bar(powerLimits, gridImportResults);

hold on;
yline(gridImportNoBattery, '--', 'Without Battery');

xlabel('Maximum Charge/Discharge Power (kW)');
ylabel('Daily Grid Import (kWh)');
title('Effect of Battery Power Rating on Grid Import');

xticks(powerLimits);
grid on;

hold off;
