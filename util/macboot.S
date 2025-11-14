/*
 * macboot.S - Apple Mac68k bootsector to load EmuTOS in RAM
 *
 * Copyright (C) 2021 The EmuTOS development team
 *
 * Authors:
 *  mmu_man   François Revol
 *
 * Parts from EMILE,
 * (c) 2005 Laurent Vivier <Laurent@Vivier.EU>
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

/* floppy constants */

.equ	drive_num, 1
.equ	fsFromStart, 1

/* floppy macros */

.macro PBReadSync
	.short 0xA002
.endm

.equ	ROMBase, 0x2ae
.equ	SysZone, 0x2a6
.equ	TheZone, 0x2a6

.macro	SetApplBase
	.short 0xa057
.endm

.equ	CPUFlag,	0x012F

.macro StripAddress
	.short 0xA055
.endm

.macro ReadXPRam
	.short 0xA051
.endm

.macro WriteXPRam
	.short 0xA052
.endm

.macro NewPtr
	.short 0xA11E
.endm

.macro NewPtrClear
	.short 0xA31E
.endm

.macro SysError
	.short 0xA9C9
.endm

.macro InitGraf
	.short 0xA86E
.endm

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
#define CPUFlag 0x12F
#define ScreenBytes 0x0C24 /* Total screen bytes [long] */
#define ScrVRes 0x102
#define ScrHRes 0x104
#define ScreenRow 0x106 /* RowBytes of screen [word] */
#define RowBits 0x0C20 /* Screen horizontal pixels [word] */
#define ColLines 0xC22 /* Screen vertical pixels[word] */

#define VIA           0x01D4  /* long  base address of 6522 VIA chip */
#define SCCRd         0x01D8  /* long  addr of Z8530 SCC chip (used when reading the chip) */
#define SCCWr         0x01DC  /* long  address of Z8530 SCC chip (used when writing the chip) */
#define IWM           0X01E0  /* long  base address of IWM chip (floppy drive controller) */

/******************************************************************************/
/* EmuTOS system variables                                             */
/******************************************************************************/

#define screenpt 0x45e /* Screen base address */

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


/******************************************************************************
 *
 * param block used to load second stage from floppy
 *
 *****************************************************************************/

param_block:
	.long	0	/* qLink : next queue entry */
	.short	0	/* qType : queue type */
	.short  0	/* ioTrap : routine trap */
	.long	0	/* ioCmdAddr: routine address */
	.long	0	/* ioCompletion : pointer to completion routine */
	.short	0	/* ioResult : result code */
	.long	0	/* ioNamePtr : pointer to pathname */
	.short	drive_num	/* ioVRefNum : volume specification */
	.short	-5	/* ioRefNum: file reference number */
	.byte	0	/* ioVersNum : version number */
	.byte	0	/* ioPermssn : read/write permission */
	.long	0	/* ioMisc : miscellaneaous */
ioBuffer: 		/* ioBuffer : data buffer */
	.long	0
ioReqCount: 		/* ioReqCount : requested number of bytes */
	.long	0	/*second_level_size*/
	.long	0	/* ioActCount : actual number of bytes */
	.short	fsFromStart	/* ioPosMode : positioning mode and newline char */
ioPosOffset: /* ioPosOffset : positionning offset */
	.long	1024	/*first_level_size; must match mkrom! */

.macro get_second_size register
	lea	ioReqCount(%pc),%a0
	move.l	(%a0), \register
.endm


.macro	switch32bitmode

	/* is a 32bit aware ROM ? */

	movea.l	ROMBase,%a0
	move.w	8(%a0), %d1		/* read ROM id */

	cmp.w	#0x0178, %d1		/* only 24bit ROM */
	bls.S	bit32_ok

	/* is a 32bit aware processor ? */

	cmp.w	#1, CPUFlag	/* Is 68000 or 68010 */
	bls.S	bit32_ok

	/* test if we are in 32bit mode */

	move.l	#-1, %d0
	StripAddress
	cmp.l	#-1, %d0
	beq.S	bit32_ok

	/* Switch to 32bit mode */

	lea	PRAM_buffer(%pc), %a0	/* where to store data */
	move.w	#1, %d0			/* size of data */
	swap	%d0
	move.w	#0x08A, %d0		/* offset in PRAM */
	ReadXPRam

	lea	PRAM_buffer(%pc), %a0
	or.b	#0x05, (%a0)

	move.w	#1, %d0			/* size of data */
	swap	%d0
	move.w	#0x08A, %d0		/* offset in PRAM */
	WriteXPRam

	/* jump to reset function in ROM */

	movea.l	ROMBase,%a0
	jmp	0x90(%a0)

bit32_ok:
.endm

	.align	4
floppy_start:
	moveal SysZone,%a0
	addal %pc@(SysHeapSize),%a0
	SetApplBase
	movel SysZone,TheZone

	/* test if we are in 32bit mode, otherwise reboot in 32bit mode */

#if 0
	switch32bitmode
#endif

	/* Needed to get the screen size as Low-Mem variables are -1 on a Classic it seems */
	pea %a5@(-170) // QD.ThePort
	InitGraf


	/* buffer size to store second stage booter */

	lea	ramtos_size(%pc),%a0
	move.l (%a0),%d0
	lea	ioReqCount(%pc),%a0
	move.l %d0,(%a0)

	/* Allocate Memory for second stage loader */

	add.l	#4, %d0
	NewPtr
	move.l	%a0, %d0
	bne	malloc_ok
	move.l	#1, %d0
	SysError
malloc_ok:
	add.l	#3, %d0
	and.l	#0xFFFFFFFC.l, %d0

	/* save result in the ParamBlockRec.ioBuffer */

	lea	ioBuffer(%pc),%a0
	move.l	%d0,(%a0)

	/* Now, load RAMTOS */

	lea	param_block(%pc),%a0
	PBReadSync
	tst.l	%d0
	beq	read_ok
	move.l	#2, %d0
	SysError
read_ok:

	move.l	ioBuffer(%pc),%a0


	/* call second stage bootloader */

	/*jmp	(%a0)*/

	move.l #15,%d0
	move.l %a0,%d0
	/*SysError*/
/*floppyloop:
	bra	floppyloop*/

	// Disable interrupts
	move.w  #0x2700,sr

	// ramtos expects TOS RAM settings to be already valid, so we do.

	// Set ST-RAM size
	clr.b   0x424.w                     // Fake memctrl
	move.l  MEMTOP,%d7                  // Copy from Mac variables
	move.l  %d7,0x42e.w                 // _phystop: Chip RAM size
	move.l  #0x752019f3,0x420.w         // Validate memvalid
	move.l  #0x237698aa,0x43a.w         // Validate memval2
	move.l  #0x5555aaaa,0x51a.w         // Validate memval3

	// Set TT-RAM size
	clr.l   0x5a4.w                     // _ramtop: No TT-RAM
	move.l  #0x1357bd13,0x5a8.w         // Validate _ramvalid

	// Set Screen address
	move.l SCRNBASE,%d0
	move.l %d0,screenpt

	// Copy various Low-Mem variables before we erase them
	// TODO: clean up those we dont use
	adda.l  #OFFSETOF(MAC68K_BOOT_ARGS),%a0    // Alt-RAM region list
	move.l	ScreenBytes,(%a0)+
	move.w	ScreenRow,(%a0)+
	move.w	RowBits,(%a0)+
	move.w	ScrVRes,(%a0)+
	move.w	ScrHRes,(%a0)+
	move.w	ColLines,(%a0)+
	// We already have QD.ScreenBits.rowBytes as ScreenRow
	move.w	%a5@(-280),(%a0)+		// QD.ScreenBits.Bounds.Right
	move.w	%a5@(-282),(%a0)+		// QD.ScreenBits.Bounds.Bottom
	move.l	VIA,(%a0)+
	move.l	SCCRd,(%a0)+
	move.l	SCCWr,(%a0)+
	move.l	IWM,(%a0)+

	// Boot ramtos

	// Detect CPU for proper cache management in _bootram
	clr.l   %d0
	move.b  CPUFlag,%d0
	mulu    #10,%d0
	move.l   %d0,-(%sp)                   // CPU = 68000
	//clr.l -(%sp)
	move.l  ramtos_size(%pc),-(%sp)       // ramtos size
	lea	ioBuffer(%pc),%a0
	move.l (%a0),%a4
	move.l  %a4,-(%sp)                    // Temporary ramtos address
	bsr     _bootram                    // Boot ramtos

	// We will never return here


PRAM_buffer:
	.long	0
end:


/******************************************************************************/
/* Data                                                                       */
/******************************************************************************/

message:
        .asciz   "LOADING EMUTOS..."


boot_block_end:
/*	.fill 1024 - (end - begin), 1, 0xda*/

#endif /* MACHINE_MAC68K */
