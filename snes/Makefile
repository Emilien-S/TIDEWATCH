ifeq ($(strip $(PVSNESLIB_HOME)),)
$(error "PVSNESLIB_HOME must point to the PVSnesLib installation directory")
endif

export ROMNAME := tidewatch_snes_test
export ROMTITLE := TIDEWATCH PORT AZUR
SRC := ./src

include ${PVSNESLIB_HOME}/devkitsnes/snes_rules

.PHONY: all clean pixel-art buildActual
all: pixel-art buildWithSummary

pixel-art: portazur.pic sprites.pic

portazur.png: tools/generate_portazur.py
	python3 tools/generate_portazur.py

portazur.pic: portazur.png
	$(GFXCONV) -s 8 -o 16 -u 16 -e 0 -p -m -i $<

sprites.png: tools/generate_sprites.py
	python3 tools/generate_sprites.py

sprites.pic: sprites.png
	$(GFXCONV) -s 32 -o 16 -u 16 -t bmp -i $<

buildActual: pixel-art $(OFILES) $(ROMNAME).sfc

clean: cleanBuildRes cleanRom cleanGfx
	rm -f portazur.png sprites.png
