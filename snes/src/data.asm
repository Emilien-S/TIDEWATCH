.include "hdr.asm"

.section ".rodata1" superfree
patterns:
.incbin "portazur.pic"
patterns_end:
.ends

.section ".rodata2" superfree
map:
.incbin "portazur.map"
map_end:
palette:
.incbin "portazur.pal"
palette_end:
.ends

.section ".rosprite" superfree
.include "sprites_data.as"
.ends
