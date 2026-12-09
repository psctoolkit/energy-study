PREFIX=$(cd ../install && pwd)
echo "Configure AMG4PSBLAS in the folder ${PREFIX}"
./configure --prefix=${PREFIX} \
    --with-psblas=${PREFIX} \
    --with-ccopt="-O3 -march=native -mtune=native" \
    --with-fcopt="-O3 -march=native -mtune=native" \
    --with-cxxopt="-O3 -march=native -mtune=native" \
    --with-blas="-L${MKLROOT}/lib/intel64 -lmkl_intel_lp64 -lmkl_sequential -lmkl_core -lpthread -lm -ldl"