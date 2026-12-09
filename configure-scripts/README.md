# To configure, compile and install

From the root ot the repository, you install first PSBLAS3
```bash
cd psblas3
sh ../configure-scripts/psb_config.sh
make -j4 install
cd ..
```
then AMG4PSBLAS
```bash
cd amg4psblas
sh ../configure-scripts/amg_config.sh
make -j4 install
cd ..
```

Finally, the numerical test:
```bash
cd src
make
```
