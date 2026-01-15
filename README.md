# PINACLES RCE Runscripts

This repository contains run scripts for Radiative-Convective Equilibrium (RCE) experiments using the PINACLES model. Each subdirectory corresponds to a different experiment with varying domain size, resolution, initialization, and output configurations.

## Repository Structure

Each `test_*` directory contains:
- **JSON configuration file**: Specifies the simulation parameters (domain size, grid resolution, physics options, output frequency, etc.)
- **`resub_test_mr.sh`**: Slurm batch script that runs the simulation and handles automatic restarts

## Experiment Naming Convention

The directory names encode key experiment characteristics:

| Component | Description | Example |
|-----------|-------------|---------|
| `_XXXxXXX` | Domain size in km × km | `_600x600` = 600km × 600km |
| `_Xkm` | Horizontal grid spacing | `_3km` = 3 km resolution |
| `_init100` | Initialized with profile from 100-day, 100×100km PINACLES simulation (averaged over last 30 days) | |
| `_coldstart` | No initial profile used (starts from default/minimal state) | |
| `_scream_init` | Initialized with profile from DP-SCREAM. | |
| `_100dz` | Vertical grid spacing of 100m | |
| `_nz330` | Full vertical levels (165 levels to 33km); without this, only half the vertical levels are used | |
| `_2dhighfreq` | 2D output at high frequency (10-minute intervals) | |

## List of Experiments

| Experiment Directory | Domain | Resolution | Initialization | Notes |
|---------------------|--------|------------|----------------|-------|
| `test_300x300_1km_init100` | 300×300 km | 1 km | init100 | |
| `test_500x500_3km_scream_init_100dZ` | 500×500 km | 3 km | SCREAM | 100m vertical spacing, half vertical levels |
| `test_500x500_3km_scream_init_100dZ_nz330` | 500×500 km | 3 km | SCREAM | 100m vertical spacing, full vertical levels |
| `test_600x600_3km_coldstart` | 600×600 km | 3 km | Cold start | |
| `test_600x600_3km_init100` | 600×600 km | 3 km | init100 | |
| `test_600x600_3km_init100_2dhighfreq` | 600×600 km | 3 km | init100 | 10-min 2D output |
| `test_600x600_3km_scream_init` | 600×600 km | 3 km | SCREAM | |
| `test_600x600_3km_scream_init_2dhighfreq` | 600×600 km | 3 km | SCREAM | 10-min 2D output |
| `test_600x600_3km_scream_init_2dhighfreq_v2` | 600×600 km | 3 km | SCREAM | 10-min 2D output (v2) |
| `test_600x600_4km_scream_init_100dz` | 600×600 km | 4 km | SCREAM | 100m vertical spacing |

## Workflow and Automatic Restart Mechanism

### Overview

The simulations use an automatic restart mechanism to run long experiments as a chain of shorter jobs. Each job:
1. Runs the PINACLES simulation for a specified duration (`simtime` in seconds)
2. Upon successful completion, calls `edit_restart_json.py` to prepare the next restart
3. Automatically resubmits itself if restarts remain

### Key Components

#### 1. Batch Script (`resub_test_mr.sh`)

The bash script manages job execution and restarts. Key variables to configure:

```bash
simname="RCE_600x600_3km"           # Base name for simulation (matches JSON filename)
simtime=691200                       # Duration of each job segment (in seconds)
batchscript="resub_test_mr.sh"      # Name of this script
inputfile="${simname}.json"         # JSON configuration file
runscriptdir="<path>"               # Directory containing this script and JSON file
pyscript_dir="<path>"               # Directory containing edit_restart_json.py. This path is fixed for all experiments
rundir="<path>"                     # Parent directory for simulation output
```

The script:
- Runs PINACLES via `srun`
- Calls `edit_restart_json.py` on successful completion
- Resubmits itself if restarts remain (managed by restart counter)

#### 2. Restart Management Script (`edit_restart_json.py`)

This Python script (included for reference; production version at `/global/cfs/cdirs/wcm_code/PINACLES/share/edit_restart_json.py`):

1. **First run**: Creates `rst_ct_<simname>.json` with initial restart count (default: 5)
2. **Subsequent runs**:
   - Decrements the restart counter
   - Finds the most recent output directory
   - Updates the JSON configuration:
     - Sets `restart.restart_simulation = true`
     - Sets `restart.infile` to the latest output directory
     - Increments `time.time_max` by `simtime`
   - Exits with code 0 to trigger resubmission, or code 10 when no restarts remain

#### 3. JSON Configuration File

Contains all simulation parameters:
- `grid`: Domain dimensions and resolution
- `time`: Time-stepping and simulation duration
- `restart`: Restart configuration
- `fields`, `fields2d`: Output settings
- Physics parameterizations and other options

**Important**: The JSON filename must match `simname` in the batch script.

## Usage Instructions

### Initial Setup

1. **Modify the batch script** for your system:
   ```bash
   pinacle_dir="<path to PINACLES source>"
   runscriptdir="<path to this experiment directory>"
   pyscript_dir="/global/cfs/cdirs/wcm_code/PINACLES/share"  # Standard location
   rundir="<output directory parent path>"
   ```

2. **Adjust Slurm parameters** as needed:
   ```bash
   #SBATCH -N 8           # Number of nodes
   #SBATCH -q regular     # Queue
   #SBATCH -t 08:00:00    # Wall time
   #SBATCH -A <account>   # Allocation account
   ```

3. **Set simulation duration**:
   ```bash
   simtime=691200  # 8 days in seconds
   ```

4. **Verify JSON configuration** matches your requirements (domain size, resolution, output frequency, etc.)

### Running a Simulation

Submit the batch script:
```bash
sbatch resub_test_mr.sh
```

The simulation will:
- Run for the specified `simtime`
- Automatically restart up to 5 times (default)
- Create a new output directory for each run segment

### Monitoring Progress

- Check `slurm-*.out` files for job output (not included in this repository)
- Inspect `rst_ct_<simname>.json` in the output directory to see remaining restarts
- View simulation output in the directories under `rundir`

### Adjusting Restart Count

Manually edit `rst_ct_<simname>.json` in your output directory:
```json
{
    "count": 10
}
```

## Notes

- **Python script location**: While `edit_restart_json.py` is included here for reference, users should ensure their batch scripts point to the standard location at `/global/cfs/cdirs/wcm_code/PINACLES/share/edit_restart_json.py` for the most up-to-date version.

- **Log files**: Slurm output files (`slurm-*.out`) are not included in this repository but will be generated during execution.

- **Paths**: All paths in the batch scripts are system-specific and must be updated for your environment.

## Requirements

- PINACLES model installation
- Python environment with standard libraries (json, os, glob, argparse)
- Slurm batch system


