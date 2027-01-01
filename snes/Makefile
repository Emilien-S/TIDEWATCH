ifeq ($(strip $(PVSNESLIB_HOME)),)
$(error "PVSNESLIB_HOME must point to the PVSnesLib installation directory")
endif

export ROMNAME := tidewatch_snes_test
export ROMTITLE := TIDEWATCH PORT AZUR 16 BIT
SRC := ./src

include ${PVSNESLIB_HOME}/devkitsnes/snes_rules

.PHONY: all clean pixel-art
all: pixel-art buildWithSummary

# Generate the indexed 16-colour SNES background and its map/palette.
pixel-art: portazur.pic

portazur.png: tools/generate_portazur.py
	python3 tools/generate_portazur.py

portazur.pic: portazur.png
	$(GFXCONV) -s 8 -o 16 -u 16 -e 0 -p -m -i $<

buildActual: portazur.pic $(OBJS) $(ROMNAME).sfc

clean: cleanBuildRes cleanRom cleanGfx
	rm -f portazur.png
