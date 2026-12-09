# Running the example

## Running the example

From the repository root, build the example with:

```bash
make -C src
```

The build places the executable `amg_d_pde3d` in `runs/`, alongside four example input files. The executable takes one argument: the path to an input file. For example, to run the CPU baseline with four MPI ranks:

```bash
cd runs
OMP_NUM_THREADS=1 mpiexec -n 4 ./amg_d_pde3d decoupled_prec_cpu_baseline.inp
```

### Choosing a baseline

The four inputs cover two execution targets and two AMG aggregation strategies. All four use the `POISSON` coefficients, an `120 × 120 × 120` interior grid, and a time step of `0.01`.

| Input file in `runs/` | Target | Matrix format | AMG aggregation | Time steps |
|---|---|---|---|---:|
| `decoupled_prec_cpu_baseline.inp` | CPU | `CSR` | Decoupled (`DEC`, `SOC1`) | 120 |
| `decoupled_prec_gpu_baseline.inp` | GPU | `HLG` | Decoupled (`DEC`, `SOC1`) | 120 |
| `matching_prec_cpu_baseline.inp` | CPU | `CSR` | Coupled matching (`COUPLED`, `MATCHBOXP`) | 120 |
| `matching_prec_gpu_baseline.inp` | GPU | `HLG` | Coupled matching (`COUPLED`, `MATCHBOXP`) | 120 |

The reported solve time and iteration count cover **all** time steps.

### Running with Slurm

The following batch script runs the decoupled CPU baseline with four MPI ranks and two OpenMP threads per rank. Submit it with `sbatch` **from the repository root**.

```bash
#!/bin/bash
#SBATCH --job-name=heat-cpu
#SBATCH --ntasks=4
#SBATCH --cpus-per-task=2

cd "$SLURM_SUBMIT_DIR/runs" || exit 1
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"

srun ./amg_d_pde3d decoupled_prec_cpu_baseline.inp > output.out 2>&1
```

The same executable supports the following configurations when the corresponding features are enabled at build time:

- **CPU, pure MPI:** select `CSR` and request one CPU per task. The script then sets `OMP_NUM_THREADS=1`.
- **CPU, MPI + OpenMP:** select `CSR`, request the desired number of CPUs per task, and use an OpenMP-enabled build.
- **GPU, MPI + CUDA:** use a CUDA-enabled build, select a GPU format such as `HLG` or `CSRG`, and request a GPU for each MPI rank. For example, add `#SBATCH --gpus-per-task=1`, request one CPU per task, and pass `decoupled_prec_gpu_baseline.inp` to `srun`.
- **GPU, MPI + OpenMP + CUDA:** use a build with both features enabled. Keep the GPU allocation and increase `--cpus-per-task` to select the number of OpenMP threads per rank.

### Customizing the input

To define a new run, copy the closest baseline to `input.inp` and edit the values in place. The driver reads the file **in order**, with one value per record. Lines beginning with `%` are comments; the text after `!` labels each value.

| Entry | Meaning |
|---|---|
| Matrix format | Selects the matrix and vector storage used by the solver, for example `CSR` on the CPU or `HLG`/`CSRG` on the GPU. |
| `IDIM` | Number of interior grid points **per coordinate direction**. The global system has `IDIM**3` unknowns. |
| `DT` | Positive backward Euler time step. |
| `NSTEPS` | Number of time steps. The final simulated time is `NSTEPS * DT`. |

The remaining entries configure the linear solver and preconditioner. The Krylov settings include the iterative method, stopping criterion, tolerance (`EPS`), and maximum iterations per time step (`ITMAX`). The AMG settings control the cycle, aggregation algorithm, pre- and post-smoothers, number of smoothing sweeps, and coarse-grid solver.

The solver builds the preconditioner once and reuses it at every time step. In `output.out`, `Total preconditioner setup time` records that one-time cost, `Time to solve system` covers the full time loop, and the residual norms refer to the final step.

The four input files implement the following  preconditioners selecting the CPU or GPU format.

| Preconditioner          | Storage  | Cycle/Aggregation               | Smoother           | Coarse Solver  |
| ----------------------- | -------- | ------------------------------- | ------------------ | -------------- |
| ML-MATCH-VCYC-L1-D-L1J40  | CPU/GPU  | V-Cycle, Compatible matching 8  | L1-Jacobi, 4 Sweep |  L1-JACOBI 40 iterations |
| ML-VBM-VCYC-L1-D-L1J40  | CPU/GPU  | V-Cycle, Smoothed aggregation  | L1-Jacobi, 4 Sweep |  L1-JACOBI 40 iterations |

To ensure the solution on the coarsest level is effective, its size must not be too large; this can be configured by setting the following in the input files:

```text
-3                          ! Target coarse matrix size per process; if <0, lib default
```

by specifying a target size per process such that the global dimension at that level is approximately 2000.

The library's default setting requires 200 unknowns per process; for a large number of processes, or a very large initial problem size, this could result in a system that is too ill-conditioned for the chosen coarse solver; hence the requirement of writing there a feasible number.