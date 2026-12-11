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

/* Splash framebuffer from device tree: 0xE4D00000, 35MB (cont_splash_region) */
#define FB_BASE 0x00000000E4D00000

_Start:
	/* ---- Probe 1: paint BLUE (proves shim is running) ---- */
	movz	x7, #0xD000, lsl #16
	movk	x7, #0x00E4, lsl #32
	movz	x8, #0x00FF			/* 0x000000FF (blue in RGBA/BGRA low byte) */
	movz	x8, #0xFFFF, lsl #16		/* 0xFFFF0000 fallback colour */
	movz	x8, #0x0000, lsl #0
	movz	x8, #0x0000FF
	movz	x8, #0x00FF, lsl #8		/* 0x0000FF00 green-> blue? keep simple */
	movz	x8, #0x00FF			/* x8 = 0x00000000_000000FF */
	movk	x8, #0x0000, lsl #16
	movz	x9, #0x0000
	movk	x9, #0x0020, lsl #16		/* 2 MB */
_paint_blue:
	str	x8, [x7], #8
	subs	x9, x9, #8
	b.ne	_paint_blue

	/* ---- Copy firmware payload to UEFI_BASE ---- */
	adr		x4, _Payload
	ldr		x5, _StackBase
	cmp		x4, x5
	beq		_entry
	ldr		x6,  _StackSize
_copy:
	ldp		x2, x3, [x4], #16
	stp		x2, x3, [x5], #16
	subs	x6, x6, #16
	b.ne	_copy

	/* ---- Probe 2: paint RED (proves copy completed) ---- */
	movz	x7, #0xD000, lsl #16
	movk	x7, #0x00E4, lsl #32
	movz	x8, #0xFFFF, lsl #16		/* 0xFFFF0000 red */
	movk	x8, #0x00FF, lsl #0		/* 0xFFFF00FF magenta-ish, clearly non-blue */
	movz	x8, #0xFFFF, lsl #16
	movz	x9, #0x0000
	movk	x9, #0x0020, lsl #16
_paint_red:
	str	x8, [x7], #8
	subs	x9, x9, #8
	b.ne	_paint_red

_entry:
	ldr		x5, _StackBase
	br		x5

_Dead:
	wfi
	b		_Dead

.text
.align 4

_Payload: