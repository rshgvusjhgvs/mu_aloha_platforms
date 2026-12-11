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
	mov		x4, x1
	ldr		x5, _StackBase
	cmp		x4, x5
	beq		_Entry
	ldr		x6,  _StackSize

_CopyLoop:
	ldp		x2, x3, [x4], #16
	stp		x2, x3, [x5], #16
	subs	x6, x6, #16
	b.ne	_CopyLoop
	ldr		x5, _StackBase

_Entry:
	/* TEST BUILD: reset instead of jumping (probe whether ABL executes us) */
	movz	x0, #0x0009
	movk	x0, #0x8400, lsl #16
	smc		#0
	movz	x0, #0x0009
	movk	x0, #0x8400, lsl #16
	hvc		#0
	b		_Dead

_Dead:
	wfi
	b		_Dead

.text
.align 4

_Payload: