_Head:
	adr		x1, _Payload
	b		_Start

_StackBase:
	.quad UEFI_BASE

_StackSize:
	.quad UEFI_SIZE

	.quad 0
	.quad 0
	.quad 0
	.quad 0

	.ascii "ARM\x64"

	.long 0

_Start:
	/* Probe 1: paint first 2MB of splash framebuffer (0xE4D00000) BLUE */
	movz	x7, #0xD000, lsl #16
	movk	x7, #0x00E4, lsl #32
	movz	x8, #0x00FF
	movz	x9, #0x0000
	movk	x9, #0x0020, lsl #16
1:
	str	x8, [x7], #8
	subs	x9, x9, #8
	b.ne	1b

	/* Copy firmware payload to UEFI_BASE */
	adr		x4, _Payload
	ldr		x5, _StackBase
	cmp		x4, x5
	beq		2f
	ldr		x6, _StackSize
3:
	ldp		x2, x3, [x4], #16
	stp		x2, x3, [x5], #16
	subs	x6, x6, #16
	b.ne	3b

	/* Probe 2: paint RED (copy completed) */
	movz	x7, #0xD000, lsl #16
	movk	x7, #0x00E4, lsl #32
	movz	x8, #0x0000
	movk	x8, #0xFF00, lsl #16		/* 0xFF000000 */
	movz	x9, #0x0000
	movk	x9, #0x0020, lsl #16
4:
	str	x8, [x7], #8
	subs	x9, x9, #8
	b.ne	4b

2:
	ldr		x5, _StackBase
	br		x5

_Dead:
	wfi
	b		_Dead

.text
.align 4

_Payload: