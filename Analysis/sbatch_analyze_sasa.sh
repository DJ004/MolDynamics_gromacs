#!/bin/bash
#SBATCH --account=________
#SBATCH --partition=______
#SBATCH --qos=____________
#SBATCH --cpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --array=15-314%10  # 300 calc; 10 at a time
#SBATCH --mem=4G
#SBATCH -o out.%x_%j.out
#SBATCH -e out.%x_%j.err
#SBATCH -J _______________

module purge
module load gcc/11.2.0-gpu openmpi/5.0.7-gpu gromacs/2024.3-gpu

export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
mkdir -p sasa_v2

grp=${SLURM_ARRAY_TASK_ID}

echo "$grp" | gmx_mpi sasa \
    -f PR_wt1_r1_pbcfix_noWat.xtc \
    -s EQ_noWat.tpr \
    -n sasa.ndx \
    -surface Protein_Memb \
    -output "$grp" \
    -or "sasa_v2/sasa_grp_${grp}"
