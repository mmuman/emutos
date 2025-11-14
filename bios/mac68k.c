/*
 * mac68k.c - Apple Mac68k specific functions
 *
 * Copyright (C) 2021 The EmuTOS development team
 *
 * Authors:
 *  mmu_man  François Revol
 *
 * This file is distributed under the GPL, version 2 or at your
 * option any later version.  See doc/license.txt for details.
 */

/* #define ENABLE_KDEBUG */

#include "emutos.h"
#include "mac68k.h"
#include "bios.h"
#include "vectors.h"
#include "asm.h"
#include "ikbd.h"
#include "delay.h"
#include "tosvars.h"
#include "screen.h"
#include "../vdi/vdi_defs.h"
#include "disk.h"
#include "gemerror.h"
#include "kprint.h"
#include "bootparams.h"


#ifdef MACHINE_MAC68K

/******************************************************************************/
/* Defines                                                                    */
/******************************************************************************/


/******************************************************************************/
/* Variables                                                                  */
/******************************************************************************/


/******************************************************************************/
/* Machine detection                                                          */
/******************************************************************************/


void mac68k_machine_detect(void)
{
    /* TODO */
}

const char *mac68k_machine_name(void)
{
    /* XXX: DEBUG */
    cprintf("ScreenBytes = %ld\n", mac68k_boot_args.ScreenBytes);
    cprintf("ScreenRow = %d\n", mac68k_boot_args.ScreenRow);
    cprintf("RowBits = %d\n", mac68k_boot_args.RowBits);
    cprintf("ScrVRes = %d\n", mac68k_boot_args.ScrVRes);
    cprintf("ScrHRes = %d\n", mac68k_boot_args.ScrHRes);
    cprintf("ColLines = %d\n", mac68k_boot_args.ColLines);
    cprintf("ScrBoundsRight = %d\n", mac68k_boot_args.ScrBoundsRight);
    cprintf("ScrBoundsBottom = %d\n", mac68k_boot_args.ScrBoundsBottom);
    /* TODO */
    return "Apple Macintosh";
}


/******************************************************************************/
/* Screen                                                                     */
/******************************************************************************/

static UWORD mac_planes;
static UWORD mac_hz_rez;
static UWORD mac_vt_rez;

void mac68k_screen_init(void)
{
    /* FIXME */
    // screenpt is already set here.
}

void mac68k_get_current_mode_info(UWORD *planes, UWORD *hz_rez, UWORD *vt_rez)
{
    *planes = (mac68k_boot_args.ScreenRow * 8) / mac68k_boot_args.ScrBoundsRight;
    *hz_rez = mac68k_boot_args.ScrBoundsRight;
    *vt_rez = mac68k_boot_args.ScrBoundsBottom;
}

const UBYTE *mac68k_physbase(void)
{
    return screenpt;
}

/******************************************************************************/
/* Keyboard and Mouse                                                         */
/******************************************************************************/


/******************************************************************************/
/* System timer                                                               */
/******************************************************************************/


/******************************************************************************/
/* Interrupts                                                                 */
/******************************************************************************/


/******************************************************************************/
/* Shutdown                                                                   */
/******************************************************************************/


/******************************************************************************/
/* Clock                                                                      */
/******************************************************************************/




#endif /* MACHINE_MAC68K */
