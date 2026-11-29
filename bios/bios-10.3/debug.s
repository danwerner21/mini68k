#NO_APP
	.file	"debug.c"
	.text
	.align	2
	.globl	is_op
	.type	is_op, @function
is_op:
	link.w %fp,#0
	move.b 11(%fp),%d0
	cmp.b #40,%d0
	jblt .L2
	cmp.b #43,%d0
	jble .L3
	cmp.b #45,%d0
	jbeq .L3
	cmp.b #47,%d0
	jbeq .L3
.L2:
	sub.l %a0,%a0
	jbra .L4
.L3:
	ext.w %d0
	move.w %d0,%a0
.L4:
	move.l %a0,%d0
	unlk %fp
	rts
	.size	is_op, .-is_op
	.align	2
	.type	size_imm, @function
size_imm:
	link.w %fp,#0
	move.w state+72,%d1
	move.w %d1,%d0
	swap %d0
	mov.w state+74,%d0
	move.l %d0,%a0
	move.w 2(%a0),%d1
	btst #8,%d1
	jbne .L7
	moveq #2,%d0
	jbra .L9
.L7:
	move.w %d1,%d0
	lsr.w #4,%d0
	and.w #3,%d0
	and.w #3,%d1
	cmp.w #2,%d0
	jbne .L10
	moveq #4,%d0
	jbra .L12
.L10:
	cmp.w #3,%d0
	jbne .L13
	moveq #6,%d0
	jbra .L12
.L13:
	moveq #2,%d0
.L12:
	cmp.w #2,%d1
	jbne .L15
	addq.l #2,%d0
	jbra .L9
.L15:
	cmp.w #3,%d1
	jbne .L9
	addq.l #4,%d0
.L9:
	unlk %fp
	rts
	.size	size_imm, .-size_imm
	.align	2
	.globl	install_breaks
	.type	install_breaks, @function
install_breaks:
	link.w %fp,#0
	lea breakpoint,%a0
.L20:
	btst #1,7(%a0)
	jbeq .L21
	move.w (%a0),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a0),%d0
	move.l %d0,%a1
	move.w #19196,(%a1)
.L21:
	cmp.l #breakpoint+128,%a0
	jbeq .L25
	addq.l #8,%a0
	jbra .L20
.L25:
	unlk %fp
	rts
	.size	install_breaks, .-install_breaks
	.align	2
	.globl	remove_breaks
	.type	remove_breaks, @function
remove_breaks:
	link.w %fp,#0
	lea breakpoint+6,%a1
.L27:
	lea (-6,%a1),%a0
	btst #1,1(%a1)
	jbeq .L28
	move.w (%a0),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a0),%d0
	move.l %d0,%a0
	move.w -2(%a1),(%a0)
.L28:
	addq.l #8,%a1
	cmp.l #breakpoint+142,%a1
	jbne .L27
	clr.w breakpoint+134
	clr.w breakpoint+128
	clr.w breakpoint+130
	unlk %fp
	rts
	.size	remove_breaks, .-remove_breaks
	.align	2
	.type	check_pc, @function
check_pc:
	link.w %fp,#0
	movm.l #0x3020,-(%sp)
	move.w state+72,%d0
	move.w %d0,%d2
	swap %d2
	mov.w state+74,%d2
	sub.l %a1,%a1
	lea breakpoint+6,%a2
	moveq #0,%d1
.L35:
	btst #1,1(%a2)
	jbeq .L36
	lea breakpoint,%a0
	move.w (%a0,%d1.l),%d3
	move.w %d3,%d0
	swap %d0
	mov.w 2(%a0,%d1.l),%d0
	cmp.l %d0,%d2
	jbeq .L38
.L36:
	addq.l #1,%a1
	addq.l #8,%d1
	addq.l #8,%a2
	moveq #16,%d0
	cmp.l %a1,%d0
	jbne .L35
	move.w #-1,%a1
.L38:
	move.l %a1,%d0
	movm.l (%sp)+,#0x40c
	unlk %fp
	rts
	.size	check_pc, .-check_pc
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	" ?\n"
	.text
	.align	2
	.type	cmd_error, @function
cmd_error:
	link.w %fp,#0
	pea .LC0
	jbsr cprintf
	addq.l #4,%sp
	unlk %fp
	rts
	.size	cmd_error, .-cmd_error
	.align	2
	.type	execute_trace, @function
execute_trace:
	link.w %fp,#0
	move.l %a2,-(%sp)
	move.l %d2,-(%sp)
	move.l 8(%fp),%d2
	jbsr check_pc
	tst.l %d0
	jblt .L46
	lsl.l #3,%d0
	move.l %d0,%a2
	add.l #breakpoint+6,%a2
	and.w #-3,(%a2)
	pea 1.w
	jbsr Trace
	or.w #2,(%a2)
	subq.l #1,%d2
	addq.l #4,%sp
.L46:
	tst.l %d2
	jble .L50
	move.l %d2,-(%sp)
	jbsr Trace
	addq.l #4,%sp
.L50:
	move.l -8(%fp),%d2
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	execute_trace, .-execute_trace
	.align	2
	.type	execute_go, @function
execute_go:
	link.w %fp,#0
	move.l %a2,-(%sp)
	jbsr check_pc
	tst.l %d0
	jblt .L52
	lsl.l #3,%d0
	move.l %d0,%a2
	add.l #breakpoint+6,%a2
	and.w #-3,(%a2)
	pea 1.w
	jbsr Trace
	or.w #2,(%a2)
	addq.l #4,%sp
.L52:
	pea 1.w
	jbsr Go
	addq.l #4,%sp
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	execute_go, .-execute_go
	.align	2
	.type	lookup, @function
lookup:
	link.w %fp,#0
	movm.l #0x3c30,-(%sp)
	move.l 12(%fp),%d2
	move.l 16(%fp),%a2
	move.b 23(%fp),%d5
	clr.w my_errno
	move.l %d2,%a3
	jbra .L56
.L57:
	addq.l #1,%a3
.L56:
	move.b (%a3),%d3
	move.b %d3,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-97,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcc .L57
	lea (-65,%a1),%a0
	cmp.l %a0,%d0
	jbcc .L57
	lea (-48,%a1),%a0
	moveq #9,%d4
	cmp.l %a0,%d4
	jbcc .L57
	clr.b (%a3)
	cmp.w #0,%a2
	jbeq .L61
	move.l %a3,(%a2)
.L61:
	move.l %d2,-(%sp)
	jbsr strlen
	addq.l #4,%sp
	move.w %d0,%d4
	move.l 8(%fp),%a2
	jbra .L63
.L64:
	cmp.w %d0,%d4
	jbne .L65
	moveq #0,%d0
	move.w 4(%a2),%d0
	moveq #0,%d1
	move.w 6(%a2),%d1
	tst.b %d5
	jbeq .L67
	move.l %d2,-(%sp)
	swap %d0
	clr.w %d0
	or.l %d0,%d1
	move.l %d1,-(%sp)
	jbsr my_strcasecmp
	jbra .L81
.L67:
	move.l %d2,-(%sp)
	swap %d0
	clr.w %d0
	or.l %d0,%d1
	move.l %d1,-(%sp)
	jbsr strcmp
.L81:
	addq.l #8,%sp
	tst.l %d0
	seq %d0
	neg.b %d0
	jbeq .L65
	move.w 2(%a2),%d2
	cmp.w #255,%d2
	jbne .L71
	btst #5,state+78
	jbne .L73
	moveq #17,%d0
	jbra .L75
.L71:
	moveq #0,%d1
	move.w %d2,%d1
	lea state,%a0
	move.l %d1,%d0
	add.l %d1,%d0
	add.l %d0,%d0
	move.w (%a0,%d0.l),%a1
	move.w %a1,%d4
	swap %d4
	mov.w 2(%a0,%d0.l),%d4
	move.l %d4,%d0
	move.l %d4,lookup_value
	cmp.w #19,%d2
	jbne .L76
	and.l #65535,%d0
	move.l %d0,lookup_value
.L76:
	move.b %d3,(%a3)
	jbra .L78
.L65:
	lea (10,%a2),%a2
.L63:
	move.w 8(%a2),%d0
	jbne .L64
	move.w #1,my_errno
	move.b %d3,(%a3)
	moveq #0,%d1
	jbra .L78
.L73:
	moveq #16,%d0
.L75:
	moveq #0,%d1
	move.w %d0,%d1
	lea state,%a0
	move.l %d1,%d0
	add.l %d1,%d0
	add.l %d0,%d0
	move.w (%a0,%d0.l),%d4
	move.w %d4,%d2
	swap %d2
	mov.w 2(%a0,%d0.l),%d2
	move.l %d2,lookup_value
	jbra .L76
.L78:
	move.l %d1,%d0
	movm.l -24(%fp),#0xc3c
	unlk %fp
	rts
	.size	lookup, .-lookup
	.globl	__mulsi3
	.globl	__divsi3
	.align	2
	.globl	eval
	.type	eval, @function
eval:
	link.w %fp,#-8
	movm.l #0x3020,-(%sp)
	move.l 8(%fp),%a0
	move.l 12(%fp),%a2
	move.w 18(%fp),%d2
	jbra .L83
.L84:
	addq.l #1,%a0
.L83:
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L84
	cmp.b #9,%d0
	jbeq .L84
	move.l %a0,-4(%fp)
	tst.w %d2
	jbne .L87
	clr.b eval_error
	jbra .L89
.L90:
	cmp.b #40,%d0
	jbne .L91
	addq.w #1,%d2
	jbra .L93
.L91:
	cmp.b #41,%d0
	jbne .L93
	subq.w #1,%d2
.L93:
	addq.l #1,%d1
	move.l %d1,-4(%fp)
.L89:
	move.l -4(%fp),%d1
	move.l %d1,%a1
	move.b (%a1),%d0
	jbeq .L95
	cmp.b #32,%d0
	jbeq .L95
	cmp.b #9,%d0
	jbne .L90
.L95:
	tst.w %d2
	jbeq .L98
	move.w #1,my_errno
	cmp.w #0,%a2
	jbeq .L135
	move.l %d1,(%a2)
.L135:
	moveq #0,%d3
	jbra .L102
.L98:
	moveq #1,%d2
.L87:
	move.l %a0,-4(%fp)
	moveq #0,%d3
	jbra .L140
.L104:
	cmp.b #40,%d0
	jblt .L105
	cmp.b #43,%d0
	jble .L106
	cmp.b #45,%d0
	jbeq .L106
	cmp.b #47,%d0
	jbeq .L106
.L105:
	moveq #0,%d0
	jbra .L107
.L106:
	ext.w %d0
	ext.l %d0
.L107:
	tst.b %d0
	jbeq .L108
	addq.l #1,%a0
	move.l %a0,-4(%fp)
	add.b #-40,%d0
	cmp.b #7,%d0
	jbhi .L140
	and.l #255,%d0
	add.l %d0,%d0
	.set .LI116,.+2
	move.w .L116-.LI116.b(%pc,%d0.l),%d0
	jmp %pc@(2,%d0:w)
	.align	2
	.swbeg	&8
.L116:
	.word .L110-.L116
	.word .L137-.L116
	.word .L112-.L116
	.word .L113-.L116
	.word .L140-.L116
	.word .L114-.L116
	.word .L140-.L116
	.word .L115-.L116
.L113:
	move.w %d2,-(%sp)
	clr.w -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	add.l %d0,%d3
	jbra .L134
.L114:
	move.w %d2,-(%sp)
	clr.w -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	sub.l %d0,%d3
.L134:
	lea (12,%sp),%sp
	jbra .L140
.L112:
	move.w %d2,-(%sp)
	clr.w -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	move.l %d0,-(%sp)
	move.l %d3,-(%sp)
	jbsr __mulsi3
	jbra .L139
.L115:
	move.w %d2,-(%sp)
	clr.w -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	move.l %d0,-(%sp)
	move.l %d3,-(%sp)
	jbsr __divsi3
.L139:
	addq.l #8,%sp
	jbra .L138
.L110:
	addq.w #1,%d2
	move.w %d2,-(%sp)
	clr.w -(%sp)
	subq.w #1,%d2
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
.L138:
	move.l %d0,%d3
	jbra .L134
.L108:
	pea 1.w
	move.l %fp,%d3
	subq.l #8,%d3
	move.l %d3,-(%sp)
	move.l %a0,-(%sp)
	pea builtin
	jbsr lookup
	lea (16,%sp),%sp
	tst.w my_errno
	jbeq .L118
	move.l radix,-(%sp)
	move.l %d3,-(%sp)
	move.l -4(%fp),-(%sp)
	jbsr strtoul
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L120
	move.l %d0,%d3
	jbra .L122
.L120:
	or.b #1,eval_error
	moveq #0,%d3
	jbra .L122
.L118:
	move.l lookup_value,%d3
.L122:
	move.l -8(%fp),-4(%fp)
.L140:
	move.l -4(%fp),%a0
	move.b (%a0),%d0
	jbeq .L123
	cmp.b #32,%d0
	jbeq .L123
	cmp.b #9,%d0
	jbeq .L123
	tst.b eval_error
	jbeq .L104
.L123:
	clr.w %d0
	move.b eval_error,%d0
	move.w %d0,my_errno
.L137:
	cmp.w #0,%a2
	jbeq .L102
	move.l %a0,(%a2)
.L102:
	move.l %d3,%d0
	movm.l -20(%fp),#0x40c
	unlk %fp
	rts
	.size	eval, .-eval
	.section	.rodata.str1.1
.LC1:
	.string	"%06lx:  "
.LC2:
	.string	"\n"
.LC3:
	.string	">>"
.LC4:
	.string	"%2hd %c %06lx\n"
.LC5:
	.string	"%02lx\n"
.LC6:
	.string	" %d\n"
.LC7:
	.string	"%04lx : "
.LC8:
	.string	"%08lx : "
.LC9:
	.string	"%06lx : "
.LC10:
	.ascii	"B <addr>  set break                    G  go from current PC"
	.ascii	"\nBC <n>  clear break                    N [<radix>]  set/as"
	.ascii	"k radix\nBD <n>  disable break                  Q  quit\nBE "
	.ascii	"<n>  enable break                   R [<reg>]  register(s) d"
	.ascii	"isplay\nBL   list breaks                       S  step over "
	.ascii	"branch or call\nD [<addr> "
	.string	"[<lth>]]  dump               T [<n>]  trace N instructions\n DB, DW, DL, DC  format                U [<addr> [<dlth>]]  unassemble\nI <port>  input byte port              <addr> for D or U may be <*>\nO <port> <byte>  out to byte port      ? or H  print help\n"
	.text
	.align	2
	.globl	debug68
	.type	debug68, @function
debug68:
	link.w %fp,#-8
	movm.l #0x3f3c,-(%sp)
	moveq #16,%d0
	move.l %d0,radix
	move.l #4096,%d7
	move.w #64,%a4
	move.w #2,%a5
	moveq #4,%d6
.L352:
	pea state
	jbsr print_state
	pea 16.w
	move.w state+72,%d2
	move.w %d2,%d1
	swap %d1
	mov.w state+74,%d1
	move.l %d1,-(%sp)
	pea 2.w
	jbsr fmt_dump
	move.w state+72,%d4
	move.w %d4,%d2
	swap %d2
	mov.w state+74,%d2
	move.l %d2,-(%sp)
	pea .LC1
	lea cprintf,%a2
	jbsr (%a2)
	moveq #-2,%d5
	and.l %d2,%d5
	move.l %d5,-(%sp)
	jbsr pinstr
	pea .LC2
	jbsr (%a2)
	lea (32,%sp),%sp
.L353:
	pea .LC3
	jbsr cprintf
	pea 260.w
	pea cmd_buffer
	jbsr getline
	lea (12,%sp),%sp
	lea cmd_buffer,%a0
	tst.l %d0
	jbne .L147
	jbra .L353
.L148:
	addq.l #1,%a0
.L147:
	move.b (%a0),%d1
	cmp.b #32,%d1
	jbeq .L148
	cmp.b #9,%d1
	jbeq .L148
	lea (1,%a0),%a1
	move.l %a1,-4(%fp)
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a2
	lea (-97,%a2),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L151
	eor.b #32,%d1
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L153
.L151:
	move.l %a2,%a0
.L153:
	lea (-66,%a0),%a0
	moveq #19,%d1
	cmp.l %a0,%d1
	jbcs .L154
	add.l %a0,%a0
	.set .LI166,.+2
	move.w .L166-.LI166.b(%pc,%a0.l),%d0
	jmp %pc@(2,%d0:w)
	.align	2
	.swbeg	&20
.L166:
	.word .L155-.L166
	.word .L154-.L166
	.word .L156-.L166
	.word .L154-.L166
	.word .L154-.L166
	.word .L346-.L166
	.word .L154-.L166
	.word .L158-.L166
	.word .L154-.L166
	.word .L154-.L166
	.word .L154-.L166
	.word .L154-.L166
	.word .L159-.L166
	.word .L160-.L166
	.word .L154-.L166
	.word .L326-.L166
	.word .L343-.L166
	.word .L163-.L166
	.word .L164-.L166
	.word .L165-.L166
.L165:
	move.l %a1,%a0
	jbra .L167
.L155:
	move.b (%a1)+,%d1
	move.l %a1,%a2
	move.l %a1,-4(%fp)
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-97,%a1),%a0
	moveq #25,%d2
	cmp.l %a0,%d2
	jbcs .L168
	eor.b #32,%d1
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L170
.L168:
	move.l %a1,%a0
.L170:
	moveq #69,%d4
	cmp.l %a0,%d4
	jbeq .L175
	jblt .L177
	moveq #67,%d0
	cmp.l %a0,%d0
	jbeq .L340
	jblt .L174
	moveq #32,%d1
	cmp.l %a0,%d1
	jbne .L350
	jbra .L172
.L177:
	moveq #76,%d2
	cmp.l %a0,%d2
	jbeq .L176
	moveq #80,%d4
	cmp.l %a0,%d4
	jbne .L350
	jbra .L172
.L178:
	addq.l #1,%a2
.L340:
	move.b (%a2),%d0
	cmp.b #32,%d0
	jbeq .L178
	cmp.b #9,%d0
	jbeq .L178
	cmp.b #42,%d0
	jbne .L181
	clr.w my_errno
	clr.w %d1
	move.w #15,%a1
	jbra .L334
.L181:
	pea 10.w
	clr.l -(%sp)
	move.l %a2,-(%sp)
	jbsr strtoul
	lea (12,%sp),%sp
	tst.w my_errno
	jbeq .L184
	jbra .L350
.L334:
	moveq #0,%d0
	move.w %d1,%d0
	lea breakpoint,%a0
	lsl.l #3,%d0
	clr.w (%a0,%d0.l)
	clr.w 2(%a0,%d0.l)
	move.l %d0,%a0
	add.l #breakpoint+4,%a0
	clr.w (%a0)
	move.l %d0,%a0
	add.l #breakpoint+6,%a0
	clr.w (%a0)
	addq.w #1,%d1
	cmp.w %a1,%d1
	jbhi .L353
	jbra .L334
.L174:
	pea 10.w
	clr.l -(%sp)
	move.l %a2,-(%sp)
	jbsr strtoul
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L350
	cmp.w #15,%d0
	jbhi .L350
	and.l #65535,%d0
	lsl.l #3,%d0
	move.l %d0,%a0
	add.l #breakpoint+6,%a0
	move.w (%a0),%d0
	btst #0,%d0
	jbeq .L350
	and.w #-3,%d0
	jbra .L349
.L175:
	pea 10.w
	clr.l -(%sp)
	move.l %a2,-(%sp)
	jbsr strtoul
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L350
	cmp.w #15,%d0
	jbhi .L350
	and.l #65535,%d0
	lsl.l #3,%d0
	move.l %d0,%a0
	add.l #breakpoint+6,%a0
	move.w (%a0),%d0
	btst #0,%d0
	jbeq .L350
	or.w #2,%d0
.L349:
	move.w %d0,(%a0)
	jbra .L353
.L176:
	moveq #0,%d4
	lea breakpoint+6,%a2
	moveq #0,%d3
.L194:
	moveq #0,%d0
	move.w (%a2),%d0
	btst #0,%d0
	jbeq .L195
	lea breakpoint,%a0
	btst #1,%d0
	seq %d0
	ext.w %d0
	move.w %d0,%a1
	move.w (%a0,%d3.l),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a0,%d3.l),%d0
	move.l %d0,-(%sp)
	pea 101(%a1)
	move.l %d4,-(%sp)
	pea .LC4
	jbsr cprintf
	lea (16,%sp),%sp
.L195:
	addq.l #1,%d4
	addq.l #8,%d3
	addq.l #8,%a2
	moveq #16,%d2
	cmp.l %d4,%d2
	jbeq .L353
	jbra .L194
.L172:
	move.l radix,-(%sp)
	clr.l -(%sp)
	move.l %a2,-(%sp)
	jbsr strtoul
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L350
	move.l %d0,%d2
	and.l #4194303,%d2
	btst #0,%d0
	jbne .L350
	cmp.l #4095,%d2
	jble .L350
	cmp.l #3670015,%d2
	jbgt .L350
	moveq #0,%d3
	lea breakpoint+6,%a1
	moveq #0,%d1
.L205:
	btst #0,1(%a1)
	jbeq .L206
	lea breakpoint,%a0
	move.w (%a0,%d1.l),%d4
	move.w %d4,%d0
	swap %d0
	mov.w 2(%a0,%d1.l),%d0
	cmp.l %d0,%d2
	jbeq .L350
.L206:
	addq.l #1,%d3
	addq.l #8,%d1
	addq.l #8,%a1
	moveq #16,%d0
	cmp.l %d3,%d0
	jbne .L205
	moveq #0,%d1
	lea breakpoint+6,%a0
.L210:
	btst #0,1(%a0)
	jbeq .L211
	addq.l #1,%d1
	addq.l #8,%a0
	moveq #16,%d4
	cmp.l %d1,%d4
	jbeq .L350
	jbra .L210
.L211:
	cmp.l #4161535,%d2
	jbgt .L350
	lea breakpoint,%a0
	lsl.l #3,%d1
	move.l %d2,%d0
	clr.w %d0
	swap %d0
	move.w %d0,(%a0,%d1.l)
	move.w %d2,2(%a0,%d1.l)
	move.l %d1,%a0
	add.l #breakpoint+4,%a0
	move.l %d2,%a1
	move.w (%a1),(%a0)
	move.l %d1,%a0
	add.l #breakpoint+6,%a0
	move.w #3,(%a0)
	jbra .L353
.L156:
	move.b (%a1)+,%d1
	move.l %a1,%d3
	move.l %a1,-4(%fp)
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-97,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L216
	eor.b #32,%d1
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L218
.L216:
	move.l %a1,%a0
.L218:
	moveq #68,%d1
	cmp.l %a0,%d1
	jbeq .L222
	jblt .L224
	moveq #66,%d2
	cmp.l %a0,%d2
	jbeq .L220
	moveq #67,%d4
	cmp.l %a0,%d4
	jbne .L219
	jbra .L221
.L224:
	moveq #76,%d0
	cmp.l %a0,%d0
	jbeq .L222
	moveq #87,%d1
	cmp.l %a0,%d1
	jbne .L219
	jbra .L223
.L222:
	moveq #4,%d3
	jbra .L225
.L221:
	moveq #3,%d3
	jbra .L225
.L220:
	moveq #1,%d3
	jbra .L225
.L223:
	moveq #2,%d3
.L225:
	move.l -4(%fp),%a0
	jbra .L226
.L219:
	subq.l #1,%d3
	move.l %d3,-4(%fp)
	move.l %a5,%d3
	jbra .L225
.L227:
	addq.l #1,%a0
.L226:
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L227
	cmp.b #9,%d0
	jbeq .L227
	move.l %a0,-4(%fp)
	cmp.b #42,%d0
	jbne .L230
.L354:
	addq.l #1,%a0
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L354
	cmp.b #9,%d0
	jbeq .L354
	move.l %a0,-4(%fp)
	jbra .L236
.L230:
	tst.b %d0
	jbeq .L236
	clr.l -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	move.l %d0,%d7
	lea (12,%sp),%sp
.L236:
	move.l -4(%fp),%a0
	jbra .L238
.L239:
	addq.l #1,%a0
.L238:
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L239
	cmp.b #9,%d0
	jbeq .L239
	move.l %a0,-4(%fp)
	tst.b %d0
	jbeq .L242
	clr.l -(%sp)
	clr.l -(%sp)
	move.l %a0,-(%sp)
	jbsr eval
	move.l %d0,%a4
	lea (12,%sp),%sp
.L242:
	move.l %a4,-(%sp)
	move.l %d7,-(%sp)
	move.l %d3,-(%sp)
	jbsr fmt_dump
	add.l %a4,%d7
	move.l %d3,%a5
	lea (12,%sp),%sp
	jbra .L353
.L158:
	clr.l -(%sp)
	clr.l -(%sp)
	move.l %a1,-(%sp)
	jbsr eval
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L353
	and.l #16383,%d0
	move.l %d0,%a0
	moveq #0,%d0
	move.b -32768(%a0),%d0
	move.l %d0,-(%sp)
	pea .LC5
	jbra .L351
.L159:
	pea 10.w
	clr.l -(%sp)
	move.l %a1,-(%sp)
	jbsr strtoul
	move.l %d0,%d1
	subq.l #2,%d0
	lea (12,%sp),%sp
	moveq #14,%d2
	cmp.l %d0,%d2
	jbcc .L245
	move.l radix,-(%sp)
	pea .LC6
.L351:
	jbsr cprintf
	addq.l #8,%sp
	jbra .L353
.L245:
	move.l %d1,radix
	jbra .L353
.L160:
	clr.l -(%sp)
	move.l %fp,%d3
	subq.l #4,%d3
	move.l %d3,-(%sp)
	move.l %a1,-(%sp)
	lea eval,%a2
	jbsr (%a2)
	move.l %d0,%d2
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L353
	clr.l -(%sp)
	move.l %d3,-(%sp)
	move.l -4(%fp),-(%sp)
	jbsr (%a2)
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L353
	and.l #16383,%d2
	move.l %d2,%a0
	move.b %d0,-32768(%a0)
	jbra .L353
.L249:
	addq.l #1,%a1
.L343:
	move.b (%a1),%d0
	cmp.b #32,%d0
	jbeq .L249
	cmp.b #9,%d0
	jbeq .L249
	ext.w %d0
	move.l %a1,%a3
	jbra .L252
.L253:
	addq.l #1,%a3
	move.b (%a3),%d0
	ext.w %d0
.L252:
	move.w %d0,%a2
	lea (-97,%a2),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcc .L253
	lea (-65,%a2),%a0
	cmp.l %a0,%d0
	jbcc .L253
	lea (-48,%a2),%a0
	moveq #9,%d1
	cmp.l %a0,%d1
	jbcc .L253
	cmp.l %a3,%a1
	sne %d0
	ext.w %d0
	ext.l %d0
	move.l %a1,%d2
	and.l %d0,%d2
	move.l %d2,%a1
	move.b (%a3),%d0
	jbeq .L259
	move.b %d0,charsave
	clr.b (%a3)
.L259:
	move.l %a3,-4(%fp)
	move.l %a1,-8(%fp)
	jbeq .L352
	pea 1.w
	pea -8(%fp)
	move.l %a1,-(%sp)
	pea builtin
	jbsr lookup
	move.w %d0,%d4
	lea (16,%sp),%sp
	tst.w my_errno
	jbeq .L263
.L350:
	jbsr cmd_error
	jbra .L353
.L263:
	moveq #0,%d3
	move.w %d0,%d3
	move.l lookup_value,%d1
	move.l #.LC7,%d0
	cmp.w #19,%d4
	jbeq .L267
	move.l #.LC8,%d0
	moveq #14,%d2
	cmp.l %d3,%d2
	jbge .L267
	move.l #.LC9,%d0
.L267:
	move.l %d1,-(%sp)
	move.l %d0,-(%sp)
	jbsr cprintf
	pea 260.w
	pea cmd_buffer
	jbsr getline
	lea (16,%sp),%sp
	tst.l %d0
	jbeq .L353
	clr.l -(%sp)
	clr.l -(%sp)
	pea cmd_buffer
	jbsr eval
	move.l %d0,%d2
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L353
	cmp.w #19,%d4
	jbne .L272
	move.w %d0,state+78
	jbra .L353
.L272:
	lea state,%a0
	move.l %d3,%d0
	add.l %d3,%d0
	add.l %d0,%d0
	move.l %d2,%d1
	clr.w %d1
	swap %d1
	move.w %d1,(%a0,%d0.l)
	move.w %d2,2(%a0,%d0.l)
	jbra .L353
.L163:
	move.w state+72,%a0
	move.w %a0,%d4
	swap %d4
	mov.w state+74,%d4
	move.l %d4,%a1
	move.w (%a1),%d2
	move.w %d2,%d1
	ext.l %d1
	move.l %d1,%d0
	and.l #65408,%d0
	cmp.l #20096,%d0
	jbne .L274
	move.w %d2,%d0
	lsr.w #3,%d0
	and.w #7,%d0
	cmp.w #4,%d0
	jbls .L291
	cmp.w #5,%d0
	jbeq .L278
	cmp.w #7,%d0
	jbne .L280
	move.w %d2,%d0
	and.w #7,%d0
	jbeq .L278
	cmp.w #2,%d0
	jbeq .L278
	cmp.w #1,%d0
	jbne .L284
	moveq #4,%d0
	jbra .L293
.L284:
	cmp.w #3,%d0
	jbne .L291
	jbsr size_imm
	jbra .L293
.L280:
	jbsr size_imm
	jbra .L293
.L278:
	moveq #2,%d0
	jbra .L293
.L274:
	move.l %d1,%d0
	and.l #61440,%d0
	cmp.l #24576,%d0
	jbne .L289
	tst.b %d1
	jbne .L291
	move.w #2,%d0
	jbra .L293
.L291:
	moveq #0,%d0
.L293:
	addq.l #2,%d0
	jbra .L288
.L289:
	move.l %d1,%d3
	and.l #61688,%d3
	cmp.l #20680,%d3
	jbeq .L294
	move.l %d1,%d0
	and.l #65520,%d0
	cmp.l #20032,%d0
	jbeq .L296
	cmp.w #20086,%d2
	jbeq .L296
	cmp.l #20728,%d3
	jbne .L299
	moveq #7,%d0
	and.l %d1,%d0
	moveq #2,%d1
	cmp.l %d0,%d1
	jbeq .L294
	moveq #3,%d2
	cmp.l %d0,%d2
	jbne .L296
	moveq #6,%d0
	jbra .L288
.L299:
	pea 1.w
	jbra .L347
.L294:
	moveq #4,%d0
	jbra .L288
.L296:
	moveq #2,%d0
.L288:
	add.l %d4,%d0
	move.l %d0,%d1
	clr.w %d1
	swap %d1
	move.w %d1,breakpoint+128
	move.w %d0,breakpoint+130
	move.l %d0,%a0
	move.w (%a0),breakpoint+132
	move.w #3,breakpoint+134
.L346:
	jbsr execute_go
	jbra .L352
.L164:
	clr.l -(%sp)
	pea -4(%fp)
	move.l %a1,-(%sp)
	jbsr eval
	lea (12,%sp),%sp
	tst.l %d0
	jbgt .L303
	moveq #1,%d0
.L303:
	move.l %d0,-(%sp)
.L347:
	jbsr execute_trace
	addq.l #4,%sp
	jbra .L352
.L305:
	addq.l #1,%a0
.L167:
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L305
	cmp.b #9,%d0
	jbeq .L305
	move.l %a0,-4(%fp)
	cmp.b #42,%d0
	jbne .L308
.L355:
	addq.l #1,%a0
	move.b (%a0),%d0
	cmp.b #32,%d0
	jbeq .L355
	cmp.b #9,%d0
	jbeq .L355
	move.l %a0,-4(%fp)
	jbra .L314
.L308:
	tst.b %d0
	jbeq .L315
	clr.l -(%sp)
	pea -4(%fp)
	move.l %a0,-(%sp)
	jbsr eval
	lea (12,%sp),%sp
	tst.w my_errno
	jbne .L317
	move.l %d0,%d5
	jbra .L314
.L317:
	jbsr cmd_error
.L314:
	move.l -4(%fp),%a0
	tst.b (%a0)
	jbeq .L315
	clr.l -(%sp)
	clr.l -(%sp)
	move.l %a0,-(%sp)
	jbsr eval
	move.l %d0,%d6
	lea (12,%sp),%sp
.L315:
	tst.l %d6
	jbgt .L320
	moveq #1,%d6
	jbra .L322
.L320:
	moveq #22,%d0
	cmp.l %d6,%d0
	jbge .L322
	moveq #22,%d6
.L322:
	moveq #-2,%d1
	and.l %d1,%d5
	move.l %d6,%d2
	jbra .L324
.L325:
	move.l %d5,-(%sp)
	pea .LC1
	lea cprintf,%a2
	jbsr (%a2)
	move.l %d5,-(%sp)
	jbsr pinstr
	add.l %d0,%d5
	pea .LC2
	jbsr (%a2)
	lea (16,%sp),%sp
.L324:
	dbra %d2,.L325
	clr.w %d2
	subq.l #1,%d2
	jbcc .L325
	jbra .L353
.L154:
	pea .LC10
	jbsr cprintf
	addq.l #4,%sp
	jbra .L353
.L184:
	move.w %d0,%a1
	move.w %d0,%d1
	jbra .L334
.L326:
	movm.l -48(%fp),#0x3cfc
	unlk %fp
	rts
	.size	debug68, .-debug68
	.section	.rodata.str1.1
.LC11:
	.string	"D0"
.LC12:
	.string	"D1"
.LC13:
	.string	"D2"
.LC14:
	.string	"D3"
.LC15:
	.string	"D4"
.LC16:
	.string	"D5"
.LC17:
	.string	"D6"
.LC18:
	.string	"D7"
.LC19:
	.string	"A0"
.LC20:
	.string	"A1"
.LC21:
	.string	"A2"
.LC22:
	.string	"A3"
.LC23:
	.string	"A4"
.LC24:
	.string	"A5"
.LC25:
	.string	"A6"
.LC26:
	.string	"A7"
.LC27:
	.string	"SSP"
.LC28:
	.string	"USP"
.LC29:
	.string	"PC"
.LC30:
	.string	"SR"
.LC31:
	.string	"SP"
	.section	.rodata
	.align	2
	.type	builtin, @object
	.size	builtin, 220
builtin:
	.long	0
	.long	.LC11
	.word	2
	.long	1
	.long	.LC12
	.word	2
	.long	2
	.long	.LC13
	.word	2
	.long	3
	.long	.LC14
	.word	2
	.long	4
	.long	.LC15
	.word	2
	.long	5
	.long	.LC16
	.word	2
	.long	6
	.long	.LC17
	.word	2
	.long	7
	.long	.LC18
	.word	2
	.long	8
	.long	.LC19
	.word	2
	.long	9
	.long	.LC20
	.word	2
	.long	10
	.long	.LC21
	.word	2
	.long	11
	.long	.LC22
	.word	2
	.long	12
	.long	.LC23
	.word	2
	.long	13
	.long	.LC24
	.word	2
	.long	14
	.long	.LC25
	.word	2
	.long	255
	.long	.LC26
	.word	2
	.long	16
	.long	.LC27
	.word	3
	.long	17
	.long	.LC28
	.word	3
	.long	18
	.long	.LC29
	.word	2
	.long	19
	.long	.LC30
	.word	2
	.long	255
	.long	.LC31
	.word	2
	.long	0
	.long	0
	.word	0
	.comm	instr,2,2
	.comm	my_errno,2,2
	.comm	break_taken,1,1
	.comm	charsave,1,1
	.comm	radix,4,4
	.comm	breakpoint,136,2
	.comm	cmd_buffer,260,1
	.comm	lookup_value,4,4
	.comm	eval_error,1,1
	.comm	dm_start,4,4
	.comm	dm_count,4,4
	.ident	"GCC: (GNU) 4.1.1"
