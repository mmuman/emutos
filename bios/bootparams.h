/*
 * bootparams.h - ramtos boot parameters
 *
 * Copyright (C) 2011-2019 The EmuTOS development team
 *
 * Authors:
 *  VRI   Vincent Rivière
 *
 * This file is distributed under the GPL, version 2 or at your
 * option any later version.  See doc/license.txt for details.
 */

#ifndef IDE_H
#define IDE_H

#ifdef MACHINE_AMIGA

/*
 * Alt-RAM regions can't be detected from hardware on warm boot. So the ramtos
 * loaders have to guess Alt-RAM regions detected by the previous OS, then
 * forward them to ramtos through this list.
 */

typedef struct
{
    UBYTE *address;
    ULONG size;
} ALTRAM_REGION;

#define MAX_ALTRAM_REGIONS 16 /* Arbitrary limit */

extern const ALTRAM_REGION altram_regions[MAX_ALTRAM_REGIONS];

#endif /* MACHINE_AMIGA */

#ifdef MACHINE_MAC68K

typedef struct
{
    /* Copy of Low Mem variables */
    ULONG ScreenBytes;
    UWORD ScreenRow;
    UWORD RowBits;
    UWORD ScrVRes;
    UWORD ScrHRes;
    UWORD ColLines;
    UWORD ScrBoundsRight;
    UWORD ScrBoundsBottom;
    ULONG VIA;
    ULONG SCCRd;
    ULONG SCCWr;
    ULONG IWM;

    UBYTE *scc_base;
} MAC68K_BOOT_ARGS;

extern const MAC68K_BOOT_ARGS mac68k_boot_args;

#endif /* MACHINE_MAC68K */

#endif /* IDE_H */
