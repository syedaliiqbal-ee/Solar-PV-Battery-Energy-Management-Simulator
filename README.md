# MATLAB-Based Solar PV and Battery Energy Storage System Simulator

## 1. Project Overview
This project simulates a grid-connected solar PV system integrated with battery storage to supply a building's electricity demand.

The system uses MATLAB to analyse solar generation, building load, battery charging and discharging, and grid electricity import and export.

## 2. System Configuration
- Solar PV reference capacity: 5 kWp
- Battery capacity: 10 kWh
- Initial battery SOC: 20%
- Minimum battery SOC: 20%
- Maximum battery SOC: 90%
- Maximum charging power: 2 kW
- Maximum discharging power: 2 kW
- Charging efficiency: 95%
- Discharging efficiency: 95%
- Simulation duration: 24 hours
- Simulation interval: 1 hour

## 3. Energy Management Strategy
1. Solar generation supplies the building load first.
2. Excess solar energy charges the battery.
3. Remaining excess solar energy is exported to the grid.
4. When solar generation is insufficient, the battery supplies the deficit.
5. The grid supplies any remaining unmet demand.

## 4. Main Simulation Results
- Daily solar generation: 30.80 kWh
- Daily building demand: 35.50 kWh
- Battery charging energy: 7.37 kWh
- Battery discharging energy: 6.65 kWh
- Grid import: 12.55 kWh
- Grid export: 7.13 kWh
- Initial and final battery SOC: 20%
- Grid dependency: approximately 35.35%
- Solar self-consumption ratio: approximately 76.85%
- Grid import reduction compared with no battery: approximately 34.64%

## 5. Model Validation
The model has passed 10 automated validation checks covering battery limits, power balance, energy balance, grid interaction and initial/final battery SOC.

## 6. Model Assumptions and Limitations
- Solar and building load profiles are illustrative hourly datasets, not measured data.
- Alternative PV capacities are modelled by scaling the reference solar profile.
- Battery operation uses fixed charging and discharging efficiencies.
- Battery electrochemical behaviour and ageing are not modelled.
- Detailed converter switching, MPPT and inverter dynamics are outside the current model scope.
- Grid charging of the battery is disabled.

## 7. Software
- MATLAB
- CSV input datasets

## 8. Project Status
The simplified 24-hour energy-management simulation, performance studies, result exports and automated validation have been completed.

## 9. How to Run the Project

### Requirements
- MATLAB
- The project files and CSV datasets included in this repository

### Execution Steps

1. Download or clone this repository.
2. Extract the project folder.
3. Open MATLAB.
4. Navigate to the project's `MATLAB` directory.
5. Ensure that the `data`, `figures`, and `documentation` folders remain in the parent project directory.
6. Open `run_project.m`.
7. Click Run.

The master execution script runs the input-data checks, simulation analyses, battery validation, graph generation and documentation update.

### Output Files

The simulation generates:
- Hourly simulation results in `data/`.
- Performance summary in `data/`.
- Model validation results in `data/`.
- Simulation graphs in `figures/`.

### Main Execution File

`MATLAB/run_project.m`

