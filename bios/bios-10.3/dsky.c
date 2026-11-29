/* dsky.c -- DSKY front panel (8279 display and keypad) */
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

  The DSKY board: an 8279 in encoded scan mode, 16-character display.
	scan 0-7	the 7-segment digits, left to right
			(bit 0 = segment a ... bit 6 = g, bit 7 = point)
	scan 8-15	LEDs D1-D32 and the buzzer (bit 5 of scan 15)
	keyboard	scan 0-4 (COL1-COL5) against RL0-RL5 (ROW1-ROW6)

  The 8279's blanking code comes from the last Clear command, and on this
  board an all-zero code lights everything between digits.  Every Clear
  sent here carries the right blanking code (K_CLEAR, K_CLEAR_FIFO).

**********************************************************************/
#include <string.h>
#include "mytypes.h"
#include "ctype.h"
#include "string.h"
#include "main68.h"
#include "ff.h"
#include "version.h"
#include "dsky.h"

void nvram_save(void);			/* in setup.c */
extern volatile int32 timer_ticks;	/* in pic202.s, about 19 per second */
#define TICKS_PER_SEC	19

#define IO		((volatile byte *)0xFFFF8000)
#define DATA_REG	IO[DSKY_PORT]
#define CMD_REG		IO[DSKY_PORT + 1]
#define SIO_LSR		IO[0x40 + 8 + 5]	/* MF/PIC 16550 line status */
#define SIO_LSR_DR	0x01			/* receive data ready */

/* 8279 commands */
#ifndef DSKY_PRESCALE
#define DSKY_PRESCALE	20	/* 2 MHz oscillator / 20 = 100 kHz */
#endif
#define K_MODE		0x08	/* 16 chars, left entry, encoded scan, 2-key lockout */
#define K_CLOCK		(0x20 | DSKY_PRESCALE)
#define K_READ_FIFO	0x40
#define K_READ_DISP	0x70	/* auto-increment from address 0 */
#define K_WRITE_DISP	0x90	/* auto-increment from address 0 */
#if DSKY_ACTIVE_LOW
#define K_CLEAR		0xDE	/* display and FIFO; blanking code all ones */
#define K_CLEAR_FIFO	0xCE	/* FIFO only; blanking code all ones */
#else
#define K_CLEAR		0xD2	/* display and FIFO; blanking code all zeros */
#define K_CLEAR_FIFO	0xC2	/* FIFO only; blanking code all zeros */
#endif

/* 8279 status */
#define ST_DU		0x80	/* display unavailable: a Clear is running */
#define ST_ERR		0x30	/* FIFO overrun, underrun */
#define ST_COUNT	0x07	/* characters in the FIFO */

#define SEG_DP		0x80
#define BUZZER_POS	15
#define BUZZER_BIT	0x20

/* Keys */
enum { KEY_FW = 16, KEY_BW, KEY_BO, KEY_GO, KEY_EX, KEY_DE, KEY_EN, KEY_CL,
	KEY_F1, KEY_F2, KEY_F3, KEY_F4 };

/* by scan line (COL1-COL5) and return line (ROW1-ROW6) */
static const signed char keymap[5][6] = {
	{ 0xD, 0xA, 7, 4, 1, KEY_FW },
	{ 0xE, 0xB, 8, 5, 2, 0      },
	{ 0xF, 0xC, 9, 6, 3, KEY_BW },
	{ KEY_BO, KEY_GO, KEY_EX, KEY_DE, KEY_EN, KEY_CL },
	{ KEY_F1, KEY_F2, KEY_F3, KEY_F4, -1, -1 }
};

/* the LED in each key, by its number on the board (D1-D32) */
#define LED_GO	9
#define LED_EX	14
#define LED_EN	24
#define LED_FW	26
#define LED_BW	28
#define LED_CL	29

/* 7-segment shapes for ' ' .. '_'; lower case is shown as upper case */
static const byte font[64] = {
	0x00, 0x00, 0x22, 0x00, 0x00, 0x00, 0x00, 0x20,	/*  !"#$%&' */
	0x39, 0x0F, 0x00, 0x00, 0x00, 0x40, 0x00, 0x52,	/* ()*+,-./ */
	0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07,	/* 01234567 */
	0x7F, 0x6F, 0x00, 0x00, 0x00, 0x48, 0x00, 0x53,	/* 89:;<=>? */
	0x00, 0x77, 0x7C, 0x39, 0x5E, 0x79, 0x71, 0x3D,	/* @ABCDEFG */
	0x76, 0x30, 0x1E, 0x75, 0x38, 0x37, 0x54, 0x3F,	/* HIJKLMNO */
	0x73, 0x67, 0x50, 0x6D, 0x78, 0x3E, 0x1C, 0x2A,	/* PQRSTUVW */
	0x76, 0x6E, 0x5B, 0x39, 0x64, 0x0F, 0x23, 0x08	/* XYZ[\]^_ */
};

/* Lets a program find out, safely, whether this BIOS has functions 24-31:
   an unknown BIOS call halts the system, so it searches the BIOS ROM
   (0xFFF80000, 64K) for this string first.  See bios_doc.txt. */
const char dsky_signature[] = "DSKY-BIOS-24-31";

static byte present;		/* a DSKY answered at DSKY_PORT */
static byte disp[16];		/* 1 = segment or LED on */


static void show(void)
{
	int i;

	CMD_REG = K_WRITE_DISP;
	for (i = 0; i < 16; i++)
		DATA_REG = DSKY_ACTIVE_LOW ? ~disp[i] : disp[i];
}

static void wait_ticks(int n)
{
	int32 t = timer_ticks;

	while (n > 0)
		if (timer_ticks != t) {
			t = timer_ticks;
			n--;
		}
}

/* Where LED Dn (1-32) is in the display RAM */
static void led_where(int n, int *pos, int *bit)
{
	if (n <= 25) {			/* LA0-LA4 against LC8-LC12 */
		*pos = 8 + (n - 1) % 5;
		*bit = 1 << ((n - 1) / 5);
	} else {			/* LA5 against LC8-LC14 */
		*pos = 8 + (n - 26);
		*bit = 0x20;
	}
}

static void led(int n, int on)	/* LED D1-D32 */
{
	int pos, bit;

	led_where(n, &pos, &bit);
	if (on)
		disp[pos] |= bit;
	else
		disp[pos] &= ~bit;
}

static void leds_off(void)
{
	int i;

	for (i = 8; i < 16; i++)
		disp[i] = 0;
}

static void beep(void)
{
	disp[BUZZER_POS] |= BUZZER_BIT;
	show();
	wait_ticks(1);
	disp[BUZZER_POS] &= ~BUZZER_BIT;
	show();
}

/* Keys waiting in the 8279's FIFO (0-8); clears a FIFO error */
static int keys_waiting(void)
{
	int st = CMD_REG;

	if (st & ST_ERR) {
		CMD_REG = K_CLEAR_FIFO;
		return 0;
	}
	return st & ST_COUNT;
}

/* The next 8279 key code from the FIFO, or -1 */
static int getcode(void)
{
	if (!keys_waiting())
		return -1;
	CMD_REG = K_READ_FIFO;
	return DATA_REG;
}

/* Key number (0-15 hex keys, KEY_FW ...) for an 8279 key code, or -1 */
static int keynum(int code)
{
	int scan = (code >> 3) & 7, ret = code & 7;

	if (scan < 5 && ret < 6)
		return keymap[scan][ret];
	return -1;
}

/* The next key from the panel, or -1 */
static int getkey(void)
{
	int code = getcode();

	return code < 0 ? -1 : keynum(code);
}


int dsky_present(void)
{
	return present;
}

/* Up to 8 characters on the digits; a '.' lights the point of the digit
   before it */
void dsky_text(const char *text)
{
	int d = 0, c;

	for (d = 0; d < 8; d++)
		disp[d] = 0;
	for (d = 0; *text && d <= 8; text++) {
		c = *text;
		if (c == '.') {
			if (d == 0)
				d = 1;
			disp[d - 1] |= SEG_DP;
			continue;
		}
		if (d == 8)
			break;
		c = toupper(c);
		disp[d++] = (c >= ' ' && c <= '_') ? font[c - ' '] : 0;
	}
	if (present)
		show();
}

/* Called from startup.s, interrupts off: find the 8279 by writing its
   display RAM and reading it back, then show the start message. */
void dsky_start(void)
{
	int i, p, ok = 1;

	present = 0;
	CMD_REG = K_CLOCK;
	CMD_REG = K_MODE;
	for (p = 0x55; p <= 0xAA && ok; p += 0x55) {
		CMD_REG = K_WRITE_DISP;
		for (i = 0; i < 16; i++)
			DATA_REG = p ^ i;
		CMD_REG = K_READ_DISP;
		for (i = 0; i < 16; i++)
			if (DATA_REG != (byte)(p ^ i))
				ok = 0;
	}
	if (!ok)
		return;

	CMD_REG = K_CLEAR;
	for (i = 0; i < 30000 && (CMD_REG & ST_DU); i++)
		;
	present = 1;
	leds_off();
	dsky_text("bIOS " VERSION_STRING);
}


/*
 * Boot menu
 */
static const char *const exts[] = { "CMD", "ELF", "OUT", "68K", "SYS", 0 };

static int runnable(const FILINFO *fi)
{
	const char *dot;
	int i;

	if (fi->fattrib & (AM_DIR | AM_HID | AM_SYS))
		return 0;
	dot = strchr(fi->fname, '.');
	if (!dot)
		return 0;
	for (i = 0; exts[i]; i++)
		if (!my_strcasecmp(dot + 1, exts[i]))
			return 1;
	return 0;
}

/* The number of runnable files in the current directory.  With want >= 0,
   the name of runnable file number 'want' is copied to 'name'. */
static int scan_files(int want, char *name)
{
	DIR dir;
	FILINFO fi;
	int n = 0;

	if (f_opendir(&dir, "") != FR_OK)
		return 0;
	while (f_readdir(&dir, &fi) == FR_OK && fi.fname[0]) {
		if (!runnable(&fi))
			continue;
		if (n++ == want) {
			strcpy(name, fi.fname);
			break;
		}
	}
	f_closedir(&dir);
	return n;
}

static void put_num(char *p, long v, int width)	/* right-aligned decimal */
{
	int i;

	for (i = width - 1; i >= 0; i--) {
		if (v > 0 || i == width - 1) {
			p[i] = '0' + (int)(v % 10);
			v /= 10;
		} else
			p[i] = ' ';
	}
}


/*
 * Setup from the panel: auto-boot time, boot disk, console baud rate
 */
static const long rates[] = { 300, 600, 1200, 1800, 2400, 3600, 4800, 7200,
		9600, 14400, 19200, 28800, 38400, 57600, 115200 };
#define NRATES		((int)nelem(rates))
#define CLOCK16		115200L		/* UART clock / 16 */

static void setup_change(int page, int key, int *fresh)
{
extern T_nv_struct nvram;
	int v, i, div;

	switch (page) {
	case 0:					/* auto-boot seconds, 0-240 */
		v = nvram.autoboot;
		if (key == KEY_FW)
			v = v < 240 ? v + 1 : 240;
		else if (key == KEY_BW)
			v = v > 0 ? v - 1 : 0;
		else if (key <= 9) {
			v = *fresh ? key : v * 10 + key;
			if (v > 240)
				v = key;
			*fresh = 0;
		}
		nvram.autoboot = v;
		break;

	case 1:					/* boot disk, A-H */
		v = nvram.boot_disk_1;
		if (key == KEY_FW)
			v = (v + 1) & 7;
		else if (key == KEY_BW)
			v = (v + 7) & 7;
		else if (key >= 0xA && key <= 0xF)
			v = key - 0xA;
		nvram.boot_disk_1 = v;
		break;

	case 2:					/* console baud rate */
		div = nvram.sio_div_lo + 256 * nvram.sio_div_hi;
		for (i = 0; i < NRATES; i++)
			if (div && rates[i] == CLOCK16 / div)
				break;
		if (i == NRATES)
			i = 8;			/* 9600 */
		if (key == KEY_FW)
			i = (i + 1) % NRATES;
		else if (key == KEY_BW)
			i = (i + NRATES - 1) % NRATES;
		div = CLOCK16 / rates[i];
		nvram.sio_div_lo = div & 0xFF;
		nvram.sio_div_hi = div >> 8;
		break;
	}
}

static void dsky_setup(void)
{
extern T_nv_struct nvram;
	T_nv_struct save;
	int page = 0, fresh = 1, key, div;
	char buf[9];

	memcpy(&save, &nvram, sizeof(save));
	cprintf("DSKY setup: EN next item, FW/BW change, digits type a value, "
		"GO save, CL cancel\n");
	leds_off();
	led(LED_EN, 1);
	led(LED_FW, 1);
	led(LED_BW, 1);
	led(LED_GO, 1);
	led(LED_CL, 1);

	for (;;) {
		strcpy(buf, "        ");
		switch (page) {
		case 0:
			memcpy(buf, "Auto", 4);
			if (nvram.autoboot)
				put_num(buf + 5, nvram.autoboot, 3);
			else
				memcpy(buf + 5, "OFF", 3);
			break;
		case 1:
			memcpy(buf, "boot", 4);
			buf[7] = 'A' + nvram.boot_disk_1;
			break;
		case 2:
			div = nvram.sio_div_lo + 256 * nvram.sio_div_hi;
			buf[0] = 'b';
			put_num(buf + 2, div ? CLOCK16 / div : 0, 6);
			break;
		}
		dsky_text(buf);

		do
			key = getkey();
		while (key < 0);
		beep();

		switch (key) {
		case KEY_EN:
			page = (page + 1) % 3;
			fresh = 1;
			break;
		case KEY_GO:
			nvram_save();
			cprintf("DSKY setup saved.\n");
			if (nvram.sio_div_lo != save.sio_div_lo ||
			    nvram.sio_div_hi != save.sio_div_hi)
				cprintf("The new console baud rate takes effect "
					"at the next reset.\n");
			dsky_text("SAvEd");
			wait_ticks(TICKS_PER_SEC);
			return;
		case KEY_CL:
			memcpy(&nvram, &save, sizeof(save));
			cprintf("DSKY setup cancelled.\n");
			dsky_text("CAnCEL");
			wait_ticks(TICKS_PER_SEC);
			return;
		default:
			setup_change(page, key, &fresh);
			break;
		}
	}
}


enum { E_AUTO, E_CPM, E_SETUP, E_CON };

static void menu_leds(void)
{
	leds_off();
	led(LED_GO, 1);
	led(LED_EX, 1);
	led(LED_FW, 1);
	led(LED_BW, 1);
	led(LED_CL, 1);
}

int dsky_menu(char *line, int len, dword *auto_boot_time, const char *autoboot)
{
	int type[4], nfixed = 0, total, sel = 0, key, redraw = 1, secs = -1, s;
	char name[13], buf[9];

	if (!present || len < 32)
		return 0;

	if (f_stat(autoboot, NULL) == FR_OK)
		type[nfixed++] = E_AUTO;
	type[nfixed++] = E_CPM;
	type[nfixed++] = E_SETUP;
	type[nfixed++] = E_CON;
	total = nfixed + scan_files(-1, name);

	cprintf("DSKY front panel: FW/BW choose, GO run, EX run in supervisor "
		"mode, CL console prompt\n");
	CMD_REG = K_CLEAR_FIFO;		/* keys pressed while booting */
	menu_leds();

	for (;;) {
		if (SIO_LSR & SIO_LSR_DR)	/* a key on the console */
			break;

		if (*auto_boot_time) {
			s = (int)(*auto_boot_time - (dword)daytime_c(1));
			if (s <= 0) {
				*auto_boot_time = 0;
				strcpy(line, autoboot);
				leds_off();
				show();
				return 1;
			}
			if (s != secs) {
				secs = s;
				redraw = 1;
			}
		}

		if (redraw) {
			redraw = 0;
			if (sel >= nfixed) {
				scan_files(sel - nfixed, name);
				cprintf("  %s\n", name);
				strcpy(buf, name);
				if (strchr(buf, '.'))
					*strchr(buf, '.') = 0;
				dsky_text(buf);
			} else if (type[sel] == E_AUTO && *auto_boot_time) {
				strcpy(buf, "Auto    ");
				put_num(buf + 5, secs, 3);
				dsky_text(buf);
			} else
				dsky_text(type[sel] == E_AUTO ? "Auto" :
					  type[sel] == E_CPM ? "CPM" :
					  type[sel] == E_SETUP ? "SEtuP" : "Con");
		}

		key = getkey();
		if (key < 0)
			continue;
		beep();
		if (*auto_boot_time) {
			*auto_boot_time = 0;	/* any key cancels auto-boot */
			cprintf("Auto boot cancelled.\n");
		}
		redraw = 1;

		if (key == KEY_FW)
			sel = (sel + 1) % total;
		else if (key == KEY_BW)
			sel = (sel + total - 1) % total;
		else if (key == KEY_CL)
			break;
		else if (key == KEY_GO || key == KEY_EX) {
			strcpy(line, key == KEY_EX ? "s " : "");
			if (sel >= nfixed) {
				scan_files(sel - nfixed, name);
				strcat(line, name);
			} else if (type[sel] == E_AUTO)
				strcat(line, autoboot);
			else if (type[sel] == E_CPM)
				strcat(line, "cpm");
			else if (type[sel] == E_SETUP) {
				dsky_setup();
				menu_leds();
				continue;
			} else
				break;		/* console prompt */
			leds_off();
			show();
			cprintf("DSKY: %s\n", line);
			return 1;
		}
	}

	leds_off();
	dsky_text("Con");
	return 0;
}


/*
 * TRAP #8 functions 24-31: the panel for operating systems and programs.
 * See bios_doc.txt.  Called from bios_dsky in bios8.s; out[0] and out[1]
 * become the caller's D0 and D1 (out[1] starts as the caller's D1).
 * Returns 0 for a good return, non-zero for an error return (carry set).
 */
static unsigned long led_mask(void)	/* bit n-1 = LED Dn */
{
	unsigned long m = 0;
	int n, pos, bit;

	for (n = 1; n <= 32; n++) {
		led_where(n, &pos, &bit);
		if (disp[pos] & bit)
			m |= 1UL << (n - 1);
	}
	return m;
}

static void set_led_mask(unsigned long m)
{
	int n;

	for (n = 1; n <= 32; n++)
		led(n, (m >> (n - 1)) & 1);
}

int dsky_bios(long fn, long d1, long d2, long d3, const byte *a0, long *out)
{
	int i, h, first, count, code;
	unsigned long m;

	if (fn == 24) {				/* status */
		out[0] = present;
		out[1] = DSKY_PORT;
		return 0;
	}
	out[0] = -1;
	if (!present)
		return 1;

	switch (fn) {
	case 25:				/* hex */
		first = 0;
		count = 8;
		if (d3) {
			first = (d3 >> 8) & 0xFF;
			count = d3 & 0xFF;
		}
		if (first > 7 || count < 1 || first + count > 8)
			return 1;
		for (i = first + count - 1; i >= first; i--) {
			h = (int)(d1 & 15);
			disp[i] = font[h < 10 ? '0' - ' ' + h : 'A' - ' ' + h - 10];
			if (d2 & (1L << i))
				disp[i] |= SEG_DP;
			d1 >>= 4;
		}
		show();
		break;

	case 26:				/* raw segments */
		for (i = 0; i < 8; i++)
			disp[i] = a0[i];
		show();
		break;

	case 27:				/* LEDs */
		m = led_mask();
		switch (d2) {
		case 0:	m = d1;		break;
		case 1:	m |= d1;	break;
		case 2:	m &= ~d1;	break;
		case 3:	m ^= d1;	break;
		default: return 1;
		}
		set_led_mask(m);
		show();
		out[0] = m;
		break;

	case 28:				/* beeper */
		i = (disp[BUZZER_POS] & BUZZER_BIT) != 0;
		if (d1 == 0 || d1 == 1)
			i = d1;
		else if (d1 == 2)
			i = !i;
		else
			return 1;
		if (i)
			disp[BUZZER_POS] |= BUZZER_BIT;
		else
			disp[BUZZER_POS] &= ~BUZZER_BIT;
		show();
		out[0] = i;
		break;

	case 29:				/* keys waiting */
		out[0] = keys_waiting();
		break;

	case 30:				/* get a key, waiting for one */
		do
			code = getcode();
		while (code < 0);
		out[1] = (keynum(code) & 0xFF)
			| ((code & 0x40) ? 0 : 0x100)	/* SHIFT held */
			| ((code & 0x80) ? 0 : 0x200)	/* CTRL held */
			| ((long)code << 16);
		out[0] = 0;
		return 0;

	case 31:				/* text */
		dsky_text((const char *)a0);
		break;

	default:
		return 1;
	}
	if (fn != 27 && fn != 28 && fn != 29)
		out[0] = 0;
	return 0;
}
