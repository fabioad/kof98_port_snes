/*---------------------------------------------------------------------------------
    KOF98 SNES - most varied line on a guitar, A/B sound test (SNESMOD)
    Built by music/kof98_dx_soundtest/tools/make_guitar_lead_test.py

    UP/DOWN    : select song
    A / START  : play the selected song from the start
    X          : play it from where the guitar comes in
    L / R / Y  : swap ATUAL <-> GUITARRA, going on from the same pattern
    B          : stop

    Module 2*n is the shipped song, 2*n+1 the guitar version.
---------------------------------------------------------------------------------*/
#include <snes.h>

#include "res/soundbank.h"
#include "songs.h"

extern char snesfont, snespal;

static u16 sel, playing, guitar, pos, pad, prev, down;

static void drawList(void)
{
    u16 i;
    for (i = 0; i < NSONGS; i++)
    {
        consoleDrawText(1, 5 + i, i == sel ? ">" : " ");
        consoleDrawText(3, 5 + i, (char *)names[i]);
        consoleDrawText(23, 5 + i, i != playing ? "        " : guitar ? "GUITARRA" : "ATUAL   ");
    }
    consoleDrawText(3, 3, guitar ? "VERSAO: GUITARRA" : "VERSAO: ATUAL   ");
}

static void playSong(u16 s, u16 from)
{
    spcStop();
    spcLoad(s * 2 + guitar);
    spcPlay(from);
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

    consoleDrawText(3, 1, "KOF98 SNES - TESTE GUITARRA");
    consoleDrawText(1, 25, "A:TOCAR  X:ENTRADA DA GUITARRA");
    consoleDrawText(1, 26, "L/R/Y:TROCAR VERSAO  B:PARAR");

    sel = 0;
    playing = 0xff;
    guitar = 1;
    setPaletteColor(0x00, RGB5(4, 0, 0));
    setScreenOn();

    playSong(0, 0);
    drawList();

    prev = 0;
    while (1)
    {
        pad = padsCurrent(0);
        down = pad & ~prev;
        prev = pad;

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
        if (down & (KEY_A | KEY_START))
        {
            playSong(sel, 0);
            drawList();
        }
        if (down & KEY_X)
        {
            playSong(sel, soloPos[sel]);
            drawList();
        }
        if (down & (KEY_L | KEY_R | KEY_Y))
        {
            guitar ^= 1;
            if (playing != 0xff)
            {
                pos = spcGetMusicPosition();
                playSong(playing, pos);
            }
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
