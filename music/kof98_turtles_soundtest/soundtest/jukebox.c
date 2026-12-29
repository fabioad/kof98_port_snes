/*---------------------------------------------------------------------------------
    KOF98 SNES - sound test with the instruments of Turtles in Time (SNESMOD)
    Built by music/kof98_turtles_soundtest/tools/build_soundtest.py

    UP/DOWN    : select song (hold to scroll)
    LEFT/RIGHT : play the previous/next song
    A / START  : play the selected song
    B          : stop
---------------------------------------------------------------------------------*/
#include <snes.h>

#include "res/soundbank.h"
#include "songs.h"

extern char snesfont, snespal;

static u16 sel, playing, pad, prev, down, held;

static void drawList(void)
{
    u16 i;
    for (i = 0; i < NSONGS; i++)
    {
        consoleDrawText(2, 6 + i, i == sel ? ">" : " ");
        consoleDrawText(4, 6 + i, (char *)names[i]);
        consoleDrawText(24, 6 + i, i == playing ? "TOCANDO" : "       ");
    }
}

static void playSong(u16 s)
{
    spcStop();
    spcLoad(s);
    spcPlay(0);
    playing = s;
}

int main(void)
{
    spcBoot();

    consoleSetTextMapPtr(0x6800);
    consoleSetTextGfxPtr(0x3000);
    consoleSetTextOffset(0x0100);
    consoleInitText(0, 16 * 2, &snesfont, &snespal);

    registerBanks();

    bgSetGfxPtr(0, 0x2000);
    bgSetMapPtr(0, 0x6800, SC_32x32);
    setMode(BG_MODE1, 0);
    bgSetDisable(1);
    bgSetDisable(2);

    consoleDrawText(5, 2, "THE KING OF FIGHTERS 98");
    consoleDrawText(4, 3, "TIMBRES: TURTLES IN TIME");
    consoleDrawText(2, 27, "A:TOCAR B:PARAR <>:ANT/PROX");

    sel = 0;
    playing = 0xff;
    setPaletteColor(0x00, RGB5(0, 0, 2));
    setScreenOn();

    drawList();
    playSong(0);
    drawList();

    prev = held = 0;
    while (1)
    {
        pad = padsCurrent(0);
        down = pad & ~prev;
        prev = pad;

        held = (pad & (KEY_UP | KEY_DOWN)) ? held + 1 : 0;
        if (held > 24)
        {
            held = 18;
            down |= pad & (KEY_UP | KEY_DOWN);
        }

        if (down & KEY_DOWN)
        {
            sel = (sel + 1) % NSONGS;
            drawList();
        }
        if (down & KEY_UP)
        {
            sel = (sel + NSONGS - 1) % NSONGS;
            drawList();
        }
        if (down & (KEY_LEFT | KEY_RIGHT))
        {
            sel = (sel + (down & KEY_RIGHT ? 1 : NSONGS - 1)) % NSONGS;
            playSong(sel);
            drawList();
        }
        if (down & (KEY_A | KEY_START))
        {
            playSong(sel);
            drawList();
        }
        if (down & KEY_B)
        {
            spcStop();
            playing = 0xff;
            drawList();
        }

        spcProcess();
        WaitForVBlank();
    }
    return 0;
}
