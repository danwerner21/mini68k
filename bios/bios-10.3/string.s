#NO_APP
	.file	"string.c"
	.text
	.align	2
	.globl	my_strcasecmp
	.type	my_strcasecmp, @function
my_strcasecmp:
	link.w %fp,#0
	movm.l #0x2038,-(%sp)
	move.l 8(%fp),%a3
	move.l 12(%fp),%a2
.L3:
	move.b (%a3),%d1
	move.b (%a2),%d2
	cmp.b %d1,%d2
	jbeq .L4
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-65,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L6
	move.b %d1,%d0
	eor.b #32,%d0
	ext.w %d0
	move.w %d0,%a4
	jbra .L8
.L6:
	move.l %a1,%a4
.L8:
	move.b %d2,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-65,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L9
	move.b %d2,%d0
	eor.b #32,%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L11
.L9:
	move.l %a1,%a0
.L11:
	cmp.l %a4,%a0
	jbeq .L12
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	move.b %d2,%d0
	ext.w %d0
	sub.w %d0,%a0
	jbra .L14
.L4:
	tst.b %d1
	jbeq .L15
.L12:
	addq.l #1,%a3
	addq.l #1,%a2
	jbra .L3
.L15:
	sub.l %a0,%a0
.L14:
	move.l %a0,%d0
	movm.l (%sp)+,#0x1c04
	unlk %fp
	rts
	.size	my_strcasecmp, .-my_strcasecmp
	.align	2
	.globl	my_strncasecmp
	.type	my_strncasecmp, @function
my_strncasecmp:
	link.w %fp,#0
	movm.l #0x3038,-(%sp)
	move.l 8(%fp),%a4
	move.l 12(%fp),%a2
	move.l 16(%fp),%d3
	jbra .L18
.L19:
	move.b (%a4),%d1
	move.b (%a2),%d2
	cmp.b %d1,%d2
	jbeq .L20
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-65,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L22
	move.b %d1,%d0
	eor.b #32,%d0
	ext.w %d0
	move.w %d0,%a3
	jbra .L24
.L22:
	move.l %a1,%a3
.L24:
	move.b %d2,%d0
	ext.w %d0
	move.w %d0,%a1
	lea (-65,%a1),%a0
	moveq #25,%d0
	cmp.l %a0,%d0
	jbcs .L25
	move.b %d2,%d0
	eor.b #32,%d0
	ext.w %d0
	move.w %d0,%a0
	jbra .L27
.L25:
	move.l %a1,%a0
.L27:
	cmp.l %a3,%a0
	jbeq .L28
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	move.b %d2,%d0
	ext.w %d0
	sub.w %d0,%a0
	jbra .L30
.L20:
	tst.b %d1
	jbeq .L31
.L28:
	addq.l #1,%a4
	addq.l #1,%a2
	subq.l #1,%d3
.L18:
	tst.l %d3
	jbne .L19
.L31:
	sub.l %a0,%a0
.L30:
	move.l %a0,%d0
	movm.l (%sp)+,#0x1c0c
	unlk %fp
	rts
	.size	my_strncasecmp, .-my_strncasecmp
	.ident	"GCC: (GNU) 4.1.1"
