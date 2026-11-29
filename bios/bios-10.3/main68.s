#NO_APP
	.file	"main68.c"
	.text
	.align	2
	.type	fromhex, @function
fromhex:
	link.w %fp,#0
	move.b 11(%fp),%d1
	move.b %d1,%d0
	add.b #-48,%d0
	cmp.b #9,%d0
	jbhi .L2
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	lea (-48,%a0),%a0
	jbra .L4
.L2:
	move.b %d1,%d0
	add.b #-97,%d0
	cmp.b #5,%d0
	jbhi .L5
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	lea (-87,%a0),%a0
	jbra .L4
.L5:
	move.b %d1,%d0
	add.b #-65,%d0
	cmp.b #5,%d0
	jbls .L7
	move.w #-1,%a0
	jbra .L4
.L7:
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	lea (-55,%a0),%a0
.L4:
	move.l %a0,%d0
	unlk %fp
	rts
	.size	fromhex, .-fromhex
	.align	2
	.globl	do_remark
	.type	do_remark, @function
do_remark:
	link.w %fp,#0
	unlk %fp
	rts
	.size	do_remark, .-do_remark
	.align	2
	.globl	is_cmd_head
	.type	is_cmd_head, @function
is_cmd_head:
	link.w %fp,#0
	movm.l #0x3020,-(%sp)
	move.l 8(%fp),%a2
	move.l 12(%fp),%d3
	sub.l %a1,%a1
	moveq #1,%d2
	jbra .L13
.L14:
	move.b (%a2,%a1.l),%d1
	move.b %d1,%d0
	ext.w %d0
	move.w %d0,%a0
	lea (-32,%a0),%a0
	moveq #94,%d0
	cmp.l %a0,%d0
	jbcc .L15
	cmp.b #13,%d1
	jbeq .L15
	cmp.b #10,%d1
	jbeq .L15
	cmp.b #9,%d1
	seq %d0
	ext.w %d0
	ext.l %d0
	neg.l %d0
	jbra .L19
.L15:
	moveq #1,%d0
.L19:
	and.l %d0,%d2
	addq.l #1,%a1
.L13:
	cmp.l %a1,%d3
	jble .L20
	tst.l %d2
	jbne .L14
.L20:
	move.l %d2,%d0
	movm.l (%sp)+,#0x40c
	unlk %fp
	rts
	.size	is_cmd_head, .-is_cmd_head
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"Limiting to %d arguments.\n"
	.text
	.align	2
	.globl	execute_cmd
	.type	execute_cmd, @function
execute_cmd:
	link.w %fp,#-164
	move.l %a2,-(%sp)
	move.l %d2,-(%sp)
	move.l 12(%fp),%a2
	moveq #0,%d2
	lea (-164,%fp),%a0
	jbra .L24
.L25:
	addq.l #4,%a0
	moveq #40,%d0
	cmp.l %d2,%d0
	jbne .L24
	pea 40.w
	pea .LC0
	jbsr cprintf
	clr.b (%a2)
	addq.l #8,%sp
	jbra .L27
.L24:
	tst.b (%a2)
	jbne .L42
	jbra .L27
.L29:
	addq.l #1,%a2
.L42:
	move.b (%a2),%d0
	cmp.b #32,%d0
	jbeq .L29
	cmp.b #9,%d0
	jbeq .L29
	move.l %a2,(%a0)
	addq.l #1,%d2
	jbra .L32
.L33:
	addq.l #1,%a2
.L32:
	move.b (%a2),%d0
	jbeq .L25
	cmp.b #32,%d0
	jbeq .L43
	cmp.b #9,%d0
	jbne .L33
	jbra .L43
.L37:
	clr.b (%a2)+
.L43:
	move.b (%a2),%d0
	cmp.b #32,%d0
	jbeq .L37
	cmp.b #9,%d0
	jbeq .L37
	jbra .L25
.L27:
	move.l %d2,%a0
	add.l %d2,%a0
	add.l %a0,%a0
	add.l %fp,%a0
	lea (-164,%a0),%a0
	clr.w (%a0)
	clr.w 2(%a0)
	move.l %d2,-(%sp)
	pea -164(%fp)
	move.l 8(%fp),%a0
	jbsr (%a0)
	move.l -172(%fp),%d2
	move.l -168(%fp),%a2
	unlk %fp
	rts
	.size	execute_cmd, .-execute_cmd
	.section	.rodata.str1.1
.LC1:
	.string	"\nBuilt-in commands:\n"
.LC2:
	.string	"%12s : %s\n"
.LC3:
	.string	"\nCommand syntax:  [u|s] [<builtin>|<file[.ext]>] [<args> ...]\n    <file[.ext]> may be *.CMD *.OUT *.68K *.SYS *.ELF  (all with Magic ID)\n\n"
	.text
	.align	2
	.globl	help
	.type	help, @function
help:
	link.w %fp,#0
	move.l %a2,-(%sp)
	move.l %d2,-(%sp)
	pea .LC1
	jbsr cprintf
	addq.l #4,%sp
	sub.l %a2,%a2
	jbra .L45
.L46:
	lea cmd_table+16,%a0
	move.w (%a0,%a2.l),%d2
	move.w %d2,%d1
	swap %d1
	mov.w 2(%a0,%a2.l),%d1
	move.l %d1,-(%sp)
	move.l %d0,-(%sp)
	pea .LC2
	jbsr (%a1)
	lea (20,%a2),%a2
	lea (12,%sp),%sp
.L45:
	lea cmd_table,%a0
	move.w (%a0,%a2.l),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a0,%a2.l),%d0
	lea cprintf,%a1
	tst.l %d0
	jbne .L46
	pea .LC3
	jbsr (%a1)
	addq.l #4,%sp
	move.l -8(%fp),%d2
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	help, .-help
	.section	.rodata.str1.1
.LC4:
	.string	"Error: %s\n"
.LC5:
	.string	"Error: Unknown error %d. Hold tight.\n"
	.text
	.align	2
	.globl	f_perror
	.type	f_perror, @function
f_perror:
	link.w %fp,#0
	move.l 8(%fp),%d0
	lea cprintf,%a1
	moveq #19,%d1
	cmp.l %d0,%d1
	jblt .L50
	add.l %d0,%d0
	add.l %d0,%d0
	lea fatfs_errmsg.2219,%a0
	move.l (%a0,%d0.l),-(%sp)
	pea .LC4
	jbra .L54
.L50:
	move.l %d0,-(%sp)
	pea .LC5
.L54:
	jbsr (%a1)
	addq.l #8,%sp
	unlk %fp
	rts
	.size	f_perror, .-f_perror
	.section	.rodata.str1.1
.LC6:
	.string	"(%s)  %4d-%02d-%02d  at  %2d:%02d:%02d\n"
	.text
	.align	2
	.globl	do_today
	.type	do_today, @function
do_today:
	link.w %fp,#-8
	move.l %d2,-(%sp)
	pea 2.w
	jbsr daytime_c
	move.l %d1,%d2
	clr.w %d2
	swap %d2
	move.w %d2,-4(%fp)
	move.w %d1,-2(%fp)
	move.l %d0,%d2
	clr.w %d2
	swap %d2
	move.w %d2,-8(%fp)
	and.l #65535,%d0
	move.w %d0,-6(%fp)
	moveq #0,%d2
	move.b -1(%fp),%d2
	move.l %d2,-(%sp)
	moveq #0,%d2
	move.b -2(%fp),%d2
	move.l %d2,-(%sp)
	moveq #0,%d2
	move.w -4(%fp),%d2
	move.l %d2,-(%sp)
	lsr.l #4,%d0
	moveq #0,%d1
	not.b %d1
	and.l %d0,%d1
	move.l %d1,-(%sp)
	move.b -6(%fp),%d0
	lsr.l #4,%d0
	moveq #15,%d1
	and.l %d0,%d1
	move.l %d1,-(%sp)
	moveq #0,%d0
	move.w -8(%fp),%d0
	move.l %d0,-(%sp)
	move.b -5(%fp),%d0
	lsl.l #2,%d0
	moveq #60,%d1
	and.l %d1,%d0
	lea dow,%a0
	move.l (%a0,%d0.l),-(%sp)
	pea .LC6
	jbsr cprintf
	lea (36,%sp),%sp
	move.l -12(%fp),%d2
	unlk %fp
	rts
	.size	do_today, .-do_today
	.section	.rodata.str1.1
.LC7:
	.string	"No DSKY front panel at port 0x%02x\n"
.LC8:
	.string	"0:/BOOT.CMD"
	.text
	.align	2
	.globl	do_panel
	.type	do_panel, @function
do_panel:
	link.w %fp,#-72
	move.l %a2,-(%sp)
	clr.l -4(%fp)
	jbsr dsky_present
	tst.l %d0
	jbne .L58
	pea 6.w
	pea .LC7
	jbsr cprintf
	jbra .L63
.L58:
	pea .LC8
	pea -4(%fp)
	pea 64.w
	lea (-68,%fp),%a2
	move.l %a2,-(%sp)
	jbsr dsky_menu
	lea (16,%sp),%sp
	tst.l %d0
	jbeq .L62
	move.l %a2,-(%sp)
	pea handle_any_command
	jbsr execute_cmd
.L63:
	addq.l #8,%sp
.L62:
	move.l -76(%fp),%a2
	unlk %fp
	rts
	.size	do_panel, .-do_panel
	.align	2
	.globl	readline
	.type	readline, @function
readline:
	link.w %fp,#-8
	movm.l #0x3820,-(%sp)
	move.l 8(%fp),%a2
	move.l 12(%fp),%d4
	move.l 16(%fp),%d3
	moveq #0,%d2
	jbra .L84
.L66:
	pea -6(%fp)
	pea 1.w
	pea -1(%fp)
	move.l %d3,-(%sp)
	jbsr f_read
	lea (16,%sp),%sp
	tst.l %d0
	jbne .L67
	move.b #1,%d0
	cmp.l -6(%fp),%d0
	jbeq .L69
.L67:
	clr.b (%a2,%d2.l)
	tst.l %d2
	jbne .L70
	moveq #-1,%d2
	jbra .L70
.L69:
	move.b -1(%fp),%d0
	cmp.b #10,%d0
	jbeq .L83
	tst.b %d0
	jbeq .L83
	cmp.b #13,%d0
	jbeq .L84
	move.b %d0,(%a2,%d2.l)
	addq.l #1,%d2
.L84:
	move.l %d4,%d0
	subq.l #1,%d0
	cmp.l %d2,%d0
	jbhi .L66
.L83:
	clr.b (%a2,%d2.l)
.L70:
	move.l %d2,%d0
	movm.l -24(%fp),#0x41c
	unlk %fp
	rts
	.size	readline, .-readline
	.section	.rodata.str1.1
.LC9:
	.string	"%s\n"
	.text
	.align	2
	.globl	load_command_file
	.type	load_command_file, @function
load_command_file:
	link.w %fp,#0
	move.l %d3,-(%sp)
	move.l %d2,-(%sp)
	move.l 16(%fp),%d3
	move.w cmd_level,%d0
	addq.w #1,%d0
	move.w %d0,cmd_level
	cmp.w #4,%d0
	jbls .L100
	moveq #0,%d0
	jbra .L88
.L100:
	move.l %d3,-(%sp)
	pea 256.w
	pea cmd_buffer+4
	jbsr readline
	move.l %d0,%d2
	lea (12,%sp),%sp
	moveq #-1,%d0
	cmp.l %d2,%d0
	jbeq .L89
	pea cmd_buffer+4
	pea .LC9
	jbsr cprintf
	addq.l #8,%sp
	cmp.b #35,cmd_buffer+4.l
	jbeq .L100
	tst.l %d2
	jbeq .L100
	pea cmd_buffer+4
	pea handle_any_command
	jbsr execute_cmd
	addq.l #8,%sp
	jbra .L100
.L89:
	subq.w #1,cmd_level
	moveq #1,%d0
.L88:
	move.l -8(%fp),%d2
	move.l -4(%fp),%d3
	unlk %fp
	rts
	.size	load_command_file, .-load_command_file
	.align	2
	.globl	extend_filename
	.type	extend_filename, @function
extend_filename:
	link.w %fp,#0
	movm.l #0x3030,-(%sp)
	move.l 8(%fp),%a3
	move.l (%a3),%d2
	clr.l -(%sp)
	move.l %d2,-(%sp)
	jbsr f_stat
	addq.l #8,%sp
	tst.l %d0
	jbeq .L102
	move.l %d2,-(%sp)
	jbsr strlen
	addq.l #4,%sp
	move.l %d0,%a2
	lea (%a2,%d2.l),%a0
	jbra .L104
.L105:
	cmp.l %a0,%d2
	jbeq .L106
	move.b (%a0),%d0
	cmp.b #47,%d0
	jbeq .L106
	cmp.b #58,%d0
	jbeq .L106
	cmp.b #92,%d0
	jbne .L110
.L106:
	move.l %d2,%d3
	subq.l #4,%d3
	move.l %d2,-(%sp)
	move.l %d3,-(%sp)
	jbsr strcpy
	move.l %d3,(%a3)
	lea (%a2,%d3.l),%a0
	move.b #46,(%a0)+
	move.l %a0,%a3
	lea exts,%a2
	addq.l #8,%sp
	jbra .L111
.L112:
	move.l %d0,-(%sp)
	move.l %a3,-(%sp)
	jbsr strcpy
	clr.l -(%sp)
	move.l %d3,-(%sp)
	jbsr f_stat
	addq.l #4,%a2
	lea (16,%sp),%sp
	tst.l %d0
	jbne .L111
	move.l %d3,%d2
	jbra .L102
.L111:
	move.l (%a2),%d0
	jbne .L112
	clr.b -1(%a3)
	jbra .L115
.L110:
	cmp.b #46,%d0
	jbeq .L115
.L104:
	subq.l #1,%a0
	cmp.w #0,%a0
	jbne .L105
.L115:
	moveq #0,%d2
.L102:
	move.l %d2,%d0
	movm.l -16(%fp),#0xc0c
	unlk %fp
	rts
	.size	extend_filename, .-extend_filename
	.section	.rodata.str1.1
.LC10:
	.string	"Cannot use drive %s\n"
.LC11:
	.string	"s"
.LC12:
	.string	""
.LC13:
	.string	"%s: takes exactly %d argument%s\n"
.LC14:
	.string	"%s: takes %d to %d arguments\n"
	.text
	.align	2
	.globl	handle_cmd_builtin
	.type	handle_cmd_builtin, @function
handle_cmd_builtin:
	link.w %fp,#0
	movm.l #0x2030,-(%sp)
	move.l 8(%fp),%a3
	move.l 12(%fp),%d2
	moveq #1,%d0
	cmp.l %d2,%d0
	jbne .L120
	move.l (%a3),%a2
	move.l %a2,-(%sp)
	jbsr strlen
	addq.l #4,%sp
	cmp.b #58,-1(%a2,%d0.l)
	jbne .L120
	move.l %a2,-(%sp)
	jbsr f_chdrive
	addq.l #4,%sp
	tst.l %d0
	jbne .L123
	move.b #1,%d0
	jbra .L125
.L123:
	move.l %d0,-(%sp)
	jbsr f_perror
	move.l (%a3),-(%sp)
	pea .LC10
	jbsr cprintf
	moveq #1,%d0
	lea (12,%sp),%sp
	jbra .L125
.L126:
	move.l %d0,-(%sp)
	move.l (%a3),-(%sp)
	jbsr my_strcasecmp
	addq.l #8,%sp
	tst.l %d0
	jbne .L127
	move.l %d2,%d1
	subq.l #1,%d1
	move.w 4(%a2),%a0
	move.w %a0,%d2
	swap %d2
	mov.w 6(%a2),%d2
	cmp.l %d1,%d2
	jbgt .L129
	move.w 8(%a2),%a0
	move.w %a0,%d0
	swap %d0
	mov.w 10(%a2),%d0
	tst.l %d0
	jbeq .L131
	cmp.l %d1,%d0
	jblt .L129
.L131:
	move.w 12(%a2),%a0
	move.w %a0,%d0
	swap %d0
	mov.w 14(%a2),%d0
	move.l %d1,-(%sp)
	pea 4(%a3)
	move.l %d0,%a0
	jbsr (%a0)
	moveq #1,%d0
	addq.l #8,%sp
	jbra .L125
.L129:
	move.w 8(%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 10(%a2),%d0
	cmp.l %d2,%d0
	jbne .L133
	move.l #.LC11,%d0
	moveq #1,%d1
	cmp.l %d2,%d1
	jbne .L137
	move.l #.LC12,%d0
.L137:
	move.l %d0,-(%sp)
	move.l %d2,-(%sp)
	move.l (%a3),-(%sp)
	pea .LC13
	jbra .L141
.L133:
	move.l %d0,-(%sp)
	move.l %d2,-(%sp)
	move.l (%a3),-(%sp)
	pea .LC14
.L141:
	jbsr cprintf
	moveq #1,%d0
	lea (16,%sp),%sp
	jbra .L125
.L127:
	lea (20,%a2),%a2
	jbra .L138
.L120:
	lea cmd_table,%a2
.L138:
	move.w (%a2),%a0
	move.w %a0,%d0
	swap %d0
	mov.w 2(%a2),%d0
	tst.l %d0
	jbne .L126
.L125:
	movm.l -12(%fp),#0xc04
	unlk %fp
	rts
	.size	handle_cmd_builtin, .-handle_cmd_builtin
	.section	.rodata.str1.1
.LC15:
	.string	"f_opendir(\"%s\"): "
.LC16:
	.string	"f_readdir(): "
.LC17:
	.string	"         %04d-%02d-%02d %02d:%02d %s/"
.LC18:
	.string	" "
.LC19:
	.string	"%8d %04d-%02d-%02d %02d:%02d %-12s"
.LC20:
	.string	"\n"
.LC21:
	.string	"  "
.LC22:
	.string	"f_closedir(): "
	.text
	.align	2
	.globl	do_ls
	.type	do_ls, @function
do_ls:
	link.w %fp,#-52
	movm.l #0x3820,-(%sp)
	move.l #.LC12,%d3
	tst.l 12(%fp)
	jbeq .L145
	move.l 8(%fp),%a0
	move.l (%a0),%d3
.L145:
	move.l %d3,-(%sp)
	pea -50(%fp)
	jbsr f_opendir
	move.l %d0,%d2
	addq.l #8,%sp
	jbeq .L146
	move.l %d3,-(%sp)
	pea .LC15
	jbsr cprintf
	move.l %d2,-(%sp)
	jbsr f_perror
	lea (12,%sp),%sp
	jbra .L167
.L168:
	pea .LC16
	jbsr cprintf
	move.l %d2,-(%sp)
	jbsr f_perror
	addq.l #8,%sp
	jbra .L152
.L146:
	moveq #1,%d3
.L149:
	pea -22(%fp)
	pea -50(%fp)
	jbsr f_readdir
	move.l %d0,%d2
	addq.l #8,%sp
	jbne .L168
	tst.b -13(%fp)
	jbeq .L152
	move.b -14(%fp),%d4
	moveq #16,%d0
	and.l %d0,%d4
	lea cprintf,%a0
	move.w -16(%fp),%d1
	move.w -18(%fp),%d0
	lea (-13,%fp),%a2
	tst.l %d4
	jbeq .L154
	move.l %a2,-(%sp)
	lsr.w #5,%d1
	move.b #63,%d2
	and.l %d1,%d2
	move.l %d2,-(%sp)
	lsr.w #6,%d1
	moveq #31,%d2
	and.l %d1,%d2
	move.l %d2,-(%sp)
	moveq #31,%d1
	and.l %d0,%d1
	move.l %d1,-(%sp)
	lsr.w #5,%d0
	moveq #15,%d2
	and.l %d0,%d2
	move.l %d2,-(%sp)
	lsr.w #4,%d0
	moveq #127,%d1
	and.l %d1,%d0
	move.l %d0,%a1
	pea 1980(%a1)
	pea .LC17
	jbsr (%a0)
	move.l %a2,-(%sp)
	jbsr strlen
	move.l %d0,%d2
	lea (32,%sp),%sp
	jbra .L156
.L157:
	pea .LC18
	jbsr cprintf
	addq.l #1,%d2
	addq.l #4,%sp
.L156:
	moveq #11,%d0
	cmp.l %d2,%d0
	jbge .L157
	jbra .L158
.L154:
	move.l %a2,-(%sp)
	lsr.w #5,%d1
	moveq #63,%d2
	and.l %d1,%d2
	move.l %d2,-(%sp)
	lsr.w #6,%d1
	moveq #31,%d2
	and.l %d1,%d2
	move.l %d2,-(%sp)
	moveq #31,%d1
	and.l %d0,%d1
	move.l %d1,-(%sp)
	lsr.w #5,%d0
	moveq #15,%d2
	and.l %d0,%d2
	move.l %d2,-(%sp)
	lsr.w #4,%d0
	moveq #127,%d1
	and.l %d1,%d0
	move.l %d0,%a1
	pea 1980(%a1)
	move.w -22(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -20(%fp),%d0
	move.l %d0,-(%sp)
	pea .LC19
	jbsr (%a0)
	lea (32,%sp),%sp
.L158:
	tst.l %d3
	jbne .L159
	pea .LC20
	jbsr cprintf
	jbra .L169
.L159:
	lea cprintf,%a0
	tst.l %d4
	jbne .L162
	pea .LC21
	jbra .L170
.L162:
	pea .LC18
.L170:
	jbsr (%a0)
.L169:
	addq.l #4,%sp
	tst.l %d3
	seq %d0
	ext.w %d0
	move.w %d0,%d3
	ext.l %d3
	neg.l %d3
	jbra .L149
.L152:
	tst.l %d3
	jbne .L164
	pea .LC20
	jbsr cprintf
	addq.l #4,%sp
.L164:
	pea -50(%fp)
	jbsr f_closedir
	move.l %d0,%d2
	addq.l #4,%sp
	jbeq .L167
	pea .LC22
	jbsr cprintf
	move.l %d2,-(%sp)
	jbsr f_perror
	addq.l #8,%sp
.L167:
	movm.l -68(%fp),#0x41c
	unlk %fp
	rts
	.size	do_ls, .-do_ls
	.align	2
	.globl	do_cd
	.type	do_cd, @function
do_cd:
	link.w %fp,#0
	move.l 8(%fp),%a0
	move.l (%a0),-(%sp)
	jbsr f_chdir
	addq.l #4,%sp
	tst.l %d0
	jbeq .L174
	move.l %d0,-(%sp)
	jbsr f_perror
	addq.l #4,%sp
.L174:
	unlk %fp
	rts
	.size	do_cd, .-do_cd
	.section	.rodata.str1.1
.LC23:
	.string	"Ambiguous value: \"%s\" (odd length).\n"
.LC24:
	.string	"Bad hex character \"%c\" in value \"%s\".\n"
	.text
	.align	2
	.globl	do_writemem
	.type	do_writemem, @function
do_writemem:
	link.w %fp,#0
	movm.l #0x3e3c,-(%sp)
	move.l 8(%fp),%d5
	move.l 12(%fp),%d6
	pea 16.w
	clr.l -(%sp)
	move.l %d5,%a5
	move.l (%a5)+,-(%sp)
	jbsr strtoul
	move.l %d0,%d4
	moveq #1,%d3
	lea (12,%sp),%sp
	jbra .L176
.L177:
	move.l (%a5),%a3
	move.l %a3,-(%sp)
	jbsr strlen
	addq.l #4,%sp
	move.l %d0,%d2
	moveq #1,%d0
	cmp.l %d2,%d0
	jbeq .L178
	btst #0,%d2
	jbeq .L178
	move.l %a3,-(%sp)
	pea .LC23
	jbsr cprintf
	addq.l #8,%sp
	jbra .L195
.L182:
	move.b (%a3,%a2.l),%d0
	ext.w %d0
	move.w %d0,%a4
	move.l %a4,-(%sp)
	jbsr fromhex
	addq.l #4,%sp
	tst.l %d0
	jbge .L183
	move.l %a3,-(%sp)
	move.l %a4,-(%sp)
	pea .LC24
	jbsr cprintf
	lea (12,%sp),%sp
	jbra .L195
.L183:
	addq.l #1,%a2
	jbra .L185
.L178:
	sub.l %a2,%a2
.L185:
	cmp.l %a2,%d2
	jbgt .L182
	addq.l #1,%d3
	addq.l #4,%a5
.L176:
	cmp.l %d3,%d6
	jbgt .L177
	move.l %d4,%d3
	move.l %d5,%a5
	addq.l #4,%a5
	moveq #1,%d5
	jbra .L188
.L189:
	move.l (%a5),%d2
	move.l %d2,-(%sp)
	jbsr strlen
	addq.l #4,%sp
	move.l %d0,%d4
	moveq #2,%d0
	cmp.l %d4,%d0
	jbge .L190
	sub.l %a4,%a4
	jbra .L192
.L190:
	pea 16.w
	clr.l -(%sp)
	move.l %d2,-(%sp)
	jbsr strtoul
	move.l %d3,%a0
	addq.l #1,%d3
	move.b %d0,(%a0)+
	lea (12,%sp),%sp
	jbra .L193
.L194:
	move.l %a4,%a3
	add.l (%a5),%a3
	move.b (%a3),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	lea fromhex,%a2
	jbsr (%a2)
	move.l %d0,%d2
	lsl.l #4,%d2
	move.b 1(%a3),%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,(%sp)
	jbsr (%a2)
	addq.l #4,%sp
	or.b %d2,%d0
	move.l %d3,%a0
	addq.l #1,%d3
	move.b %d0,(%a0)+
	addq.l #2,%a4
.L192:
	cmp.l %a4,%d4
	jbgt .L194
.L193:
	addq.l #1,%d5
	addq.l #4,%a5
.L188:
	cmp.l %d5,%d6
	jbgt .L189
.L195:
	movm.l -36(%fp),#0x3c7c
	unlk %fp
	rts
	.size	do_writemem, .-do_writemem
	.section	.rodata.str1.1
.LC25:
	.string	"Please specify the load address as an argument (in hex).\n"
.LC26:
	.string	"Loading flat binary at 0x%x\n"
.LC27:
	.string	"Unable to load file.\n"
	.text
	.align	2
	.globl	load_flat_executable
	.type	load_flat_executable, @function
load_flat_executable:
	link.w %fp,#-4
	movm.l #0x2030,-(%sp)
	move.l 16(%fp),%a2
	lea cprintf,%a3
	moveq #2,%d0
	cmp.l 12(%fp),%d0
	jbeq .L197
	pea .LC25
	jbsr (%a3)
	jbra .L204
.L197:
	pea 16.w
	clr.l -(%sp)
	move.l 8(%fp),%a0
	move.l 4(%a0),-(%sp)
	jbsr strtoul
	move.l %d0,%d2
	move.l %d0,-(%sp)
	pea .LC26
	jbsr (%a3)
	move.w 12(%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 14(%a2),%d0
	move.l %fp,%a0
	move.l %d0,-(%a0)
	move.l %a0,-(%sp)
	move.l %d0,-(%sp)
	move.l %d2,-(%sp)
	move.l %a2,-(%sp)
	jbsr f_read
	lea (36,%sp),%sp
	tst.l %d0
	jbne .L200
	move.w 12(%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 14(%a2),%d0
	cmp.l -4(%fp),%d0
	jbne .L200
	moveq #1,%d0
	jbra .L199
.L200:
	pea .LC27
	jbsr cprintf
.L204:
	moveq #0,%d0
	addq.l #4,%sp
.L199:
	movm.l -16(%fp),#0xc04
	unlk %fp
	rts
	.size	load_flat_executable, .-load_flat_executable
	.align	2
	.globl	do_dump
	.type	do_dump, @function
do_dump:
	link.w %fp,#0
	move.l %a2,-(%sp)
	move.l 8(%fp),%a2
	move.l 12(%fp),%d0
	moveq #1,%d1
	cmp.l %d0,%d1
	jbge .L206
	pea 16.w
	clr.l -(%sp)
	move.l 4(%a2),-(%sp)
	jbsr strtoul
	move.l %d0,dm_count
	lea (12,%sp),%sp
	jbra .L208
.L206:
	moveq #1,%d1
	cmp.l %d0,%d1
	jbne .L209
.L208:
	move.l (%a2),%a0
	cmp.b #42,(%a0)
	jbeq .L209
	pea 16.w
	clr.l -(%sp)
	move.l %a0,-(%sp)
	jbsr strtoul
	move.l %d0,dm_start
	lea (12,%sp),%sp
.L209:
	move.l dm_count,-(%sp)
	move.l dm_start,-(%sp)
	move.l dm_format,-(%sp)
	jbsr fmt_dump
	move.l dm_count,%d0
	add.l %d0,dm_start
	lea (12,%sp),%sp
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	do_dump, .-do_dump
	.align	2
	.globl	run_program
	.type	run_program, @function
run_program:
	link.w %fp,#0
	move.l h_m_a,%a0
	move.l %a0,-(%sp)
	pea -4096(%a0)
	move.l 12(%fp),-(%sp)
	tst.w 10(%fp)
	seq %d0
	ext.w %d0
	ext.l %d0
	neg.l %d0
	move.l %d0,-(%sp)
	jbsr _run_us_mode
	lea (16,%sp),%sp
	unlk %fp
	rts
	.size	run_program, .-run_program
	.section	.rodata.str1.1
.LC28:
	.string	"Cannot read ELF file header\n"
.LC29:
	.string	"Bad ELF header\n"
.LC30:
	.string	"Not a 32-bit ELF file.\n"
.LC31:
	.string	"ELF file is not an executable.\n"
.LC32:
	.string	"ELF file is not for 68000 processor.\n"
	.globl	__mulsi3
.LC33:
	.string	"Cannot read ELF program header.\n"
.LC34:
	.string	"ELF executable is dynamically linked.\n"
.LC35:
	.string	"Loading %d bytes from file offset 0x%x to memory at 0x%x\n"
.LC36:
	.string	"Unable to read segment from ELF file.\n"
.LC37:
	.string	"ELF executable requires an interpreter.\n"
.LC38:
	.string	"Linux kernel detected:"
.LC39:
	.string	" does not support KISS68030.\n"
.LC40:
	.string	" wrong bootinfo version.\n"
.LC41:
	.string	" creating bootinfo at 0x%x\n"
.LC42:
	.string	"initrd="
.LC43:
	.string	"Loading initrd \"%s\": %d bytes at 0x%x\n"
.LC44:
	.string	"Unable to load initrd.\n"
.LC45:
	.string	"COMMAND LINE: ||%s||\n"
.LC46:
	.string	"user"
.LC47:
	.string	"supervisor"
.LC48:
	.string	"Entry at 0x%x in %s mode\n"
.LC49:
	.string	"Unable to open \"%s\": No initrd.\n"
	.text
	.align	2
	.globl	load_elf_executable
	.type	load_elf_executable, @function
load_elf_executable:
	link.w %fp,#-828
	movm.l #0x3f3c,-(%sp)
	move.l 8(%fp),%d7
	move.l 16(%fp),%a4
	clr.l -(%sp)
	move.l %a4,-(%sp)
	jbsr f_lseek
	pea -4(%fp)
	pea 52.w
	pea -88(%fp)
	move.l %a4,-(%sp)
	jbsr f_read
	lea (24,%sp),%sp
	tst.l %d0
	jbne .L215
	move.b #52,%d0
	cmp.l -4(%fp),%d0
	jbeq .L217
.L215:
	pea .LC28
	jbra .L294
.L217:
	cmp.b #127,-88(%fp)
	jbne .L219
	cmp.b #69,-87(%fp)
	jbne .L219
	cmp.b #76,-86(%fp)
	jbne .L219
	cmp.b #70,-85(%fp)
	jbne .L219
	cmp.b #1,-82(%fp)
	jbeq .L224
.L219:
	pea .LC29
	jbra .L294
.L224:
	cmp.b #1,-84(%fp)
	jbne .L225
	cmp.b #2,-83(%fp)
	jbne .L225
	tst.b -81(%fp)
	jbne .L225
	tst.b -80(%fp)
	jbeq .L229
.L225:
	pea .LC30
	jbra .L294
.L229:
	cmp.w #2,-72(%fp)
	jbeq .L230
	pea .LC31
	jbra .L294
.L230:
	cmp.w #4,-70(%fp)
	jbne .L232
	moveq #0,%d4
	moveq #0,%d6
	move.w #-1,%a3
	moveq #0,%d3
	jbra .L234
.L232:
	pea .LC32
	jbra .L294
.L235:
	move.w -60(%fp),%d1
	move.w %d1,%d2
	swap %d2
	mov.w -58(%fp),%d2
	moveq #0,%d0
	move.w -46(%fp),%d0
	move.l %d0,-(%sp)
	move.l %d4,-(%sp)
	jbsr __mulsi3
	addq.l #8,%sp
	move.l %d2,%a0
	pea (%a0,%d0.l)
	move.l %a4,-(%sp)
	move.l #f_lseek,%d5
	move.l %d5,%a1
	jbsr (%a1)
	move.l %fp,%d2
	subq.l #4,%d2
	move.l %d2,-(%sp)
	pea 32.w
	pea -36(%fp)
	move.l %a4,-(%sp)
	lea f_read,%a5
	jbsr (%a5)
	lea (24,%sp),%sp
	tst.l %d0
	jbne .L236
	move.b #32,%d0
	cmp.l -4(%fp),%d0
	jbeq .L238
.L236:
	pea .LC33
	jbra .L294
.L238:
	move.w -36(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -34(%fp),%d0
	moveq #2,%d1
	cmp.l %d0,%d1
	jbeq .L241
	jbcs .L243
	move.b #1,%d1
	cmp.l %d0,%d1
	jbne .L239
	jbra .L240
.L243:
	moveq #3,%d1
	cmp.l %d0,%d1
	jbeq .L242
	move.b #5,%d1
	cmp.l %d0,%d1
	jbne .L239
.L241:
	pea .LC34
	jbra .L294
.L240:
	move.w -24(%fp),%a0
	move.w %a0,%d0
	swap %d0
	mov.w -22(%fp),%d0
	tst.l %d0
	jbne .L244
	move.w -32(%fp),%a1
	move.w %a1,%d0
	swap %d0
	mov.w -30(%fp),%d0
	add.l #4096,%d0
	move.l %d0,%d1
	clr.w %d1
	swap %d1
	move.w %d1,-32(%fp)
	move.w %d0,-30(%fp)
	clr.w -24(%fp)
	move.w #4096,-22(%fp)
	move.w -20(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -18(%fp),%d0
	add.l #-4096,%d0
	move.l %d0,%d1
	clr.w %d1
	swap %d1
	move.w %d1,-20(%fp)
	move.w %d0,-18(%fp)
	move.w -16(%fp),%a0
	move.w %a0,%d0
	swap %d0
	mov.w -14(%fp),%d0
	add.l #-4096,%d0
	move.l %d0,%d1
	clr.w %d1
	swap %d1
	move.w %d1,-16(%fp)
	move.w %d0,-14(%fp)
.L244:
	move.w -24(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -22(%fp),%d0
	move.l %d0,-(%sp)
	move.w -32(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -30(%fp),%d0
	move.l %d0,-(%sp)
	move.w -20(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -18(%fp),%d0
	move.l %d0,-(%sp)
	pea .LC35
	lea cprintf,%a2
	jbsr (%a2)
	move.w -32(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -30(%fp),%d0
	move.l %d0,-(%sp)
	move.l %a4,-(%sp)
	move.l %d5,%a0
	jbsr (%a0)
	move.l %d2,-(%sp)
	move.w -20(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -18(%fp),%d0
	move.l %d0,-(%sp)
	move.w -24(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -22(%fp),%d0
	move.l %d0,-(%sp)
	move.l %a4,-(%sp)
	jbsr (%a5)
	lea (40,%sp),%sp
	tst.l %d0
	jbne .L246
	move.l -4(%fp),%a0
	move.w -20(%fp),%a1
	move.w %a1,%d0
	swap %d0
	mov.w -18(%fp),%d0
	cmp.l %a0,%d0
	jbeq .L248
.L246:
	pea .LC36
	jbsr (%a2)
	jbra .L295
.L248:
	move.w -16(%fp),%d0
	move.w %d0,%d1
	swap %d1
	mov.w -14(%fp),%d1
	cmp.l %d1,%a0
	jbcc .L249
	move.w -24(%fp),%a1
	move.w %a1,%d0
	swap %d0
	mov.w -22(%fp),%d0
	sub.l %a0,%d1
	move.l %d1,-(%sp)
	clr.l -(%sp)
	pea (%a0,%d0.l)
	jbsr memset
	lea (12,%sp),%sp
.L249:
	move.w -24(%fp),%d0
	move.w %d0,%d1
	swap %d1
	mov.w -22(%fp),%d1
	cmp.l %a3,%d1
	jbcc .L251
	move.l %d1,%a3
.L251:
	move.w -20(%fp),%a0
	move.w %a0,%d0
	swap %d0
	mov.w -18(%fp),%d0
	add.l %d1,%d0
	cmp.l %d0,%d6
	jbcs .L252
	jbra .L293
.L242:
	pea .LC37
	jbra .L294
.L252:
	move.l %d0,%d6
.L293:
	moveq #1,%d3
.L239:
	addq.l #1,%d4
.L234:
	moveq #0,%d0
	move.w -44(%fp),%d0
	cmp.l %d4,%d0
	jbgt .L235
	tst.l %d3
	jbne .L255
	moveq #1,%d0
	jbra .L218
.L255:
	move.b 2(%a3),%d0
	lsl.w #8,%d0
	swap %d0
	clr.w %d0
	moveq #0,%d1
	move.b 3(%a3),%d1
	swap %d1
	clr.w %d1
	or.l %d0,%d1
	moveq #0,%d0
	move.b 4(%a3),%d0
	lsl.l #8,%d0
	or.l %d1,%d0
	or.b 5(%a3),%d0
	cmp.l #1112102426,%d0
	jbne .L257
	pea .LC38
	jbsr cprintf
	addq.l #4,%sp
	move.l %a3,%a0
.L259:
	move.b 6(%a0),%d1
	lsl.w #8,%d1
	swap %d1
	clr.w %d1
	moveq #0,%d0
	move.b 7(%a0),%d0
	swap %d0
	clr.w %d0
	or.l %d1,%d0
	moveq #0,%d1
	move.b 8(%a0),%d1
	lsl.l #8,%d1
	or.l %d0,%d1
	or.b 9(%a0),%d1
	tst.l %d1
	jbeq .L292
	cmp.l #1653,%d1
	jbne .L262
	move.b 10(%a0),%d0
	lsl.w #8,%d0
	swap %d0
	clr.w %d0
	moveq #0,%d1
	move.b 11(%a0),%d1
	swap %d1
	clr.w %d1
	or.l %d0,%d1
	moveq #0,%d0
	move.b 12(%a0),%d0
	lsl.l #8,%d0
	or.l %d1,%d0
	or.b 13(%a0),%d0
	lea cprintf,%a4
	cmp.l #131072,%d0
	jbeq .L264
	pea .LC40
	jbsr (%a4)
	jbra .L295
.L262:
	addq.l #8,%a0
	jbra .L259
.L264:
	move.l %d6,%a2
	lea (4095,%a2),%a2
	move.l %a2,%d0
	and.w #61440,%d0
	move.l %d0,%a2
	move.l %d0,-(%sp)
	pea .LC41
	jbsr (%a4)
	move.w #1,(%a2)
	clr.w 4(%a2)
	move.w #1653,6(%a2)
	move.w #8,2(%a2)
	addq.l #8,%a2
	move.w #2,(%a2)
	clr.w 4(%a2)
	move.w #2,6(%a2)
	move.w #8,2(%a2)
	lea (8,%a2),%a0
	move.w #4,(%a0)
	clr.w 4(%a0)
	move.w #2,6(%a0)
	move.w #8,2(%a0)
	addq.l #8,%a0
	move.w #3,(%a0)
	clr.w 4(%a0)
	clr.w 6(%a0)
	move.w #8,2(%a0)
	addq.l #8,%a0
	move.w #5,(%a0)
	move.w #12,2(%a0)
	lea (28,%a2),%a2
	clr.w (%a2)
	clr.w 2(%a2)
	move.w h_m_a,4(%a2)
	move.w h_m_a+2,6(%a2)
	moveq #0,%d0
	move.w 2(%a0),%d0
	lea (%a0,%d0.l),%a3
	clr.b -288(%fp)
	move.l %d7,%a2
	addq.l #4,%a2
	moveq #1,%d2
	moveq #0,%d3
	addq.l #8,%sp
	jbra .L266
.L267:
	pea 7.w
	pea .LC42
	move.l (%a2),-(%sp)
	jbsr my_strncasecmp
	lea (12,%sp),%sp
	tst.l %d0
	jbne .L268
	move.l (%a2),%d3
	addq.l #7,%d3
	jbra .L270
.L268:
	tst.b -288(%fp)
	jbeq .L271
	pea .LC18
	pea -288(%fp)
	jbsr strcat
	addq.l #8,%sp
.L271:
	pea 200.w
	move.l (%a2),-(%sp)
	pea -288(%fp)
	jbsr strncat
	lea (12,%sp),%sp
.L270:
	addq.l #1,%d2
	addq.l #4,%a2
.L266:
	cmp.l 12(%fp),%d2
	jblt .L267
	move.l %fp,%d2
	add.l #-288,%d2
	move.l %d2,-(%sp)
	jbsr strlen
	addq.l #4,%d0
	moveq #-4,%d1
	and.l %d1,%d0
	move.w #7,(%a3)
	move.w %d0,%a0
	addq.w #4,%a0
	move.w %a0,2(%a3)
	move.l %d0,(%sp)
	move.l %d2,-(%sp)
	pea 4(%a3)
	jbsr memcpy
	moveq #0,%d0
	move.w 2(%a3),%d0
	add.l %d0,%a3
	lea (12,%sp),%sp
	tst.l %d3
	jbeq .L274
	pea 1.w
	move.l %d3,-(%sp)
	add.l #-540,%d2
	move.l %d2,-(%sp)
	jbsr f_open
	lea (12,%sp),%sp
	lea cprintf,%a4
	tst.l %d0
	jbne .L276
	move.w #6,(%a3)
	move.w #12,2(%a3)
	lea (4,%a3),%a2
	move.l %a3,%d0
	add.l #4095,%d0
	and.w #61440,%d0
	add.l #4194304,%d0
	move.l %d0,%d1
	clr.w %d1
	swap %d1
	move.w %d1,(%a2)
	move.w %d0,2(%a2)
	move.w -816(%fp),%a1
	move.w %a1,%d1
	swap %d1
	mov.w -814(%fp),%d1
	move.l %d1,%d0
	clr.w %d0
	swap %d0
	move.w %d0,4(%a2)
	move.w %d1,6(%a2)
	move.w (%a2),%a0
	move.w %a0,%d0
	swap %d0
	mov.w 2(%a2),%d0
	move.l %d0,-(%sp)
	move.l %d1,-(%sp)
	move.l %d3,-(%sp)
	pea .LC43
	jbsr (%a4)
	pea -4(%fp)
	move.w 4(%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 6(%a2),%d0
	move.l %d0,-(%sp)
	move.w (%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a2),%d0
	move.l %d0,-(%sp)
	move.l %d2,-(%sp)
	jbsr f_read
	lea (32,%sp),%sp
	tst.l %d0
	jbne .L278
	move.w 4(%a2),%a0
	move.w %a0,%d0
	swap %d0
	mov.w 6(%a2),%d0
	cmp.l -4(%fp),%d0
	jbeq .L280
.L278:
	pea .LC44
	jbsr (%a4)
	addq.l #4,%sp
	jbra .L281
.L280:
	moveq #0,%d0
	move.w 2(%a3),%d0
	add.l %d0,%a3
.L281:
	pea -828(%fp)
	jbsr f_close
	addq.l #4,%sp
.L274:
	clr.w (%a3)
	move.w #4,2(%a3)
	jbsr cpu_cache_disable
	jbra .L282
.L257:
	move.l usermode,%d3
	clr.b -288(%fp)
	move.l %d7,%a2
	move.w #1,%a3
	jbra .L283
.L284:
	pea .LC18
	move.l %d2,-(%sp)
	jbsr strcat
	pea 200.w
	move.l (%a2),-(%sp)
	move.l %d2,-(%sp)
	jbsr strncat
	addq.l #1,%a3
	lea (20,%sp),%sp
.L283:
	addq.l #4,%a2
	move.l %fp,%d2
	add.l #-288,%d2
	cmp.l 12(%fp),%a3
	jblt .L284
	move.l %d2,-(%sp)
	pea .LC45
	jbsr cprintf
	move.l %d2,0.w
	move.w -64(%fp),%a1
	move.w %a1,%d1
	swap %d1
	mov.w -62(%fp),%d1
	addq.l #8,%sp
	move.l %d1,%a0
	cmp.l #352698590,(%a0)
	jbne .L286
	addq.l #4,%d1
	move.l %d1,%d0
	clr.w %d0
	swap %d0
	move.w %d0,-64(%fp)
	move.w %d1,-62(%fp)
	jbra .L282
.L286:
	move.l #.LC46,%d0
	tst.l %d3
	jbne .L290
.L288:
	move.l #.LC47,%d0
.L290:
	move.l %d0,-(%sp)
	move.w -64(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -62(%fp),%d0
	move.l %d0,-(%sp)
	pea .LC48
	jbsr cprintf
	move.w -64(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -62(%fp),%d0
	move.l %d0,-(%sp)
	move.w %d3,-(%sp)
	clr.w -(%sp)
	jbsr run_program
	moveq #1,%d0
	lea (20,%sp),%sp
	jbra .L218
.L276:
	move.l %d3,-(%sp)
	pea .LC49
	jbsr (%a4)
	addq.l #8,%sp
	jbra .L274
.L282:
	moveq #0,%d3
	jbra .L288
.L292:
	pea .LC39
.L294:
	jbsr cprintf
.L295:
	moveq #0,%d0
	addq.l #4,%sp
.L218:
	movm.l -868(%fp),#0x3cfc
	unlk %fp
	rts
	.size	load_elf_executable, .-load_elf_executable
	.align	2
	.globl	do_execute
	.type	do_execute, @function
do_execute:
	link.w %fp,#0
	move.l %d2,-(%sp)
	pea 16.w
	clr.l -(%sp)
	move.l 8(%fp),%a0
	move.l (%a0),-(%sp)
	jbsr strtoul
	move.l %d0,%d2
	lea (12,%sp),%sp
	move.l #.LC46,%d0
	tst.l usermode
	jbne .L299
	move.l #.LC47,%d0
.L299:
	move.l %d0,-(%sp)
	move.l %d2,-(%sp)
	pea .LC48
	jbsr cprintf
	move.l %d2,-(%sp)
	moveq #0,%d0
	move.w usermode+2,%d0
	move.l %d0,-(%sp)
	jbsr run_program
	lea (20,%sp),%sp
	move.l -4(%fp),%d2
	unlk %fp
	rts
	.size	do_execute, .-do_execute
	.section	.rodata.str1.1
.LC50:
	.string	"Cannot read COFF file header.\n"
.LC51:
	.string	"Bad COFF header.\n"
.LC52:
	.string	"COFF file would overwrite processor vectors.\n"
.LC53:
	.string	"Loading section \"%s\": %d bytes from offset 0x%x to memory at 0x%x\n"
.LC54:
	.string	"Unable to read section from COFF file.\n"
.LC55:
	.string	"Zeroing section \"%s\": %d bytes at 0x%x\n"
	.text
	.align	2
	.globl	load_coff_executable
	.type	load_coff_executable, @function
load_coff_executable:
	link.w %fp,#-372
	movm.l #0x3c3c,-(%sp)
	move.l 16(%fp),%d4
	pea -4(%fp)
	pea 368.w
	pea -372(%fp)
	move.l %d4,-(%sp)
	jbsr f_read
	lea (16,%sp),%sp
	tst.l %d0
	jbne .L302
	move.b #23,%d0
	cmp.l -4(%fp),%d0
	jbcs .L304
.L302:
	pea .LC50
	jbra .L330
.L304:
	cmp.w #336,-372(%fp)
	jbne .L306
	move.w -370(%fp),%d2
	jbeq .L306
	cmp.w #8,%d2
	jbhi .L306
	moveq #0,%d1
	jbra .L310
.L306:
	pea .LC51
.L330:
	jbsr cprintf
.L331:
	moveq #0,%d0
	addq.l #4,%sp
	jbra .L305
.L311:
	move.l %d1,%d0
	add.l %d1,%d0
	add.l %d0,%d0
	add.l %d1,%d0
	lsl.l #3,%d0
	lea (%fp,%d0.l),%a0
	move.w -304(%a0),%d5
	move.w %d5,%d0
	swap %d0
	mov.w -302(%a0),%d0
	tst.l %d0
	jbeq .L312
	move.w -312(%a0),%a1
	move.w %a1,%d0
	swap %d0
	mov.w -310(%a0),%d0
	cmp.l #4095,%d0
	jbls .L329
.L312:
	addq.l #1,%d1
.L310:
	moveq #0,%d0
	move.w %d2,%d0
	cmp.l %d1,%d0
	jbne .L311
	moveq #0,%d3
	lea (-304,%fp),%a4
	lea (-308,%fp),%a3
	moveq #0,%d2
	jbra .L316
.L317:
	lea (%fp,%d2.l),%a2
	move.w (%a3),%d0
	move.w %d0,%d1
	swap %d1
	mov.w 2(%a3),%d1
	tst.l %d1
	jbeq .L318
	move.w (%a4),%d5
	move.w %d5,%d0
	swap %d0
	mov.w 2(%a4),%d0
	lea cprintf,%a5
	tst.l %d0
	jbeq .L320
	lea (-312,%a2),%a2
	move.w (%a2),%a0
	move.w %a0,%d5
	swap %d5
	mov.w 2(%a2),%d5
	move.l %d5,-(%sp)
	move.l %d0,-(%sp)
	move.l %d1,-(%sp)
	lea (-372,%fp),%a0
	pea 48(%a0,%d2.l)
	pea .LC53
	jbsr (%a5)
	move.w (%a4),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a4),%d0
	move.l %d0,-(%sp)
	move.l %d4,-(%sp)
	jbsr f_lseek
	pea -4(%fp)
	move.w (%a3),%a0
	move.w %a0,%d5
	swap %d5
	mov.w 2(%a3),%d5
	move.l %d5,-(%sp)
	move.w (%a2),%d1
	move.w %d1,%d0
	swap %d0
	mov.w 2(%a2),%d0
	move.l %d0,-(%sp)
	move.l %d4,-(%sp)
	jbsr f_read
	lea (44,%sp),%sp
	tst.l %d0
	jbne .L322
	move.w (%a3),%d5
	move.w %d5,%d0
	swap %d0
	mov.w 2(%a3),%d0
	cmp.l -4(%fp),%d0
	jbeq .L318
.L322:
	pea .LC54
	jbsr (%a5)
	jbra .L331
.L320:
	move.w -232(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -230(%fp),%d0
	move.l %d0,-(%sp)
	move.w -228(%fp),%a0
	move.w %a0,%d5
	swap %d5
	mov.w -226(%fp),%d5
	move.l %d5,-(%sp)
	pea -244(%fp)
	pea .LC55
	jbsr (%a5)
	move.w -228(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -226(%fp),%d0
	move.l %d0,-(%sp)
	clr.l -(%sp)
	move.w -232(%fp),%a0
	move.w %a0,%d5
	swap %d5
	mov.w -230(%fp),%d5
	move.l %d5,-(%sp)
	jbsr memset
	lea (28,%sp),%sp
.L318:
	addq.l #1,%d3
	moveq #40,%d0
	add.l %d0,%d2
	lea (40,%a3),%a3
	lea (40,%a4),%a4
.L316:
	moveq #0,%d0
	move.w -370(%fp),%d0
	cmp.l %d3,%d0
	jbgt .L317
	move.l #.LC46,%d0
	tst.l usermode
	jbne .L327
	jbra .L325
.L329:
	pea .LC52
	jbra .L330
.L325:
	move.l #.LC47,%d0
.L327:
	move.l %d0,-(%sp)
	move.w -336(%fp),%d5
	move.w %d5,%d1
	swap %d1
	mov.w -334(%fp),%d1
	move.l %d1,-(%sp)
	pea .LC48
	jbsr cprintf
	move.w -336(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -334(%fp),%d0
	move.l %d0,-(%sp)
	moveq #0,%d0
	move.w usermode+2,%d0
	move.l %d0,-(%sp)
	jbsr run_program
	moveq #1,%d0
	lea (20,%sp),%sp
.L305:
	movm.l -404(%fp),#0x3c3c
	unlk %fp
	rts
	.size	load_coff_executable, .-load_coff_executable
	.section	.rodata.str1.1
.LC56:
	.string	"Cannot read .68K file header.\n"
.LC57:
	.string	"Unable to load file below 0x%04x or above 0x%x\n"
.LC58:
	.string	"Error loading .68K file.\n"
	.text
	.align	2
	.globl	load_m68k_executable
	.type	load_m68k_executable, @function
load_m68k_executable:
	link.w %fp,#-32
	movm.l #0x3c20,-(%sp)
	move.l 16(%fp),%d5
	move.l %fp,%d4
	subq.l #4,%d4
	move.l %d4,-(%sp)
	pea 28.w
	pea -32(%fp)
	move.l %d5,-(%sp)
	lea f_read,%a2
	jbsr (%a2)
	lea (16,%sp),%sp
	tst.l %d0
	jbne .L333
	move.b #27,%d0
	cmp.l -4(%fp),%d0
	jbcs .L335
.L333:
	pea .LC56
	jbra .L345
.L335:
	move.w -30(%fp),%d2
	move.w %d2,%d1
	swap %d1
	mov.w -28(%fp),%d1
	move.w -26(%fp),%a0
	move.w %a0,%d0
	swap %d0
	mov.w -24(%fp),%d0
	move.w -10(%fp),%d2
	move.w %d2,%d3
	swap %d3
	mov.w -8(%fp),%d3
	cmp.w #24602,-32(%fp)
	jbne .L337
	cmp.l #4095,%d3
	jbls .L337
	addq.l #1,%d1
	moveq #-2,%d2
	and.l %d2,%d1
	addq.l #1,%d0
	and.l %d2,%d0
	move.l %d1,%d2
	add.l %d0,%d2
	move.w -22(%fp),%a0
	move.w %a0,%d0
	swap %d0
	mov.w -20(%fp),%d0
	addq.l #1,%d0
	moveq #-2,%d1
	and.l %d1,%d0
	add.l %d3,%d0
	add.l %d2,%d0
	cmp.l #1048576,%d0
	jbls .L340
.L337:
	move.l #1048576,-(%sp)
	pea 4096.w
	pea .LC57
	jbsr cprintf
	moveq #0,%d0
	lea (12,%sp),%sp
	jbra .L336
.L340:
	move.l %d4,-(%sp)
	move.l %d2,-(%sp)
	move.l %d3,-(%sp)
	move.l %d5,-(%sp)
	jbsr (%a2)
	lea (16,%sp),%sp
	tst.l %d0
	jbne .L341
	cmp.l -4(%fp),%d2
	jbls .L343
.L341:
	pea .LC58
.L345:
	jbsr cprintf
	moveq #0,%d0
	addq.l #4,%sp
	jbra .L336
.L343:
	move.l %d3,-(%sp)
	moveq #0,%d0
	move.w usermode+2,%d0
	move.l %d0,-(%sp)
	jbsr run_program
	moveq #1,%d0
	addq.l #8,%sp
.L336:
	movm.l -52(%fp),#0x43c
	unlk %fp
	rts
	.size	load_m68k_executable, .-load_m68k_executable
	.section	.rodata.str1.1
.LC59:
	.string	"%s: Cannot load: "
.LC60:
	.string	"%s: %d bytes, "
.LC61:
	.string	"ELF.\n"
.LC62:
	.string	"COFF.\n"
.LC63:
	.string	"68K or SYS\n"
.LC64:
	.string	"Command file.\n"
.LC65:
	.string	"unknown format.\n"
.LC66:
	.string	"%s: Cannot read: "
	.text
	.align	2
	.globl	handle_cmd_executable
	.type	handle_cmd_executable, @function
handle_cmd_executable:
	link.w %fp,#-548
	movm.l #0x383c,-(%sp)
	move.l 8(%fp),%a3
	move.l 12(%fp),%d4
	move.l %a3,-(%sp)
	jbsr extend_filename
	addq.l #4,%sp
	tst.l %d0
	jbeq .L347
	pea 1.w
	move.l (%a3),-(%sp)
	move.l %fp,%d3
	add.l #-548,%d3
	move.l %d3,-(%sp)
	jbsr f_open
	move.l %d0,%d2
	subq.l #4,%d0
	lea (12,%sp),%sp
	moveq #1,%d1
	cmp.l %d0,%d1
	jbcc .L347
	lea cprintf,%a2
	tst.l %d2
	jbeq .L350
	move.l (%a3),-(%sp)
	pea .LC59
	jbsr (%a2)
	move.l %d2,-(%sp)
	jbsr f_perror
	moveq #1,%d0
	lea (12,%sp),%sp
	jbra .L352
.L350:
	lea (-4,%fp),%a4
	clr.w (%a4)
	clr.w -2(%fp)
	move.w -536(%fp),%d1
	move.w %d1,%d0
	swap %d0
	mov.w -534(%fp),%d0
	move.l %d0,-(%sp)
	move.l (%a3),-(%sp)
	pea .LC60
	move.l %a2,%a5
	jbsr (%a2)
	pea -8(%fp)
	pea 4.w
	move.l %a4,-(%sp)
	move.l %d3,-(%sp)
	jbsr f_read
	move.l %d0,%d2
	clr.l -(%sp)
	move.l %d3,-(%sp)
	jbsr f_lseek
	lea (36,%sp),%sp
	tst.l %d2
	jbne .L353
	pea 4.w
	pea elf_header_bytes
	move.l %a4,-(%sp)
	lea memcmp,%a2
	jbsr (%a2)
	lea (12,%sp),%sp
	tst.l %d0
	jbne .L355
	pea .LC61
	jbsr (%a5)
	move.l %d3,-(%sp)
	move.l %d4,-(%sp)
	move.l %a3,-(%sp)
	jbsr load_elf_executable
	jbra .L365
.L355:
	pea 2.w
	pea coff_header_bytes
	move.l %a4,-(%sp)
	jbsr (%a2)
	lea (12,%sp),%sp
	tst.l %d0
	jbne .L358
	pea .LC62
	jbsr (%a5)
	move.l %d3,-(%sp)
	move.l %d4,-(%sp)
	move.l %a3,-(%sp)
	jbsr load_coff_executable
.L365:
	lea (16,%sp),%sp
	jbra .L357
.L358:
	pea 2.w
	pea m68k_header_bytes
	move.l %a4,-(%sp)
	jbsr (%a2)
	lea (12,%sp),%sp
	tst.l %d0
	jbne .L360
	pea .LC63
	jbsr (%a5)
	move.l %d3,-(%sp)
	move.l %d4,-(%sp)
	move.l %a3,-(%sp)
	jbsr load_m68k_executable
	jbra .L365
.L360:
	pea 4.w
	move.l %a4,-(%sp)
	jbsr is_cmd_head
	addq.l #8,%sp
	tst.l %d0
	jbeq .L362
	pea .LC64
	jbsr (%a5)
	move.l %d3,-(%sp)
	move.l %d4,-(%sp)
	move.l %a3,-(%sp)
	jbsr load_command_file
	jbra .L365
.L362:
	pea .LC65
	jbsr (%a5)
	move.l %d3,-(%sp)
	move.l %d4,-(%sp)
	move.l %a3,-(%sp)
	jbsr load_flat_executable
	jbra .L365
.L353:
	move.l (%a3),-(%sp)
	pea .LC66
	jbsr (%a2)
	move.l %d2,-(%sp)
	jbsr f_perror
	lea (12,%sp),%sp
.L357:
	pea -548(%fp)
	jbsr f_close
	moveq #1,%d0
	addq.l #4,%sp
	jbra .L352
.L347:
	moveq #0,%d0
.L352:
	movm.l -576(%fp),#0x3c1c
	unlk %fp
	rts
	.size	handle_cmd_executable, .-handle_cmd_executable
	.section	.rodata.str1.1
.LC67:
	.string	"%s: Unknown command.  Try 'help'.\n"
	.text
	.align	2
	.globl	handle_any_command
	.type	handle_any_command, @function
handle_any_command:
	link.w %fp,#0
	move.l %a2,-(%sp)
	move.l %d2,-(%sp)
	move.l 8(%fp),%a2
	move.l 12(%fp),%d2
	jble .L367
	move.l %d2,-(%sp)
	move.l %a2,-(%sp)
	jbsr handle_cmd_builtin
	addq.l #8,%sp
	tst.l %d0
	jbne .L367
	move.l %d2,-(%sp)
	move.l %a2,-(%sp)
	jbsr handle_cmd_executable
	addq.l #8,%sp
	tst.l %d0
	jbne .L367
	move.l (%a2),-(%sp)
	pea .LC67
	jbsr cprintf
	moveq #1,%d0
	addq.l #8,%sp
	jbra .L371
.L367:
	moveq #0,%d0
.L371:
	move.l -8(%fp),%d2
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	handle_any_command, .-handle_any_command
	.align	2
	.globl	do_set_mode
	.type	do_set_mode, @function
do_set_mode:
	link.w %fp,#0
	move.l %d2,-(%sp)
	move.l 8(%fp),%d1
	move.l 16(%fp),%d0
	jbne .L374
	move.l %d1,usermode
	jbra .L377
.L374:
	move.l usermode,%d2
	move.l %d1,usermode
	move.l %d0,-(%sp)
	move.l 12(%fp),-(%sp)
	jbsr handle_any_command
	move.l %d2,usermode
	addq.l #8,%sp
.L377:
	move.l -4(%fp),%d2
	unlk %fp
	rts
	.size	do_set_mode, .-do_set_mode
	.align	2
	.globl	do_set_supv
	.type	do_set_supv, @function
do_set_supv:
	link.w %fp,#0
	move.l 12(%fp),-(%sp)
	move.l 8(%fp),-(%sp)
	clr.l -(%sp)
	jbsr do_set_mode
	lea (12,%sp),%sp
	unlk %fp
	rts
	.size	do_set_supv, .-do_set_supv
	.align	2
	.globl	do_set_user
	.type	do_set_user, @function
do_set_user:
	link.w %fp,#0
	move.l 12(%fp),-(%sp)
	move.l 8(%fp),-(%sp)
	pea 1.w
	jbsr do_set_mode
	lea (12,%sp),%sp
	unlk %fp
	rts
	.size	do_set_user, .-do_set_user
	.section	.rodata.str1.1
.LC68:
	.string	"CPM     SYS"
.LC69:
	.string	"No CPM.SYS in ROM found.\n"
.LC70:
	.string	"Bad header on CPM.SYS file.\n"
.LC71:
	.string	"Cannot load CPM.sys out of allowable address range.\n"
	.text
	.align	2
	.globl	do_run_rom_cpm
	.type	do_run_rom_cpm, @function
do_run_rom_cpm:
	link.w %fp,#0
	move.l %d3,-(%sp)
	move.l %d2,-(%sp)
	pea 11.w
	pea location_zero+49153
	pea .LC68
	jbsr strncmp
	lea (12,%sp),%sp
	tst.l %d0
	jbeq .L383
	pea .LC69
	jbra .L392
.L383:
	cmp.w #24602,location_zero+51200.l
	jbeq .L386
	pea .LC70
.L392:
	jbsr cprintf
	addq.l #4,%sp
	jbra .L391
.L386:
	move.w location_zero+51202,%d0
	move.w %d0,%d1
	swap %d1
	mov.w location_zero+51204,%d1
	move.w location_zero+51206,%a0
	move.w %a0,%d0
	swap %d0
	mov.w location_zero+51208,%d0
	move.w location_zero+51222,%a0
	move.w %a0,%d2
	swap %d2
	mov.w location_zero+51224,%d2
	cmp.l #4095,%d2
	jble .L388
	move.l %d1,%d3
	add.l %d0,%d3
	move.l %d2,%d0
	add.l %d3,%d0
	move.w location_zero+51210,%a0
	move.w %a0,%d1
	swap %d1
	mov.w location_zero+51212,%d1
	add.l %d1,%d0
	cmp.l #1048576,%d0
	jbls .L390
.L388:
	pea .LC71
	jbra .L392
.L390:
	move.l %d3,-(%sp)
	pea location_zero+51228
	move.l %d2,-(%sp)
	jbsr memmove
	move.l #49152,0.w
	move.l %d2,-(%sp)
	clr.l -(%sp)
	jbsr run_program
	lea (20,%sp),%sp
.L391:
	move.l -8(%fp),%d2
	move.l -4(%fp),%d3
	unlk %fp
	rts
	.size	do_run_rom_cpm, .-do_run_rom_cpm
	.align	2
	.globl	rubout
	.type	rubout, @function
rubout:
	link.w %fp,#0
	move.l %a2,-(%sp)
	pea 8.w
	lea _con_out,%a2
	jbsr (%a2)
	pea 32.w
	jbsr (%a2)
	pea 8.w
	jbsr (%a2)
	lea (12,%sp),%sp
	move.l -4(%fp),%a2
	unlk %fp
	rts
	.size	rubout, .-rubout
	.align	2
	.globl	getline
	.type	getline, @function
getline:
	link.w %fp,#0
	movm.l #0x3830,-(%sp)
	move.l 8(%fp),%a3
	move.l 12(%fp),%a2
	moveq #0,%d4
.L426:
	jbsr sio_get
	move.l %d0,%d3
	tst.l auto_boot_time
	jbeq .L397
	pea 1.w
	jbsr daytime_c
	addq.l #4,%sp
	cmp.l auto_boot_time.l,%d1
	jbcs .L397
	clr.l auto_boot_time
	pea .LC8
	move.l %a3,-(%sp)
	jbsr strcpy
	move.l %a3,-(%sp)
	pea .LC9
	jbsr cprintf
	move.l %a3,-(%sp)
	jbsr strlen
	move.l %d0,%d4
	lea (20,%sp),%sp
	jbra .L400
.L397:
	move.b %d3,%d2
	jblt .L426
	clr.l auto_boot_time
	move.b %d3,%d0
	add.b #-32,%d0
	cmp.b #94,%d0
	jbhi .L402
	move.b %d3,(%a3,%d4.l)
	addq.l #1,%d4
	move.b %d3,%d0
	ext.w %d0
	move.w %d0,%a0
	move.l %a0,-(%sp)
	jbra .L425
.L402:
	cmp.b #13,%d3
	jbeq .L405
	cmp.b #10,%d3
	jbne .L407
.L405:
	pea 13.w
	lea _con_out,%a2
	jbsr (%a2)
	pea 10.w
	jbsr (%a2)
	addq.l #8,%sp
	jbra .L408
.L407:
	cmp.b #8,%d3
	jbeq .L409
	cmp.b #127,%d3
	jbne .L411
.L409:
	tst.l %d4
	jble .L411
	jbsr rubout
	subq.l #1,%d4
	jbra .L404
.L411:
	cmp.b #24,%d2
	jbne .L422
	jbra .L423
.L415:
	jbsr rubout
	subq.l #1,%d4
.L423:
	tst.l %d4
	jbne .L415
	jbra .L416
.L422:
	pea 7.w
.L425:
	jbsr _con_out
	addq.l #4,%sp
.L404:
	tst.b %d2
	jbeq .L408
.L416:
	move.l %a2,%d0
	subq.l #1,%d0
	cmp.l %d4,%d0
	jbgt .L426
.L408:
	clr.b (%a3,%d4.l)
.L400:
	move.l %d4,%d0
	movm.l -20(%fp),#0xc1c
	unlk %fp
	rts
	.size	getline, .-getline
	.section	.rodata.str1.1
.LC72:
	.string	"Auto boot in %d seconds; hit any key to cancel.\r\n"
.LC73:
	.string	"%s> "
	.text
	.align	2
	.globl	main68
	.type	main68, @function
main68:
	link.w %fp,#0
	move.l %d3,-(%sp)
	move.l %d2,-(%sp)
	jbsr cpu_cache_disable
	moveq #1,%d0
	move.l %d0,usermode
	move.l #128,dm_count
	clr.l dm_start
	moveq #0,%d2
	move.l #fat_fs_workarea,%d3
.L428:
	lea drive_status,%a0
	move.b #1,(%a0,%d2.l)
	move.b %d2,%d0
	add.b #48,%d0
	move.b %d0,cmd_buffer+4
	move.b #58,cmd_buffer+5
	clr.b cmd_buffer+6
	clr.l -(%sp)
	pea cmd_buffer+4
	move.l %d3,-(%sp)
	jbsr f_mount
	addq.l #1,%d2
	add.l #554,%d3
	lea (12,%sp),%sp
	moveq #4,%d0
	cmp.l %d2,%d0
	jbne .L428
	move.b nvram+3,%d0
	asr.b #4,%d0
	add.b #65,%d0
	move.b %d0,cmd_buffer+4
	move.b #58,cmd_buffer+5
	clr.b cmd_buffer+6
	pea cmd_buffer+4
	pea handle_any_command
	jbsr execute_cmd
	addq.l #8,%sp
	tst.b nvram+17
	jbeq .L430
	clr.l -(%sp)
	pea .LC8
	jbsr f_stat
	addq.l #8,%sp
	tst.l %d0
	jbne .L430
	pea 1.w
	jbsr daytime_c
	moveq #0,%d0
	move.b nvram+17,%d0
	move.l %d0,%d2
	add.l %d1,%d2
	move.l %d2,auto_boot_time
	move.l %d0,-(%sp)
	pea .LC72
	jbsr cprintf
	lea (12,%sp),%sp
	jbra .L433
.L430:
	clr.l auto_boot_time
.L433:
	jbsr dsky_present
	tst.l %d0
	jbeq .L445
	pea .LC8
	pea auto_boot_time
	pea 256.w
	pea cmd_buffer+4
	jbsr dsky_menu
	lea (16,%sp),%sp
	tst.l %d0
	jbeq .L445
	clr.w cmd_level
	pea cmd_buffer+4
	pea handle_any_command
	jbsr execute_cmd
	addq.l #8,%sp
.L445:
	clr.w cmd_level
	pea 256.w
	pea cmd_buffer+4
	jbsr f_getcwd
	move.b cmd_buffer+4,%d1
	move.b %d1,%d0
	add.b #-48,%d0
	addq.l #8,%sp
	cmp.b #9,%d0
	jbhi .L437
	add.b #19,%d1
	move.b %d1,cmd_buffer+4
.L437:
	tst.l usermode
	jbeq .L439
	moveq #45,%d0
	jbra .L441
.L439:
	moveq #43,%d0
.L441:
	move.l %d0,-(%sp)
	jbsr putch
	pea cmd_buffer+4
	pea .LC73
	jbsr cprintf
	pea 256.w
	pea cmd_buffer+4
	jbsr getline
	pea cmd_buffer+4
	pea handle_any_command
	jbsr execute_cmd
	lea (28,%sp),%sp
	jbra .L445
	nop
	.size	main68, .-main68
	.globl	msg_welcome
	.section	.rodata
	.type	msg_welcome, @object
	.size	msg_welcome, 64
msg_welcome:
	.string	"\r\n\r\n        Welcome to the MINI-M68000 System     BIOS 10.3\r\n\r\n"
	.globl	msg_GNU_license
	.type	msg_GNU_license, @object
	.size	msg_GNU_license, 749
msg_GNU_license:
	.ascii	"\r\nThis program is free software: you can redistribute it a"
	.ascii	"nd/or modify\r\nit under the terms of the GNU General Public"
	.ascii	" License as published by\r\nthe Free Software Foundation, ei"
	.ascii	"ther version 3 of the License, or\r\n(at your option) any la"
	.ascii	"ter version.\r\n\r\nThis program is distributed in the hope "
	.ascii	"that it will be useful,\r\nbut WITHOUT ANY WARRANTY; without"
	.ascii	" even the implied warranty of\r\nMERCHANTABILITY or FITNESS "
	.ascii	"FOR A PARTICULAR PURPOSE.  See the\r\nGNU General Public Lic"
	.ascii	"ense for more details.\r\n\r\nYou "
	.string	"should have received a copy of the GNU General Public License\r\nin the file COPYING in the distribution directory along with this\r\nprogram.  If not, see <http://www.gnu.org/licenses/>.\r\n\r\nLicensed for hobbyist use on the RetroBrew MINI-M68000 CPU board.\r\n\r\n"
	.globl	cmd_table
	.section	.rodata.str1.1
.LC74:
	.string	"cd"
.LC75:
	.string	"change directory <dir>"
.LC76:
	.string	"cpm"
.LC77:
	.string	"run ROM CP/M-68"
.LC78:
	.string	"dir"
.LC79:
	.string	"list directory [<vol>:]"
.LC80:
	.string	"dm"
.LC81:
	.string	"synonym for DUMP"
.LC82:
	.string	"dump"
.LC83:
	.string	"dump memory <from> <count>"
.LC84:
	.string	"execute"
.LC85:
	.string	"execute <addr>"
.LC86:
	.string	"help"
.LC87:
	.string	"list this help info"
.LC88:
	.string	"ls"
.LC89:
	.string	"synonym for DIR"
.LC90:
	.string	"panel"
.LC91:
	.string	"boot menu on the DSKY front panel"
.LC92:
	.string	"rem"
.LC93:
	.string	"remark (in command file)"
.LC94:
	.string	"synonym for SUPV"
.LC95:
	.string	"supv"
.LC96:
	.string	"set Supervisor mode (prefix or command)"
.LC97:
	.string	"today"
.LC98:
	.string	"dispay the date and time"
.LC99:
	.string	"u"
.LC100:
	.string	"synonym for USER"
.LC101:
	.string	"set User mode (prefix or command)"
.LC102:
	.string	"wm"
.LC103:
	.string	"synonym for WRITEMEM"
.LC104:
	.string	"writemem"
.LC105:
	.string	"write memory <addr> [byte ...]"
	.section	.rodata
	.align	2
	.type	cmd_table, @object
	.size	cmd_table, 360
cmd_table:
	.long	.LC74
	.long	1
	.long	1
	.long	do_cd
	.long	.LC75
	.long	.LC76
	.long	0
	.long	1
	.long	do_run_rom_cpm
	.long	.LC77
	.long	.LC78
	.long	0
	.long	1
	.long	do_ls
	.long	.LC79
	.long	.LC80
	.long	0
	.long	2
	.long	do_dump
	.long	.LC81
	.long	.LC82
	.long	0
	.long	2
	.long	do_dump
	.long	.LC83
	.long	.LC84
	.long	1
	.long	2
	.long	do_execute
	.long	.LC85
	.long	.LC86
	.long	0
	.long	0
	.long	help
	.long	.LC87
	.long	.LC88
	.long	0
	.long	1
	.long	do_ls
	.long	.LC89
	.long	.LC90
	.long	0
	.long	0
	.long	do_panel
	.long	.LC91
	.long	.LC92
	.long	0
	.long	0
	.long	do_remark
	.long	.LC93
	.long	.LC11
	.long	0
	.long	0
	.long	do_set_supv
	.long	.LC94
	.long	.LC95
	.long	0
	.long	0
	.long	do_set_supv
	.long	.LC96
	.long	.LC97
	.long	0
	.long	0
	.long	do_today
	.long	.LC98
	.long	.LC99
	.long	0
	.long	0
	.long	do_set_user
	.long	.LC100
	.long	.LC46
	.long	0
	.long	0
	.long	do_set_user
	.long	.LC101
	.long	.LC102
	.long	2
	.long	0
	.long	do_writemem
	.long	.LC103
	.long	.LC104
	.long	2
	.long	0
	.long	do_writemem
	.long	.LC105
	.long	0
	.long	0
	.long	0
	.long	0
	.long	0
	.globl	coff_header_bytes
	.type	coff_header_bytes, @object
	.size	coff_header_bytes, 2
coff_header_bytes:
	.byte	1
	.byte	80
	.globl	elf_header_bytes
	.type	elf_header_bytes, @object
	.size	elf_header_bytes, 4
elf_header_bytes:
	.byte	127
	.byte	69
	.byte	76
	.byte	70
	.globl	m68k_header_bytes
	.type	m68k_header_bytes, @object
	.size	m68k_header_bytes, 2
m68k_header_bytes:
	.byte	96
	.byte	26
	.section	.rodata.str1.1
.LC106:
	.string	"CMD"
.LC107:
	.string	"ELF"
.LC108:
	.string	"OUT"
.LC109:
	.string	"68K"
.LC110:
	.string	"SYS"
	.section	.rodata
	.align	4
	.type	exts, @object
	.size	exts, 24
exts:
	.long	.LC106
	.long	.LC107
	.long	.LC108
	.long	.LC109
	.long	.LC110
	.long	0
	.section	.rodata.str1.1
.LC111:
	.string	"Succeeded"
.LC112:
	.string	"A hard error occurred in the low level disk I/O layer"
.LC113:
	.string	"Assertion failed"
.LC114:
	.string	"The physical drive is not operational"
.LC115:
	.string	"Could not find the file"
.LC116:
	.string	"Could not find the path"
.LC117:
	.string	"The path name format is invalid"
.LC118:
	.string	"Access denied due to prohibited access or directory full"
.LC119:
	.string	"Access denied due to prohibited access"
.LC120:
	.string	"The file/directory object is invalid"
.LC121:
	.string	"The physical drive is write protected"
.LC122:
	.string	"The logical drive number is invalid"
.LC123:
	.string	"The volume has no work area"
.LC124:
	.string	"There is no valid FAT volume"
.LC125:
	.string	"The f_mkfs() aborted due to any parameter error"
.LC126:
	.string	"Could not get a grant to access the volume within defined period"
.LC127:
	.string	"The operation is rejected according to the file sharing policy"
.LC128:
	.string	"LFN working buffer could not be allocated"
.LC129:
	.string	"Number of open files > _FS_LOCK"
.LC130:
	.string	"Given parameter is invalid"
	.section	.rodata
	.align	4
	.type	fatfs_errmsg.2219, @object
	.size	fatfs_errmsg.2219, 80
fatfs_errmsg.2219:
	.long	.LC111
	.long	.LC112
	.long	.LC113
	.long	.LC114
	.long	.LC115
	.long	.LC116
	.long	.LC117
	.long	.LC118
	.long	.LC119
	.long	.LC120
	.long	.LC121
	.long	.LC122
	.long	.LC123
	.long	.LC124
	.long	.LC125
	.long	.LC126
	.long	.LC127
	.long	.LC128
	.long	.LC129
	.long	.LC130
	.local	fat_fs_workarea
	.comm	fat_fs_workarea,2216,2
	.comm	my_errno,2,2
	.comm	cmd_buffer,260,1
	.comm	auto_boot_time,4,4
	.comm	cmd_level,2,2
	.comm	usermode,4,4
	.comm	dm_start,4,4
	.comm	dm_count,4,4
	.comm	dm_format,4,4
	.ident	"GCC: (GNU) 4.1.1"
