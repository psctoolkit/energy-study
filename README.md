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
