/* dskycall.h -- C calls for the DSKY front panel BIOS functions 24-31 */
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

**********************************************************************

  For programs and operating systems built with an m68k gcc (m68k-elf,
  m68k-linux-gnu, m68k-atari-mint); it needs nothing else from the BIOS.
  The calls are described in bios_doc.txt.  Every function returns a
  negative value if there is no panel or an argument is wrong (the BIOS
  set Carry); dsky_leds() reports that through *err instead, since an
  LED mask can be negative.

  On a BIOS without DSKY support, functions 24-31 are undefined and an
  undefined BIOS call halts the system.  Call dsky_bios_has_calls() once
  first; it searches the BIOS ROM for the DSKY signature string.

	if (dsky_bios_has_calls() && dsky_status(0) > 0) {
		dsky_string("HELLO");
		dsky_hex(0x1234UL, 0, DSKY_DIGITS(4, 4));
		dsky_beep(DSKY_BEEP_ON);
	}

**********************************************************************/
#ifndef _DSKYCALL_H
#define _DSKYCALL_H 1

/* D3 for dsky_hex(): 'count' digits starting at digit 'first' (0 = left) */
#define DSKY_DIGITS(first, count)	(((first) << 8) | (count))

/* operations for dsky_leds() */
#define DSKY_SET	0	/* set all LEDs to the mask */
#define DSKY_ON		1	/* turn on the LEDs in the mask */
#define DSKY_OFF	2	/* turn off the LEDs in the mask */
#define DSKY_TOGGLE	3	/* toggle the LEDs in the mask */

/* operations for dsky_beep() */
#define DSKY_BEEP_OFF	0
#define DSKY_BEEP_ON	1
#define DSKY_BEEP_TOGGLE 2

/* keys from dsky_keyget(), bits 0-7 */
#define DSKY_KEY_FW	0x10
#define DSKY_KEY_BW	0x11
#define DSKY_KEY_BO	0x12
#define DSKY_KEY_GO	0x13
#define DSKY_KEY_EX	0x14
#define DSKY_KEY_DE	0x15
#define DSKY_KEY_EN	0x16
#define DSKY_KEY_CL	0x17
#define DSKY_KEY_F1	0x18
#define DSKY_KEY_F2	0x19
#define DSKY_KEY_F3	0x1A
#define DSKY_KEY_F4	0x1B
#define DSKY_KEY(k)	((k) & 0xFF)
#define DSKY_SHIFT	0x100
#define DSKY_CTRL	0x200

/* One BIOS call: D0 = fn, D1-D3, A0 in; D0 (and *d1, if given) out.
   Returns 0 for success, 1 if the BIOS set Carry. */
static __inline__ int dsky_trap(long fn, long d1, long d2, long d3,
				const void *a0, long *d0_out, long *d1_out)
{
	register long r0 __asm__("d0") = fn;
	register long r1 __asm__("d1") = d1;
	register long r2 __asm__("d2") = d2;
	register long r3 __asm__("d3") = d3;
	register const void *ra0 __asm__("a0") = a0;
	char carry;

	__asm__ __volatile__ (
		"trap	#8\n\t"
		"scs	%2"
		: "+d" (r0), "+d" (r1), "=&d" (carry)
		: "d" (r2), "d" (r3), "a" (ra0)
		: "a1", "cc", "memory");
	if (d0_out)
		*d0_out = r0;
	if (d1_out)
		*d1_out = r1;
	return carry != 0;
}

/* 1 if this BIOS has functions 24-31: its ROM (0xFFF80000, 64K) holds
   the string "DSKY-BIOS-24-31".  Safe to call on any BIOS. */
static __inline__ int dsky_bios_has_calls(void)
{
	static const char sig[] = "DSKY-BIOS-24-31";
	const char *p = (const char *)0xFFF80000UL;
	const char *end = p + 64UL * 1024 - sizeof(sig);
	int i;

	for (; p < end; p++) {
		for (i = 0; sig[i] && p[i] == sig[i]; i++)
			;
		if (!sig[i])
			return 1;
	}
	return 0;
}

/* 24: 1 if there is a panel, 0 if not; *port gets its port */
static __inline__ int dsky_status(int *port)
{
	long d0, d1;

	dsky_trap(24, 0, 0, 0, 0, &d0, &d1);
	if (port)
		*port = (int)d1;
	return (int)d0;
}

/* 25: 'value' in hex; 'points' bit n lights the point of digit n;
   'where' 0 = all 8 digits, or DSKY_DIGITS(first, count) */
static __inline__ int dsky_hex(unsigned long value, unsigned points,
			       unsigned where)
{
	return dsky_trap(25, (long)value, points, where, 0, 0, 0) ? -1 : 0;
}

/* 26: 8 raw segment bytes, left digit first (bit 0 = a ... 7 = point) */
static __inline__ int dsky_segs(const unsigned char seg[8])
{
	return dsky_trap(26, 0, 0, 0, seg, 0, 0) ? -1 : 0;
}

/* 27: LEDs; bit n-1 of 'mask' is LED Dn; 'op' is DSKY_SET, DSKY_ON,
   DSKY_OFF or DSKY_TOGGLE.  Returns the new LED mask; *err (if given)
   is set to 1 on an error.  dsky_leds(0, DSKY_ON, 0) reads the LEDs. */
static __inline__ unsigned long dsky_leds(unsigned long mask, int op, int *err)
{
	long d0;
	int e = dsky_trap(27, (long)mask, op, 0, 0, &d0, 0);

	if (err)
		*err = e;
	return (unsigned long)d0;
}

/* 28: beeper; 'op' is DSKY_BEEP_OFF, DSKY_BEEP_ON or DSKY_BEEP_TOGGLE.
   Returns the new state, 0 off or 1 on. */
static __inline__ int dsky_beep(int op)
{
	long d0;

	return dsky_trap(28, op, 0, 0, 0, &d0, 0) ? -1 : (int)d0;
}

/* 29: the number of keys waiting, 0-8 */
static __inline__ int dsky_keytst(void)
{
	long d0;

	return dsky_trap(29, 0, 0, 0, 0, &d0, 0) ? -1 : (int)d0;
}

/* 30: the next key, waiting for one: key in bits 0-7 (0x00-0x0F hex
   keys, DSKY_KEY_FW ...), DSKY_SHIFT, DSKY_CTRL, 8279 code in 16-23 */
static __inline__ long dsky_keyget(void)
{
	long d1;

	return dsky_trap(30, 0, 0, 0, 0, 0, &d1) ? -1 : d1;
}

/* 31: up to 8 characters; '.' lights the point of the one before it */
static __inline__ int dsky_string(const char *text)
{
	return dsky_trap(31, 0, 0, 0, text, 0, 0) ? -1 : 0;
}

#endif	/* _DSKYCALL_H */
