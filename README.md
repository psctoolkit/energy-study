# Energy-Study

EoCoE-III Energy Study Checkpoints

You can obtain the code in this repository by doing
```bash
git clone --recurse-submodules git@github.com:psctoolkit/energy-study.git
```
which clones both
- PSBLAS V. 3.9.0 - Maintenance
- AMG4PSBLS V. 1.2.0 - Maintenance
and the [`src`](/src) for the test problem to be exercised in this test.

## Compile and run

There are some examples of configuration scripts under the folder [`configure-scripts`](/configure-scripts/).
These demonstrate how to configure and install PSBLAS and AMG4PSBLAS to run these tests using the minimal 
set of available auxiliary packages. OpenMP and CUDA functionality for PSBLAS can be enabled or disabled 
using the `--enable-openmp`/`--disable-openmp` and `--enable-cuda`/`--disable-cuda` options. In the case of 
a CUDA-aware build, it is still possible to execute the code entirely on the CPU by simply selecting a 
CPU-resident format, rather than a GPU-resident one—within the input files located in the `runs` folder. 
This allows for the use of a single executable, with the flexibility to choose the execution 
target at runtime.

## Test problem: heat equation on the unit cube

With `PDECOEFF = POISSON`, the example solves the heat equation on the unit cube
$\Omega=(0,1)^3$ with diffusivity $\kappa=1/80$ and a spatially uniform heat source:

$$
\frac{\partial u}{\partial t} - \kappa \nabla^2 u = f(t),
\qquad f(t) = 1 + \tfrac{1}{2}\sin(2\pi t).
$$

The interior temperature is initially zero. The faces at $x=0$ and $x=1$ are
held at temperature one, and the other four faces are held at zero. The source
oscillates between $0.5$ and $1.5$ with period one, so it continues to drive the
solution during long runs.

The spatial discretization uses a seven-point finite-difference stencil with
`IDIM` interior points in each direction, giving `IDIM³` unknowns and grid
spacing $h=1/(\mathrm{IDIM}+1)$. Time integration uses backward Euler. At each
step, the solver evaluates the source at $t_{n+1}=(n+1)\Delta t$ and solves

$$
(I+\Delta t\,A)u^{n+1}
= u^n + \Delta t\bigl(b_D + f(t_{n+1})\mathbf{1}\bigr),
$$

where $A$ discretizes $-\kappa\nabla^2$ on the interior grid, $b_D$ contains
the fixed Dirichlet boundary contributions, and $\mathbf{1}$ is the vector of
ones. The matrix and preconditioner are built once and reused for all steps.
Each solve starts from the previous temperature vector.

In the parameter file, the two entries immediately after `PDECOEFF` are `dt`
(the positive time step) and `nsteps` (the number of steps). The final simulated
time is `nsteps * dt`.