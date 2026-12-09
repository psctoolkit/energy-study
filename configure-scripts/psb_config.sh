PREFIX=$(cd ../install && pwd)
echo "Configure PSBLAS in the folder ${PREFIX}"
./configure --prefix=${PREFIX} \
    --enable-cuda \
    --with-cudadir=${CUDA_HOME} \
    --with-cudacc=89,90 \
    --enable-openmp \
    --with-ccopt="-O3 -march=native -mtune=native" \
    --with-fcopt="-O3 -march=native -mtune=native" \
    --with-cxxopt="-O3 -march=native -mtune=native" \
    --with-blas="-L${MKLROOT}/lib/intel64 -lmkl_intel_lp64 -lmkl_sequential -lmkl_core -lpthread -lm -ldl"