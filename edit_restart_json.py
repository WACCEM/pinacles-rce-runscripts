#!/usr/bin/env python
# coding: utf-8
# python edit_restart_json.py [simname] [batchdir] [rundir] 
# python edit_restart_json.py "test_1km_N8xC2" "/global/cfs/cdirs/wcm_code/ksa/PINACLES/batch_scripts" "/pscratch/sd/k/ksa/simulation/PINACLES/rce/1km"

# In[1]:


import json
import os
import glob
import argparse


# In[2]:

parser = argparse.ArgumentParser()
parser.add_argument('simname')
parser.add_argument('batchdir')
parser.add_argument('rundir_root')
parser.add_argument('simtime')
args = parser.parse_args()
simname = args.simname
rundir_root = args.rundir_root
batchdir = args.batchdir
simtime = args.simtime
simtime = int(simtime)
    
# rundir_root = '/pscratch/sd/k/ksa/simulation/PINACLES/rce/1km'
# batchdir = '/global/cfs/cdirs/wcm_code/ksa/PINACLES/batch_scripts'
# simname ='test_1km_N8xC2'
#simtime = 1800 #simulation length per job (sec)

print('simname : ' + simname)
print('rundir_root : ' + rundir_root)
print('batchdir : ' + batchdir)
print('sim_time_max : ' + str(simtime))

input_file = (simname + '.json')
rst_ct_file = ('rst_ct_' + simname + '.json')


# In[3]:


isfile = os.path.isfile((rundir_root + '/' + rst_ct_file))


# In[4]:


#if not exist yet
restart = {}

if(not isfile):  #if not exist yet
    
    restart['count'] = 5
    print('writing ' + rst_ct_file)

    with open((rundir_root + '/' + rst_ct_file), 'w') as json_file:
        json.dump(restart, json_file,indent = 4, sort_keys=True)
else:
    print(rst_ct_file + ' already exists')
    with open((rundir_root + '/' + rst_ct_file), 'r') as f:
        data = json.load(f)
        restart['count']  = data['count'] 


print('resubmission count is ' + str(restart['count']))

if(restart['count'] > 0):
    print('preparing resubmission to restart the simulation')
else:
    #print('no more resubmissions')
    exit(10) #stop script


#get simulation name and its input json file
restart['count'] = restart['count']  - 1


#update (delete and create) the restart count file 
os.remove((rundir_root + '/' + rst_ct_file))
with open((rundir_root + '/' + rst_ct_file), 'w') as json_file:
        json.dump(restart, json_file,indent = 4, sort_keys=True)


list_of_runs = glob.glob(rundir_root + '/' + simname +  '*') # list of execution directory under the same simname
latest_file = max(list_of_runs, key=os.path.getctime)
print(latest_file)


#get simulation input info to edit
f = open((batchdir + '/' + input_file),'r') 

input_dic = json.load(f)

f.close()


simtime_last = input_dic['time']['time_max']
simtime_next = simtime_last + simtime

#update the restart information

input_dic['restart']['infile'] = latest_file
input_dic['restart']['restart_simulation'] = 'true'
input_dic['time']['time_max'] = simtime_next


#edit the simulation input file
#os.remove((batchdir + '/' + input_file))
#reopen with write mode
print('updating ' + input_file + ' for the next restart run')
with open((batchdir + '/' + input_file), 'w') as json_file:
        json.dump(input_dic, json_file, sort_keys=True, indent=4)
        
exit(0)
