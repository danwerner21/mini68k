/* dsky.h -- DSKY front panel (8279 display and keypad) */
/*
	Copyright (C) 2026 Dan Werner.
	Licensed for hobbyist use on the RetroBrew 68000 CPU boards.
***********************************************************************

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    in the file COPYING in the distribution directory along with this
    program.  If not, see <http://www.gnu.org/licenses/>.

**********************************************************************/
#ifndef _DSKY_H
#define _DSKY_H 1

#include "mytypes.h"

/* ECB port of the 8279: data at DSKY_PORT, command/status at DSKY_PORT+1.
   The board's DIP switches 1-5 on, 6-7 off give port 0x06. */
#ifndef DSKY_PORT
#define DSKY_PORT	0x06
#endif

/* The segment and LED drivers on the DSKY board are PNP transistors
   driven by a 74ACT244: a 1 in the 8279 display RAM turns a segment off.
   Set to 0 if U15 becomes an inverting 74ACT240. */
#ifndef DSKY_ACTIVE_LOW
#define DSKY_ACTIVE_LOW	1
#endif

void dsky_start(void);		/* from startup.s: probe, set up, start message */
int dsky_present(void);
void dsky_text(const char *text);	/* up to 8 characters on the digits */

/* Boot menu.  Returns 1 with a command line in 'line' to run, or 0 to go to
   the serial command prompt.  'auto_boot_time' is the auto-boot deadline
   (seconds since midnight, 0 = none); the menu runs the countdown, and any
   panel key cancels it.  'autoboot' is the auto-boot command file. */
int dsky_menu(char *line, int len, dword *auto_boot_time, const char *autoboot);

/* TRAP #8 functions 24-31 (see bios_doc.txt), called from bios8.s */
int dsky_bios(long fn, long d1, long d2, long d3, const byte *a0, long *out);

#endif	/* _DSKY_H */
