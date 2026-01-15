# Configuration Guide: 600km x 600km DP-SCREAM Domain at 3km Resolution

## Overview
This document summarizes the required changes to configure a DP-SCREAM (Doubly Periodic SCREAMv1) experiment with a **600km x 600km domain** at approximately **3km grid spacing**, modified from the default 500km x 500km domain at 3.33km resolution.

## Configuration Changes

### 1. Domain Elements
```csh
set num_ne_x = 67  # Changed from 50
set num_ne_y = 67  # Changed from 50
```
**Rationale**: Each element contains 3×3 grid points. For 3km spacing over 600km:
- Total grid points needed = 600km ÷ 3km = 200 points
- Elements needed = 200 ÷ 3 = 66.7 ≈ 67 elements
- **Actual resolution**: 600,000m ÷ (67 × 3) = 2,985m ≈ **2.99km**

### 2. Domain Size
```csh
set domain_size_x = 600000  # Changed from 500000 (meters)
set domain_size_y = 600000  # Changed from 500000 (meters)
```
**Rationale**: Increases physical domain from 500km to 600km in both directions.

### 3. Physics Time Step
```csh
set model_dtime = 90  # Changed from 100 (seconds)
```
**Rationale**: Higher resolution requires smaller time step for numerical stability. Since resolution increased by ~10% (3.33km → 3.0km), time step is reduced by ~10%.

### 4. Dynamics Time Step
```csh
set dyn_dtime = 7.5  # Changed from 8.33 (seconds)
```
**Rationale**: Must divide evenly into physics time step. Following the rule of thumb (physics_timestep ÷ 12): 90 ÷ 12 = 7.5 seconds.

### 5. Second-Order Viscosity
```csh
set nu_top_dyn = 9e3  # Changed from 1e4 (m²/s)
```
**Rationale**: Higher resolution requires less artificial viscosity for numerical stability. Reduced proportionally with resolution increase (~10% reduction).

### 6. Number of Processors
```csh
set num_procs = [depends on node allocation]
```
**Rationale**: 
- Old configuration: 50² = 2,500 elements
- New configuration: 67² = 4,489 elements (79% more)
- Set based on your actual node allocation
- **For pm-cpu (Perlmutter)**: 128 cores/node
  - 8 nodes = 1024 cores
  - 16 nodes = 2048 cores (recommended for better scaling)

## General Scaling Rules

When modifying resolution or domain size, follow these rules:

| Parameter | Scaling Rule |
|-----------|--------------|
| `num_ne_x/y` | = domain_size ÷ (desired_resolution × 3) |
| `model_dtime` | Reduce by factor of 2 for each 2× resolution increase |
| `dyn_dtime` | ≈ model_dtime ÷ 12 |
| `nu_top_dyn` | Reduce by factor of 2 for each 2× resolution increase |
| `num_procs` | ≤ num_ne_x × num_ne_y (total elements) |

## Grid Specifications

### New Configuration (600km domain)
- **Domain size**: 600km × 600km
- **Number of elements**: 67 × 67 = 4,489
- **Grid points**: 201 × 201 = 40,401 (67 elements × 3 points)
- **Horizontal resolution**: ~2.99km
- **Physics time step**: 90 seconds
- **Dynamics time step**: 7.5 seconds

### Original Configuration (500km domain)
- **Domain size**: 500km × 500km
- **Number of elements**: 50 × 50 = 2,500
- **Grid points**: 150 × 150 = 22,500 (50 elements × 3 points)
- **Horizontal resolution**: ~3.33km
- **Physics time step**: 100 seconds
- **Dynamics time step**: 8.33 seconds

## Directory Structure

The DP-SCREAM experiment uses the following main directories:

### User-Defined Directories (in script)

1. **Case Directory** (`casedirectory`):
   ```csh
   /pscratch/sd/p/paccini/temp/output_dp_scream/dp_screamxx
   ```
   - Root directory for all case-related files
   - Defined by user in script settings

2. **Code Directory** (`code_dir`):
   ```csh
   /global/cfs/cdirs/wcm_code/lpaccini/
   ```
   - Location where E3SM source code resides
   - Contains the E3SM repository

3. **YAML Configuration Path** (`yamlpath`):
   ```csh
   /global/cfs/cdirs/wcm_code/lpaccini/scmlib/DPxx_SCREAM_SCRIPTS/yaml_file_example
   ```
   - Contains output configuration YAML files
   - User must configure output streams here

### Auto-Generated Directories

Once the case is created, the following subdirectories are automatically generated under `$CASEDIR`:

4. **Case Scripts Directory** (`case_scripts_dir`):
   ```
   $CASEDIR/case_scripts/
   ```
   - Contains case configuration scripts
   - Where you run `case.setup`, `case.build`, `case.submit`
   - Created during `create_newcase`

5. **Build Directory** (`case_build_dir`):
   ```
   $CASEDIR/build/
   ```
   - Contains compiled model executable
   - Build artifacts and object files
   - Set via `EXEROOT` XML variable

6. **Run Directory** (`case_run_dir`):
   ```
   $CASEDIR/run/
   ```
   - Where the model actually runs
   - Contains input files, namelists, and output files
   - Set via `RUNDIR` XML variable

### Input Data Directory

7. **Input Data Root** (`DIN_LOC_ROOT`):
   ```
   Queried via: ./xmlquery DIN_LOC_ROOT -value
   ```
   - Contains IOP files and other input data
   - Machine-specific location (e.g., `/global/cfs/cdirs/e3sm/inputdata` on Perlmutter)
   - IOP file path: `$DIN_LOC_ROOT/atm/cam/scam/iop/RCE_300K_iopfile_4scam.nc`

### Directory Organization Example

```
$CASEDIR/ (e.g., /pscratch/.../dp_screamxx/scream_dpxx_RCE_300K/)
├── case_scripts/          # Configuration and run scripts
│   ├── *.xml              # Case configuration files
│   ├── user_nl_*          # User namelists
│   ├── case.setup
│   ├── case.build
│   └── case.submit
├── build/                 # Compiled model
│   ├── e3sm.exe           # Model executable
│   └── *.o                # Object files
└── run/                   # Runtime and output
    ├── *.nc               # Model output files
    ├── rpointer.*         # Restart pointers
    ├── *.log              # Log files
    └── input files
```

## Important Notes

1. **Processor Allocation**: Ensure your job script requests sufficient nodes:
   ```bash
   #SBATCH --nodes=8         # For 1024 cores (minimum)
   #SBATCH --nodes=16        # For 2048 cores (recommended)
   ```

2. **Output Configuration**: Remember to configure your output YAML files located at:
   ```csh
   ${yamlpath}/scream_output_avg_1hour.yaml
   ${yamlpath}/scream_horiz_avg_output_15min.yaml
   ```

3. **Scratch Space**: The case directory should be on scratch filesystem (`/pscratch`) as it will contain large output files and temporary runtime data.

4. **Computational Cost**: The 600km domain requires approximately **1.8× more computational resources** than the 500km domain due to the increased number of elements and smaller time steps.

5. **Stability**: Monitor the first few simulation hours to ensure numerical stability with these settings. If instabilities occur, consider:
   - Reducing time steps further
   - Increasing viscosity slightly
   - Checking CFL conditions

## References
- Base script: `run_dpxx_scream_RCE_300k.csh`
- Case type: Radiative Convective Equilibrium (RCEMIP1 configuration)
- Model: SCREAMv1 (E3SM Atmosphere Model)


---
*Last updated: January 14, 2026*
