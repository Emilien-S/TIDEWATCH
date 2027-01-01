#!/usr/bin/env python3
"""Generate a small indexed pixel-art Port Azur street for the SNES BG1."""
from PIL import Image, ImageDraw

W,H=256,224
colors=[
 (18,28,44),(42,61,79),(76,100,113),(135,154,158),
 (222,207,166),(173,110,67),(116,66,55),(64,93,76),
 (95,137,112),(190,164,119),(231,220,185),(42,45,54),
 (84,88,93),(129,139,145),(204,178,129),(247,238,211)
]
im=Image.new("P",(W,H),0)
im.putpalette([v for c in colors for v in c]+[0]*(768-len(colors)*3))
d=ImageDraw.Draw(im)
# Asphalt and sidewalks
d.rectangle((0,0,255,223),fill=1)
d.rectangle((0,0,255,35),fill=2)
d.rectangle((0,188,255,223),fill=2)
d.rectangle((0,36,255,187),fill=11)
# road center markings
for y in range(48,184,24):
 d.rectangle((125,y,130,y+11),fill=14)
# sidewalk edges
d.rectangle((0,34,255,39),fill=9)
d.rectangle((0,184,255,189),fill=9)
# four buildings, roofs and facade details
def building(x,y,w,h,wall,roof):
 d.rectangle((x,y,x+w,y+h),fill=wall,outline=15)
 d.rectangle((x-3,y-4,x+w+3,y+7),fill=roof,outline=15)
 d.rectangle((x+7,y+16,x+24,y+31),fill=3,outline=15)
 d.rectangle((x+w-24,y+16,x+w-7,y+31),fill=3,outline=15)
 d.rectangle((x+w//2-5,y+h-22,x+w//2+5,y+h),fill=6,outline=15)
 d.line((x+2,y+11,x+w-2,y+11),fill=15)
building(8,48,72,48,5,6)
building(176,48,72,48,7,8)
building(8,128,72,48,9,5)
building(176,128,72,48,5,7)
# street lights
for x in (88,168):
 for y in (58,166):
  d.rectangle((x,y,x+2,y+16),fill=13)
  d.rectangle((x-3,y-3,x+5,y),fill=14)
# crosswalk strips
for x in range(103,153,12):
 d.rectangle((x,176,x+5,183),fill=15)
im.save("portazur.png",optimize=True)
