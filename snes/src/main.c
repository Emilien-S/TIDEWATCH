/*
 * TIDEWATCH - SNES visual prototype
 * PVSnesLib / C
 * D-pad: move | A: collect a parcel when adjacent.
 *
 * This is a character-tile visual pass. It is not yet custom pixel art:
 * custom CHR tiles and sprite sheets are the next graphics milestone.
 */
#include <snes.h>

#define SCREEN_W 32
#define MAX_PARCELS 3

typedef struct { u8 x, y, collected; } Parcel;

static Parcel parcels[3] = {
    {10, 12, 0}, {21, 14, 0}, {15, 21, 0}
};
static u8 player_x = 15, player_y = 11;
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

static void at(u8 x, u8 y, const char *s)
{
    consoleDrawText(x, y, (char *)s);
}

static void draw_building(u8 x, u8 y, const char *name)
{
    at(x, y, "+-----+");
    at(x, (u8)(y + 1), "|[] []|");
    at(x, (u8)(y + 2), "|  [] |");
    at(x, (u8)(y + 3), "|     |");
    at(x, (u8)(y + 4), "+-----+");
    at((u8)(x + 1), (u8)(y + 3), name);
}

static void draw_player(void)
{
    /* Compact two-row character marker; replaced by a CHR sprite later. */
    at(player_x, player_y, "o");
    at(player_x, (u8)(player_y + 1), "A");
}

static void draw_scene(void)
{
    u8 x, y, i;
    char row[SCREEN_W + 1];

    at(0, 0, "TIDEWATCH / PORT AZUR");
    at(0, 1, "DELIVERY RUN - 16 BIT TEST");
    at(0, 3, "SHOP          MAIN STREET       HOMES");

    for (y = 4; y < 24; y++) {
        for (x = 0; x < SCREEN_W; x++) {
            char tile = ' ';
            if (x == 0 || x == 31) tile = '|';
            if (x == 9 || x == 22) tile = ':';
            if (x == 15 && (y % 3) == 0) tile = '.';
            if (y == 4 || y == 23) tile = '-';
            if (in_building(x, y)) tile = '#';
            row[x] = tile;
        }
        row[SCREEN_W] = 0;
        at(0, y, row);
    }

    /* Four compact storefront / residential facades. */
    draw_building(2, 6, "SHOP");
    draw_building(23, 6, "HOME");
    draw_building(2, 17, "CAFE");
    draw_building(23, 17, "DOCK");

    /* Sidewalk edging and street lamps. */
    at(9, 5, "o");
    at(22, 5, "o");
    at(9, 15, "o");
    at(22, 15, "o");

    for (i = 0; i < 3; i++) {
        if (!parcels[i].collected) {
            at(parcels[i].x, parcels[i].y, "[P]");
        }
    }

    draw_player();

    at(0, 25, "D-PAD MOVE   A: PICK UP PARCEL");
    if (collected_count == 3) {
        at(0, 26, "DELIVERY COMPLETE!  3/3");
        at(0, 27, "PORT AZUR THANKS YOU!");
    } else {
        at(0, 26, "DELIVERIES:");
        if (collected_count == 0) at(12, 26, "0/3");
        else if (collected_count == 1) at(12, 26, "1/3");
        else if (collected_count == 2) at(12, 26, "2/3");
        at(17, 26, "FIND THE PACKAGES");
    }
}

static void collect_nearby(void)
{
    u8 i;
    for (i = 0; i < 3; i++) {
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
        u8 nx = player_x, ny = player_y;

        if (pressed & KEY_LEFT)  nx--;
        if (pressed & KEY_RIGHT) nx++;
        if (pressed & KEY_UP)    ny--;
        if (pressed & KEY_DOWN)  ny++;

        if (!is_blocked(nx, ny)) {
            player_x = nx;
            player_y = ny;
        }
        if (pressed & KEY_A) collect_nearby();

        previous_pad = pad;
        draw_scene();
        WaitForVBlank();
    }
    return 0;
}
