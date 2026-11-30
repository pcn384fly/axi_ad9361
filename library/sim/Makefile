# VCS + Verdi. DUT is axi_ad9361 in LVDS mode.
#
#   cd library/sim
#   make sine    TX/RX loopback of a complex tone
#   make prbs    TX/RX loopback of the internal PN sequence
#   make bist    RX-only AD9361 BIST PRBS (SPI 0x3F4)
#   make all
#
# FSDB is compiled in only when VERDI_HOME is set:
#   make sine VERDI_PLI=$VERDI_HOME/share/PLI/VCS/linux64
#
# Do not add Xilinx unisims. stubs/xilinx_lvds_sim.v is the IO model.

FILELIST = axi_ad9361_lvds.f

VCS      ?= vcs
VCS_OPTS  = -full64 -sverilog -kdb -lca -debug_access+all \
            -override_timescale=1ns/1ps +v2k

ifeq ($(strip $(VERDI_HOME)),)
  PLI_OPTS =
  DEF_OPTS =
else
  VERDI_PLI ?= $(VERDI_HOME)/share/PLI/VCS/LINUX64
  PLI_OPTS   = -P $(VERDI_PLI)/novas.tab $(VERDI_PLI)/pli.a
  DEF_OPTS   = +define+FSDB
endif

.PHONY: all sine prbs bist verdi_sine verdi_prbs verdi_bist \
       verdi_vcd_sine verdi_vcd_prbs verdi_vcd_bist clean

all: sine prbs bist

sine:
	$(VCS) $(VCS_OPTS) $(DEF_OPTS) $(PLI_OPTS) \
	  tb_axi_ad9361_lvds_sine.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_sine -o simv_sine -Mdir=csrc_sine -l comp_sine.log
	./simv_sine -l sim_sine.log

prbs:
	$(VCS) $(VCS_OPTS) $(DEF_OPTS) $(PLI_OPTS) \
	  tb_axi_ad9361_lvds_prbs.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_prbs -o simv_prbs -Mdir=csrc_prbs -l comp_prbs.log
	./simv_prbs -l sim_prbs.log

bist:
	$(VCS) $(VCS_OPTS) $(DEF_OPTS) $(PLI_OPTS) \
	  tb_axi_ad9361_lvds_bist.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_bist -o simv_bist -Mdir=csrc_bist -l comp_bist.log
	./simv_bist -l sim_bist.log

verdi_sine:
	verdi -sv tb_axi_ad9361_lvds_sine.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_sine -ssf tb_axi_ad9361_lvds_sine.fsdb &

verdi_prbs:
	verdi -sv tb_axi_ad9361_lvds_prbs.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_prbs -ssf tb_axi_ad9361_lvds_prbs.fsdb &

verdi_bist:
	verdi -sv tb_axi_ad9361_lvds_bist.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_bist -ssf tb_axi_ad9361_lvds_bist.fsdb &

verdi_vcd_sine:
	verdi -sv tb_axi_ad9361_lvds_sine.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_sine -vcd tb_axi_ad9361_lvds_sine.vcd &

verdi_vcd_prbs:
	verdi -sv tb_axi_ad9361_lvds_prbs.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_prbs -vcd tb_axi_ad9361_lvds_prbs.vcd &

verdi_vcd_bist:
	verdi -sv tb_axi_ad9361_lvds_bist.v -f $(FILELIST) \
	  -top tb_axi_ad9361_lvds_bist -vcd tb_axi_ad9361_lvds_bist.vcd &

clean:
	rm -rf csrc csrc_sine csrc_prbs csrc_bist simv simv_sine simv_prbs simv_bist simv*.daidir \
	       DVEfiles novas* vdCovLog *.fsdb *.vcd *.vpd *.log ucli.key
