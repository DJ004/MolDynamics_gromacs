#!/bin/bash
#SBATCH --account=________
#SBATCH --partition=______
#SBATCH --qos=____________
#SBATCH --cpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --array=1-6%6  # 6 traj are being analyzed simultaneously
#SBATCH --mem=4G
#SBATCH -o out.%x_%j.out
#SBATCH -e out.%x_%j.err
#SBATCH -J _______________

module --force purge
module load gcc/11.2.0-gpu openmpi/5.0.3-gpu gromacs/2024.3-gpu

export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

# cd /path/to/parent/dir  # navigate to dir where job was submitted from

# Six systems in the exact order of the array indices
labels=(
  "chol25_00pN"
  "chol25_20pN"
  "chol45_00pN"
  "chol45_20pN"
  "chol65_00pN"
  "chol65_20pN"
)

xtc_files=(
  "chol25%/PROD_00pN/PR_gti_chol25_00pN_r1_5us.xtc"
  "chol25%/PROD_20pN/PR_gti_chol25_20pN_r1_5us.xtc"
  "chol45%/PROD_00pN/PR_gti_chol45_00pN_r1_5us.xtc"
  "chol45%/PROD_20pN/PR_gti_chol45_20pN_r1_5us.xtc"
  "chol65%/PROD_00pN/PR_gti_chol65_00pN_r1_5us.xtc"
  "chol65%/PROD_20pN/PR_gti_chol65_20pN_r1_5us.xtc"
)

tpr_files=(
  "chol25%/PROD_00pN/PR_gti_chol25_00pN_r1.tpr"
  "chol25%/PROD_20pN/PR_gti_chol25_20pN_r1.tpr"
  "chol45%/PROD_00pN/PR_gti_chol45_00pN_r1.tpr"
  "chol45%/PROD_20pN/PR_gti_chol45_20pN_r1.tpr"
  "chol65%/PROD_00pN/PR_gti_chol65_00pN_r1.tpr"
  "chol65%/PROD_20pN/PR_gti_chol65_20pN_r1.tpr"
)

i=$SLURM_ARRAY_TASK_ID

xtc="${xtc_files[$i]}"
tpr="${tpr_files[$i]}"
label="${labels[$i]}"

out="rmsd_BB_${label}.xvg"

# Replace 4 4 with the correct index-group numbers for your backbone selection.
printf "4\n4\n" | gmx_mpi rms -f "$xtc" -s "$tpr" -o "$out"
