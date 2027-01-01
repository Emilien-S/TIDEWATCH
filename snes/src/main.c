/*
 * TIDEWATCH - SNES proof of concept
 * PVSnesLib / C
 * D-pad: move | A: collect a parcel when adjacent.
 *
 * This build deliberately uses the SNES text console. It validates
 * the playable map and mission loop before replacing glyphs with
 * custom 16-bit tile graphics and sprites.
 */
#include <snes.h>

#define SCREEN_W 32
#define SCREEN_H 28
#define MAX_PARCELS 3

typedef struct {
    u8 x;
    u8 y;
    u8 collected;
} Parcel;

static Parcel parcels[MAX_PARCELS] = {
    {10, 12, 0},
    {21, 14, 0},
    {15, 21, 0}
};

static u8 player_x = 15;
static u8 player_y = 11;
static u8 collected_count = 0;
static u16 previous_pad = 0;

static u8 in_building(u8 x, u8 y)
{
    if (y >= 6 && y <= 10 && x >= 2 && x <= 8) return 1;
    if (y >= 6 && y <= 10 && x >= 23 && x <= 29) return 1;
    if (y >= 17 && y <= 21 && x >= 2 && x <= 8) return 1;
    if (y >= 17 && y <= 21 && x >= 23 && x <= 29) return 1;
    return 0;
}

static u8 is_blocked(u8 x, u8 y)
{
    if (x < 1 || x > 30 || y < 4 || y > 23) return 1;
    return in_building(x, y);
}

static void draw_at(u8 x, u8 y, const char *text)
{
    consoleDrawText(x, y, (char *)text);
}

static void draw_scene(void)
{
    u8 x, y, i;
    char row[SCREEN_W + 1];

    draw_at(0, 0, "TIDEWATCH / PORT AZUR");
    draw_at(0, 1, "DELIVERY RUN - SNES TEST");
    draw_at(0, 3, "BUILDINGS     STREET     BUILDINGS");

    for (y = 4; y < 24; y++) {
        for (x = 0; x < SCREEN_W; x++) {
            char tile = ' ';
            if (x == 0 || x == 31) tile = '|';
            if (x == 10 || x == 21) tile = ':';
            if (y == 4 || y == 23) tile = '-';
            if (in_building(x, y)) tile = '#';
            row[x] = tile;
        }
        row[SCREEN_W] = 0;
        draw_at(0, y, row);
    }

    draw_at(3, 7, "SHOP");
    draw_at(24, 7, "HOME");
    draw_at(3, 18, "CAFE");
    draw_at(24, 18, "DOCK");

    for (i = 0; i < MAX_PARCELS; i++) {
        if (!parcels[i].collected) {
            char marker[2];
            marker[0] = (char)('1' + i);
            marker[1] = 0;
            draw_at(parcels[i].x, parcels[i].y, marker);
        }
    }

    draw_at(player_x, player_y, "@");
    draw_at(0, 25, "D-PAD MOVE   A COLLECT");
    if (collected_count == MAX_PARCELS) {
        draw_at(0, 26, "MISSION COMPLETE - 3/3");
    } else {
        draw_at(0, 26, "PARCELS:");
        if (collected_count == 0) draw_at(9, 26, "0/3");
        else if (collected_count == 1) draw_at(9, 26, "1/3");
        else if (collected_count == 2) draw_at(9, 26, "2/3");
        draw_at(14, 26, "FIND THE OTHERS");
    }
}

static void collect_nearby(void)
{
    u8 i;
    for (i = 0; i < MAX_PARCELS; i++) {
        if (!parcels[i].collected) {
            s16 dx = (s16)player_x - (s16)parcels[i].x;
            s16 dy = (s16)player_y - (s16)parcels[i].y;
            if (dx >= -1 && dx <= 1 && dy >= -1 && dy <= 1) {
                parcels[i].collected = 1;
                collected_count++;
                return;
            }
        }
    }
}

int main(void)
{
    consoleInitDefaultText(0);
    bgSetGfxPtr(0, 0x3000);
    bgSetMapPtr(0, 0x6800, SC_32x32);
    setMode(BG_MODE1, 0);
    bgSetDisable(1);
    bgSetDisable(2);
    setScreenOn();

    draw_scene();

    while (1) {
        u16 pad = padsCurrent(0);
        u16 pressed = pad & (u16)~previous_pad;
        u8 next_x = player_x;
        u8 next_y = player_y;

        if (pressed & KEY_LEFT)  next_x--;
        if (pressed & KEY_RIGHT) next_x++;
        if (pressed & KEY_UP)    next_y--;
        if (pressed & KEY_DOWN)  next_y++;

        if (!is_blocked(next_x, next_y)) {
            player_x = next_x;
            player_y = next_y;
        }

        if (pressed & KEY_A) collect_nearby();

        previous_pad = pad;
        draw_scene();
        WaitForVBlank();
    }
    return 0;
}
