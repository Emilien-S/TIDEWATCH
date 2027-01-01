#include <snes.h>
extern char patterns, patterns_end;
extern char palette, palette_end;
extern char map, map_end;
#define MAX_PARCELS 3
typedef struct { u8 x,y,collected; } Parcel;
static Parcel parcels[3]={{10,12,0},{21,14,0},{15,21,0}};
static u8 player_x=15, player_y=13, collected_count=0;
static u16 previous_pad=0;
static u8 in_building(u8 x,u8 y) {
 if(y>=6&&y<=10&&x>=2&&x<=8)return 1;
 if(y>=6&&y<=10&&x>=23&&x<=29)return 1;
 if(y>=17&&y<=21&&x>=2&&x<=8)return 1;
 if(y>=17&&y<=21&&x>=23&&x<=29)return 1;
 return 0;
}
static u8 is_blocked(u8 x,u8 y) {
 if(x<1||x>30||y<4||y>23)return 1;
 return in_building(x,y);
}
static void draw_hud(void) {
 consoleDrawText(0,0,"TIDEWATCH / PORT AZUR");
 consoleDrawText(0,1,"DELIVERY RUN - SNES 16 BIT");
 consoleDrawText(0,25,"D-PAD MOVE   A: COLLECT");
 if(collected_count==3) {
  consoleDrawText(0,26,"DELIVERY COMPLETE! 3/3");
  consoleDrawText(0,27,"PORT AZUR THANKS YOU!");
 } else {
  consoleDrawText(0,26,"PARCELS:");
  if(collected_count==0)consoleDrawText(9,26,"0/3");
  else if(collected_count==1)consoleDrawText(9,26,"1/3");
  else consoleDrawText(9,26,"2/3");
  consoleDrawText(14,26,"FIND THE PACKAGES");
 }
}
static void collect_nearby(void) {
 u8 i;
 for(i=0;i<MAX_PARCELS;i++) if(!parcels[i].collected) {
  s16 dx=(s16)player_x-(s16)parcels[i].x;
  s16 dy=(s16)player_y-(s16)parcels[i].y;
  if(dx>=-1&&dx<=1&&dy>=-1&&dy<=1) {
   parcels[i].collected=1; collected_count++; return;
  }
 }
}
int main(void) {
 bgInitTileSet(1,&patterns,&palette,0,(&patterns_end-&patterns),
               (&palette_end-&palette),BG_16COLORS,0x4000);
 bgInitMapSet(1,&map,(&map_end-&map),SC_32x32,0x1000);
 consoleInitDefaultText(0);
 setMode(BG_MODE1,0);
 bgSetDisable(2);
 bgSetEnable(0); bgSetEnable(1); setScreenOn();
 draw_hud();
 while(1) {
  u16 pad=padsCurrent(0), pressed=pad&(u16)~previous_pad;
  u8 nx=player_x,ny=player_y;
  if(pressed&KEY_LEFT)nx--;
  if(pressed&KEY_RIGHT)nx++;
  if(pressed&KEY_UP)ny--;
  if(pressed&KEY_DOWN)ny++;
  if(!is_blocked(nx,ny)){player_x=nx;player_y=ny;}
  if(pressed&KEY_A)collect_nearby();
  previous_pad=pad; draw_hud(); WaitForVBlank();
 }
 return 0;
}
