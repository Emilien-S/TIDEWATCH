#include <snes.h>
#include "sprites.inc"

extern char patterns, patterns_end;
extern char palette, palette_end;
extern char map, map_end;

#define MAX_PARCELS 3
typedef struct { u16 x, y; u8 collected; } Parcel;
static Parcel parcels[MAX_PARCELS] = {
    {72, 112, 0}, {176, 112, 0}, {120, 160, 0}
};
static u16 player_x = 112, player_y = 96;
static u16 previous_pad = 0;
static u8 collected_count = 0;

static u8 blocked(u16 x, u16 y) {
    /* Keep the courier on the road and sidewalks, outside building footprints. */
    if (x < 8 || x > 216 || y < 40 || y > 184) return 1;
    if ((y < 104 || y > 128) && (x < 88 || x > 168)) return 1;
    return 0;
}

static void draw_sprites(void) {
    u8 i;
    oamSet(0, player_x, player_y, 3, 0, 0, 0, 0);
    oamSetEx(0, OBJ_SMALL, OBJ_SHOW);
    for (i = 0; i < MAX_PARCELS; i++) {
        u16 x = parcels[i].collected ? 250 : parcels[i].x;
        u16 y = parcels[i].collected ? 220 : parcels[i].y;
        /* Second 32x32 cell starts at tile 4 in the converted 128px row. */
        oamSet(i + 1, x, y, 2, 0, 0, 4, 0);
        oamSetEx(i + 1, OBJ_SMALL, parcels[i].collected ? OBJ_HIDE : OBJ_SHOW);
    }
}

static void collect_nearby(void) {
    u8 i;
    for (i = 0; i < MAX_PARCELS; i++) {
        if (!parcels[i].collected) {
            s16 dx = (s16)player_x - (s16)parcels[i].x;
            s16 dy = (s16)player_y - (s16)parcels[i].y;
            if (dx >= -20 && dx <= 20 && dy >= -20 && dy <= 20) {
                parcels[i].collected = 1;
                collected_count++;
                return;
            }
        }
    }
}

int main(void) {
    bgInitTileSet(0, &patterns, &palette, 0, (&patterns_end - &patterns),
                  (&palette_end - &palette), BG_16COLORS, 0x4000);
    bgInitMapSet(0, &map, (&map_end - &map), SC_32x32, 0x0000);

    oamInit();
    oamInitGfxSet(&sprites_til, (&sprites_tilend - &sprites_til),
                  &sprites_pal, (&sprites_palend - &sprites_pal),
                  0, 0x6000, OBJ_SIZE32_L64);

    setMode(BG_MODE1, 0);
    bgSetDisable(1);
    bgSetDisable(2);
    bgSetEnable(0);
    setScreenOn();

    while (1) {
        u16 pad = padsCurrent(0);
        u16 pressed = pad & (u16)~previous_pad;
        u16 nx = player_x, ny = player_y;

        if (pad & KEY_LEFT)  nx = (nx > 2) ? nx - 2 : 0;
        if (pad & KEY_RIGHT) nx += 2;
        if (pad & KEY_UP)    ny = (ny > 2) ? ny - 2 : 0;
        if (pad & KEY_DOWN)  ny += 2;

        if (!blocked(nx, ny)) {
            player_x = nx;
            player_y = ny;
        }
        if (pressed & KEY_A) collect_nearby();

        draw_sprites();
        previous_pad = pad;
        WaitForVBlank();
    }
    return 0;
}
