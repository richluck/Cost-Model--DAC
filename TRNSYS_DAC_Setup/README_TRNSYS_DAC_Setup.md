# TRNSYS Direct Air Carbon Capture (DAC) Simulation Setup

## Overview

This TRNSYS simulation setup provides a comprehensive framework for modeling Direct Air Carbon Capture (DAC) processes using three different technologies:

1. **Liquid Solvent (LS)** - Aqueous amine-based solutions
2. **Solid Sorbent (SS)** - Porous solid materials with high CO2 affinity
3. **Calcium Oxide (CaO)** - High-temperature carbonate looping process

## File Structure

```
TRNSYS_DAC_Setup/
├── DAC_Components.trd                    # TRNSYS component definitions
├── DAC_Main_Simulation.dck              # Liquid Solvent DAC simulation
├── DAC_Solid_Sorbent_Simulation.dck     # Solid Sorbent DAC simulation
├── DAC_Calcium_Oxide_Simulation.dck     # Calcium Oxide DAC simulation
├── DAC_Weather_Data.dat                 # Weather data input file
├── DAC_Control_Logic.trd                # Advanced control strategies
└── README_TRNSYS_DAC_Setup.md           # This documentation
```

## Component Types

### Type 9001: DAC Air Contactor
- **Purpose**: Air contactor for CO2 absorption/adsorption
- **Key Parameters**: Contact surface area, air flow capacity, efficiency factor
- **Outputs**: CO2 capture rate, energy consumption, pressure drop

### Type 9002: DAC Regeneration Unit
- **Purpose**: Regeneration system for CO2 desorption and material recovery
- **Key Parameters**: Regeneration temperature, heat recovery efficiency, technology type
- **Outputs**: CO2 production rate, energy consumption, regeneration efficiency

### Type 9003: DAC Heat Recovery System
- **Purpose**: Heat recovery and thermal management
- **Key Parameters**: Heat exchanger effectiveness, storage capacity
- **Outputs**: Recovered heat rate, efficiency

### Type 9004: DAC CO2 Compression Unit
- **Purpose**: CO2 compression and conditioning
- **Key Parameters**: Compression ratio, efficiency, target pressure
- **Outputs**: Compressed CO2 properties, power consumption

### Type 9005: DAC Process Control Unit
- **Purpose**: Process control and optimization
- **Key Parameters**: Control strategy, optimization horizon
- **Outputs**: Control signals, operating mode

### Type 9006: DAC Energy Supply Unit
- **Purpose**: Energy supply system (electricity, heat, steam)
- **Key Parameters**: Maximum power capacities, efficiency factors
- **Outputs**: Energy supplied, costs, emissions

### Type 9007: DAC Solvent/Sorbent Management
- **Purpose**: Material storage and circulation system
- **Key Parameters**: Storage capacity, circulation efficiency
- **Outputs**: Available volume, pump consumption, makeup requirements

### Type 9008: DAC Weather Interface
- **Purpose**: Weather data interface for ambient conditions
- **Key Parameters**: Weather data file, CO2 concentration profile
- **Outputs**: Ambient conditions, CO2 concentration

## Technology Comparison

| Parameter | Liquid Solvent | Solid Sorbent | Calcium Oxide |
|-----------|----------------|---------------|---------------|
| **Regeneration Temperature** | 120°C | 80°C | 900°C |
| **Energy Consumption** | Medium | Low | High |
| **CO2 Capture Efficiency** | 85% | 90% | 75% |
| **Material Consumption** | Low | Very Low | High |
| **Heat Recovery Potential** | Good | Excellent | Limited |
| **Capital Cost** | High | Medium | Low |
| **Operating Cost** | Medium | Low | High |

## Control Strategies

### 1. Constant Operation Mode
- Maintains constant CO2 capture rate
- Simple control logic
- Suitable for baseline operation

### 2. Variable Operation Mode
- Adjusts operation based on ambient conditions
- Energy price responsive
- CO2 price responsive

### 3. Optimized Operation Mode
- Advanced optimization considering multiple factors
- Weather-responsive operation
- Economic optimization

### 4. Predictive Control Mode
- Uses weather and price forecasts
- 24-hour operation scheduling
- Optimal resource allocation

### 5. Multi-Objective Optimization
- Balances multiple objectives simultaneously
- CO2 capture, cost, efficiency, environmental impact
- Weighted optimization approach

## Weather Data Format

The weather data file (`DAC_Weather_Data.dat`) includes:
- Hourly temperature, humidity, wind speed
- Solar radiation data
- CO2 concentration profiles
- Seasonal variations

## Simulation Parameters

### Time Settings
- **Simulation Period**: 1 year (8760 hours)
- **Time Step**: 1 hour
- **Output Interval**: 1 hour

### Convergence Settings
- **Tolerance**: 0.001
- **Maximum Iterations**: 50
- **Integration Method**: Adaptive

## Key Outputs

### Process Performance
- CO2 capture rate (kg/s)
- CO2 production rate (kg/s)
- Energy consumption (kW)
- Process efficiency (%)

### Economic Metrics
- Energy costs ($/h)
- Operating costs ($/h)
- Levelized cost of CO2 removal ($/tonne)

### Environmental Impact
- Net CO2 emissions (kg/h)
- Energy intensity (kWh/kg CO2)
- Renewable energy utilization (%)

## Usage Instructions

### 1. Setup
1. Ensure TRNSYS software is installed
2. Copy all files to your TRNSYS simulation directory
3. Verify weather data file path in simulation files

### 2. Running Simulations
1. **Liquid Solvent**: Use `DAC_Main_Simulation.dck`
2. **Solid Sorbent**: Use `DAC_Solid_Sorbent_Simulation.dck`
3. **Calcium Oxide**: Use `DAC_Calcium_Oxide_Simulation.dck`

### 3. Parameter Adjustment
- Modify component parameters in the deck files
- Adjust control strategies in `DAC_Control_Logic.trd`
- Update weather data for different locations

### 4. Results Analysis
- Output files: `*_Output_Results.txt`
- Plot files: `*_Plot_Results.plt`
- Use TRNSYS plotting tools for visualization

## Optimization Guidelines

### For Maximum CO2 Capture
- Use optimized control strategy
- Maximize air flow rates
- Minimize energy costs during operation

### For Minimum Energy Cost
- Use variable operation mode
- Operate during low energy price periods
- Maximize heat recovery

### For Maximum Efficiency
- Use solid sorbent technology
- Implement predictive control
- Optimize heat recovery systems

## Troubleshooting

### Common Issues
1. **Convergence Problems**: Reduce time step or increase tolerance
2. **Energy Balance Errors**: Check component connections
3. **Weather Data Issues**: Verify file format and path

### Performance Optimization
1. **Slow Simulation**: Reduce output frequency
2. **Memory Issues**: Simplify control logic
3. **Accuracy Problems**: Increase convergence tolerance

## References

- TRNSYS Documentation
- Direct Air Capture Technology Reviews
- Carbon Capture and Storage Literature
- Process Optimization Studies

## Contact

For questions or support regarding this TRNSYS DAC simulation setup, please refer to the TRNSYS user community or consult the TRNSYS documentation.

---

**Note**: This simulation setup is designed for research and educational purposes. For commercial applications, additional validation and customization may be required.