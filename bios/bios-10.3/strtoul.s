#NO_APP
	.file	"strtoul.c"
	.text
	.align	2
	.type	ndigit, @function
ndigit:
	link.w %fp,#0
	move.b 11(%fp),%d1
	move.b %d1,%d0
	add.b #-48,%d0
	cmp.b #9,%d0
	jbls .L4
	move.b %d1,%d0
	add.b #-65,%d0
	cmp.b #25,%d0
	jbhi .L5
	add.b #10,%d0
	jbra .L4
.L5:
	move.b %d1,%d0
	add.b #-97,%d0
	cmp.b #25,%d0
	jbls .L7
	st %d0
	jbra .L4
.L7:
	move.b %d1,%d0
	add.b #-87,%d0
.L4:
	ext.w %d0
	ext.l %d0
	unlk %fp
	rts
	.size	ndigit, .-ndigit
	.globl	__udivsi3
	.globl	__umodsi3
	.globl	__mulsi3
	.align	2
	.globl	strtoul
	.type	strtoul, @function
strtoul:
	link.w %fp,#0
	movm.l #0x3f3c,-(%sp)
	move.l 8(%fp),%a5
	move.l 12(%fp),%d7
	move.l 16(%fp),%d2
	tst.b (%a5)
	jbne .L11
	move.w #1,my_errno
	tst.l %d7
	jbeq .L56
	move.l %d7,%a0
	move.l %a5,(%a0)
.L56:
	moveq #-1,%d4
	jbra .L15
.L11:
	clr.w my_errno
	move.l %a5,%a2
	jbra .L16
.L17:
	addq.l #1,%a2
.L16:
	move.b (%a2),%d0
	cmp.b #32,%d0
	jbeq .L17
	cmp.b #9,%d0
	jbeq .L17
	cmp.b #45,%d0
	jbne .L20
	addq.l #1,%a2
	st %d6
	jbra .L22
.L20:
	cmp.b #43,%d0
	jbeq .L23
	clr.b %d6
	jbra .L22
.L23:
	addq.l #1,%a2
	moveq #1,%d6
.L22:
	move.b (%a2),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	lea ndigit,%a4
	jbsr (%a4)
	addq.l #4,%sp
	move.b %d0,%d3
	cmp.b #-1,%d0
	jbne .L25
	move.w #1,my_errno
	jbra .L56
.L25:
	tst.l %d2
	jbne .L27
	tst.b %d0
	jbeq .L29
	move.b #10,%d2
	jbra .L31
.L29:
	lea (1,%a2),%a3
	move.b (%a3),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	jbsr (%a4)
	addq.l #4,%sp
	cmp.b #33,%d0
	jbne .L32
	lea (1,%a3),%a2
	move.b (%a2),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	jbsr (%a4)
	addq.l #4,%sp
	move.b %d0,%d3
	moveq #16,%d2
	jbra .L31
.L32:
	moveq #8,%d2
	jbra .L31
.L27:
	moveq #16,%d0
	cmp.l %d2,%d0
	jbne .L31
	tst.b %d3
	jbne .L31
	lea (1,%a2),%a3
	move.b (%a3),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	jbsr (%a4)
	addq.l #4,%sp
	cmp.b #33,%d0
	jbne .L31
	move.l %a3,%a2
.L31:
	and.l #255,%d3
	cmp.l %d3,%d2
	jbgt .L37
	move.l %a5,%d0
	subq.l #1,%d0
	move.w #1,my_errno
	moveq #0,%d4
	jbra .L39
.L37:
	move.l %d2,-(%sp)
	pea -1.w
	jbsr __udivsi3
	addq.l #8,%sp
	move.l %d0,%a3
	move.l %d2,-(%sp)
	pea -1.w
	jbsr __umodsi3
	addq.l #8,%sp
	move.b %d0,%d5
	move.l %d3,%d4
	jbra .L57
.L41:
	moveq #0,%d3
	move.b %d0,%d3
	cmp.l %d3,%d2
	jble .L42
	cmp.l %d4,%a3
	jbhi .L44
	jbne .L42
	cmp.b %d0,%d5
	jbcs .L42
.L44:
	move.l %d2,-(%sp)
	move.l %d4,-(%sp)
	jbsr __mulsi3
	addq.l #8,%sp
	move.l %d0,%d4
	add.l %d3,%d4
	jbra .L57
.L42:
	move.w #1,my_errno
	addq.l #1,%a2
	moveq #0,%d4
.L57:
	addq.l #1,%a2
	move.b (%a2),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	jbsr ndigit
	addq.l #4,%sp
	cmp.b #-1,%d0
	jbne .L41
	move.l %a2,%d0
	subq.l #1,%d0
	tst.b %d6
	jbge .L39
	neg.l %d4
.L39:
	tst.l %d7
	jbeq .L15
	addq.l #1,%d0
	move.l %d7,%a0
	move.l %d0,(%a0)
.L15:
	move.l %d4,%d0
	movm.l -40(%fp),#0x3cfc
	unlk %fp
	rts
	.size	strtoul, .-strtoul
	.align	2
	.globl	atoi
	.type	atoi, @function
atoi:
	link.w %fp,#0
	clr.l -(%sp)
	clr.l -(%sp)
	move.l 8(%fp),-(%sp)
	jbsr strtoul
	unlk %fp
	rts
	.size	atoi, .-atoi
	.comm	my_errno,2,2
	.ident	"GCC: (GNU) 4.1.1"
