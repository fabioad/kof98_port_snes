/*---------------------------------------------------------------------------------
    Castlevania: Dracula X - standalone SNESMOD soundtrack player

    The tracks were transcribed to MIDI, converted to Impulse Tracker modules
    (mid2it_ffg with the Dracula X BRR bank in ../../dx_bank) and packed by
    smconv into this ROM.  The instruments are the waveforms and drum samples
    of the original game, decoded from its SPC dumps.
    Nothing here touches the KOF '98 sound banks: it is a separate test ROM.

    UP/DOWN        : select track
    A / START      : play the selected track
    B              : stop
---------------------------------------------------------------------------------*/
#include <snes.h>

#include "res/soundbank.h"
#include "songs.h"

extern char snesfont, snespal;

static u16 sel, playing, pad, prev, down;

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

    consoleDrawText(5, 2, "CASTLEVANIA - DRACULA X");
    consoleDrawText(4, 4, "SOUNDTRACK SNESMOD (KONAMI)");
    consoleDrawText(2, 25, "A:TOCAR  B:PARAR  CIMA/BAIXO");

    sel = 0;
    playing = 0xff;
    setPaletteColor(0x00, RGB5(0, 0, 2));
    setScreenOn();

    drawList();
    playSong(0);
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
