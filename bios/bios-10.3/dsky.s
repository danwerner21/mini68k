#NO_APP
	.file	"dsky.c"
	.text
	.align	2
	.type	show, @function
show:
	link.w %fp,#0
	move.b #-112,-32761.w
	lea disp,%a0
.L2:
	move.b (%a0)+,%d0
	not.b %d0
	move.b %d0,-32762.w
	cmp.l #disp+16,%a0
	jbne .L2
	unlk %fp
	rts
	.size	show, .-show
	.align	2
	.type	wait_ticks, @function
wait_ticks:
	link.w %fp,#0
	move.l 8(%fp),%d1
	move.l timer_ticks,%a0
	jbra .L18
.L9:
	move.l timer_ticks,%d0
	cmp.l %d0,%a0
	jbeq .L18
	move.l timer_ticks,%a0
	subq.l #1,%d1
.L18:
	tst.l %d1
	jbgt .L9
	unlk %fp
	rts
	.size	wait_ticks, .-wait_ticks
	.globl	__modsi3
	.globl	__divsi3
	.align	2
	.type	led_where, @function
led_where:
	link.w %fp,#0
	movm.l #0x2030,-(%sp)
	move.l 8(%fp),%d2
	move.l 12(%fp),%a2
	move.l 16(%fp),%a3
	moveq #25,%d0
	cmp.l %d2,%d0
	jblt .L20
	subq.l #1,%d2
	pea 5.w
	move.l %d2,-(%sp)
	jbsr __modsi3
	addq.l #8,%sp
	addq.l #8,%d0
	move.l %d0,(%a2)
	pea 5.w
	move.l %d2,-(%sp)
	jbsr __divsi3
	addq.l #8,%sp
	moveq #1,%d1
	lsl.l %d0,%d1
	move.l %d1,(%a3)
	jbra .L23
.L20:
	moveq #-18,%d0
	add.l %d2,%d0
	move.l %d0,(%a2)
	moveq #32,%d0
	move.l %d0,(%a3)
.L23:
	movm.l -12(%fp),#0xc04
	unlk %fp
	rts
	.size	led_where, .-led_where
	.align	2
	.type	led, @function
led:
	link.w %fp,#-8
	pea -8(%fp)
	pea -4(%fp)
	move.l 8(%fp),-(%sp)
	jbsr led_where
	lea (12,%sp),%sp
	move.l -4(%fp),%d1
	lea disp,%a0
	move.l -8(%fp),%d0
	tst.l 12(%fp)
	jbeq .L25
	or.b %d0,(%a0,%d1.l)
	jbra .L28
.L25:
	not.b %d0
	and.b %d0,(%a0,%d1.l)
.L28:
	unlk %fp
	rts
	.size	led, .-led
	.align	2
	.type	beep, @function
beep:
	link.w %fp,#0
	movm.l #0x2030,-(%sp)
	lea disp+15,%a2
	move.b (%a2),%d2
	or.b #32,%d2
	move.b %d2,(%a2)
	lea show,%a3
	jbsr (%a3)
	pea 1.w
	jbsr wait_ticks
	and.b #-33,%d2
	move.b %d2,(%a2)
	jbsr (%a3)
	addq.l #4,%sp
	movm.l -12(%fp),#0xc04
	unlk %fp
	rts
	.size	beep, .-beep
	.align	2
	.type	keys_waiting, @function
keys_waiting:
	link.w %fp,#0
	move.b -32761.w,%d0
	moveq #0,%d1
	move.b %d0,%d1
	moveq #48,%d0
	and.l %d1,%d0
	jbeq .L32
	move.b #-50,-32761.w
	moveq #0,%d0
	jbra .L34
.L32:
	moveq #7,%d0
	and.l %d1,%d0
.L34:
	unlk %fp
	rts
	.size	keys_waiting, .-keys_waiting
	.align	2
	.type	getcode, @function
getcode:
	link.w %fp,#0
	jbsr keys_waiting
	tst.l %d0
	jbne .L37
	moveq #-1,%d0
	jbra .L39
.L37:
	move.b #64,-32761.w
	move.b -32762.w,%d0
	and.l #255,%d0
.L39:
	unlk %fp
	rts
	.size	getcode, .-getcode
	.align	2
	.type	keynum, @function
keynum:
	link.w %fp,#0
	move.l %d2,-(%sp)
	move.l 8(%fp),%d0
	move.l %d0,%d1
	asr.l #3,%d1
	moveq #7,%d2
	and.l %d2,%d1
	move.b #4,%d2
	cmp.l %d1,%d2
	jblt .L42
	move.b #7,%d2
	and.l %d0,%d2
	moveq #5,%d0
	cmp.l %d2,%d0
	jblt .L42
	move.l %d1,%d0
	add.l %d1,%d0
	add.l %d1,%d0
	move.l %d0,%a0
	add.l %d0,%a0
	add.l #keymap,%a0
	move.b (%a0,%d2.l),%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L45
.L42:
	move.w #-1,%a0
.L45:
	move.l %a0,%d0
	move.l (%sp)+,%d2
	unlk %fp
	rts
	.size	keynum, .-keynum
	.align	2
	.type	getkey, @function
getkey:
	link.w %fp,#0
	jbsr getcode
	tst.l %d0
	jbge .L48
	moveq #-1,%d0
	jbra .L50
.L48:
	move.l %d0,-(%sp)
	jbsr keynum
	addq.l #4,%sp
.L50:
	unlk %fp
	rts
	.size	getkey, .-getkey
	.align	2
	.globl	dsky_present
	.type	dsky_present, @function
dsky_present:
	link.w %fp,#0
	moveq #0,%d0
	move.b present,%d0
	unlk %fp
	rts
	.size	dsky_present, .-dsky_present
	.align	2
	.globl	dsky_text
	.type	dsky_text, @function
dsky_text:
	link.w %fp,#0
	move.l %a2,-(%sp)
	move.l %d2,-(%sp)
	move.l 8(%fp),%a2
	lea disp,%a0
.L55:
	clr.b (%a0)+
	cmp.l #disp+8,%a0
	jbne .L55
	moveq #0,%d1
	jbra .L57
.L58:
	cmp.b #46,%d0
	jbne .L59
	tst.l %d1
	jbne .L61
	move.b #1,%d1
.L61:
	lea disp,%a0
	or.b #-128,-1(%a0,%d1.l)
	jbra .L63
.L59:
	moveq #8,%d2
	cmp.l %d1,%d2
	jbeq .L64
	ext.w %d0
	move.w %d0,%a1
	lea (-97,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L66
	move.l %a1,%d2
	eor.w #32,%d2
	move.l %d2,%a1
.L66:
	lea (-32,%a1),%a0
	moveq #63,%d0
	cmp.l %a0,%d0
	jbcc .L68
	clr.b %d0
	jbra .L70
.L68:
	lea font,%a0
	move.b -32(%a0,%a1.l),%d0
.L70:
	lea disp,%a0
	move.b %d0,(%a0,%d1.l)
	addq.l #1,%d1
.L63:
	addq.l #1,%a2
.L57:
	move.b (%a2),%d0
	jbeq .L64
	moveq #8,%d2
	cmp.l %d1,%d2
	jbge .L58
.L64:
	tst.b present
	jbeq .L74
	jbsr show
.L74:
	move.l -8(%fp),%d2
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	dsky_text, .-dsky_text
	.align	2
	.type	put_num, @function
put_num:
	link.w %fp,#0
	movm.l #0x3820,-(%sp)
	move.l 12(%fp),%d3
	move.l 16(%fp),%a0
	move.l %a0,%d4
	subq.l #1,%d4
	add.l 8(%fp),%a0
	lea (-1,%a0),%a2
	move.l %d4,%d2
	jbra .L78
.L79:
	tst.l %d3
	jbgt .L80
	cmp.l %d2,%d4
	jbne .L82
.L80:
	pea 10.w
	move.l %d3,-(%sp)
	jbsr __modsi3
	addq.l #8,%sp
	add.b #48,%d0
	move.b %d0,(%a2)
	pea 10.w
	move.l %d3,-(%sp)
	jbsr __divsi3
	addq.l #8,%sp
	move.l %d0,%d3
	jbra .L83
.L82:
	move.b #32,(%a2)
.L83:
	subq.l #1,%d2
	subq.l #1,%a2
.L78:
	tst.l %d2
	jbge .L79
	movm.l -16(%fp),#0x41c
	unlk %fp
	rts
	.size	put_num, .-put_num
	.align	2
	.type	menu_leds, @function
menu_leds:
	link.w %fp,#0
	move.l %a2,-(%sp)
	lea disp+8,%a0
.L87:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L87
	pea 1.w
	pea 9.w
	lea led,%a2
	jbsr (%a2)
	pea 1.w
	pea 14.w
	jbsr (%a2)
	pea 1.w
	pea 26.w
	jbsr (%a2)
	pea 1.w
	pea 28.w
	jbsr (%a2)
	lea (28,%sp),%sp
	move.l #1,(%sp)
	pea 29.w
	jbsr (%a2)
	addq.l #8,%sp
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	menu_leds, .-menu_leds
	.align	2
	.globl	dsky_bios
	.type	dsky_bios, @function
dsky_bios:
	link.w %fp,#-8
	movm.l #0x3c30,-(%sp)
	move.l 8(%fp),%a0
	move.l 12(%fp),%d2
	move.l 16(%fp),%d5
	move.l 20(%fp),%d1
	move.l 24(%fp),%a1
	move.l 28(%fp),%a3
	moveq #24,%d0
	cmp.l %a0,%d0
	jbne .L93
	moveq #0,%d0
	move.b present,%d0
	move.l %d0,(%a3)
	moveq #6,%d1
	move.l %d1,4(%a3)
	jbra .L160
.L93:
	moveq #-1,%d0
	move.l %d0,(%a3)
	tst.b present
	jbeq .L96
	lea (-25,%a0),%a0
	moveq #6,%d0
	cmp.l %a0,%d0
	jbcs .L96
	add.l %a0,%a0
	.set .LI105,.+2
	move.w .L105-.LI105.b(%pc,%a0.l),%d0
	jmp %pc@(2,%d0:w)
	.align	2
	.swbeg	&7
.L105:
	.word .L98-.L105
	.word .L99-.L105
	.word .L100-.L105
	.word .L101-.L105
	.word .L102-.L105
	.word .L149-.L105
	.word .L104-.L105
.L98:
	tst.l %d1
	jbne .L106
	moveq #8,%d0
	moveq #0,%d3
	jbra .L108
.L106:
	move.l %d1,%d3
	asr.l #8,%d3
	moveq #0,%d0
	not.b %d0
	and.l %d0,%d3
	move.b #7,%d0
	cmp.l %d3,%d0
	jblt .L96
	move.b #-1,%d0
	and.l %d1,%d0
	jble .L96
	add.l %d3,%d0
	moveq #8,%d1
	cmp.l %d0,%d1
	jblt .L96
.L108:
	move.l %d0,%d1
	subq.l #1,%d1
	move.l %d1,%a2
	add.l #disp,%a2
	jbra .L111
.L112:
	moveq #15,%d0
	and.l %d2,%d0
	move.l %d0,%a0
	moveq #9,%d0
	cmp.l %a0,%d0
	jblt .L113
	lea (16,%a0),%a1
	jbra .L115
.L113:
	lea (23,%a0),%a1
.L115:
	lea font,%a0
	move.b (%a1,%a0.l),%d0
	move.b %d0,(%a2)
	btst %d1,%d5
	jbeq .L116
	or.b #-128,%d0
	move.b %d0,(%a2)
.L116:
	asr.l #4,%d2
	subq.l #1,%d1
	subq.l #1,%a2
.L111:
	cmp.l %d1,%d3
	jble .L112
	jbra .L159
.L99:
	moveq #0,%d0
.L120:
	lea disp,%a0
	move.b (%a1,%d0.l),(%a0,%d0.l)
	addq.l #1,%d0
	moveq #8,%d1
	cmp.l %d0,%d1
	jbne .L120
.L159:
	jbsr show
	jbra .L119
.L100:
	moveq #0,%d4
	moveq #1,%d3
.L122:
	pea -8(%fp)
	pea -4(%fp)
	move.l %d3,-(%sp)
	jbsr led_where
	lea disp,%a0
	move.l -4(%fp),%d0
	move.b (%a0,%d0.l),%d0
	and.l #255,%d0
	and.l -8(%fp),%d0
	lea (12,%sp),%sp
	jbeq .L123
	move.l %d3,%d1
	subq.l #1,%d1
	moveq #1,%d0
	lsl.l %d1,%d0
	or.l %d0,%d4
.L123:
	addq.l #1,%d3
	moveq #33,%d0
	cmp.l %d3,%d0
	jbne .L122
	moveq #1,%d1
	cmp.l %d5,%d1
	jbeq .L127
	jblt .L130
	tst.l %d5
	jbeq .L131
	jbra .L96
.L130:
	moveq #2,%d0
	cmp.l %d5,%d0
	jbeq .L128
	moveq #3,%d1
	cmp.l %d5,%d1
	jbne .L96
	jbra .L129
.L127:
	or.l %d4,%d2
	jbra .L131
.L128:
	not.l %d2
	and.l %d4,%d2
	jbra .L131
.L129:
	eor.l %d4,%d2
.L131:
	moveq #1,%d3
.L132:
	move.l %d3,%d0
	subq.l #1,%d0
	move.l %d2,%d1
	lsr.l %d0,%d1
	move.l %d1,%d0
	moveq #1,%d1
	and.l %d0,%d1
	move.l %d1,-(%sp)
	move.l %d3,-(%sp)
	jbsr led
	addq.l #1,%d3
	addq.l #8,%sp
	moveq #33,%d0
	cmp.l %d3,%d0
	jbne .L132
.L161:
	jbsr show
	move.l %d2,(%a3)
.L160:
	moveq #0,%d0
	jbra .L95
.L101:
	move.b disp+15,%d1
	moveq #1,%d0
	cmp.l %d2,%d0
	jbcc .L136
	moveq #2,%d0
	cmp.l %d2,%d0
	jbne .L96
	btst #5,%d1
	seq %d0
	ext.w %d0
	move.w %d0,%d2
	ext.l %d2
	neg.l %d2
.L136:
	tst.l %d2
	jbeq .L138
	or.b #32,%d1
	jbra .L158
.L138:
	and.b #-33,%d1
.L158:
	move.b %d1,disp+15
	jbra .L161
.L102:
	jbsr keys_waiting
	move.l %d0,(%a3)
	jbra .L160
.L149:
	jbsr getcode
	move.l %d0,%d2
	jblt .L149
	move.l %d0,-(%sp)
	jbsr keynum
	addq.l #4,%sp
	move.l #256,%d3
	btst #6,%d2
	jbeq .L144
	clr.w %d3
.L144:
	move.l #512,%d1
	tst.b %d2
	jbge .L147
	clr.w %d1
.L147:
	or.b %d0,%d1
	or.l %d1,%d3
	swap %d2
	clr.w %d2
	or.l %d2,%d3
	move.l %d3,4(%a3)
	jbra .L119
.L104:
	move.l %a1,-(%sp)
	jbsr dsky_text
	addq.l #4,%sp
.L119:
	clr.l (%a3)
	jbra .L160
.L96:
	moveq #1,%d0
.L95:
	movm.l -32(%fp),#0xc3c
	unlk %fp
	rts
	.size	dsky_bios, .-dsky_bios
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	""
	.text
	.align	2
	.type	scan_files, @function
scan_files:
	link.w %fp,#-52
	movm.l #0x3830,-(%sp)
	move.l 8(%fp),%d4
	pea .LC0
	pea -50(%fp)
	jbsr f_opendir
	addq.l #8,%sp
	tst.l %d0
	jbeq .L163
	moveq #0,%d3
	jbra .L165
.L163:
	moveq #0,%d3
	jbra .L166
.L167:
	move.b -14(%fp),%d0
	moveq #22,%d1
	and.l %d1,%d0
	jbne .L168
	pea 46.w
	pea -13(%fp)
	jbsr strchr
	addq.l #8,%sp
	move.l %d0,%a3
	lea exts,%a2
	tst.l %d0
	jbne .L171
	jbra .L168
.L172:
	move.l %d0,-(%sp)
	pea 1(%a3)
	jbsr my_strcasecmp
	addq.l #4,%a2
	addq.l #8,%sp
	tst.l %d0
	jbeq .L173
.L171:
	move.l (%a2),%d0
	jbne .L172
.L168:
	move.l %d3,%d2
	jbra .L174
.L175:
	pea -13(%fp)
	move.l 12(%fp),-(%sp)
	jbsr strcpy
	move.l %d2,%d3
	addq.l #8,%sp
	jbra .L176
.L174:
	move.l %d2,%d3
.L166:
	pea -22(%fp)
	pea -50(%fp)
	jbsr f_readdir
	addq.l #8,%sp
	tst.l %d0
	jbne .L176
	tst.b -13(%fp)
	jbne .L167
.L176:
	pea -50(%fp)
	jbsr f_closedir
	addq.l #4,%sp
	jbra .L165
.L173:
	move.l %d3,%d2
	addq.l #1,%d2
	cmp.l %d3,%d4
	jbne .L174
	jbra .L175
.L165:
	move.l %d3,%d0
	movm.l -72(%fp),#0xc1c
	unlk %fp
	rts
	.size	scan_files, .-scan_files
	.section	.rodata.str1.1
.LC1:
	.string	"bIOS 10.3"
	.text
	.align	2
	.globl	dsky_start
	.type	dsky_start, @function
dsky_start:
	link.w %fp,#0
	movm.l #0x3c00,-(%sp)
	clr.b present
	move.b #52,-32761.w
	move.b #8,-32761.w
	moveq #85,%d3
	moveq #1,%d4
.L180:
	move.b #-112,-32761.w
	moveq #0,%d1
.L181:
	move.b %d3,%d0
	eor.b %d1,%d0
	move.b %d0,-32762.w
	addq.l #1,%d1
	moveq #16,%d0
	cmp.l %d1,%d0
	jbne .L181
	move.b %d3,%d5
	move.b #112,-32761.w
	moveq #0,%d2
.L183:
	move.b -32762.w,%d1
	move.b %d5,%d0
	eor.b %d2,%d0
	cmp.b %d1,%d0
	seq %d0
	ext.w %d0
	ext.l %d0
	and.l %d0,%d4
	addq.l #1,%d2
	moveq #16,%d0
	cmp.l %d2,%d0
	jbne .L183
	move.b #85,%d0
	add.l %d0,%d3
	cmp.l #255,%d3
	jbeq .L187
	tst.l %d4
	jbeq .L196
	jbra .L180
.L187:
	tst.l %d4
	jbeq .L196
	move.b #-34,-32761.w
	moveq #0,%d1
	jbra .L191
.L192:
	addq.l #1,%d1
	cmp.l #30000,%d1
	jbeq .L193
.L191:
	move.b -32761.w,%d0
	jblt .L192
.L193:
	move.b #1,present
	lea disp+8,%a0
.L194:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L194
	pea .LC1
	jbsr dsky_text
	addq.l #4,%sp
.L196:
	movm.l -16(%fp),#0x3c
	unlk %fp
	rts
	.size	dsky_start, .-dsky_start
	.section	.rodata.str1.1
.LC2:
	.string	"DSKY front panel: FW/BW choose, GO run, EX run in supervisor mode, CL console prompt\n"
.LC3:
	.string	"  %s\n"
.LC4:
	.string	"Auto"
.LC5:
	.string	"Auto    "
.LC6:
	.string	"CPM"
.LC7:
	.string	"SEtuP"
.LC8:
	.string	"Con"
.LC9:
	.string	"Auto boot cancelled.\n"
.LC10:
	.string	"s "
.LC11:
	.string	"cpm"
.LC12:
	.string	"DSKY setup: EN next item, FW/BW change, digits type a value, GO save, CL cancel\n"
.LC13:
	.string	"        "
.LC14:
	.string	"OFF"
.LC15:
	.string	"DSKY setup saved.\n"
.LC16:
	.string	"The new console baud rate takes effect at the next reset.\n"
.LC17:
	.string	"SAvEd"
.LC18:
	.string	"DSKY setup cancelled.\n"
.LC19:
	.string	"CAnCEL"
.LC20:
	.string	"DSKY: %s\n"
	.text
	.align	2
	.globl	dsky_menu
	.type	dsky_menu, @function
dsky_menu:
	link.w %fp,#-76
	movm.l #0x3f3c,-(%sp)
	move.l 8(%fp),%d6
	move.l 16(%fp),%d7
	tst.b present
	jbeq .L205
	moveq #31,%d0
	cmp.l 12(%fp),%d0
	jbge .L205
	clr.l -(%sp)
	move.l 20(%fp),-(%sp)
	jbsr f_stat
	addq.l #8,%sp
	tst.l %d0
	jbeq .L208
	moveq #0,%d0
	jbra .L210
.L319:
	lea (-31,%fp),%a2
	move.l %a2,-(%sp)
	sub.l %d4,%d3
	move.l %d3,-(%sp)
	jbsr scan_files
	move.l %a2,-(%sp)
	move.l %d6,-(%sp)
	jbsr strcat
	lea (16,%sp),%sp
	jbra .L253
.L320:
	move.l 20(%fp),-(%sp)
	jbra .L350
.L321:
	pea .LC11
.L350:
	move.l %d6,-(%sp)
	jbsr strcat
	addq.l #8,%sp
	jbra .L253
.L208:
	clr.w -48(%fp)
	clr.w -46(%fp)
	moveq #1,%d0
.L210:
	move.l %d0,%a0
	add.l %d0,%a0
	add.l %a0,%a0
	lea -48(%fp,%a0.l),%a0
	clr.w (%a0)
	move.w #1,2(%a0)
	addq.l #1,%d0
	move.l %d0,%a0
	add.l %d0,%a0
	add.l %a0,%a0
	lea -48(%fp,%a0.l),%a0
	clr.w (%a0)
	move.w #2,2(%a0)
	addq.l #1,%d0
	move.l %d0,%a0
	add.l %d0,%a0
	add.l %a0,%a0
	lea -48(%fp,%a0.l),%a0
	clr.w (%a0)
	move.w #3,2(%a0)
	move.l %d0,%d4
	addq.l #1,%d4
	pea -31(%fp)
	pea -1.w
	jbsr scan_files
	move.l %d4,%d5
	add.l %d0,%d5
	pea .LC2
	jbsr cprintf
	move.b #-50,-32761.w
	jbsr menu_leds
	moveq #0,%d3
	move.w #1,%a3
	moveq #-1,%d1
	move.l %d1,-74(%fp)
	lea (12,%sp),%sp
	jbra .L351
.L212:
	sub.l %a3,%a3
.L351:
	move.b -32691.w,%d0
	btst #0,%d0
	jbne .L213
	move.l %d7,%a0
	move.l (%a0),%a2
	cmp.w #0,%a2
	jbeq .L215
	pea 1.w
	jbsr daytime_c
	move.l %a2,%d0
	sub.l %d1,%d0
	addq.l #4,%sp
	tst.l %d0
	jbgt .L217
	move.l %d7,%a0
	clr.l (%a0)
	move.l 20(%fp),-(%sp)
	move.l %d6,-(%sp)
	jbsr strcpy
	lea disp+8,%a0
	addq.l #8,%sp
.L219:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L219
	jbsr show
	moveq #1,%d0
	jbra .L221
.L217:
	cmp.l -74(%fp),%d0
	jbeq .L215
	move.l %d0,-74(%fp)
	jbra .L223
.L215:
	cmp.w #0,%a3
	jbeq .L224
.L223:
	cmp.l %d3,%d4
	jbgt .L225
	lea (-31,%fp),%a2
	move.l %a2,-(%sp)
	move.l %d3,%d0
	sub.l %d4,%d0
	move.l %d0,-(%sp)
	jbsr scan_files
	move.l %a2,-(%sp)
	pea .LC3
	jbsr cprintf
	move.l %a2,-(%sp)
	lea (-9,%fp),%a2
	move.l %a2,-(%sp)
	jbsr strcpy
	pea 46.w
	move.l %a2,-(%sp)
	jbsr strchr
	move.l %d0,%a0
	lea (32,%sp),%sp
	tst.l %d0
	jbeq .L227
	clr.b (%a0)
.L227:
	move.l %a2,-(%sp)
	jbra .L345
.L225:
	move.l %d3,%a0
	add.l %d3,%a0
	add.l %a0,%a0
	move.w -48(%fp,%a0.l),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -46(%fp,%a0.l),%d0
	tst.l %d0
	jbne .L229
	move.l #.LC4,%d1
	move.l %d7,%a0
	tst.l (%a0)
	jbeq .L233
	pea .LC5
	lea (-9,%fp),%a2
	move.l %a2,-(%sp)
	jbsr strcpy
	pea 3.w
	move.l -74(%fp),-(%sp)
	pea -4(%fp)
	jbsr put_num
	move.l %a2,-(%sp)
	jbsr dsky_text
	lea (24,%sp),%sp
	jbra .L224
.L229:
	move.l #.LC6,%d1
	moveq #1,%d2
	cmp.l %d0,%d2
	jbeq .L233
	move.l #.LC7,%d1
	move.b #2,%d2
	cmp.l %d0,%d2
	jbeq .L233
	move.l #.LC8,%d1
.L233:
	move.l %d1,-(%sp)
.L345:
	jbsr dsky_text
	addq.l #4,%sp
.L224:
	jbsr getkey
	move.l %d0,%a2
	tst.l %d0
	jblt .L212
	jbsr beep
	move.l %d7,%a0
	tst.l (%a0)
	jbeq .L239
	clr.l (%a0)
	pea .LC9
	jbsr cprintf
	addq.l #4,%sp
.L239:
	moveq #16,%d0
	cmp.l %a2,%d0
	jbne .L241
	move.l %d5,-(%sp)
	move.l %d3,%a0
	pea 1(%a0)
	jbsr __modsi3
	jbra .L343
.L241:
	moveq #17,%d0
	cmp.l %a2,%d0
	jbne .L243
	move.l %d5,-(%sp)
	move.l %d3,%a0
	pea -1(%a0,%d5.l)
	jbsr __modsi3
.L343:
	addq.l #8,%sp
	move.l %d0,%d3
.L344:
	move.w #1,%a3
	jbra .L351
.L243:
	moveq #23,%d0
	cmp.l %a2,%d0
	jbeq .L213
	lea (-19,%a2),%a0
	moveq #1,%d1
	cmp.l %a0,%d1
	jbcs .L344
	move.l #.LC10,%d0
	moveq #20,%d2
	cmp.l %a2,%d2
	jbeq .L250
	move.l #.LC0,%d0
.L250:
	move.l %d0,-(%sp)
	move.l %d6,-(%sp)
	jbsr strcpy
	addq.l #8,%sp
	cmp.l %d3,%d4
	jble .L319
	move.l %d3,%a0
	add.l %d3,%a0
	add.l %a0,%a0
	move.w -48(%fp,%a0.l),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -46(%fp,%a0.l),%d0
	tst.l %d0
	jbeq .L320
	moveq #1,%d2
	cmp.l %d0,%d2
	jbeq .L321
	moveq #2,%d1
	cmp.l %d0,%d1
	jbne .L213
	pea 18.w
	pea nvram
	pea -66(%fp)
	jbsr memcpy
	pea .LC12
	jbsr cprintf
	lea disp+8,%a0
	lea (16,%sp),%sp
.L259:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L259
	pea 1.w
	pea 24.w
	lea led,%a2
	jbsr (%a2)
	pea 1.w
	pea 26.w
	jbsr (%a2)
	pea 1.w
	pea 28.w
	jbsr (%a2)
	pea 1.w
	pea 9.w
	jbsr (%a2)
	lea (28,%sp),%sp
	move.l #1,(%sp)
	pea 29.w
	jbsr (%a2)
	sub.l %a5,%a5
	moveq #1,%d2
	move.l %d2,-70(%fp)
	addq.l #8,%sp
.L352:
	pea .LC13
	lea (-18,%fp),%a2
	move.l %a2,-(%sp)
	jbsr strcpy
	addq.l #8,%sp
	moveq #1,%d0
	cmp.l %a5,%d0
	jbeq .L264
	moveq #2,%d1
	cmp.l %a5,%d1
	jbeq .L265
	cmp.w #0,%a5
	jbne .L262
	move.w #16757,(%a2)
	move.w #29807,-16(%fp)
	move.b nvram+17,%d0
	lea (-13,%fp),%a0
	jbeq .L266
	pea 3.w
	and.l #255,%d0
	move.l %d0,-(%sp)
	move.l %a0,-(%sp)
	jbra .L346
.L266:
	pea 3.w
	pea .LC14
	move.l %a0,-(%sp)
	jbsr memcpy
	jbra .L347
.L264:
	move.w #25199,(%a2)
	move.w #28532,-16(%fp)
	move.b nvram+3,%d0
	asr.b #4,%d0
	add.b #65,%d0
	move.b %d0,-11(%fp)
	jbra .L262
.L265:
	moveq #0,%d1
	move.b nvram,%d1
	moveq #0,%d0
	move.b nvram+1,%d0
	lsl.l #8,%d0
	add.l %d0,%d1
	jbne .L268
	moveq #0,%d0
	jbra .L270
.L268:
	move.l %d1,-(%sp)
	move.l #115200,-(%sp)
	jbsr __divsi3
	addq.l #8,%sp
.L270:
	move.b #98,-18(%fp)
	pea 6.w
	move.l %d0,-(%sp)
	pea -16(%fp)
.L346:
	jbsr put_num
.L347:
	lea (12,%sp),%sp
.L262:
	pea -18(%fp)
	jbsr dsky_text
	addq.l #4,%sp
.L271:
	jbsr getkey
	move.l %d0,%a2
	tst.l %d0
	jblt .L271
	jbsr beep
	moveq #22,%d2
	cmp.l %a2,%d2
	jbeq .L275
	moveq #23,%d0
	cmp.l %a2,%d0
	jbeq .L276
	moveq #19,%d1
	cmp.l %a2,%d1
	jbne .L337
	jbra .L274
.L275:
	pea 3.w
	pea 1(%a5)
	jbsr __modsi3
	addq.l #8,%sp
	move.l %d0,%a5
	moveq #1,%d2
	move.l %d2,-70(%fp)
	jbra .L352
.L274:
	jbsr nvram_save
	pea .LC15
	lea cprintf,%a2
	jbsr (%a2)
	addq.l #4,%sp
	move.w -66(%fp),%d0
	cmp.w nvram.l,%d0
	jbeq .L277
	pea .LC16
	jbsr (%a2)
	addq.l #4,%sp
.L277:
	pea .LC17
	jbsr dsky_text
	pea 19.w
	jbsr wait_ticks
	addq.l #8,%sp
	jbra .L279
.L276:
	pea 18.w
	pea -66(%fp)
	pea nvram
	jbsr memcpy
	pea .LC18
	jbsr cprintf
	pea .LC19
	jbsr dsky_text
	pea 19.w
	jbsr wait_ticks
	lea (24,%sp),%sp
	jbra .L279
.L337:
	moveq #1,%d1
	cmp.l %a5,%d1
	jbeq .L281
	moveq #2,%d2
	cmp.l %a5,%d2
	jbeq .L282
	cmp.w #0,%a5
	jbne .L352
	moveq #0,%d1
	move.b nvram+17,%d1
	moveq #16,%d0
	cmp.l %a2,%d0
	jbne .L283
	cmp.l #239,%d1
	jble .L285
	moveq #15,%d1
	not.b %d1
	jbra .L287
.L285:
	addq.l #1,%d1
	jbra .L287
.L283:
	moveq #17,%d2
	cmp.l %a2,%d2
	jbne .L288
	tst.l %d1
	jbgt .L290
	moveq #0,%d1
	jbra .L287
.L290:
	subq.l #1,%d1
	jbra .L287
.L288:
	moveq #9,%d0
	cmp.l %a2,%d0
	jblt .L287
	tst.l -70(%fp)
	jbne .L293
	move.l %d1,%d0
	add.l %d1,%d0
	add.l %d0,%d0
	add.l %d1,%d0
	add.l %d0,%d0
	add.l %a2,%d0
	cmp.l #240,%d0
	jbgt .L293
	move.l %d0,%a2
.L293:
	move.l %a2,%d1
	clr.l -70(%fp)
.L287:
	move.b %d1,nvram+17
	jbra .L352
.L281:
	move.b nvram+3,%d0
	asr.b #4,%d0
	ext.w %d0
	ext.l %d0
	moveq #16,%d1
	cmp.l %a2,%d1
	jbne .L296
	addq.l #1,%d0
	jbra .L348
.L296:
	moveq #17,%d1
	cmp.l %a2,%d1
	jbne .L299
	addq.l #7,%d0
.L348:
	moveq #7,%d2
	and.l %d2,%d0
	jbra .L298
.L299:
	lea (-10,%a2),%a0
	moveq #5,%d1
	cmp.l %a0,%d1
	jbcs .L298
	move.l %a0,%d0
.L298:
	move.b %d0,%d1
	lsl.b #4,%d1
	move.b nvram+3,%d0
	and.b #15,%d0
	or.b %d1,%d0
	move.b %d0,nvram+3
	jbra .L352
.L282:
	moveq #0,%d1
	move.b nvram,%d1
	moveq #0,%d0
	move.b nvram+1,%d0
	lsl.l #8,%d0
	move.l %d1,%d2
	add.l %d0,%d2
	sub.l %a3,%a3
	lea rates,%a4
.L302:
	tst.l %d2
	jbeq .L303
	move.l %d2,-(%sp)
	move.l #115200,-(%sp)
	jbsr __divsi3
	addq.l #8,%sp
	cmp.l (%a4),%d0
	jbeq .L305
.L303:
	addq.l #1,%a3
	addq.l #4,%a4
	moveq #15,%d0
	cmp.l %a3,%d0
	jbne .L302
	move.w #8,%a3
.L305:
	moveq #16,%d1
	cmp.l %a2,%d1
	jbne .L308
	pea 15.w
	pea 1(%a3)
	jbsr __modsi3
	jbra .L349
.L308:
	moveq #17,%d2
	cmp.l %a2,%d2
	jbne .L310
	pea 15.w
	pea 14(%a3)
	jbsr __modsi3
.L349:
	addq.l #8,%sp
	move.l %d0,%a3
.L310:
	lea (%a3,%a3.l),%a0
	add.l %a0,%a0
	lea rates,%a1
	move.l (%a1,%a0.l),-(%sp)
	move.l #115200,-(%sp)
	jbsr __divsi3
	addq.l #8,%sp
	move.b %d0,nvram
	asr.l #8,%d0
	move.b %d0,nvram+1
	jbra .L352
.L279:
	jbsr menu_leds
	jbra .L344
.L253:
	lea disp+8,%a0
.L312:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L312
	jbsr show
	move.l %d6,-(%sp)
	pea .LC20
	jbsr cprintf
	moveq #1,%d0
	addq.l #8,%sp
	jbra .L221
.L213:
	lea disp+8,%a0
.L314:
	clr.b (%a0)+
	cmp.l #disp+16,%a0
	jbne .L314
	pea .LC8
	jbsr dsky_text
	moveq #0,%d0
	addq.l #4,%sp
	jbra .L221
.L205:
	moveq #0,%d0
.L221:
	movm.l -116(%fp),#0x3cfc
	unlk %fp
	rts
	.size	dsky_menu, .-dsky_menu
	.globl	dsky_signature
	.section	.rodata
	.type	dsky_signature, @object
	.size	dsky_signature, 16
dsky_signature:
	.string	"DSKY-BIOS-24-31"
	.type	font, @object
	.size	font, 64
font:
	.byte	0
	.byte	0
	.byte	34
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	32
	.byte	57
	.byte	15
	.byte	0
	.byte	0
	.byte	0
	.byte	64
	.byte	0
	.byte	82
	.byte	63
	.byte	6
	.byte	91
	.byte	79
	.byte	102
	.byte	109
	.byte	125
	.byte	7
	.byte	127
	.byte	111
	.byte	0
	.byte	0
	.byte	0
	.byte	72
	.byte	0
	.byte	83
	.byte	0
	.byte	119
	.byte	124
	.byte	57
	.byte	94
	.byte	121
	.byte	113
	.byte	61
	.byte	118
	.byte	48
	.byte	30
	.byte	117
	.byte	56
	.byte	55
	.byte	84
	.byte	63
	.byte	115
	.byte	103
	.byte	80
	.byte	109
	.byte	120
	.byte	62
	.byte	28
	.byte	42
	.byte	118
	.byte	110
	.byte	91
	.byte	57
	.byte	100
	.byte	15
	.byte	35
	.byte	8
	.type	keymap, @object
	.size	keymap, 30
keymap:
	.byte	13
	.byte	10
	.byte	7
	.byte	4
	.byte	1
	.byte	16
	.byte	14
	.byte	11
	.byte	8
	.byte	5
	.byte	2
	.byte	0
	.byte	15
	.byte	12
	.byte	9
	.byte	6
	.byte	3
	.byte	17
	.byte	18
	.byte	19
	.byte	20
	.byte	21
	.byte	22
	.byte	23
	.byte	24
	.byte	25
	.byte	26
	.byte	27
	.byte	-1
	.byte	-1
	.section	.rodata.str1.1
.LC21:
	.string	"CMD"
.LC22:
	.string	"ELF"
.LC23:
	.string	"OUT"
.LC24:
	.string	"68K"
.LC25:
	.string	"SYS"
	.section	.rodata
	.align	4
	.type	exts, @object
	.size	exts, 24
exts:
	.long	.LC21
	.long	.LC22
	.long	.LC23
	.long	.LC24
	.long	.LC25
	.long	0
	.align	4
	.type	rates, @object
	.size	rates, 60
rates:
	.long	300
	.long	600
	.long	1200
	.long	1800
	.long	2400
	.long	3600
	.long	4800
	.long	7200
	.long	9600
	.long	14400
	.long	19200
	.long	28800
	.long	38400
	.long	57600
	.long	115200
	.local	present
	.comm	present,1,1
	.local	disp
	.comm	disp,16,1
	.ident	"GCC: (GNU) 4.1.1"
