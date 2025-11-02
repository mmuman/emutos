/*
 * macboot.S - Apple Mac68k bootsector to load EmuTOS in RAM
 *
 * Copyright (C) 2021 The EmuTOS development team
 *
 * Authors:
 *  mmu_man   François Revol
 *
 * This file is distributed under the GPL, version 2 or at your
 * option any later version.  See doc/license.txt for details.
 */

#include "asmdefs.h"

#ifdef MACHINE_MAC68K

#ifndef GENERATING_DEPENDENCIES
/* Defines generated from emutos.map */
#include "../obj/ramtos.h"
#endif

.macro PSTRING s
pstring_begin_\@:
	.byte pstring_end_\@ - pstring_string_\@ - 1
pstring_string_\@:
	.string "\s"
pstring_end_\@:
	.fill 16 - (pstring_end_\@ - pstring_begin_\@), 1, 0
.endm

/******************************************************************************/
/* Mac68k Boot ROM system variables                                             */
/******************************************************************************/

#define SCRNBASE 0x824 /* Screen base address */
#define MEMTOP 0x108 /* Total amount of RAM */

/******************************************************************************/
/* Boot sector header, patched by mkrom                                       */
/******************************************************************************/

boot_block:
	.short	0x4C4B	// signature
Entry:
	bra	floppy_start
	.short 0x4418	// version
	.short 0x00
	// Some not very useful filenames. XXX: we could fit code in there maybe
	PSTRING "EmuTOS Boot"
	PSTRING "EmuTOS"
	PSTRING "EmuTOS 1"
	PSTRING "EmuTOS 2"
	PSTRING "EmuTOS 3"
	PSTRING "EmuTOS 4"
	PSTRING "EmuTOS 5"
	.short	10
	.short	20
	// heap sizes
	.long	0x00004300
	.long	0x00008000
SysHeapSize:	.long	0x00020000

ramtos_size:
        .dc.l   0xaa000055                           // ramtos size, patched by mkrom

floppy_start:

	bra	floppy_start



/******************************************************************************/
/* Data                                                                       */
/******************************************************************************/

message:
        .asciz   "LOADING EMUTOS..."


#endif /* MACHINE_MAC68K */
