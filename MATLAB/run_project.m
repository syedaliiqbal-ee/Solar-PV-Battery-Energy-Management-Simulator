
clc;
close all;

fprintf('\n====================================\n');
fprintf(' SOLAR PV + BATTERY SIMULATOR\n');
fprintf(' COMPLETE PROJECT EXECUTION\n');
fprintf('====================================\n');

%% STEP 1: Input Data Validation
fprintf('\nStep 1: Checking input datasets...\n');
run('check_input_data.m');

%% STEP 2: Plot Input Profiles
fprintf('\nStep 2: Plotting input profiles...\n');
run('plot_input_data.m');

%% STEP 3: Compare Solar and Load
fprintf('\nStep 3: Comparing solar and load...\n');
run('compare_profiles.m');

%% STEP 4: Calculate Power Balance
fprintf('\nStep 4: Calculating power surplus and deficit...\n');
run('calculate_power_balance.m');

%% STEP 5: Battery Capacity Analysis
fprintf('\nStep 5: Running battery capacity analysis...\n');
run('battery_capacity_analysis.m');

%% STEP 6: Battery Power Analysis
fprintf('\nStep 6: Running battery power analysis...\n');
run('battery_power_analysis.m');

%% STEP 7: Solar PV Capacity Analysis
fprintf('\nStep 7: Running PV capacity analysis...\n');
run('pv_capacity_analysis.m');

%% STEP 8: Building Load Analysis
fprintf('\nStep 8: Running building demand analysis...\n');
run('load_demand_analysis.m');

%% STEP 9: Main Simulation and Validation
fprintf('\nStep 9: Running main simulation and validation...\n');
run('validate_model.m');

%% STEP 10: Export Project Graphs
fprintf('\nStep 10: Exporting final graphs...\n');
run('export_project_figures.m');

%% STEP 11: Update Project README
fprintf('\nStep 11: Updating project documentation...\n');
run('create_readme.m');

%% COMPLETION
fprintf('\n====================================\n');
fprintf(' PROJECT EXECUTION COMPLETED\n');
fprintf(' Check data and figures folders.\n');
fprintf('====================================\n');
