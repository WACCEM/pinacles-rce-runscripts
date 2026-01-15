#!/bin/bash
#SBATCH -N 8
#SBATCH -C cpu
#SBATCH -q debug
#SBATCH -t 00:30:00
#SBATCH -J RCE_300km
#SBATCH -A m1867
#SBATCH --mail-user=laura.paccini@pnnl.gov
#SBATCH --mail-type=FAIL,END

module load python
module load cray-fftw

module list

conda activate /global/common/software/m1867/python/pinacles_share

#pinacle_dir="/global/common/software/m1867/PINACLES"
pinacle_dir="/global/common/software/m1867/lpaccini/PINACLES/" #PINACLES source code


#need to edit the following variables ------
simname="RCE_300x300" #I usually use this as part of the json file name
simtime=36000 #11hours 43200 #43200 #12hours 18000 #5hours #32400 #180000 #50hours #32400 #9hours #7200 #57600 #16 hours #72000, 20 hours  #how long (simulation time in seconds) each simulation will run
batchscript="resub_test_mr.sh"  #name of this script (bash variable $0 does not work)
inputfile="${simname}.json"

runscriptdir="/global/cfs/cdirs/wcm_code/lpaccini/pinacles/test_300x300_1km_init100"
#batch script and input json file are saved here

pyscript_dir="/global/cfs/cdirs/wcm_code/PINACLES/share" #UNIQUE SCRIPT FOR EVERYONE
#edit_restart_json.py saved here

rundir="/pscratch/sd/p/paccini/test_runs/output_new_RCE_300x300_init100/"
#parent directory above the actual directory to run the simulation
#restart_count file (rst_ct_test_mr.json in this example) is saved here


#--------------------------------------
###for 2 nodes (SBATCH -N 2)
# srun -n 64 -c 8 --cpu_bind=cores python -u ${pinacle_dir}/main_simulation.py ${runscriptdir}/${inputfile}

##for 8 nodes (SBATCH -N 8)
srun -n 1024 -c 2 --cpu_bind=cores python -u ${pinacle_dir}/main_simulation.py ${runscriptdir}/${inputfile}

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
