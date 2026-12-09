AMGDIR=../install
AMGINCDIR=$(AMGDIR)/include
include $(AMGINCDIR)/Make.inc.amg4psblas
AMGMODDIR=$(AMGDIR)/modules
AMGLIBDIR=$(AMGDIR)/lib
AMG_LIBS=-L$(AMGLIBDIR) -lpsb_linsolve -lamg_prec -lpsb_prec 
FINCLUDES=$(FMFLAG). $(FMFLAG)$(AMGMODDIR) $(FMFLAG)$(AMGINCDIR) $(PSBLAS_INCLUDES) $(FIFLAG).
# This code will include the appropriate defines and libraries
# if you have compiled the main PSBLAS library with CUDA support
include $(PSBLASDIR)/include/Make.inc.psblas
PSBLIBDIR=$(PSBLASDIR)/lib/
FINCLUDES=$(FMFLAG). $(FMFLAG)$(AMGMODDIR) $(FMFLAG)$(AMGINCDIR) \
$(PSBLAS_INCLUDES) $(FIFLAG). 
AMG_LIB=-L$(AMGLIBDIR) -lamg_prec 
PSBLAS_LIB= -L$(PSBLIBDIR)  -lpsb_linsolve  -lpsb_prec -lpsb_util -lpsb_ext  \
	 -lpsb_base 
FDEFINES=$(AMGFDEFINES) $(FCUDEFINES)

LINKOPT=-lstdc++
EXEDIR=../runs
DGEN3D=amg_d_pde3d_poisson_mod.o amg_d_pde3d_exp_mod.o \
  amg_d_pde3d_gauss_mod.o amg_d_pde3d_box_mod.o 	

all: amg_d_pde3d

amg_d_pde3d: amg_d_pde3d_repeated.o amg_d_genpde_mod.o $(DGEN3D) data_input.o
	$(FLINK) $(LINKOPT) amg_d_pde3d_repeated.o  amg_d_genpde_mod.o $(DGEN3D) data_input.o \
         -o amg_d_pde3d $(AMG_LIBS) $(PSBGPULDLIBS) $(PSBLAS_LIB)  $(LDLIBS)
	/bin/mv amg_d_pde3d $(EXEDIR)


amg_d_pde3d_repeated.o: data_input.o

amg_d_pde3d_repeated.o: amg_d_genpde_mod.o $(DGEN3D)

amg_d_genpde_mod.o: $(DGEN3D)

clean:
	/bin/rm -f data_input.o *.o *$(.mod) $(EXEDIR)/amg_d_pde3d  
