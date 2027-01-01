ifeq ($(strip $(PVSNESLIB_HOME)),)
$(error "PVSNESLIB_HOME must point to the PVSnesLib installation directory")
endif

export ROMNAME := tidewatch_snes_test
export ROMTITLE := TIDEWATCH SNES TEST
SRC := ./src

include ${PVSNESLIB_HOME}/devkitsnes/snes_rules

.PHONY: all
all: buildWithSummary
buildActual: $(OBJS) $(ROMNAME).sfc
