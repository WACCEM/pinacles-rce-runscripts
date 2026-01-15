#!/bin/bash
#SBATCH -N 16
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 10:00:00
#SBATCH -J RCE_500km
#SBATCH -A m1867
#SBATCH --mail-user=laura.paccini@pnnl.gov
#SBATCH --mail-type=FAIL,END

module load python
module load cray-fftw

module list

## note: original configuration: partition=regular, time=7:30:00


conda activate /global/common/software/m1867/python/pinacles_share

#pinacle_dir="/global/common/software/m1867/PINACLES"
pinacle_dir="/global/common/software/m1867/lpaccini/PINACLES/" #PINACLES source code. 


#need to edit the following variables ------
simname="RCE_500x500_3km" #I usually use this as part of the json file name
simtime=691200 #8days #777600 #9days #864000 #8days #864000 #10days #288000 #80hours 14400 #40 hours #18000 #5hours #32400 #9 hours #68400 #19hours #54000 #15hours #50 hours #36hours 68400 #19hours #144000 #40hours #16 hours #72000, 20 hours  #how long (simulation time in seconds) each simulation will run
batchscript="resub_test_mr.sh"  #name of this script (bash variable $0 does not work)
inputfile="${simname}.json" #name of the input json file. original: "${simname}.json"

runscriptdir="/global/cfs/cdirs/wcm_code/lpaccini/pinacles/test_500x500_3km_scream_init_100dZ_nz330"
#batch script and input json file are saved here

pyscript_dir="/global/cfs/cdirs/wcm_code/PINACLES/share" #UNIQUE SCRIPT FOR EVERYONE
#edit_restart_json.py saved here

rundir="/pscratch/sd/p/paccini/test_runs/output_RCE_500x500_3km_scream_init_100dz_nz330/"
#parent directory above the actual directory to run the simulation
#restart_count file (rst_ct_test_mr.json in this example) is saved here


#--------------------------------------
###for 2 nodes (SBATCH -N 2)
# srun -n 64 -c 8 --cpu_bind=cores python -u ${pinacle_dir}/main_simulation.py ${runscriptdir}/${inputfile}

## for 8 nodes
# srun -n 1024 -c 2 --cpu_bind=cores python -u ${pinacle_dir}/main_simulation.py ${runscriptdir}/${inputfile}

#for 16 nodes
srun -n 2048 -c 2 --cpu_bind=cores  python -u ${pinacle_dir}/main_simulation.py ${runscriptdir}/${inputfile}
#capture error code
srunval=$?

if [ $srunval -eq 0 ]; then  #successfully finished the simulation

    python ${pyscript_dir}/edit_restart_json.py ${simname} ${runscriptdir} ${rundir} ${simtime}
    #capture output code
    pyval=$?
    if [ $pyval -eq 0 ]; then
        sbatch ${runscriptdir}/${batchscript}
    else
        echo "no more restart"
    fi

else
    echo "run failed"
    exit 10
fi
