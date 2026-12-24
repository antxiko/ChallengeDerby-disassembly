; ==========================================================================
; Challenge Derby - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: "AB", INIT = 0x4010, y sin mas
;   rutinas para la BIOS
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 4000
	defw 04010h,00000h,00000h,00000h,00000h,00000h,00000h	; 4002

; ======================================================================
; CODIGO 0x4010..0x4099  (137 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; Busca en que ranura esta el cartucho, para poner tambien su segunda mitad en 0x8000. Se queda con la primera ranura que tenga una "A" en 0x4000, sin mirar mas.
; ----------------------------------------------------------------------
init:		; INIT: la BIOS salta aqui; busca su ranura, monta la pantalla y arranca el nucleo de cuatro tareas
	di			;4010   ; sin interrupciones mientras se cambian ranuras
	xor a			;4011   ; empieza por la ranura 0
mira_ranura:
	ld e,a			;4012   ; E la conserva mientras A se usa para leer
	ld hl,0fcc1h		;4013   ; EXPTBL: un byte por ranura, 0x80 si esta expandida
	ld c,a			;4016
	ld b,000h		;4017   ; BC = numero de ranura
	add hl,bc			;4019
	ld a,(hl)			;401a
	cp 080h		;401b   ; expandida?
	ld a,e			;401d   ; otra vez la ranura en A
	jr nz,mira_sin_expandir		;401e   ; no: una sola lectura
	set 7,a		;4020   ; si: formato 1000SSPP, con la subranura en los bits 2 y 3
mira_subranura:
	push af			;4022   ; RDSLT cambia A
	ld hl,04000h		;4023   ; el primer byte de un cartucho
	call 0000ch		;4026   ; BIOS RDSLT - Reads the value of an address in another slot
	cp 041h		;4029   ; la "A" de "AB", el unico byte que mira: vale la de cualquier otra ROM
	jr z,ranura_encontrada		;402b   ; da esta por buena
	pop af			;402d
	add a,004h		;402e   ; la subranura siguiente
	bit 4,a		;4030   ; pasadas las cuatro, el acarreo llega al bit 4
	jr z,mira_subranura		;4032
	res 7,a		;4034   ; quita la marca de expandida
	res 4,a		;4036   ; y el acarreo: queda la ranura
	jr ranura_siguiente		;4038
mira_sin_expandir:
	push af			;403a   ; RDSLT cambia A
	ld hl,04000h		;403b
	call 0000ch		;403e   ; BIOS RDSLT - Reads the value of an address in another slot
	cp 041h		;4041   ; tambien aqui se conforma con la "A"
	jr z,ranura_encontrada		;4043
	pop af			;4045
ranura_siguiente:
	inc a			;4046
	bit 2,a		;4047   ; despues de la 3, se acabo
	jr z,mira_ranura		;4049
	jr arranca_programa		;404b   ; ninguna: sigue sin tocar la pagina 2
ranura_encontrada:
	pop af			;404d
	ld hl,08000h		;404e   ; la pagina 2, donde estan parte de los dibujos y los colores
	call 00024h		;4051   ; BIOS ENASLT - Switches to specified slot and page definitively
arranca_programa:		; Con las ranuras ya puestas: borra la memoria, pone SCREEN 1 con los registros cambiados y monta el nucleo
	ld sp,0e540h		;4054   ; la pila del nucleo
	ld hl,0e000h		;4057   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	ld de,0e001h		;405a   ; cuantos juegan; 0, demostracion
	ld bc,007ffh		;405d   ; 2.048 bytes de variables y pilas, 0xE000-0xE7FF
	ld (hl),000h		;4060   ; todo a cero
	ldir		;4062   ; lo repite hasta el final
	call calla		;4064   ; el PSG callado
	xor a			;4067
	ld (0f3dbh),a		;4068   ; CLIKSW a cero: las teclas no hacen clic
	ld a,001h		;406b   ; SCREEN 1
	ld (0fcafh),a		;406d   ; SCRMOD, para que la BIOS lo sepa
	call 0005fh		;4070   ; BIOS CHGMOD - Switches to given screen mode
	call 00069h		;4073   ; BIOS CLRSPR - Initialises all sprites
	call 00041h		;4076   ; BIOS DISSCR - Inhibits the screen display
	call 000c3h		;4079   ; BIOS CLS - Clears the screen
	call monta_titulo		;407c   ; registros y dibujos del titulo
	call 00044h		;407f   ; BIOS ENASCR - Displays the screen
	call prepara_tareas		;4082   ; cuatro tareas, y solo la 3 en marcha
	di			;4085   ; que ninguna otra tarea toque la VRAM a la vez
	ld hl,0fd9ah		;4086   ; H.KEYI: la BIOS pasa por aqui al principio de cada interrupcion
	ld de,04100h		;4089   ; la rutina de cada interrupcion
	call pon_gancho		;408c
	jp reparte		;408f   ; entra en el nucleo, y ya no vuelve
pon_gancho:		; Escribe "jp DE" en el gancho HL
	ld (hl),0c3h		;4092   ; el codigo de "jp"
	inc hl			;4094
	ld (hl),e			;4095
	inc hl			;4096
	ld (hl),d			;4097
	ret			;4098

; ----------------------------------------------------------------------
; DATOS relleno_1: Relleno, 0x00 y 0xFF alternos con algun bit cambiado: lo
;   que habia en una memoria sin escribir. Nada lo lee
;   0x4099..0x4100  (103 bytes)
DATA_relleno_1:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4099  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 40a9  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,000h,011h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 40b9  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 40c9  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 40d9  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 40e9  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h	; 40f9

; ======================================================================
; CODIGO 0x4100..0x4206  (262 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL NUCLEO: CUATRO TAREAS A LA VEZ =====
; Cuatro programas que se turnan. En cada interrupcion se guarda el que estaba y se da paso al primero que pueda seguir, por orden: el 0 manda sobre todos.
; Estado de cada tarea en 0xE414: bit 7, empezada y con sus registros guardados; bit 6, le toca; bit 4, dormida. Los que quedan por dormir, en 0xE418; las pilas guardadas, en 0xE40C.
; ----------------------------------------------------------------------
gancho_interrupcion:		; H.KEYI: cambia la direccion a la que volvera la BIOS por la del nucleo, y guarda la buena
	di			;4100   ; que ninguna otra tarea toque la VRAM a la vez
	ld (0e42ch),sp		;4101   ; la pila tal como esta dentro de la BIOS
	ld hl,(0e42ch)		;4105   ; la pila de la interrupcion
	ld de,00016h		;4108   ; 22 bytes mas arriba: la vuelta al gancho y diez registros que apila la BIOS
	ld bc,tras_interrupcion		;410b   ; a donde va a volver en su lugar
	add hl,de			;410e   ; HL apunta a la direccion del programa interrumpido
	ld a,(hl)			;410f
	ld (0e42ah),a		;4110   ; la guarda, los dos bytes
	ld (hl),c			;4113   ; y pone la del nucleo
	inc hl			;4114
	ld a,(hl)			;4115
	ld (0e42bh),a		;4116   ; la direccion interrumpida, byte alto
	ld (hl),b			;4119
	ret			;411a   ; la BIOS sigue con lo suyo: lee el estado del VDP y el teclado
tras_interrupcion:		; Aqui "vuelve" la BIOS: guarda la tarea interrumpida, suena la musica, cuenta el tiempo y reparte
	di			;411b   ; que ninguna otra tarea toque la VRAM a la vez
	dec sp			;411c   ; hueco para la direccion de vuelta de verdad
	dec sp			;411d
	push hl			;411e   ; guarda HL debajo sin perder el hueco
	inc sp			;411f
	inc sp			;4120
	ld hl,(0e42ah)		;4121   ; la direccion donde se corto el programa
	ex (sp),hl			;4124   ; HL recupera su valor y el hueco se queda con la direccion
	dec sp			;4125   ; vuelve a poner la pila en su sitio
	dec sp			;4126
	pop hl			;4127
	push af			;4128   ; y todos los registros, encima
	push bc			;4129
	push de			;412a
	push hl			;412b
	push ix		;412c
	push iy		;412e
	call guarda_pila		;4130   ; apunta la pila de la tarea
	ld sp,0e540h		;4133   ; desde aqui, con la pila del nucleo
	call cuenta_interrupcion		;4136   ; una interrupcion mas
	call suena		;4139   ; la musica
	call cuenta_dormidas		;413c   ; los que duermen, un paso menos
	jp reparte		;413f   ; a ver a quien le toca

; ----------------------------------------------------------------------
; ===== EL REPARTO =====
; ----------------------------------------------------------------------
reparte:		; Busca la primera tarea que pueda correr y le da paso; si no hay ninguna, espera a la interrupcion
	ld a,0ffh		;4142   ; 0xFF: ninguna en marcha
	ld (0e406h),a		;4144   ; la tarea en marcha
	ei			;4147   ; si salta aqui la interrupcion, no hay nada que guardar
	ld hl,0e414h		;4148   ; el estado de las cuatro
	ld b,000h		;414b
	ld c,004h		;414d   ; cuatro tareas
mira_tarea:
	ld a,(hl)			;414f
	and 030h		;4150   ; dormida: la siguiente
	jp nz,tarea_siguiente		;4152
	ld a,(hl)			;4155
	and 0c0h		;4156   ; empezada o con turno: esta
	jp nz,da_paso		;4158
tarea_siguiente:
	inc hl			;415b
	inc b			;415c
	dec c			;415d
	jp nz,mira_tarea		;415e   ; hasta acabar
	halt			;4161   ; todas dormidas: hasta la interrupcion
da_paso:
	di			;4162   ; que ninguna otra tarea toque la VRAM a la vez
	ld a,b			;4163   ; el numero de la tarea
	ld (0e406h),a		;4164   ; la tarea en marcha
	ld a,(hl)			;4167
	and 080h		;4168   ; ya empezada?
	jp nz,sigue_tarea		;416a
	ld (hl),080h		;416d   ; no: empieza ahora y gasta su turno
	ld hl,(0e406h)		;416f   ; la tarea en marcha
	ld de,04733h		;4172   ; la pila de cada una
	add hl,hl			;4175   ; dos bytes por tarea
	add hl,de			;4176
	ld e,(hl)			;4177
	inc hl			;4178
	ld d,(hl)			;4179
	ex de,hl			;417a
	ld sp,hl			;417b   ; su pila
	ld hl,(0e406h)		;417c   ; la tarea en marcha
	ex de,hl			;417f
	ld hl,(0e41ch)		;4180   ; la tabla de tareas, por su puntero
	add hl,de			;4183
	add hl,de			;4184
	ld e,(hl)			;4185
	inc hl			;4186
	ld d,(hl)			;4187
	ex de,hl			;4188
	ei			;4189   ; y ya pueden
	jp (hl)			;418a   ; entra por el principio
sigue_tarea:		; Recupera pila y registros de una tarea ya empezada
	ld hl,(0e406h)		;418b   ; la tarea en marcha
	ld de,0e40ch		;418e   ; donde se guardaron las pilas
	add hl,hl			;4191
	add hl,de			;4192
	ld e,(hl)			;4193
	inc hl			;4194
	ld d,(hl)			;4195
	ex de,hl			;4196
	ld sp,hl			;4197   ; la pila tal como estaba
	pop iy		;4198
	pop ix		;419a
	pop hl			;419c
	pop de			;419d
	pop bc			;419e
	pop af			;419f
	ei			;41a0   ; y ya pueden
	reti		;41a1   ; y sigue donde se quedo
duerme:		; Duerme la tarea que llama durante A interrupciones y da paso a otra
	di			;41a3   ; que ninguna otra tarea toque la VRAM a la vez
	push af			;41a4   ; se guarda como si la hubiera cortado una interrupcion
	push bc			;41a5
	push de			;41a6
	push hl			;41a7
	push ix		;41a8
	push iy		;41aa
	call guarda_pila		;41ac   ; apunta su pila y deja A en 0xE40B
	ld sp,0e540h		;41af   ; la pila del nucleo
	ld hl,(0e406h)		;41b2   ; la tarea en marcha
	ld de,0e418h		;41b5   ; lo que le queda por dormir
	add hl,de			;41b8
	ld a,(0e40bh)		;41b9   ; lo que va a dormir
	ld (hl),a			;41bc
	ld hl,(0e406h)		;41bd   ; la tarea en marcha
	ld de,0e414h		;41c0   ; su estado
	add hl,de			;41c3
	ld a,(hl)			;41c4
	or 010h		;41c5   ; dormida
	ld (hl),a			;41c7
	jp reparte		;41c8   ; a ver a quien le toca
acaba_tarea:		; La tarea que llama se da por terminada: en la interrupcion siguiente empezara desde el principio
	di			;41cb   ; que ninguna otra tarea toque la VRAM a la vez
	ld sp,0e540h		;41cc   ; deja la suya: no va a volver
	ld hl,(0e406h)		;41cf   ; la tarea en marcha
	ld de,0e414h		;41d2   ; el estado de las tareas
	add hl,de			;41d5
	ld a,(hl)			;41d6   ; sin empezar
	and 07fh		;41d7
	ld (hl),a			;41d9
	jp reparte		;41da   ; a ver a quien le toca

; ----------------------------------------------------------------------
; ===== PANTALLA Y DIBUJOS =====
; ----------------------------------------------------------------------
monta_titulo:		; Registros del VDP, dibujos y colores del titulo, y la pantalla limpia
	ld hl,04206h		;41dd   ; ocho registros
	call carga_dibujos		;41e0   ; los pone
	call borra_pantalla		;41e3   ; en blanco
	ld hl,04216h		;41e6   ; y el 1 otra vez, ahora con la pantalla encendida
	ld b,(hl)			;41e9
	inc hl			;41ea
	ld c,(hl)			;41eb
	call 00047h		;41ec   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;41ef
monta_juego:		; Cambia los primeros 64 caracteres por los de las apuestas y la carrera
	call 00041h		;41f0   ; BIOS DISSCR - Inhibits the screen display | apaga la pantalla mientras tanto
	call cambia_caracteres		;41f3   ; cifras, circulos, gradas y arboles en vez del rotulo
	call borra_pantalla		;41f6   ; en blanco
	ld hl,04216h		;41f9   ; registro 1, con la pantalla encendida
	ld b,(hl)			;41fc
	inc hl			;41fd
	ld c,(hl)			;41fe
	call 00047h		;41ff   ; BIOS WRTVDP - Writes data in the VDP-register
	call 00044h		;4202   ; BIOS ENASCR - Displays the screen
	ret			;4205

; ----------------------------------------------------------------------
; DATOS r_vdp: Registros del VDP, (valor, registro): SCREEN 2, nombres en
;   0x3800, colores en 0x2000, dibujos en 0x0000, sprites en 0x1C00 y sus
;   dibujos en 0x1800, de 16x16
;   0x4206..0x4216  (16 bytes)
DATA_r_vdp:
	defb 002h,000h	; 4206
	defb 0a2h,001h	; 4208
	defb 00eh,002h	; 420a
	defb 0ffh,003h	; 420c
	defb 003h,004h	; 420e
	defb 038h,005h	; 4210
	defb 003h,006h	; 4212
	defb 0f0h,007h	; 4214

; ----------------------------------------------------------------------
; DATOS r_vdp_enciende: Registro 1 con la pantalla encendida
;   0x4216..0x4218  (2 bytes)
DATA_r_vdp_enciende:
	defb 0e2h,001h	; 4216

; ======================================================================
; CODIGO 0x4218..0x4701  (1257 bytes)
; ======================================================================


carga_dibujos:		; Los ocho registros de HL y los dibujos: el mismo juego de caracteres en los tres tercios
	ld d,008h		;4218   ; ocho parejas
registro:
	ld b,(hl)			;421a
	inc hl			;421b
	ld c,(hl)			;421c
	inc hl			;421d
	call 00047h		;421e   ; BIOS WRTVDP - Writes data in the VDP-register
	dec d			;4221
	jr nz,registro		;4222
	ld hl,07800h		;4224   ; 256 caracteres
	ld de,04000h		;4227   ; VRAM 0x0000, primer tercio
	ld bc,00800h		;422a
	call a_la_vram		;422d   ; copia
	ld hl,07800h		;4230
	ld de,04800h		;4233   ; segundo tercio
	ld bc,00800h		;4236
	call a_la_vram		;4239   ; copia
	ld hl,07800h		;423c
	ld de,05000h		;423f   ; tercer tercio
	ld bc,00800h		;4242
	call a_la_vram		;4245   ; copia
	ld hl,08800h		;4248   ; un color por caracter
	ld de,06000h		;424b   ; VRAM 0x2000
	ld bc,00800h		;424e
	call cambia_hl_de		;4251   ; cambia HL y DE: el siguiente los quiere al reves
	call vuelca_colores		;4254   ; cada color, ocho veces
	ld hl,08800h		;4257
	ld de,06800h		;425a   ; segundo tercio
	ld bc,00800h		;425d
	call cambia_hl_de		;4260
	call vuelca_colores		;4263   ; ocho lineas por caracter
	ld hl,08800h		;4266
	ld de,07000h		;4269   ; tercer tercio
	ld bc,00800h		;426c
	call cambia_hl_de		;426f
	call vuelca_colores		;4272   ; ocho lineas por caracter
	ld hl,09800h		;4275   ; los sprites
	ld de,05800h		;4278   ; VRAM 0x1800
	ld bc,00400h		;427b   ; 1.024 bytes; solo los 256 primeros son dibujos, lo demas es relleno
	call a_la_vram		;427e   ; copia
	ret			;4281
cambia_caracteres:		; Los 64 primeros caracteres y sus colores, en los tres tercios
	ld hl,08000h		;4282   ; los dibujos de la carrera
	ld de,04000h		;4285   ; primer tercio
	ld bc,00200h		;4288   ; 64 caracteres
	call a_la_vram_por_partes		;428b   ; en cuanto empiece un cuadro
	ld hl,08000h		;428e
	ld de,04800h		;4291   ; segundo tercio
	ld bc,00200h		;4294
	call a_la_vram_por_partes		;4297   ; en cuanto empiece un cuadro
	ld hl,08000h		;429a
	ld de,05000h		;429d   ; tercer tercio
	ld bc,00200h		;42a0
	call a_la_vram_por_partes		;42a3   ; en cuanto empiece un cuadro
	ld hl,08900h		;42a6   ; los colores, ya con sus ocho lineas por caracter
	ld de,06000h		;42a9
	ld bc,00200h		;42ac
	call a_la_vram_por_partes		;42af   ; en cuanto empiece un cuadro
	ld hl,08b00h		;42b2   ; y los de los 64 siguientes, que conservan su dibujo
	ld de,06200h		;42b5
	ld bc,00200h		;42b8
	call a_la_vram_por_partes		;42bb   ; en cuanto empiece un cuadro
	ld hl,08900h		;42be
	ld de,06800h		;42c1
	ld bc,00200h		;42c4
	call a_la_vram_por_partes		;42c7   ; en cuanto empiece un cuadro
	ld hl,08b00h		;42ca
	ld de,06a00h		;42cd
	ld bc,00200h		;42d0
	call a_la_vram_por_partes		;42d3   ; en cuanto empiece un cuadro
	ld hl,08900h		;42d6
	ld de,07000h		;42d9
	ld bc,00200h		;42dc
	call a_la_vram_por_partes		;42df   ; en cuanto empiece un cuadro
	ld hl,08b00h		;42e2
	ld de,07200h		;42e5
	ld bc,00200h		;42e8
	call a_la_vram_por_partes		;42eb   ; en cuanto empiece un cuadro
	ret			;42ee
a_la_vram_por_partes:		; Como a_la_vram, pero espera antes a que empiece un cuadro
	push bc			;42ef
	ld a,(0e408h)		;42f0   ; la cuenta de interrupciones
	inc a			;42f3   ; la siguiente
	ld b,a			;42f4
espera_cuadro:
	ld a,(0e408h)		;42f5   ; la cuenta de interrupciones
	cp b			;42f8
	jr nz,espera_cuadro		;42f9
	pop bc			;42fb
	call a_la_vram		;42fc   ; copia
	ret			;42ff
cambia_hl_de:
	ex de,hl			;4300
	ret			;4301
a_la_vram:		; BC bytes de HL a la VRAM DE
	call 0005ch		;4302   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;4305
rellena_vram:		; BC bytes de A en la VRAM HL
	ld d,a			;4306   ; WRTVRM no conserva A
rellena_vram_byte:
	ld a,d			;4307
	call 0004dh		;4308   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;430b
	dec bc			;430c
	ld a,c			;430d
	or b			;430e
	jr nz,rellena_vram_byte		;430f
	ret			;4311
vuelca_colores:		; Cada byte de DE, ocho veces en la VRAM HL: las ocho lineas del caracter
	ld a,008h		;4312
vuelca_colores_linea:
	push af			;4314
	ld a,(de)			;4315
	call 0004dh		;4316   ; BIOS WRTVRM - Writes data in VRAM
	dec bc			;4319   ; cuenta los que quedan en la VRAM
	ld a,c			;431a
	or b			;431b
	jr z,vuelca_colores_fin		;431c
	inc hl			;431e
	pop af			;431f
	dec a			;4320
	jr nz,vuelca_colores_linea		;4321
	inc de			;4323   ; el color del caracter siguiente
	jr vuelca_colores		;4324   ; ocho lineas por caracter
vuelca_colores_fin:
	pop af			;4326
	ret			;4327
borra_pantalla:		; Espacios en las 24 filas y ningun sprite. Tarda mas de un cuadro, y si la tarea 0 toca la VRAM en medio se queda alguna letra sin borrar
	call 00041h		;4328   ; BIOS DISSCR - Inhibits the screen display
	ld hl,07800h		;432b   ; VRAM 0x3800, las 16 primeras filas
	ld a,020h		;432e   ; el espacio
	ld bc,00200h		;4330
	call rellena_vram		;4333
	ld hl,07a00h		;4336   ; y las ocho ultimas
	ld a,020h		;4339
	ld bc,00100h		;433b
	call rellena_vram		;433e
	ld hl,05c00h		;4341   ; los 32 sprites
	xor a			;4344   ; Y = 0 y color transparente
	ld bc,00080h		;4345
	call rellena_vram		;4348
	ld hl,07880h		;434b   ; filas 4 a 7: ya estaban borradas
	ld a,020h		;434e
	ld bc,00080h		;4350
	call rellena_vram		;4353
	call 00044h		;4356   ; BIOS ENASCR - Displays the screen
	ret			;4359
prepara_tareas:		; La tabla de tareas y su estado de salida: tres paradas y la 3 lista
	ld hl,0472bh		;435a   ; titulo, apuestas, carrera y cursor
	ld (0e41ch),hl		;435d   ; la tabla de tareas
	ld hl,0e414h		;4360   ; el estado de las cuatro
	ld bc,00040h		;4363   ; B = 0, parada; C = 0x40, le toca
	ld a,003h		;4366
tarea_parada:
	ld (hl),b			;4368
	inc hl			;4369
	dec a			;436a
	jr nz,tarea_parada		;436b
	ld (hl),c			;436d   ; la 3: el titulo
	ret			;436e
cuenta_interrupcion:		; Suma uno al reloj general, 0xE408
	ld hl,(0e408h)		;436f   ; la cuenta de interrupciones
	inc hl			;4372
	ld (0e408h),hl		;4373   ; la cuenta de interrupciones
	ret			;4376
guarda_pila:		; Apunta la pila de la tarea en marcha; con 0xFF no hay ninguna
	ld (0e40bh),a		;4377   ; de paso, lo que va a dormir
	ld hl,(0e406h)		;437a   ; la tarea en marcha
	ld a,l			;437d
	cp 0ffh		;437e   ; 0xFF: se estaba esperando
	ret z			;4380
	ld de,0e40ch		;4381   ; las pilas guardadas
	add hl,hl			;4384   ; dos bytes por tarea
	add hl,de			;4385
	ex de,hl			;4386
	ld hl,00000h		;4387
	add hl,sp			;438a   ; la pila de ahora
	inc hl			;438b   ; menos la vuelta de esta llamada
	inc hl			;438c
	ex de,hl			;438d
	ld (hl),e			;438e
	inc hl			;438f
	ld (hl),d			;4390
	ret			;4391
cuenta_dormidas:		; Un paso menos a cada tarea dormida, y turno nuevo para todas
	ld hl,0e418h		;4392   ; lo que les queda
	ld de,0e414h		;4395   ; su estado
	ld b,004h		;4398
mira_dormida:
	ld a,(hl)			;439a
	or a			;439b
	jr z,dormida_siguiente		;439c   ; no dormia
	dec (hl)			;439e
	jr nz,dormida_siguiente		;439f
	ld a,(de)			;43a1
	and 0efh		;43a2   ; cumplido: despierta
	ld (de),a			;43a4
dormida_siguiente:
	inc hl			;43a5
	inc de			;43a6
	dec b			;43a7
	jr nz,mira_dormida		;43a8   ; hasta acabar
	ld hl,0e414h		;43aa   ; el estado de las tareas
	ld b,004h		;43ad
turno_nuevo:
	ld a,(hl)			;43af
	or 040h		;43b0   ; a las cuatro les toca otra vez
	ld (hl),a			;43b2
	inc hl			;43b3
	dec b			;43b4
	jr nz,turno_nuevo		;43b5
	ret			;43b7

; ----------------------------------------------------------------------
; ===== MANDOS =====
; Todo el mundo juega con lo mismo: cualquiera de los dos mandos o el teclado. 0xE400 y 0xE401: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 disparo.
; ----------------------------------------------------------------------
lee_mandos:		; Teclado y los dos mandos, juntos en 0xE400 y 0xE401
	di			;43b8   ; que ninguna otra tarea toque la VRAM a la vez
	push af			;43b9
	push bc			;43ba
	push de			;43bb
	push hl			;43bc
	push ix		;43bd
	push iy		;43bf
	call lee_barra_y_return		;43c1   ; panel tactil, barra y RETURN
	call lee_cursores		;43c4   ; cursores, barra y RETURN
	call lee_mando_1		;43c7   ; mando 1
	call lee_mando_2		;43ca   ; mando 2
	ld a,(0e402h)		;43cd   ; mando 1
	ld b,a			;43d0
	ld a,(0e400h)		;43d1   ; lo que hay pulsado
	or b			;43d4   ; mando 1 con el teclado
	ld (0e400h),a		;43d5   ; lo que hay pulsado
	ld a,(0e403h)		;43d8   ; mando 2
	ld b,a			;43db
	ld a,(0e401h)		;43dc   ; mando 2 y cursores
	or b			;43df   ; mando 2 con los cursores
	ld (0e401h),a		;43e0   ; mando 2 y cursores
	pop iy		;43e3
	pop ix		;43e5
	pop hl			;43e7
	pop de			;43e8
	pop bc			;43e9
	pop af			;43ea
	ei			;43eb   ; y ya pueden
	ret			;43ec
lee_barra_y_return:
	ld a,000h		;43ed   ; GTPAD 0: si hay un panel tactil apoyado en el puerto 1. Donde pide GTPAD, todo lo demas parece esperar GTSTCK
	call 000dbh		;43ef   ; BIOS GTPAD - Returns current touch pad status
	call direccion_a_bits		;43f2   ; 0x00 o 0xFF: ninguno de los dos es una direccion
	ld a,008h		;43f5   ; fila 8 del teclado
	call 00141h		;43f7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;43fa   ; pulsada = 1
	sla a		;43fb   ; la barra, del bit 0 al 4
	sla a		;43fd
	sla a		;43ff
	sla a		;4401
	and 010h		;4403
	ld (0e400h),a		;4405   ; lo que hay pulsado
	ld a,007h		;4408   ; fila 7
	call 00141h		;440a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;440d
	srl a		;440e   ; RETURN, del bit 7 al 5
	srl a		;4410
	and 020h		;4412
	ld b,a			;4414
	ld a,(0e400h)		;4415   ; lo que hay pulsado
	or b			;4418
	ld b,a			;4419
	ld a,(0e404h)		;441a   ; la direccion, en bits
	or b			;441d
	ld (0e400h),a		;441e   ; lo que hay pulsado
	ret			;4421
lee_cursores:
	ld a,008h		;4422   ; fila 8: cursores y barra
	call 00141h		;4424   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4427
	ld b,a			;4428
	and 0f0h		;4429   ; los cursores, en los bits altos
	bit 4,a		;442b   ; izquierda
	jr z,cursor_arriba		;442d
	set 2,a		;442f
cursor_arriba:
	bit 5,a		;4431   ; arriba
	jr z,cursor_abajo		;4433
	set 0,a		;4435
cursor_abajo:
	bit 6,a		;4437   ; abajo
	jr z,cursor_derecha		;4439
	set 1,a		;443b
cursor_derecha:
	bit 7,a		;443d   ; derecha
	jr z,cursor_barra		;443f
	set 3,a		;4441
cursor_barra:
	and 00fh		;4443
	ld c,a			;4445
	ld a,b			;4446
	sla a		;4447   ; la barra, al bit 4
	sla a		;4449
	sla a		;444b
	and 010h		;444d
	or c			;444f
	ld (0e401h),a		;4450   ; mando 2 y cursores
	ld a,007h		;4453   ; fila 7
	call 00141h		;4455   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4458
	srl a		;4459   ; RETURN, al bit 5
	and 020h		;445b
	ld b,a			;445d
	ld a,(0e401h)		;445e   ; mando 2 y cursores
	or b			;4461
	ld (0e401h),a		;4462   ; mando 2 y cursores
	ret			;4465
lee_mando_1:
	ld a,001h		;4466   ; palanca 1
	call 000d5h		;4468   ; BIOS GTSTCK - Returns the joystick status
	call direccion_a_bits		;446b   ; de 1 a 8, a bits
	ld a,001h		;446e   ; boton A
	call 000d8h		;4470   ; BIOS GTTRIG - Returns current trigger status
	ld (0e402h),a		;4473   ; mando 1
	ld a,003h		;4476   ; boton B
	call 000d8h		;4478   ; BIOS GTTRIG - Returns current trigger status
	ld b,000h		;447b
	cp 0ffh		;447d
	jr nz,boton_1a		;447f
	set 4,b		;4481
boton_1a:
	ld a,(0e402h)		;4483   ; mando 1
	cp 0ffh		;4486
	jr nz,mando_1_junta		;4488
	set 5,b		;448a
mando_1_junta:
	ld a,(0e404h)		;448c   ; la direccion, en bits
	or b			;448f   ; direccion y botones
	ld (0e402h),a		;4490   ; mando 1
	ret			;4493
lee_mando_2:
	ld a,002h		;4494   ; palanca 2
	call 000d5h		;4496   ; BIOS GTSTCK - Returns the joystick status
	call direccion_a_bits		;4499
	ld a,002h		;449c   ; boton A
	call 000d8h		;449e   ; BIOS GTTRIG - Returns current trigger status
	ld (0e403h),a		;44a1   ; mando 2
	ld a,004h		;44a4   ; boton B
	call 000d8h		;44a6   ; BIOS GTTRIG - Returns current trigger status
	ld b,000h		;44a9
	cp 0ffh		;44ab
	jr nz,boton_2a		;44ad
	set 4,b		;44af
boton_2a:
	ld a,(0e403h)		;44b1   ; mando 2
	cp 0ffh		;44b4
	jr nz,mando_2_junta		;44b6
	set 5,b		;44b8
mando_2_junta:
	ld a,(0e404h)		;44ba   ; la direccion, en bits
	or b			;44bd
	ld (0e403h),a		;44be   ; mando 2
	ret			;44c1
direccion_a_bits:		; De la direccion de GTSTCK (0 a 8) a un bit por sentido, en 0xE404
	ld b,000h		;44c2
	or a			;44c4
	jr z,dir_fin		;44c5
	cp 001h		;44c7   ; arriba
	jr nz,dir_2		;44c9
	set 0,b		;44cb
dir_2:
	cp 002h		;44cd   ; arriba a la derecha
	jr nz,dir_3		;44cf
	set 0,b		;44d1
	set 3,b		;44d3
dir_3:
	cp 003h		;44d5   ; derecha
	jr nz,dir_4		;44d7
	set 3,b		;44d9
dir_4:
	cp 004h		;44db   ; abajo a la derecha
	jr nz,dir_5		;44dd
	set 1,b		;44df
	set 3,b		;44e1
dir_5:
	cp 005h		;44e3   ; abajo
	jr nz,dir_6		;44e5
	set 1,b		;44e7
dir_6:
	cp 006h		;44e9   ; abajo a la izquierda
	jr nz,dir_7		;44eb
	set 1,b		;44ed
	set 2,b		;44ef
dir_7:
	cp 007h		;44f1   ; izquierda
	jr nz,dir_8		;44f3
	set 2,b		;44f5
dir_8:
	cp 008h		;44f7   ; arriba a la izquierda
	jr nz,dir_fin		;44f9
	set 0,b		;44fb
	set 2,b		;44fd
dir_fin:
	ld a,b			;44ff
	ld (0e404h),a		;4500   ; la direccion, en bits
	ret			;4503

; ----------------------------------------------------------------------
; ===== TEXTOS Y NUMEROS =====
; ----------------------------------------------------------------------
pinta:		; BC caracteres de HL en la fila D, columna E. No cambia ningun registro
	push af			;4504
	push bc			;4505
	push de			;4506
	push hl			;4507
	call a_direccion		;4508   ; fila y columna a direccion
	call a_la_vram		;450b   ; copia
	pop hl			;450e
	pop de			;450f
	pop bc			;4510
	pop af			;4511
	ret			;4512
a_direccion:		; DE (fila, columna) pasa a ser su direccion en la tabla de nombres
	push hl			;4513
	ex de,hl			;4514   ; HL = fila y columna
	ld a,h			;4515
	ld h,000h		;4516
	ld de,00020h		;4518   ; 32 por fila
baja_fila:
	or a			;451b
	jr z,suma_columna		;451c
	add hl,de			;451e
	dec a			;451f
	jr baja_fila		;4520
suma_columna:
	ld de,07800h		;4522   ; VRAM 0x3800
	add hl,de			;4525
	ex de,hl			;4526
	pop hl			;4527
	ret			;4528
pon_sprites:		; C bytes de HL en los atributos, desde el sprite E
	push af			;4529
	push bc			;452a
	push de			;452b
	push hl			;452c
	ld a,e			;452d
	ld hl,00000h		;452e
	ld de,00004h		;4531   ; cuatro bytes cada uno
sprite_siguiente:
	or a			;4534
	jr z,sprites_a_vram		;4535
	add hl,de			;4537
	dec a			;4538
	jr sprite_siguiente		;4539
sprites_a_vram:
	ld de,05c00h		;453b   ; VRAM 0x1C00
	add hl,de			;453e
	ex de,hl			;453f
	pop hl			;4540
	push hl			;4541
	ld b,000h		;4542   ; BC = cuantos
	call a_la_vram		;4544   ; copia
	pop hl			;4547
	pop de			;4548
	pop bc			;4549
	pop af			;454a
	ret			;454b
pinta_numero:		; C cifras de HL (dos por byte) en D, E. B: bit 0, con las cifras de las apuestas; bit 1, con sus ceros delante
	push af			;454c
	push bc			;454d
	push de			;454e
	push hl			;454f
	push ix		;4550
	call a_direccion		;4552   ; a direccion de VRAM
	call saca_cifras		;4555   ; las cifras, a 0xE41E
	ld hl,0e41eh		;4558   ; las cifras, ya como caracteres
	bit 0,c		;455b   ; con cifras impares se salta la primera
	jr z,pinta_cifras		;455d
	ld hl,0e41fh		;455f   ; las cifras, desde la segunda
pinta_cifras:
	ld b,000h		;4562   ; BC = cuantos
	call a_la_vram		;4564   ; copia
	pop ix		;4567
	pop hl			;4569
	pop de			;456a
	pop bc			;456b
	pop af			;456c
	ret			;456d
saca_cifras:		; De dos cifras por byte a un caracter por cifra, y borra los ceros de delante
	push bc			;456e
	ld ix,0e41eh		;456f   ; las cifras, ya como caracteres
cifra_alta:
	ld a,(hl)			;4573
	and 0f0h		;4574   ; la mitad alta
	srl a		;4576   ; a la mitad baja
	srl a		;4578
	srl a		;457a
	srl a		;457c
	bit 0,b		;457e
	jr z,cifra_alta_ascii		;4580
	cp 00ah		;4582   ; con el bit 0, la cifra es el propio caracter: 0x00 a 0x09, las del otro color, con las que se escriben las apuestas
	jr cifra_alta_letra		;4584
cifra_alta_ascii:
	or 030h		;4586   ; el caracter de la cifra
	cp 03ah		;4588
cifra_alta_letra:
	jr c,guarda_cifra_alta		;458a
	add a,007h		;458c   ; de A a F
guarda_cifra_alta:
	ld (ix+000h),a		;458e
	inc ix		;4591
	ld a,(hl)			;4593
	and 00fh		;4594
	bit 0,b		;4596
	jr z,cifra_baja_ascii		;4598
	cp 00ah		;459a
	jr cifra_baja_letra		;459c
cifra_baja_ascii:
	or 030h		;459e   ; a caracter
	cp 03ah		;45a0
cifra_baja_letra:
	jr c,guarda_cifra_baja		;45a2
	add a,007h		;45a4
guarda_cifra_baja:
	ld (ix+000h),a		;45a6
	inc hl			;45a9
	inc ix		;45aa
	dec c			;45ac   ; dos cifras menos
	jr z,quita_ceros		;45ad
	dec c			;45af
	jr nz,cifra_alta		;45b0
quita_ceros:
	pop bc			;45b2
	push bc			;45b3
	bit 1,b		;45b4   ; con el bit 1 se dejan
	jr nz,cifras_listas		;45b6
	bit 0,c		;45b8   ; impares: la primera no cuenta
	jr nz,quita_ceros_desde		;45ba
	dec c			;45bc
quita_ceros_desde:
	ld hl,0e41eh		;45bd   ; las cifras, ya como caracteres
mira_cero:
	ld a,(hl)			;45c0
	bit 0,b		;45c1
	jr z,cero_ascii		;45c3
	cp 000h		;45c5
	jr no_es_cero		;45c7
cero_ascii:
	cp 030h		;45c9
no_es_cero:
	jr nz,cifras_listas		;45cb
	ld a,020h		;45cd   ; un espacio en su lugar
	ld (hl),a			;45cf
	inc hl			;45d0
	ld a,c			;45d1
	or a			;45d2
	jr z,cifras_listas		;45d3
	dec c			;45d5   ; la ultima cifra se queda aunque sea cero
	jr nz,mira_cero		;45d6   ; hasta acabar
cifras_listas:
	pop bc			;45d8
	ret			;45d9

; ----------------------------------------------------------------------
; ===== MUSICA Y SONIDOS =====
; Una nota son dos bytes: (duracion en interrupciones, volumen al reves) y (canal, octava, nota). Las que van seguidas con el canal distinto de cero suenan a la vez: la ultima es la del canal 0. 0xFF acaba, 0xF8 vuelve a empezar.
; ----------------------------------------------------------------------
suena:		; Una vez por interrupcion: atiende el encargo de 0xE42E y pone las notas que tocan
	ld a,(0e42eh)		;45da   ; el sonido que se pide
	and 00fh		;45dd
	ret z			;45df   ; cero: nada que hacer
	cp 00fh		;45e0   ; 0x0F: silencio
	jr z,fin_del_sonido		;45e2   ; silencio
	ld c,a			;45e4
	ld a,(0e42fh)		;45e5   ; el que esta sonando
	cp c			;45e8   ; el mismo que ya suena?
	jr z,pon_notas		;45e9
	ld a,c			;45eb   ; uno nuevo: desde el principio
	ld (0e42fh),a		;45ec   ; el que esta sonando
	dec a			;45ef
	ld b,000h		;45f0
	add a,a			;45f2   ; dos bytes por sonido
	ld c,a			;45f3
	ld ix,04719h		;45f4
	add ix,bc		;45f8
	ld l,(ix+000h)		;45fa   ; donde empieza
	ld h,(ix+001h)		;45fd
	ld (0e430h),hl		;4600   ; por donde va
notas_siguientes:		; Copia a 0xE432 las notas que suenan a la vez
	ld hl,(0e430h)		;4603   ; por donde va
	ld de,0e432h		;4606   ; las notas que suenan
	ld a,(hl)			;4609
	cp 0ffh		;460a   ; final
	jr z,sonido_acabado		;460c
	cp 0f8h		;460e   ; vuelta a empezar
	jr z,desde_el_principio		;4610
copia_nota:
	ld a,(0e42eh)		;4612   ; el sonido que se pide
	cp 004h		;4615   ; el galope lleva su propio azar
	jr z,nota_de_galope		;4617
copia_nota_tal_cual:
	ld a,(hl)			;4619
guarda_nota:
	ld (de),a			;461a
	inc hl			;461b
	inc de			;461c
	ld a,(hl)			;461d
	ld (de),a			;461e
	inc hl			;461f
	inc de			;4620
	and 0c0h		;4621   ; canal 0: era la ultima
	jr nz,copia_nota		;4623
	ld (0e430h),hl		;4625   ; por donde va
	ld a,b			;4628   ; en la primera vez no espera a la interrupcion siguiente
	or a			;4629
	jr z,pon_notas		;462a
	ret			;462c
desde_el_principio:
	xor a			;462d
	ld (0e42fh),a		;462e   ; como si no sonara nada
	jr suena		;4631
fin_del_sonido:
	call calla		;4633   ; calla las tres voces
	xor a			;4636
	ld (0e42eh),a		;4637   ; el sonido que se pide
	ld (0e42fh),a		;463a   ; el que esta sonando
	ret			;463d
pon_notas:		; Las notas de 0xE432 al PSG, y un paso menos a su duracion
	ld de,0e432h		;463e   ; las notas que suenan
pon_una_nota:
	inc de			;4641
	call saca_tono		;4642   ; el tono
	dec de			;4645
	call saca_volumen		;4646   ; el volumen
	push de			;4649
	ld hl,0e43bh		;464a   ; el tono
	ld a,(0e43ah)		;464d   ; el canal
	and 0c0h		;4650   ; el canal, en los dos bits altos
	rlc a		;4652
	rlc a		;4654
	ld d,a			;4656
	rlc a		;4657   ; dos registros de tono por canal
	ld e,(hl)			;4659
	call 00093h		;465a   ; BIOS WRTPSG - Writes data to PSG-register | parte baja
	inc hl			;465d
	inc a			;465e
	ld e,(hl)			;465f
	call 00093h		;4660   ; BIOS WRTPSG - Writes data to PSG-register | parte alta
	inc hl			;4663
	ld a,d			;4664
	add a,008h		;4665   ; registro 8, 9 o 10: el volumen
	ld e,(hl)			;4667
	call 00093h		;4668   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;466b
	ld a,(de)			;466c
	sub 010h		;466d   ; la duracion va en la mitad alta
	ld (de),a			;466f
	and 0f0h		;4670   ; agotada?
	ld b,001h		;4672
	jr z,notas_siguientes		;4674
	inc de			;4676
	ld a,(de)			;4677
	inc de			;4678
	and 0c0h		;4679   ; canal 0: no hay mas
	jr nz,pon_una_nota		;467b
	ret			;467d
sonido_acabado:
	ld a,(0e42eh)		;467e   ; el sonido que se pide
	cp 004h		;4681   ; el galope no acaba nunca
	jr nz,fin_del_sonido		;4683   ; silencio
	ld hl,(0e430h)		;4685   ; por donde va
	dec hl			;4688   ; vuelve cuatro bytes atras
	dec hl			;4689
	dec hl			;468a
	dec hl			;468b
	ld (0e430h),hl		;468c   ; por donde va
	ld b,001h		;468f
	jp notas_siguientes		;4691
nota_de_galope:
	ld a,(hl)			;4694
	and 00fh		;4695
	cp 00fh		;4697   ; solo el silencio entre dos golpes
	jp nz,copia_nota_tal_cual		;4699
	ld a,(0e31ch)		;469c   ; el azar
	call azar		;469f   ; azar
	and 030h		;46a2
	add a,010h		;46a4   ; de 1 a 4 interrupciones: por eso el galope suena desigual
	or 00fh		;46a6
	jp guarda_nota		;46a8
calla:		; Mezclador con tres tonos y sin ruido, y los registros 8 a 10 a cero
	push de			;46ab
	ld a,007h		;46ac   ; registro 7
	ld e,0b8h		;46ae   ; tono en las tres voces
calla_registro:
	call 00093h		;46b0   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,000h		;46b3
	inc a			;46b5
	cp 00bh		;46b6
	jr nz,calla_registro		;46b8
	pop de			;46ba
	ret			;46bb
saca_tono:		; Del segundo byte de la nota a los dos registros de tono
	push de			;46bc
	ld a,(de)			;46bd
	and 0c0h		;46be   ; el canal
	ld (0e43ah),a		;46c0   ; el canal
	ld a,(de)			;46c3
	ld b,a			;46c4
	and 00fh		;46c5   ; la nota, de 0 a 11
	sla a		;46c7
	ld e,a			;46c9
	ld d,000h		;46ca   ; a 16 bits, para sumarlo
	ld hl,04701h		;46cc   ; periodos de la octava mas grave
	add hl,de			;46cf
	ld a,b			;46d0
	srl a		;46d1   ; la mitad alta del byte
	srl a		;46d3
	srl a		;46d5
	srl a		;46d7
	and 003h		;46d9   ; la octava
	ld c,a			;46db
	ld e,(hl)			;46dc
	inc hl			;46dd
	ld d,(hl)			;46de
	ld a,c			;46df
	or a			;46e0
	jr z,tono_listo		;46e1
sube_octava:
	ld a,d			;46e3
	srl a		;46e4   ; una octava mas: la mitad de periodo
	ld d,a			;46e6
	ld a,e			;46e7
	rra			;46e8
	ld e,a			;46e9
	dec c			;46ea
	jr nz,sube_octava		;46eb
tono_listo:
	ld a,e			;46ed
	ld (0e43bh),a		;46ee   ; el tono
	ld a,d			;46f1
	and 00fh		;46f2
	ld (0e43ch),a		;46f4   ; el tono, parte alta
	pop de			;46f7
	ret			;46f8
saca_volumen:
	ld a,(de)			;46f9
	cpl			;46fa   ; 0 es el mas fuerte
	and 00fh		;46fb
	ld (0e43dh),a		;46fd   ; el volumen
	ret			;4700

; ----------------------------------------------------------------------
; DATOS r_periodos: Los periodos de las doce notas de la octava mas grave, de
;   Do a Si
;   0x4701..0x4719  (24 bytes)
DATA_r_periodos:
	defw 007f2h,00780h,0071ah,006afh,0064eh,005f4h,0059eh,0054eh,00501h,004bah,00476h,00436h	; 4701

; ----------------------------------------------------------------------
; DATOS r_sonidos: Donde empieza cada uno de los nueve sonidos. El 2 y el 3
;   son el mismo y los tres ultimos estan vacios
;   0x4719..0x472b  (18 bytes)
DATA_r_sonidos:
	defw 07138h,0713dh,0713dh,071c0h,071c5h,0721eh,07223h,07223h,07223h	; 4719

; ----------------------------------------------------------------------
; DATOS r_tareas: Las cuatro tareas: cursor y paisaje, carrera, apuestas y
;   titulo
;   0x472b..0x4733  (8 bytes)
DATA_r_tareas:
	defw 068d1h,05ba7h,04cabh,04800h	; 472b  -> tarea_cursor tarea_carrera tarea_apuestas tarea_titulo

; ----------------------------------------------------------------------
; DATOS r_pilas: La pila de cada tarea
;   0x4733..0x473b  (8 bytes)
DATA_r_pilas:
	defw 0e580h,0e5c0h,0e600h,0e640h	; 4733

; ----------------------------------------------------------------------
; DATOS relleno_2: Relleno. Nada lo lee
;   0x473b..0x4800  (197 bytes)
DATA_relleno_2:
	defb 000h,0ffh,000h,0ffh,000h,091h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 473b  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 474b  ................
	defb 000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 475b  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 476b  ................
	defb 000h,0ffh,000h,0ffh,000h,049h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 477b  .....I..........
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 478b  ................
	defb 000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 479b  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 47ab  ................
	defb 000h,0ffh,000h,0ffh,000h,049h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 47bb  .....I..........
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 47cb  ................
	defb 000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 47db  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 47eb  ................
	defb 000h,0ffh,000h,0ffh,000h	; 47fb

; ======================================================================
; CODIGO 0x4800..0x4bfd  (1021 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== TAREA 3: TITULO Y NOMBRES =====
; La fase va en 0xE000: 0, titulo; 1, apuestas; 2, carrera. Cada tarea la mira al empezar y, si no es la suya, acaba.
; ----------------------------------------------------------------------
tarea_titulo:		; El titulo, cuantos juegan y como se llaman
	ld a,(0e000h)		;4800   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	cp 000h		;4803   ; solo en la fase 0
	jr z,titulo		;4805
	call acaba_tarea		;4807   ; fuera hasta la interrupcion siguiente
titulo:
	call borra_pantalla		;480a   ; en blanco
	ld a,001h		;480d   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;480f   ; mientras, trabajan las otras
	call pinta_titulo		;4812   ; el rotulo y los textos
suelta_titulo:
	call mira_mandos		;4815   ; los mandos, y de paso remueve el azar
	or a			;4818
	jr nz,suelta_titulo		;4819   ; espera a que no haya nada pulsado
	ld (0e001h),a		;481b   ; ningun jugador todavia
	ld hl,(0e408h)		;481e   ; la cuenta de interrupciones
	ld de,0003ch		;4821   ; un segundo
	add hl,de			;4824
espera_titulo:
	call mira_mandos		;4825   ; los mandos, y de paso remueve el azar
	ld a,(0e408h)		;4828   ; mientras tanto va removiendo el azar
	cp l			;482b
	jr nz,espera_titulo		;482c
	ld a,(0e409h)		;482e   ; la cuenta de interrupciones, byte alto
	cp h			;4831
	jr nz,espera_titulo		;4832
al_primero:		; Pone la flecha en el 1
	ld a,(0e001h)		;4834   ; cuantos juegan; 0, demostracion
	and 0c0h		;4837   ; guarda los bits 6 y 7: hacia donde se movia
	or 001h		;4839
	ld hl,07060h		;483b   ; debajo del 1
	jr pon_flecha		;483e
al_octavo:		; Pone la flecha en el 8
	ld a,(0e001h)		;4840   ; cuantos juegan; 0, demostracion
	and 0c0h		;4843   ; los dos bits altos
	or 008h		;4845
	ld hl,07064h		;4847
pon_flecha:
	ld (0e001h),a		;484a   ; cuantos juegan; 0, demostracion
	ld de,0e2feh		;484d   ; el sprite del cursor
	ld bc,00004h		;4850   ; 4 bytes
	ldir		;4853   ; lo copia
espera_jugadores:		; Mueve la flecha; con 512 interrupciones sin tocar nada, demostracion
	ld hl,(0e408h)		;4855   ; la cuenta de interrupciones
	ld de,00200h		;4858   ; 512 interrupciones: ocho segundos y medio
	add hl,de			;485b
	ld a,001h		;485c   ; la flecha, parpadeando
	ld (0e002h),a		;485e   ; 0 parado, 1 en marcha, 2 fijo
mira_jugadores:
	call mira_mandos		;4861   ; los mandos, y de paso remueve el azar
	or a			;4864
	jr nz,tecla_titulo		;4865   ; algo pulsado
	ld (0e31bh),a		;4867   ; la cuenta de repeticion, a cero
	ld a,(0e001h)		;486a   ; cuantos juegan; 0, demostracion
	and 00fh		;486d   ; al soltar olvida hacia donde iba
	ld (0e001h),a		;486f   ; cuantos juegan; 0, demostracion
	ld a,(0e408h)		;4872   ; la cuenta de interrupciones
	cp l			;4875
	jr nz,mira_jugadores		;4876
	ld a,(0e409h)		;4878   ; la cuenta de interrupciones, byte alto
	cp h			;487b
	jr nz,mira_jugadores		;487c
	xor a			;487e   ; ningun jugador: la demostracion
	ld (0e001h),a		;487f   ; cuantos juegan; 0, demostracion
elige_jugadores:
	ld a,002h		;4882   ; la flecha, fija
	ld (0e002h),a		;4884   ; 0 parado, 1 en marcha, 2 fijo
	ld a,(0e001h)		;4887   ; cuantos juegan; 0, demostracion
	and 00fh		;488a   ; de 1 a 8
	ld (0e001h),a		;488c   ; cuantos juegan; 0, demostracion
	ld a,03ch		;488f   ; un segundo
	call duerme		;4891   ; mientras, trabajan las otras
	xor a			;4894
	ld (0e002h),a		;4895   ; 0 parado, 1 en marcha, 2 fijo
	ld (0e003h),a		;4898   ; cuenta del parpadeo
	ld (0e31bh),a		;489b   ; cuenta de la repeticion
	jp pide_nombres		;489e
tecla_titulo:
	ld a,006h		;48a1   ; el pitido del cursor
	ld (0e42eh),a		;48a3   ; el sonido que se pide
	ld a,001h		;48a6   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;48a8   ; mientras, trabajan las otras
	ld a,(0e400h)		;48ab   ; lo que hay pulsado
	bit 3,a		;48ae   ; derecha
	jr nz,flecha_derecha		;48b0
	bit 2,a		;48b2   ; izquierda
	jr nz,flecha_izquierda		;48b4
	bit 0,a		;48b6   ; arriba: nada
	jr nz,espera_jugadores		;48b8   ; a esperar otra tecla
	bit 1,a		;48ba   ; abajo: nada
	jr nz,espera_jugadores		;48bc   ; a esperar otra tecla
	bit 4,a		;48be   ; un disparo
	jr nz,elige_jugadores		;48c0   ; elegido
	bit 5,a		;48c2   ; el otro
	jr nz,elige_jugadores		;48c4   ; elegido
	ld a,00fh		;48c6   ; nada util: calla el pitido
	ld (0e42eh),a		;48c8   ; el sonido que se pide
	jr espera_jugadores		;48cb   ; a esperar otra tecla
flecha_derecha:
	ld a,(0e001h)		;48cd   ; cuantos juegan; 0, demostracion
	bit 7,a		;48d0   ; venia de la izquierda: hay que soltar antes
	jp nz,espera_jugadores		;48d2   ; a esperar otra tecla
	bit 6,a		;48d5   ; sigue apretada?
	jr z,un_jugador_mas		;48d7
	call repite_tecla		;48d9   ; la repeticion
	jp nz,espera_jugadores		;48dc   ; a esperar otra tecla
un_jugador_mas:
	ld a,(0e001h)		;48df   ; cuantos juegan; 0, demostracion
	set 6,a		;48e2   ; apunta que va a la derecha
	inc a			;48e4
	ld (0e001h),a		;48e5   ; cuantos juegan; 0, demostracion
	and 00fh		;48e8
	cp 009h		;48ea   ; despues del 8, el 1
	jp z,al_primero		;48ec
	ld a,(0e2ffh)		;48ef   ; X del cursor
	add a,018h		;48f2   ; 24 puntos
	ld (0e2ffh),a		;48f4   ; X del cursor
	jp espera_jugadores		;48f7   ; a esperar otra tecla
flecha_izquierda:
	ld a,(0e001h)		;48fa   ; cuantos juegan; 0, demostracion
	bit 6,a		;48fd   ; venia de la derecha
	jp nz,espera_jugadores		;48ff   ; a esperar otra tecla
	bit 7,a		;4902
	jr z,un_jugador_menos		;4904
	call repite_tecla		;4906   ; si sigue apretada, a su ritmo
	jp nz,espera_jugadores		;4909   ; a esperar otra tecla
un_jugador_menos:
	ld a,(0e001h)		;490c   ; cuantos juegan; 0, demostracion
	set 7,a		;490f   ; apunta que va a la izquierda
	dec a			;4911
	ld (0e001h),a		;4912   ; cuantos juegan; 0, demostracion
	and 00fh		;4915
	cp 000h		;4917   ; antes del 1, el 8
	jp z,al_octavo		;4919
	ld a,(0e2ffh)		;491c   ; X del cursor
	sub 018h		;491f   ; 24 puntos
	ld (0e2ffh),a		;4921   ; X del cursor
	jp espera_jugadores		;4924   ; a esperar otra tecla
pide_nombres:		; Ficha de cada jugador y, si no es la demostracion, su nombre
	ld a,001h		;4927   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4929   ; mientras, trabajan las otras
	call borra_pantalla		;492c   ; en blanco
	ld a,001h		;492f   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4931   ; mientras, trabajan las otras
	ld a,(0e001h)		;4934   ; cuantos juegan; 0, demostracion
	or a			;4937
	jp z,sin_nombres		;4938   ; en la demostracion no se preguntan
	call pinta_cuadro_de_letras		;493b   ; el cuadro de letras
suelta_nombres:
	call mira_mandos		;493e   ; los mandos, y de paso remueve el azar
	or a			;4941
	jr nz,suelta_nombres		;4942   ; sigue apretado
	call fichas_de_fabrica		;4944   ; las ocho fichas, con el nombre de fabrica
	ld a,001h		;4947   ; el jugador 1
	ld (0e00ah),a		;4949   ; el jugador que escribe
	ld hl,(07068h)		;494c   ; fila 7, columna 4
	ld (0e00bh),hl		;494f   ; donde va su nombre
	xor a			;4952   ; hacia donde iba el cursor
	ld (0e00dh),a		;4953   ; hacia donde iba el cursor
nombre_de_un_jugador:
	ld hl,0706ah		;4956   ; el cursor, sobre la E
	ld de,0e2feh		;4959   ; Y del cursor
	ld bc,00004h		;495c   ; 4 bytes
	ldir		;495f   ; lo copia
	ld a,0fah		;4961   ; 0xFA: la letra bajo el cursor, la E de acabar
	ld (0e00eh),a		;4963   ; la letra bajo el cursor
	ld hl,0e00fh		;4966   ; el nombre que se escribe
	ld de,0e010h		;4969   ; el resto del nombre
	ld bc,00008h		;496c   ; 8 bytes
	ld (hl),0dah		;496f   ; ocho huecos
	ldir		;4971   ; lo repite hasta el final
	ld a,0afh		;4973   ; el "?" donde se va a escribir
	ld (0e00fh),a		;4975   ; el nombre que se escribe
	xor a			;4978
	ld (0e018h),a		;4979   ; ninguna letra escrita
pinta_nombre:
	call pinta_nombre_actual		;497c
	ld a,001h		;497f
	ld (0e002h),a		;4981   ; 0 parado, 1 en marcha, 2 fijo
espera_letra:
	call mira_mandos		;4984   ; los mandos, y de paso remueve el azar
	or a			;4987
	jr nz,tecla_nombre		;4988
	ld (0e31bh),a		;498a   ; sin repeticion
	ld (0e00dh),a		;498d   ; y sin direccion
	jr espera_letra		;4990   ; a esperar otra tecla
tecla_nombre:
	ld a,006h		;4992   ; el pitido
	ld (0e42eh),a		;4994   ; el sonido que se pide
	ld a,001h		;4997   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4999   ; mientras, trabajan las otras
	ld a,(0e400h)		;499c   ; lo que hay pulsado
	bit 3,a		;499f   ; derecha
	jr nz,letra_derecha		;49a1
	bit 2,a		;49a3   ; izquierda
	jr nz,letra_izquierda		;49a5
	bit 0,a		;49a7   ; arriba
	jp nz,letra_arriba		;49a9
	bit 1,a		;49ac   ; abajo
	jp nz,letra_abajo		;49ae
	bit 4,a		;49b1   ; un disparo
	jp nz,escribe_letra		;49b3   ; elegida
	bit 5,a		;49b6   ; el otro
	jp nz,escribe_letra		;49b8   ; elegida
	ld a,00fh		;49bb   ; nada util: calla el pitido
	ld (0e42eh),a		;49bd   ; el sonido que se pide
	jr espera_letra		;49c0   ; a esperar otra tecla
letra_derecha:
	ld a,(0e00dh)		;49c2   ; hacia donde iba el cursor
	ld b,a			;49c5
	and 007h		;49c6   ; viene de otra direccion: hay que soltar
	jr nz,espera_letra		;49c8   ; a esperar otra tecla
	ld a,b			;49ca
	bit 3,a		;49cb   ; la misma: a su ritmo
	jr z,letra_derecha_ya		;49cd
	call repite_tecla		;49cf   ; si sigue apretada, a su ritmo
	jr nz,espera_letra		;49d2   ; a esperar otra tecla
letra_derecha_ya:
	ld a,(0e00dh)		;49d4   ; hacia donde iba el cursor
	set 3,a		;49d7
	ld (0e00dh),a		;49d9   ; hacia donde iba el cursor
	ld a,(0e00eh)		;49dc   ; la letra bajo el cursor
	ld b,a			;49df
	and 0f0h		;49e0   ; la mitad alta
	cp 0f0h		;49e2   ; ultima columna?
	jr z,letra_primera_columna		;49e4
	ld a,b			;49e6
	add a,010h		;49e7   ; una columna son 16 en el codigo de la letra
	ld (0e00eh),a		;49e9   ; la letra bajo el cursor
	ld a,(0e2ffh)		;49ec   ; X del cursor
	add a,010h		;49ef   ; y 16 puntos en la pantalla
	ld (0e2ffh),a		;49f1   ; X del cursor
	jr espera_letra		;49f4   ; a esperar otra tecla
letra_primera_columna:
	ld a,b			;49f6
	sub 070h		;49f7   ; siete columnas atras
	ld (0e00eh),a		;49f9   ; la letra bajo el cursor
	ld a,(0e2ffh)		;49fc   ; X del cursor
	sub 070h		;49ff
	ld (0e2ffh),a		;4a01   ; X del cursor
	jp espera_letra		;4a04   ; a esperar otra tecla
letra_izquierda:
	ld a,(0e00dh)		;4a07   ; hacia donde iba el cursor
	ld b,a			;4a0a
	and 00bh		;4a0b   ; viene de otra direccion
	jp nz,espera_letra		;4a0d   ; a esperar otra tecla
	ld a,b			;4a10
	bit 2,a		;4a11
	jr z,letra_izquierda_ya		;4a13
	call repite_tecla		;4a15   ; si sigue apretada, a su ritmo
	jp nz,espera_letra		;4a18   ; a esperar otra tecla
letra_izquierda_ya:
	ld a,(0e00dh)		;4a1b   ; hacia donde iba el cursor
	set 2,a		;4a1e
	ld (0e00dh),a		;4a20   ; hacia donde iba el cursor
	ld a,(0e00eh)		;4a23   ; la letra bajo el cursor
	ld b,a			;4a26
	and 0f0h		;4a27   ; la mitad alta
	cp 080h		;4a29   ; primera columna?
	jr z,letra_ultima_columna		;4a2b
	ld a,b			;4a2d
	sub 010h		;4a2e
	ld (0e00eh),a		;4a30   ; la letra bajo el cursor
	ld a,(0e2ffh)		;4a33   ; X del cursor
	sub 010h		;4a36
	ld (0e2ffh),a		;4a38   ; X del cursor
	jp espera_letra		;4a3b   ; a esperar otra tecla
letra_ultima_columna:
	ld a,b			;4a3e
	add a,070h		;4a3f
	ld (0e00eh),a		;4a41   ; la letra bajo el cursor
	ld a,(0e2ffh)		;4a44   ; X del cursor
	add a,070h		;4a47
	ld (0e2ffh),a		;4a49   ; X del cursor
	jp espera_letra		;4a4c   ; a esperar otra tecla
letra_arriba:
	ld a,(0e00dh)		;4a4f   ; hacia donde iba el cursor
	ld b,a			;4a52
	and 00eh		;4a53   ; viene de otra direccion
	jp nz,espera_letra		;4a55   ; a esperar otra tecla
	ld a,b			;4a58
	bit 0,a		;4a59
	jr z,letra_arriba_ya		;4a5b
	call repite_tecla		;4a5d   ; si sigue apretada, a su ritmo
	jp nz,espera_letra		;4a60   ; a esperar otra tecla
letra_arriba_ya:
	ld a,(0e00dh)		;4a63   ; hacia donde iba el cursor
	set 0,a		;4a66
	ld (0e00dh),a		;4a68   ; hacia donde iba el cursor
	ld a,(0e00eh)		;4a6b   ; la letra bajo el cursor
	ld b,a			;4a6e
	and 00fh		;4a6f
	cp 000h		;4a71   ; primera fila?
	jr z,letra_ultima_fila		;4a73
	ld a,b			;4a75
	sub 001h		;4a76   ; la letra de encima
	ld (0e00eh),a		;4a78   ; la letra bajo el cursor
	ld a,(0e2feh)		;4a7b   ; Y del cursor
	sub 010h		;4a7e   ; 16 puntos
	ld (0e2feh),a		;4a80   ; Y del cursor
	jp espera_letra		;4a83   ; a esperar otra tecla
letra_ultima_fila:
	ld a,b			;4a86
	add a,00ah		;4a87   ; diez filas mas abajo
	ld (0e00eh),a		;4a89   ; la letra bajo el cursor
	ld a,(0e2feh)		;4a8c   ; Y del cursor
	add a,0a0h		;4a8f
	ld (0e2feh),a		;4a91   ; Y del cursor
	jp espera_letra		;4a94   ; a esperar otra tecla
letra_abajo:
	ld a,(0e00dh)		;4a97   ; hacia donde iba el cursor
	ld b,a			;4a9a
	and 00dh		;4a9b   ; viene de otra direccion
	jp nz,espera_letra		;4a9d   ; a esperar otra tecla
	ld a,b			;4aa0
	bit 1,a		;4aa1
	jr z,letra_abajo_ya		;4aa3
	call repite_tecla		;4aa5   ; si sigue apretada, a su ritmo
	jp nz,espera_letra		;4aa8   ; a esperar otra tecla
letra_abajo_ya:
	ld a,(0e00dh)		;4aab   ; hacia donde iba el cursor
	set 1,a		;4aae
	ld (0e00dh),a		;4ab0   ; hacia donde iba el cursor
	ld a,(0e00eh)		;4ab3   ; la letra bajo el cursor
	ld b,a			;4ab6
	and 00fh		;4ab7
	cp 00ah		;4ab9   ; ultima fila?
	jr z,letra_primera_fila		;4abb
	ld a,b			;4abd
	add a,001h		;4abe
	ld (0e00eh),a		;4ac0   ; la letra bajo el cursor
	ld a,(0e2feh)		;4ac3   ; Y del cursor
	add a,010h		;4ac6
	ld (0e2feh),a		;4ac8   ; Y del cursor
	jp espera_letra		;4acb   ; a esperar otra tecla
letra_primera_fila:
	ld a,b			;4ace
	sub 00ah		;4acf
	ld (0e00eh),a		;4ad1   ; la letra bajo el cursor
	ld a,(0e2feh)		;4ad4   ; Y del cursor
	sub 0a0h		;4ad7
	ld (0e2feh),a		;4ad9   ; Y del cursor
	jp espera_letra		;4adc   ; a esperar otra tecla
escribe_letra:
	ld a,002h		;4adf   ; cursor fijo
	ld (0e002h),a		;4ae1   ; 0 parado, 1 en marcha, 2 fijo
	ld a,(0e00eh)		;4ae4   ; la letra bajo el cursor
	cp 0fah		;4ae7   ; la E: acaba el nombre
	jr z,acaba_nombre		;4ae9
	cp 0eah		;4aeb   ; la C: borra la ultima
	jr z,borra_letra		;4aed
	ld b,a			;4aef
	ld a,(0e018h)		;4af0   ; cuantas letras lleva
	cp 008h		;4af3   ; ya van ocho?
	jr nz,letra_nueva		;4af5
	ld a,001h		;4af7   ; no caben mas
	ld (0e002h),a		;4af9   ; 0 parado, 1 en marcha, 2 fijo
	ld (0e42eh),a		;4afc   ; pitido de error
	jp espera_letra		;4aff   ; a esperar otra tecla
letra_nueva:
	inc a			;4b02
	ld (0e018h),a		;4b03   ; cuantas letras lleva
	ld e,a			;4b06
	ld d,000h		;4b07   ; a 16 bits, para sumarlo
	ld hl,0e00fh		;4b09   ; el nombre que se escribe
	add hl,de			;4b0c
	ld (hl),0afh		;4b0d   ; el "?" pasa al hueco siguiente
	dec hl			;4b0f
	ld (hl),b			;4b10   ; y la letra ocupa el suyo
	jp suelta_letra		;4b11   ; hay que soltar antes de seguir
borra_letra:
	ld a,(0e018h)		;4b14   ; cuantas letras lleva
	or a			;4b17
	jr nz,borra_letra_ya		;4b18   ; no hay que borrar
	ld a,001h		;4b1a   ; pitido de error
	ld (0e42eh),a		;4b1c   ; el sonido que se pide
	jp espera_letra		;4b1f   ; a esperar otra tecla
borra_letra_ya:
	dec a			;4b22
	ld (0e018h),a		;4b23   ; cuantas letras lleva
	ld e,a			;4b26
	ld d,000h		;4b27   ; a 16 bits, para sumarlo
	ld hl,0e00fh		;4b29   ; el nombre que se escribe
	add hl,de			;4b2c
	ld (hl),0afh		;4b2d
	inc hl			;4b2f
	ld (hl),0dah		;4b30   ; el hueco de detras, en blanco
	jp suelta_letra		;4b32   ; hay que soltar antes de seguir
acaba_nombre:
	ld a,(0e018h)		;4b35   ; cuantas letras lleva
	ld e,a			;4b38
	ld d,000h		;4b39   ; a 16 bits, para sumarlo
	ld hl,0e00fh		;4b3b   ; el nombre que se escribe
	add hl,de			;4b3e
	ld (hl),0dah		;4b3f   ; quita el "?"
	ld hl,0e00fh		;4b41   ; el nombre que se escribe
	ld d,008h		;4b44
mira_en_blanco:
	ld a,(hl)			;4b46
	cp 0dah		;4b47   ; en blanco?
	jr nz,guarda_nombre		;4b49
	inc hl			;4b4b
	dec d			;4b4c
	jr nz,mira_en_blanco		;4b4d   ; hasta acabar
	call ficha_del_jugador		;4b4f   ; los ocho: se queda con el de fabrica
	ld de,0e00fh		;4b52   ; el nombre que se escribe
	ld bc,00008h		;4b55   ; 8 bytes
	ldir		;4b58   ; lo copia
	jr jugador_siguiente		;4b5a
guarda_nombre:
	call ficha_del_jugador		;4b5c   ; la ficha del jugador
	ex de,hl			;4b5f
	ld hl,0e00fh		;4b60   ; el nombre que se escribe
	ld bc,00008h		;4b63   ; 8 bytes
	ldir		;4b66   ; lo copia
jugador_siguiente:
	call pinta_nombre_actual		;4b68
	ld a,(0e00ch)		;4b6b   ; fila del nombre
	add a,002h		;4b6e   ; dos filas mas abajo
	ld (0e00ch),a		;4b70   ; fila del nombre
	ld a,(0e00ah)		;4b73   ; el jugador que escribe
	inc a			;4b76
	ld (0e00ah),a		;4b77   ; el jugador que escribe
	dec a			;4b7a
	ld hl,0e001h		;4b7b   ; cuantos juegan; 0, demostracion
	cp (hl)			;4b7e   ; era el ultimo?
	jp nz,suelta_jugador		;4b7f   ; sigue apretado
	ld a,060h		;4b82   ; un segundo y medio
	call duerme		;4b84   ; mientras, trabajan las otras
	xor a			;4b87
	ld (0e002h),a		;4b88   ; 0 parado, 1 en marcha, 2 fijo
	ld (0e003h),a		;4b8b   ; cuenta del parpadeo
	ld (0e31bh),a		;4b8e   ; cuenta de la repeticion
	jp empieza_temporada		;4b91
suelta_letra:
	call mira_mandos		;4b94   ; los mandos, y de paso remueve el azar
	or a			;4b97
	jr nz,suelta_letra		;4b98   ; hay que soltar antes de seguir
	jp pinta_nombre		;4b9a
suelta_jugador:
	call mira_mandos		;4b9d   ; los mandos, y de paso remueve el azar
	or a			;4ba0
	jr nz,suelta_jugador		;4ba1   ; sigue apretado
	jp nombre_de_un_jugador		;4ba3
sin_nombres:
	call fichas_de_fabrica		;4ba6
empieza_temporada:		; Los dibujos del juego, 64 caballos nuevos y a la fase de apuestas
	ld a,002h		;4ba9   ; 2 interrupciones
	call duerme		;4bab   ; mientras, trabajan las otras
	call monta_juego		;4bae   ; cambia el juego de caracteres
temporada_nueva:		; Aqui se vuelve tras la clasificacion final: los nombres se quedan, el dinero vuelve a 100.000
	call crea_caballos		;4bb1   ; 64 caballos nuevos
	ld a,031h		;4bb4   ; reunion 1, dia 1, carrera 1
	ld (0e004h),a		;4bb6   ; el dia, "1" o "2"
	ld (0e005h),a		;4bb9   ; la reunion, "1" a "3"
	ld (0e006h),a		;4bbc   ; el numero de carrera, "1" a "8"
	ld de,0e024h		;4bbf   ; el dinero del primer jugador
	ld a,008h		;4bc2   ; las ocho fichas
dinero_de_salida:
	ld hl,04c05h		;4bc4   ; 100.000 yenes
	ld bc,00006h		;4bc7   ; 6 bytes
	ldir		;4bca   ; lo copia
	ex de,hl			;4bcc
	ld de,00008h		;4bcd   ; la ficha siguiente, 14 bytes en total
	add hl,de			;4bd0
	ex de,hl			;4bd1
	dec a			;4bd2
	jr nz,dinero_de_salida		;4bd3
	ld a,001h		;4bd5   ; a las apuestas
	ld (0e000h),a		;4bd7   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	call acaba_tarea		;4bda   ; fuera hasta la interrupcion siguiente
fichas_de_fabrica:		; Las ocho fichas iguales, salvo el numero del nombre
	ld hl,04bfdh		;4bdd
	ld de,0e00ah		;4be0   ; una copia que ira cambiando
	ld bc,0000eh		;4be3   ; 14 bytes
	ldir		;4be6   ; lo copia
	ld de,0e01ch		;4be8   ; las fichas de los ocho jugadores
	ld a,008h		;4beb
ficha_de_fabrica:
	ld hl,0e00ah		;4bed   ; la ficha que se copia
	ld bc,0000eh		;4bf0   ; 14 bytes
	ldir		;4bf3   ; lo copia
	ld hl,0e010h		;4bf5   ; la cifra del nombre
	inc (hl)			;4bf8
	dec a			;4bf9
	jr nz,ficha_de_fabrica		;4bfa
	ret			;4bfc

; ----------------------------------------------------------------------
; DATOS r_ficha: Ficha de salida: ocho letras ("PUREIYAA 1"), dinero en cinco
;   bytes de dos cifras (0000100000) y si ha apostado
;   0x4bfd..0x4c0b  (14 bytes)
DATA_r_ficha:
	defb 0e7h,088h,081h,0f0h,098h,020h,031h,020h	; 4bfd  ..... 1 
	defb 000h,000h,010h,000h,000h	; 4c05
	defb 000h	; 4c0a

; ======================================================================
; CODIGO 0x4c0b..0x51f4  (1513 bytes)
; ======================================================================


pinta_nombre_actual:
	ld hl,0e00fh		;4c0b   ; el nombre que se escribe
	ld de,(0e00bh)		;4c0e   ; fila y columna de este jugador
	ld bc,00009h		;4c12   ; ocho letras y el "?"
	call pinta		;4c15   ; a la pantalla
	ret			;4c18
ficha_del_jugador:		; HL = la ficha del jugador 0xE00A (desde 1)
	ld hl,0e01ch		;4c19   ; las fichas de los ocho jugadores
	ld de,0000eh		;4c1c   ; 14 bytes cada una
	ld a,(0e00ah)		;4c1f   ; el jugador
ficha_siguiente:
	dec a			;4c22
	ret z			;4c23
	add hl,de			;4c24
	jr ficha_siguiente		;4c25

; ----------------------------------------------------------------------
; ===== LOS 64 CABALLOS =====
; Seis bytes cada uno, desde 0xE08C: numero; estilo (bits 7-6), empeno del estilo (5-3) y fuerza (2-0); valor (5-0) y grandes premios ganados (7-6); ha ganado (7), ya inscrito (6), forma del dia (4-3) y remate (2-0); y los dos ultimos resultados.
; ----------------------------------------------------------------------
crea_caballos:		; Una temporada nueva: 64 caballos al azar y otros nombres
	ld a,(0e31ch)		;4c27   ; el azar
	call azar		;4c2a   ; prepara el siguiente: se usa el de antes
	ld (0e31eh),a		;4c2d   ; lo que se suma al numero para sacar el nombre
	ld a,001h		;4c30   ; el primer numero
	ld (0e31fh),a		;4c32   ; el numero del proximo caballo nuevo
	ld hl,0e08ch		;4c35   ; los 64 caballos
	ld de,0e08dh		;4c38
	ld bc,0017fh		;4c3b   ; 384 bytes: los 64
	ld (hl),000h		;4c3e
	ldir		;4c40   ; lo repite hasta el final
rellena_huecos:		; Un caballo nuevo en cada ficha vacia
	ld hl,0e08ch		;4c42   ; los 64 caballos
	ld de,00006h		;4c45
	ld c,040h		;4c48   ; 64 fichas
mira_ficha:
	ld a,(hl)			;4c4a
	or a			;4c4b
	jr nz,ficha_ocupada		;4c4c   ; ocupada
	ld a,(0e31fh)		;4c4e   ; el numero del proximo caballo nuevo
	ld (hl),a			;4c51   ; su numero, que no se repite en la temporada
	inc hl			;4c52
	inc a			;4c53
	ld (0e31fh),a		;4c54   ; el numero del proximo caballo nuevo
	ld a,(0e31ch)		;4c57   ; el azar
	call azar		;4c5a   ; prepara el siguiente: se usa el de antes
	and 0c0h		;4c5d   ; estilo: los cuatro salen igual de a menudo
	ld b,a			;4c5f
	ld a,(0e31ch)		;4c60   ; el azar
	call azar		;4c63   ; prepara el siguiente: se usa el de antes
	sla a		;4c66   ; empeno del estilo, de 0 a 7
	sla a		;4c68
	sla a		;4c6a
	and 038h		;4c6c
	or b			;4c6e
	ld b,a			;4c6f
	ld a,(0e31ch)		;4c70   ; el azar
	call azar		;4c73   ; prepara el siguiente: se usa el de antes
	and 007h		;4c76   ; fuerza, de 0 a 7
	or b			;4c78
	ld (hl),a			;4c79
	inc hl			;4c7a
	ld a,010h		;4c7b   ; valor de salida, 16
	ld (hl),a			;4c7d
	inc hl			;4c7e
	ld a,(0e31ch)		;4c7f   ; el azar
	call azar		;4c82   ; prepara el siguiente: se usa el de antes
	and 007h		;4c85   ; remate, de 0 a 7
	ld (hl),a			;4c87
	inc hl			;4c88
	ld (hl),000h		;4c89   ; sin resultados
	inc hl			;4c8b
	ld (hl),000h		;4c8c
	inc hl			;4c8e
	jr ficha_hecha		;4c8f
ficha_ocupada:
	add hl,de			;4c91
ficha_hecha:
	dec c			;4c92
	jr nz,mira_ficha		;4c93   ; hasta acabar
	ret			;4c95
repite_tecla:		; Con la tecla apretada: Z una de cada ocho veces
	ld a,001h		;4c96   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4c98   ; mientras, trabajan las otras
	ld a,(0e31bh)		;4c9b   ; cuenta de la repeticion
	inc a			;4c9e
	ld (0e31bh),a		;4c9f   ; cuenta de la repeticion
	cp 008h		;4ca2   ; ocho interrupciones entre paso y paso
	ret nz			;4ca4
	xor a			;4ca5
	ld (0e31bh),a		;4ca6   ; cuenta de la repeticion
	or a			;4ca9
	ret			;4caa

; ----------------------------------------------------------------------
; ===== TAREA 2: LAS APUESTAS =====
; ----------------------------------------------------------------------
tarea_apuestas:		; Prepara la carrera, calcula lo que se paga y recoge las apuestas de cada jugador
	ld a,(0e000h)		;4cab   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	cp 001h		;4cae   ; solo en la fase 1
	jr z,apuestas		;4cb0
	call acaba_tarea		;4cb2   ; fuera hasta la interrupcion siguiente
apuestas:
	ld a,001h		;4cb5   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4cb7   ; mientras, trabajan las otras
	call borra_pantalla		;4cba   ; en blanco
	ld c,007h		;4cbd
	ld b,0f2h		;4cbf   ; letra blanca sobre verde
	call 00047h		;4cc1   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,001h		;4cc4   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4cc6   ; mientras, trabajan las otras
	ld a,(0e006h)		;4cc9   ; el numero de carrera, "1" a "8"
	cp 038h		;4ccc   ; la octava del dia lleva siempre ocho caballos
	jr z,cuantos_caballos		;4cce
	ld a,(0e31ch)		;4cd0   ; el azar
	and 003h		;4cd3   ; las demas, de 5 a 8
	add a,005h		;4cd5
	or 030h		;4cd7   ; como caracter
cuantos_caballos:
	ld (0e007h),a		;4cd9   ; cuantos corren, "5" a "8"
	call azar		;4cdc   ; otro numero al azar
	ld a,(0e005h)		;4cdf   ; que carrera de la temporada es: 16 por reunion...
	and 00fh		;4ce2   ; de caracter a numero
	dec a			;4ce4
	sla a		;4ce5   ; por 16
	sla a		;4ce7
	sla a		;4ce9
	sla a		;4ceb
	ld b,a			;4ced
	ld a,(0e004h)		;4cee   ; ...8 por dia...
	and 00fh		;4cf1   ; de caracter a numero
	dec a			;4cf3
	sla a		;4cf4
	sla a		;4cf6
	sla a		;4cf8
	add a,b			;4cfa
	ld b,a			;4cfb
	ld a,(0e006h)		;4cfc   ; ...y el numero de carrera
	and 00fh		;4cff   ; de caracter a numero
	dec a			;4d01
	add a,b			;4d02
	ld b,000h		;4d03   ; a 16 bits, para sumarlo
	ld c,a			;4d05
	ld hl,06d2eh		;4d06   ; la tabla de las 48 carreras
	add hl,bc			;4d09
	ld a,(hl)			;4d0a
	ld (0e008h),a		;4d0b   ; distancia (mitad alta) y clase (mitad baja)
	and 0f0h		;4d0e   ; la mitad alta
	jr nz,monta_apuestas		;4d10   ; sin distancia: a sorteo
	ld a,(0e31ch)		;4d12   ; el azar
	and 030h		;4d15   ; de 1 a 4: 1.200, 1.600, 2.000 o 2.400 metros
	add a,010h		;4d17
	ld b,a			;4d19
	ld a,(0e008h)		;4d1a   ; distancia y clase de la carrera
	or b			;4d1d   ; con la clase
	ld (0e008h),a		;4d1e   ; distancia y clase de la carrera
	call azar		;4d21   ; prepara el siguiente: se usa el de antes
monta_apuestas:
	call elige_caballos		;4d24   ; los que corren
	ld a,001h		;4d27   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4d29   ; mientras, trabajan las otras
	call pinta_encabezado		;4d2c   ; el encabezado
	ld a,001h		;4d2f   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4d31   ; mientras, trabajan las otras
	call pinta_caballos		;4d34   ; la lista de caballos
	call pinta_parejas		;4d37   ; la tabla de parejas
	call calcula_cuotas		;4d3a   ; la cuota de cada caballo
	call calcula_parejas		;4d3d   ; y lo que paga cada pareja
	call guarda_pagos		;4d40   ; a la VRAM, que ahi se guarda
	ld a,001h		;4d43   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4d45   ; mientras, trabajan las otras
	call pinta_pagos		;4d48   ; pinta lo que se paga
	call pinta_pronosticos		;4d4b   ; los pronosticos
	call sortea_forma		;4d4e   ; la forma del dia: se sortea despues de los pronosticos
	xor a			;4d51
	ld (0e00ah),a		;4d52   ; el jugador 0
turno_de_jugador:
	call mira_mandos		;4d55   ; los mandos, y de paso remueve el azar
	or a			;4d58
	jr nz,turno_de_jugador		;4d59
	call borra_apuestas_vistas		;4d5b   ; quita las apuestas del anterior
	ld a,001h		;4d5e   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4d60   ; mientras, trabajan las otras
	call pinta_jugador		;4d63   ; su nombre y su dinero
	ld hl,0e234h		;4d66   ; 84 bytes: las 28 parejas
	ld de,0e235h		;4d69
	ld bc,00053h		;4d6c   ; 83 bytes
	ld (hl),000h		;4d6f
	ldir		;4d71   ; lo repite hasta el final
	call lista_parejas		;4d73   ; a cero
	ld a,(0e001h)		;4d76   ; cuantos juegan; 0, demostracion
	or a			;4d79
	jp z,a_la_carrera		;4d7a   ; la demostracion no apuesta
	ld hl,0706eh		;4d7d
	ld de,0e2feh		;4d80   ; el cursor, 16x16
	ld bc,00004h		;4d83   ; 4 bytes
	ldir		;4d86   ; lo copia
	ld a,012h		;4d88   ; la pareja 1-2
	ld (0e010h),a		;4d8a   ; la pareja bajo el cursor
	ld hl,00e06h		;4d8d   ; fila 14, columna 6
	ld (0e011h),hl		;4d90   ; donde se escribe la apuesta
	xor a			;4d93
	ld (0e013h),a		;4d94   ; en las unidades
	ld (0e014h),a		;4d97   ; hacia donde iba el cursor
pide_apuesta:
	ld a,001h		;4d9a   ; cursor visible
	ld (0e002h),a		;4d9c   ; 0 parado, 1 en marcha, 2 fijo
espera_apuesta:
	call mira_mandos		;4d9f   ; los mandos, y de paso remueve el azar
	or a			;4da2
	jr nz,tecla_apuesta		;4da3
	ld (0e31bh),a		;4da5   ; cuenta de la repeticion
	ld (0e014h),a		;4da8   ; hacia donde iba el cursor
	jr espera_apuesta		;4dab   ; a esperar otra tecla
tecla_apuesta:
	ld a,006h		;4dad   ; el pitido
	ld (0e42eh),a		;4daf   ; el sonido que se pide
	ld a,001h		;4db2   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;4db4   ; mientras, trabajan las otras
	ld a,(0e400h)		;4db7   ; lo que hay pulsado
	bit 0,a		;4dba   ; arriba
	jp nz,pareja_arriba		;4dbc
	bit 1,a		;4dbf   ; abajo
	jp nz,pareja_abajo		;4dc1
	bit 3,a		;4dc4   ; derecha
	jr nz,cifra_derecha		;4dc6
	bit 2,a		;4dc8   ; izquierda
	jr nz,cifra_izquierda		;4dca
	bit 4,a		;4dcc   ; un disparo
	jp nz,apuesta		;4dce   ; a apostar
	bit 5,a		;4dd1   ; el otro
	jp nz,apuesta		;4dd3   ; a apostar
	ld a,00fh		;4dd6   ; nada util
	ld (0e42eh),a		;4dd8   ; el sonido que se pide
	jr espera_apuesta		;4ddb   ; a esperar otra tecla
cifra_derecha:
	ld a,(0e014h)		;4ddd   ; hacia donde iba el cursor
	ld b,a			;4de0
	and 007h		;4de1   ; no sirve de nada: el ld siguiente vuelve a mirar todos los bits
	ld a,b			;4de3
	bit 3,a		;4de4   ; hay que soltar para volver a mover
	jr nz,espera_apuesta		;4de6   ; a esperar otra tecla
	ld a,(0e014h)		;4de8   ; hacia donde iba el cursor
	set 3,a		;4deb
	ld (0e014h),a		;4ded   ; hacia donde iba el cursor
	ld a,(0e013h)		;4df0   ; 0 unidades, 1 decenas, 2 centenas
	cp 000h		;4df3   ; ya en las unidades
	jr z,espera_apuesta		;4df5   ; a esperar otra tecla
	dec a			;4df7
	ld (0e013h),a		;4df8   ; 0 unidades, 1 decenas, 2 centenas
	ld a,(0e2ffh)		;4dfb   ; X del cursor
	add a,008h		;4dfe   ; ocho puntos
	ld (0e2ffh),a		;4e00   ; X del cursor
	jr espera_apuesta		;4e03   ; a esperar otra tecla
cifra_izquierda:
	ld a,(0e2feh)		;4e05   ; Y del cursor
	cp 0a0h		;4e08   ; en la C y en la E no hay cifras que elegir
	jr nc,espera_apuesta		;4e0a   ; a esperar otra tecla
	ld a,(0e014h)		;4e0c   ; hacia donde iba el cursor
	ld b,a			;4e0f
	and 00bh		;4e10   ; tampoco aqui sirve
	ld a,b			;4e12
	bit 2,a		;4e13
	jp nz,espera_apuesta		;4e15   ; a esperar otra tecla
	ld a,(0e014h)		;4e18   ; hacia donde iba el cursor
	set 2,a		;4e1b
	ld (0e014h),a		;4e1d   ; hacia donde iba el cursor
	ld a,(0e013h)		;4e20   ; 0 unidades, 1 decenas, 2 centenas
	cp 002h		;4e23   ; ya en las centenas
	jp z,espera_apuesta		;4e25   ; a esperar otra tecla
	inc a			;4e28
	ld (0e013h),a		;4e29   ; 0 unidades, 1 decenas, 2 centenas
	ld a,(0e2ffh)		;4e2c   ; X del cursor
	sub 008h		;4e2f
	ld (0e2ffh),a		;4e31   ; X del cursor
	jp espera_apuesta		;4e34   ; a esperar otra tecla
pareja_arriba:
	ld a,(0e014h)		;4e37   ; hacia donde iba el cursor
	ld b,a			;4e3a
	and 00eh		;4e3b   ; tampoco aqui
	ld a,b			;4e3d
	bit 0,a		;4e3e
	jr z,pareja_arriba_ya		;4e40
	call repite_tecla		;4e42   ; si sigue apretada, a su ritmo
	jp nz,espera_apuesta		;4e45   ; a esperar otra tecla
pareja_arriba_ya:
	ld a,(0e014h)		;4e48   ; hacia donde iba el cursor
	set 0,a		;4e4b
	ld (0e014h),a		;4e4d   ; hacia donde iba el cursor
sube_pareja:
	ld hl,0e010h		;4e50   ; la pareja bajo el cursor
	dec (hl)			;4e53   ; la segunda cifra de la pareja, una menos
	ld hl,0e012h		;4e54   ; la fila de la apuesta
	dec (hl)			;4e57   ; y una fila menos
	ld d,000h		;4e58
	call salta_de_grupo		;4e5a   ; si se sale de la columna, salta a la de al lado
	or a			;4e5d   ; no corren tantos caballos: otra mas
	jr nz,sube_pareja		;4e5e
	jp pide_apuesta		;4e60   ; a esperar otra tecla
pareja_abajo:
	ld a,(0e014h)		;4e63   ; hacia donde iba el cursor
	ld b,a			;4e66
	and 00dh		;4e67
	ld a,b			;4e69
	bit 1,a		;4e6a
	jr z,pareja_abajo_ya		;4e6c
	call repite_tecla		;4e6e   ; si sigue apretada, a su ritmo
	jp nz,espera_apuesta		;4e71   ; a esperar otra tecla
pareja_abajo_ya:
	ld a,(0e014h)		;4e74   ; hacia donde iba el cursor
	set 1,a		;4e77
	ld (0e014h),a		;4e79   ; hacia donde iba el cursor
baja_pareja:
	ld hl,0e010h		;4e7c   ; la pareja bajo el cursor
	inc (hl)			;4e7f   ; la segunda cifra de la pareja, una mas
	ld hl,0e012h		;4e80   ; la fila de la apuesta
	inc (hl)			;4e83   ; y una fila mas
	ld d,001h		;4e84
	call salta_de_grupo		;4e86   ; y arregla el salto de columna
	or a			;4e89   ; no corren tantos: otra mas
	jr nz,baja_pareja		;4e8a
	jp pide_apuesta		;4e8c   ; a esperar otra tecla
apuesta:		; Pone 1, 10 o 100 boletos en la pareja del cursor
	ld a,000h		;4e8f
	ld (0e002h),a		;4e91   ; 0 parado, 1 en marcha, 2 fijo
	ld a,(0e010h)		;4e94   ; la pareja bajo el cursor
	cp 001h		;4e97   ; la C: este jugador empieza de nuevo
	jp z,turno_de_jugador		;4e99
	cp 002h		;4e9c   ; la E: ha acabado
	jp z,acaba_apuestas		;4e9e
	ld c,01bh		;4ea1   ; cuantas parejas hay delante de las que empiezan por cada caballo
	cp 070h		;4ea3
	jr nc,pareja_a_direccion		;4ea5
	ld c,019h		;4ea7
	cp 060h		;4ea9
	jr nc,pareja_a_direccion		;4eab
	ld c,016h		;4ead
	cp 050h		;4eaf
	jr nc,pareja_a_direccion		;4eb1
	ld c,012h		;4eb3
	cp 040h		;4eb5
	jr nc,pareja_a_direccion		;4eb7
	ld c,00dh		;4eb9
	cp 030h		;4ebb
	jr nc,pareja_a_direccion		;4ebd
	ld c,007h		;4ebf
	cp 020h		;4ec1
	jr nc,pareja_a_direccion		;4ec3
	ld c,000h		;4ec5
pareja_a_direccion:
	ld b,a			;4ec7
	and 00fh		;4ec8   ; el segundo caballo
	ld d,a			;4eca
	srl b		;4ecb
	srl b		;4ecd
	srl b		;4ecf
	srl b		;4ed1
	sub b			;4ed3   ; menos el primero, menos uno
	dec a			;4ed4
	add a,c			;4ed5   ; y las que van delante
	ld c,a			;4ed6
	add a,c			;4ed7   ; tres bytes por pareja
	add a,c			;4ed8
	ld e,a			;4ed9
	ld d,000h		;4eda   ; a 16 bits, para sumarlo
	ld hl,0e234h		;4edc   ; las 28 parejas
	add hl,de			;4edf
	inc hl			;4ee0   ; su apuesta esta detras de la pareja
	inc hl			;4ee1
	ld a,(0e013h)		;4ee2   ; la cifra del cursor
	ld de,00100h		;4ee5   ; centenas
	cp 002h		;4ee8
	jr z,mira_dinero		;4eea
	ld de,00010h		;4eec   ; decenas
	cp 001h		;4eef
	jr z,mira_dinero		;4ef1
	ld de,00001h		;4ef3   ; unidades
mira_dinero:
	ld a,(0e00bh)		;4ef6   ; con un millon de yenes o mas no hace falta comparar
	or a			;4ef9
	jr nz,mira_tope		;4efa
	ld a,(0e00ch)		;4efc   ; su dinero
	or a			;4eff
	jr nz,mira_tope		;4f00
	push hl			;4f02
	ld a,(0e00dh)		;4f03   ; en cientos de yenes
	ld h,a			;4f06
	ld a,(0e00eh)		;4f07   ; su dinero, en cientos
	ld l,a			;4f0a
	sbc hl,de		;4f0b   ; cada boleto vale 100 yenes
	jr nc,llega_el_dinero		;4f0d
	pop hl			;4f0f
	ld a,001h		;4f10   ; no llega: pitido de error
	ld (0e42eh),a		;4f12   ; el sonido que se pide
	jp pide_apuesta		;4f15   ; a esperar otra tecla
llega_el_dinero:
	pop hl			;4f18
mira_tope:
	ld a,(hl)			;4f19
	cp 099h		;4f1a   ; no mas de 999 boletos por pareja
	jr nz,mira_tope_alto		;4f1c
	dec hl			;4f1e
	ld a,(hl)			;4f1f
	cp 009h		;4f20   ; ya hay 999
	jp z,pide_apuesta		;4f22   ; a esperar otra tecla
	inc hl			;4f25
	jr cobra_apuesta		;4f26
mira_tope_alto:
	dec hl			;4f28
	ld a,(hl)			;4f29
	inc hl			;4f2a
	cp 009h		;4f2b   ; novecientos y pico
	jr nz,cobra_apuesta		;4f2d
	ld a,d			;4f2f
	cp 000h		;4f30
	jp nz,pide_apuesta		;4f32   ; cien mas se pasaria
	ld a,e			;4f35
	cp 010h		;4f36
	jr nz,cobra_apuesta		;4f38
	ld a,(hl)			;4f3a
	cp 090h		;4f3b
	jp nc,pide_apuesta		;4f3d   ; noventa y pico: diez mas, tambien
cobra_apuesta:
	ld a,(hl)			;4f40
	add a,e			;4f41   ; en decimal, dos cifras por byte
	daa			;4f42   ; en decimal
	ld (hl),a			;4f43
	dec hl			;4f44
	ld a,(hl)			;4f45
	adc a,d			;4f46   ; con lo que se lleva
	daa			;4f47   ; en decimal
	ld (hl),a			;4f48
	ld a,(0e00eh)		;4f49   ; su dinero, en cientos
	sub e			;4f4c   ; los quita del dinero
	daa			;4f4d   ; en decimal
	ld (0e00eh),a		;4f4e   ; su dinero, en cientos
	ld a,(0e00dh)		;4f51   ; su dinero, en decenas de miles
	sbc a,d			;4f54   ; con lo que se lleva
	daa			;4f55   ; en decimal
	ld (0e00dh),a		;4f56   ; su dinero, en decenas de miles
	ld a,(0e00ch)		;4f59   ; su dinero
	sbc a,000h		;4f5c   ; con lo que se lleva
	daa			;4f5e   ; en decimal
	ld (0e00ch),a		;4f5f   ; su dinero
	ld a,(0e00bh)		;4f62   ; su dinero, las cifras mas altas
	sbc a,000h		;4f65   ; con lo que se lleva
	daa			;4f67   ; en decimal
	ld (0e00bh),a		;4f68   ; su dinero, las cifras mas altas
	ld de,(0e011h)		;4f6b   ; donde esta el cursor
	ld b,001h		;4f6f
	ld c,003h		;4f71   ; tres cifras
	call pinta_numero		;4f73   ; a la pantalla, como numero
	ld hl,0e00ch		;4f76   ; el dinero que queda
	ld de,0160fh		;4f79   ; fila 22, columna 15
	ld b,000h		;4f7c   ; sin ceros delante
	ld c,008h		;4f7e   ; 8 cifras
	call pinta_numero		;4f80   ; a la pantalla, como numero
	ld a,01ah		;4f83   ; 26 interrupciones hasta poder poner otra
	call duerme		;4f85   ; mientras, trabajan las otras
	jp pide_apuesta		;4f88   ; a esperar otra tecla
acaba_apuestas:		; Guarda en la VRAM las apuestas del jugador y pasa al siguiente
	ld a,(0e00ah)		;4f8b   ; el jugador que apuesta, desde 0
	ld hl,07c00h		;4f8e   ; detras de los sprites, 128 bytes por jugador
	ld de,00080h		;4f91
suma_hueco:
	or a			;4f94
	jr z,guarda_apuestas		;4f95
	add hl,de			;4f97
	dec a			;4f98
	jr suma_hueco		;4f99
guarda_apuestas:
	ex de,hl			;4f9b
	di			;4f9c   ; con el mismo fallo que 0x58B5: la BIOS vuelve a permitir las interrupciones
	ld hl,0e234h		;4f9d   ; las 28 parejas
	ld bc,00080h		;4fa0
	call a_la_vram		;4fa3   ; copia
	ei			;4fa6   ; y ya pueden
	ld a,(0e00ah)		;4fa7   ; el jugador que apuesta, desde 0
	ld hl,0e024h		;4faa   ; su dinero en la ficha
	ld de,0000eh		;4fad   ; 14 bytes por ficha
suma_ficha:
	or a			;4fb0
	jr z,compara_dinero		;4fb1
	dec a			;4fb3
	add hl,de			;4fb4
	jr suma_ficha		;4fb5
compara_dinero:
	ex de,hl			;4fb7
	ld hl,0e00bh		;4fb8   ; su dinero, las cifras mas altas
	ld bc,00005h		;4fbb   ; los cinco bytes
compara_byte:
	ld a,(de)			;4fbe
	cp (hl)			;4fbf
	jr z,compara_siguiente		;4fc0
	ld b,001h		;4fc2   ; ha cambiado: es que ha apostado
compara_siguiente:
	inc hl			;4fc4
	inc de			;4fc5
	dec c			;4fc6
	jr nz,compara_byte		;4fc7   ; hasta acabar
	ld a,b			;4fc9
	or a			;4fca
	jr z,guarda_dinero		;4fcb
	ex de,hl			;4fcd
	ld (hl),a			;4fce   ; lo apunta en la ficha
guarda_dinero:
	ld bc,00005h		;4fcf   ; 5 bytes
	or a			;4fd2
	sbc hl,bc		;4fd3
	ex de,hl			;4fd5   ; vuelve al principio de los dos
	sbc hl,bc		;4fd6
	ldir		;4fd8
	ld a,(0e00ah)		;4fda   ; el jugador que apuesta, desde 0
	inc a			;4fdd
	ld (0e00ah),a		;4fde   ; el jugador que apuesta, desde 0
	ld b,a			;4fe1
	ld a,(0e001h)		;4fe2   ; cuantos juegan; 0, demostracion
	cp b			;4fe5
	jp nz,turno_de_jugador		;4fe6   ; quedan jugadores
a_la_carrera:
	ld a,060h		;4fe9   ; un segundo y medio
	call duerme		;4feb   ; mientras, trabajan las otras
	xor a			;4fee
	ld (0e002h),a		;4fef   ; 0 parado, 1 en marcha, 2 fijo
	ld (0e003h),a		;4ff2   ; cuenta del parpadeo
	ld (0e31bh),a		;4ff5   ; cuenta de la repeticion
	ld a,002h		;4ff8   ; fase 2
	ld (0e000h),a		;4ffa   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	call acaba_tarea		;4ffd   ; fuera hasta la interrupcion siguiente

; ----------------------------------------------------------------------
; ===== QUIEN CORRE =====
; Los 64 caballos estan ordenados por valor, los mejores al final. Cada clase mira un tramo, del mejor al peor, y tira una moneda por cada uno; si no salen bastantes, otra pasada.
; ----------------------------------------------------------------------
elige_caballos:		; Los que corren, en 0xE20C: numero y direccion de su ficha
	ld hl,0e20ch		;5000   ; los que corren
	ld de,0e20dh		;5003
	ld bc,00017h		;5006   ; 23 bytes
	ld (hl),000h		;5009
	ldir		;500b   ; lo repite hasta el final
	ld a,(0e008h)		;500d   ; la clase
	and 00fh		;5010   ; la clase
	ld hl,06d5fh		;5012   ; tabla de tramos: ultimo caballo y cuantos
	or a			;5015
	jr nz,tramo_de_clase		;5016   ; clase 0, los que debutan
	ld a,(0e005h)		;5018   ; el primer dia de la temporada los 64 son nuevos
	and 00fh		;501b   ; de caracter a numero
	ld b,a			;501d
	ld a,(0e004h)		;501e   ; el dia, "1" o "2"
	and 00fh		;5021   ; de caracter a numero
	add a,b			;5023
	cp 002h		;5024   ; reunion 1, dia 1
	jr z,tramo_elegido		;5026
	ld de,00003h		;5028   ; los demas dias, los 16 de abajo
	add hl,de			;502b
	jr tramo_elegido		;502c
tramo_de_clase:
	ld de,00003h		;502e   ; tres bytes cada uno
	add hl,de			;5031   ; la clase 1 es la tercera entrada
	add hl,de			;5032
suma_tramo:
	dec a			;5033
	jr z,tramo_elegido		;5034
	add hl,de			;5036
	jr suma_tramo		;5037
tramo_elegido:
	ld a,(hl)			;5039   ; desplazamiento del ultimo
	ld (0e00ah),a		;503a   ; el ultimo caballo del tramo
	inc hl			;503d
	ld a,(hl)			;503e
	ld (0e00bh),a		;503f   ; el ultimo caballo del tramo, byte alto
	inc hl			;5042
	ld a,(hl)			;5043   ; cuantos
	ld (0e00ch),a		;5044   ; cuantos hay en el tramo
	ld a,(0e007h)		;5047   ; cuantos corren, "5" a "8"
	and 00fh		;504a   ; de caracter a numero
	ld b,a			;504c
	ld hl,0e20ch		;504d   ; donde se apuntan
	xor a			;5050
	ld (0e009h),a		;5051   ; el valor mas alto de los elegidos
otra_pasada:
	ld ix,(0e00ah)		;5054   ; el ultimo caballo del tramo
	ld de,0e08ch		;5058   ; la primera ficha
	add ix,de		;505b
	ld a,(0e00ch)		;505d   ; cuantos hay en el tramo
	ld c,a			;5060
mira_caballo:
	ld a,(ix+002h)		;5061   ; premios y valor
	and 03fh		;5064   ; valor cero: retirado
	jp z,caballo_anterior		;5066   ; no entra
	ld a,(ix+003h)		;5069   ; su cuarto byte
	bit 6,a		;506c   ; ya elegido
	jp nz,caballo_anterior		;506e   ; no entra
	ld a,(0e008h)		;5071   ; distancia y clase de la carrera
	and 00fh		;5074   ; la clase
	cp 007h		;5076   ; el Derby
	jp z,derby		;5078
	cp 006h		;507b   ; el premio Satsuki
	jp z,satsuki		;507d
	cp 005h		;5080   ; el premio Tsukuda
	jp z,tsukuda		;5082
	cp 004h		;5085   ; abiertas a todos
	jp z,la_moneda		;5087   ; a sorteo
	cp 000h		;508a   ; y los que debutan
	jp z,la_moneda		;508c   ; a sorteo
	ld a,(ix+002h)		;508f   ; premios y valor
	bit 7,a		;5092   ; de 1 a 3: fuera los que han ganado un gran premio
	jr nz,caballo_anterior		;5094   ; no entra
	bit 6,a		;5096
	jr nz,caballo_anterior		;5098   ; no entra
	ld a,(0e31ch)		;509a   ; el azar
	call azar		;509d   ; prepara el siguiente: se usa el de antes
	bit 0,a		;50a0   ; la moneda
	jr nz,caballo_anterior		;50a2   ; no entra
	ld a,(ix+002h)		;50a4   ; premios y valor
	ld d,a			;50a7
	ld a,(0e009h)		;50a8   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	ld e,a			;50ab
	and 07fh		;50ac   ; se queda con el valor mas alto
	cp d			;50ae
	jr nc,mira_si_ha_ganado		;50af
	ld a,e			;50b1
	and 080h		;50b2
	or d			;50b4   ; sin perder la marca del bit 7
	ld (0e009h),a		;50b5   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
mira_si_ha_ganado:
	ld a,(ix+003h)		;50b8   ; su cuarto byte
	bit 7,a		;50bb   ; ha ganado alguna vez?
	jr z,inscribe		;50bd   ; entra
	ld a,(0e009h)		;50bf   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	set 7,a		;50c2   ; entonces no es carrera de no ganadores
	ld (0e009h),a		;50c4   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	jr inscribe		;50c7   ; entra
derby:
	ld a,(ix+002h)		;50c9   ; premios y valor
	bit 7,a		;50cc   ; con el bit 7 entra seguro
	jr nz,inscribe		;50ce   ; entra
	jr la_moneda		;50d0   ; a sorteo
satsuki:
	ld a,(ix+002h)		;50d2   ; premios y valor
	bit 7,a		;50d5   ; con cualquiera de los dos bits
	jr nz,inscribe		;50d7   ; entra
	bit 6,a		;50d9
	jr nz,inscribe		;50db   ; entra
	jr la_moneda		;50dd   ; a sorteo
tsukuda:
	ld a,(ix+002h)		;50df   ; premios y valor
	bit 6,a		;50e2   ; con el bit 6: cuando se corre el Tsukuda no lo tiene nadie, porque se gana despues
	jr nz,inscribe		;50e4   ; entra
la_moneda:
	ld a,(0e31ch)		;50e6   ; el azar
	call azar		;50e9   ; prepara el siguiente: se usa el de antes
	bit 0,a		;50ec   ; la mitad de las veces no entra
	jr nz,caballo_anterior		;50ee   ; no entra
inscribe:
	ld a,(ix+003h)		;50f0   ; su cuarto byte
	set 6,a		;50f3   ; marcado: no saldra dos veces
	ld (ix+003h),a		;50f5
	ld a,(ix+000h)		;50f8   ; su numero
	ld (hl),a			;50fb   ; su numero
	inc hl			;50fc
	push ix		;50fd
	pop de			;50ff
	ld (hl),e			;5100   ; y donde esta su ficha
	inc hl			;5101
	ld (hl),d			;5102
	inc hl			;5103
	dec b			;5104
	jr z,ordena_inscritos		;5105   ; ya estan todos
caballo_anterior:
	ld de,00006h		;5107   ; seis bytes por caballo
	push hl			;510a
	push ix		;510b
	pop hl			;510d
	or a			;510e
	sbc hl,de		;510f
	push hl			;5111
	pop ix		;5112
	pop hl			;5114
	dec c			;5115
	jp nz,mira_caballo		;5116   ; queda tramo
	jp otra_pasada		;5119   ; se acabo y faltan: desde el mejor otra vez
ordena_inscritos:		; De menor a mayor numero de caballo: el dorsal no dice nada de quien es mejor
	ld ix,0e20ch		;511c   ; los que corren
	ld a,(0e007h)		;5120   ; cuantos corren, "5" a "8"
	and 00fh		;5123   ; de caracter a numero
	dec a			;5125
	ld b,a			;5126
	xor a			;5127
	ld c,a			;5128
compara_inscritos:
	ld a,(ix+000h)		;5129   ; su numero
	cp (ix+003h)		;512c
	jr c,inscrito_siguiente		;512f   ; en orden
	ld a,(ix+000h)		;5131   ; los cambia, tres bytes
	ld d,(ix+003h)		;5134
	ld (ix+000h),d		;5137
	ld (ix+003h),a		;513a
	ld a,(ix+001h)		;513d   ; estilo, empeno y fuerza
	ld d,(ix+004h)		;5140
	ld (ix+001h),d		;5143
	ld (ix+004h),a		;5146
	ld a,(ix+002h)		;5149   ; premios y valor
	ld d,(ix+005h)		;514c
	ld (ix+002h),d		;514f
	ld (ix+005h),a		;5152
	ld c,001h		;5155   ; hubo cambio: otra vuelta
inscrito_siguiente:
	ld de,00003h		;5157   ; tres bytes cada uno
	add ix,de		;515a
	dec b			;515c
	jr nz,compara_inscritos		;515d   ; hasta acabar
	ld a,c			;515f
	or a			;5160
	jp nz,ordena_inscritos		;5161
	ret			;5164

; ----------------------------------------------------------------------
; ===== LA PANTALLA DE APUESTAS =====
; ----------------------------------------------------------------------
pinta_encabezado:		; Reunion, dia, carrera, caballos, distancia y clase
	ld hl,051f4h		;5165
	call pinta_lista		;5168   ; los textos
	ld hl,0e005h		;516b   ; la reunion, "1" a "3"
	ld de,00102h		;516e   ; fila 1, columna 2
	ld bc,00001h		;5171   ; un caracter
	call pinta		;5174   ; a la pantalla
	ld hl,0e004h		;5177   ; el dia, "1" o "2"
	ld de,00105h		;517a   ; columna 5
	call pinta		;517d   ; a la pantalla
	ld hl,0e006h		;5180   ; el numero de carrera, "1" a "8"
	ld de,00109h		;5183   ; columna 9
	call pinta		;5186   ; a la pantalla
	ld hl,0e007h		;5189   ; cuantos corren, "5" a "8"
	ld de,0010ch		;518c   ; columna 12
	call pinta		;518f   ; a la pantalla
	ld hl,0520dh		;5192   ; 12, 16, 20 o 24, y el "00M" ya esta puesto
	ld a,(0e008h)		;5195   ; distancia y clase de la carrera
	and 0f0h		;5198   ; la distancia
busca_distancia:
	sub 010h		;519a
	jr z,pinta_distancia		;519c
	inc hl			;519e
	inc hl			;519f
	jr busca_distancia		;51a0
pinta_distancia:
	ld de,00112h		;51a2   ; columna 18
	ld bc,00002h		;51a5   ; 2 caracteres
	call pinta		;51a8   ; a la pantalla
	ld hl,05215h		;51ab
	ld a,(0e008h)		;51ae   ; distancia y clase de la carrera
	and 00fh		;51b1   ; la clase
	ld de,00006h		;51b3   ; seis bytes por caballo
	or a			;51b6
	jr z,pinta_clase		;51b7   ; ya esta
	cp 004h		;51b9   ; de 1 a 3, segun lo que hayan ganado
	jr c,clase_por_valor		;51bb
	sub 004h		;51bd
	add hl,de			;51bf
busca_clase:
	or a			;51c0
	jr z,pinta_clase		;51c1   ; ya esta
	add hl,de			;51c3
	dec a			;51c4
	jr busca_clase		;51c5
pinta_clase:
	ld de,00118h		;51c7   ; columna 24
	ld bc,00006h		;51ca   ; 6 caracteres
	call pinta		;51cd   ; a la pantalla
	ret			;51d0
clase_por_valor:		; El rotulo sale del valor mas alto de los que corren
	ld hl,05233h		;51d1
	ld a,(0e009h)		;51d4   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	bit 7,a		;51d7   ; ninguno ha ganado nunca: "MISHOURI", sin ganar
	jr z,pinta_clase		;51d9   ; ya esta
	and 07fh		;51db
	add hl,de			;51dd
	cp 011h		;51de   ; hasta 16
	jr c,pinta_clase		;51e0   ; ya esta
	add hl,de			;51e2
	cp 019h		;51e3   ; hasta 24
	jr c,pinta_clase		;51e5   ; ya esta
	add hl,de			;51e7
	cp 021h		;51e8   ; hasta 32
	jr c,pinta_clase		;51ea   ; ya esta
	add hl,de			;51ec
	cp 031h		;51ed   ; hasta 48
	jr c,pinta_clase		;51ef   ; ya esta
	add hl,de			;51f1
	jr pinta_clase		;51f2   ; ya esta

; ----------------------------------------------------------------------
; DATOS t_encabezado: "KAI NICHIME R TOUDATE 00M": reunion, dia, carrera,
;   cuantos corren, metros
;   0x51f4..0x520d  (25 bytes)
DATA_t_encabezado:
	defb 003h,001h,014h,000h	; 51f4
	defb 08eh,0dah,0dah,09eh,0aeh,0dah,0dah,0fch,0dah,0dah,0b4h,082h,0c5h,0b3h,0dah,0dah,0dah,030h,030h,08dh	; 51f8  .................00.
	defb 0ffh	; 520c

; ----------------------------------------------------------------------
; DATOS t_distancias: "12", "16", "20", "24"
;   0x520d..0x5215  (8 bytes)
DATA_t_distancias:
	defb 031h,032h	; 520d
	defb 031h,036h	; 520f
	defb 032h,030h	; 5211
	defb 032h,034h	; 5213

; ----------------------------------------------------------------------
; DATOS t_clases: Debutantes, abierta, premio Tsukuda, premio Satsuki y Derby
;   0x5215..0x5233  (30 bytes)
DATA_t_clases:
	defb 0a1h,097h,0d5h,0a3h,097h,0dah	; 5215
	defb 084h,098h,0e7h,097h,0dah,0dah	; 521b
	defb 0b2h,092h,0c5h,0a1h,0f5h,082h	; 5221
	defb 0a0h,0b2h,091h,0a1h,0f5h,082h	; 5227
	defb 0c5h,098h,0d6h,098h,0dah,0dah	; 522d

; ----------------------------------------------------------------------
; DATOS t_condiciones: Sin ganar, y menos de 1, 2, 4, 8 y 12 millones
;   0x5233..0x5257  (36 bytes)
DATA_t_condiciones:
	defb 0e1h,0a1h,0f5h,082h,086h,0dah	; 5233
	defb 031h,030h,030h,0beh,0ceh,0dah	; 5239
	defb 032h,030h,030h,0beh,0ceh,0dah	; 523f
	defb 034h,030h,030h,0beh,0ceh,0dah	; 5245
	defb 038h,030h,030h,0beh,0ceh,0dah	; 524b
	defb 031h,032h,030h,030h,0beh,0ceh	; 5251

; ======================================================================
; CODIGO 0x5257..0x537b  (292 bytes)
; ======================================================================


pinta_caballos:		; Una linea por caballo: numero, nombre, estilo y sus dos ultimos resultados
	ld ix,0e20ch		;5257   ; los que corren
	ld a,031h		;525b   ; el 1
	ld de,00302h		;525d   ; fila 3, columna 2
	ld (0e00ah),a		;5260   ; el dorsal
	ld (0e00bh),de		;5263   ; fila y columna
pinta_caballo:
	ld hl,0e00ah		;5267   ; el dorsal
	ld de,(0e00bh)		;526a   ; fila y columna
	ld bc,00001h		;526e   ; un caracter
	call pinta		;5271   ; a la pantalla
	ex de,hl			;5274
	ld de,00003h		;5275   ; tres columnas mas alla, el nombre
	add hl,de			;5278
	ld (0e00dh),hl		;5279   ; por donde va escribiendo
	ld a,(ix+000h)		;527c
	call nombre_de_caballo		;527f   ; el nombre, a 0xE012
	ld hl,0e012h		;5282   ; el nombre
	ld de,(0e00dh)		;5285   ; por donde va escribiendo
	ld bc,00008h		;5289   ; 8 caracteres
	call pinta		;528c   ; a la pantalla
	ld hl,00009h		;528f   ; nueve columnas mas alla, el estilo
	add hl,de			;5292
	ld (0e00dh),hl		;5293   ; por donde va escribiendo
	ld h,(ix+002h)		;5296
	ld l,(ix+001h)		;5299
	inc hl			;529c
	ld (0e00fh),hl		;529d   ; por donde va leyendo la ficha
	ld a,(hl)			;52a0
	and 0c0h		;52a1   ; los dos bits altos
	ld hl,053fbh		;52a3
	ld de,00004h		;52a6   ; cuatro cada uno
busca_estilo:
	or a			;52a9
	jr z,pinta_estilo		;52aa
	add hl,de			;52ac
	sub 040h		;52ad
	jr busca_estilo		;52af
pinta_estilo:
	ld de,(0e00dh)		;52b1   ; cuatro letras
	ld bc,00004h		;52b5   ; 4 caracteres
	call pinta		;52b8   ; a la pantalla
	ld hl,00005h		;52bb   ; cinco columnas mas alla
	add hl,de			;52be
	ld (0e00dh),hl		;52bf   ; por donde va escribiendo
	ld hl,(0e00fh)		;52c2   ; por donde va leyendo la ficha
	inc hl			;52c5   ; el penultimo resultado
	inc hl			;52c6
	inc hl			;52c7
	ld a,(hl)			;52c8
	ld (0e00fh),hl		;52c9   ; por donde va leyendo la ficha
	call texto_de_resultado		;52cc   ; lo compone
	ld de,(0e00dh)		;52cf   ; por donde va escribiendo
	ld bc,00005h		;52d3   ; 5 caracteres
	call pinta		;52d6   ; a la pantalla
	ld hl,00006h		;52d9   ; seis mas alla
	add hl,de			;52dc
	ld (0e00dh),hl		;52dd   ; por donde va escribiendo
	ld hl,(0e00fh)		;52e0   ; por donde va leyendo la ficha
	inc hl			;52e3   ; el ultimo
	ld a,(hl)			;52e4
	call texto_de_resultado		;52e5   ; lo compone
	ld de,(0e00dh)		;52e8   ; por donde va escribiendo
	ld bc,00005h		;52ec   ; 5 caracteres
	call pinta		;52ef   ; a la pantalla
	ld a,(0e00ah)		;52f2   ; el dorsal
	inc a			;52f5
	ld (0e00ah),a		;52f6   ; el dorsal
	cp 039h		;52f9   ; pasado el 8, fin
	ret z			;52fb
	ld a,(0e00ch)		;52fc   ; la fila
	inc a			;52ff
	ld (0e00ch),a		;5300   ; la fila
	inc ix		;5303
	inc ix		;5305
	inc ix		;5307
	ld a,001h		;5309   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;530b   ; mientras, trabajan las otras
	ld a,(ix+000h)		;530e   ; un cero: no hay mas caballos
	or a			;5311
	jp nz,pinta_caballo		;5312
	ret			;5315
nombre_de_caballo:		; El nombre del caballo A, en 0xE012: ocho letras con la segunda parte pegada a la primera
	push af			;5316
	push bc			;5317
	push de			;5318
	push hl			;5319
	ld b,a			;531a
	ld a,(0e31eh)		;531b   ; lo que toca esta temporada
	add a,b			;531e
	ld b,a			;531f
	sla a		;5320   ; por 16
	sla a		;5322
	sla a		;5324
	sla a		;5326
	add a,b			;5328   ; y uno mas: por 17
	push af			;5329
	and 0f0h		;532a   ; la mitad alta elige la primera parte
	srl a		;532c
	srl a		;532e
	ld e,a			;5330
	ld d,000h		;5331   ; a 16 bits, para sumarlo
	ld hl,0537bh		;5333
	add hl,de			;5336
	ld de,0e012h		;5337   ; el texto que se compone
	ld bc,00004h		;533a   ; 4 bytes
	ldir		;533d   ; lo copia
	pop af			;533f
	and 00fh		;5340   ; la mitad baja, la segunda
	sla a		;5342
	sla a		;5344
	ld e,a			;5346
	ld d,000h		;5347   ; a 16 bits, para sumarlo
	ld hl,053bbh		;5349
	add hl,de			;534c
	ld de,0e016h		;534d   ; el puesto
	ld bc,00004h		;5350   ; 4 bytes
	ldir		;5353   ; lo copia
	ld hl,0e012h		;5355   ; busca donde acaba la primera
	ld b,004h		;5358
mira_hueco:
	ld a,(hl)			;535a
	cp 0dah		;535b   ; un espacio
	jr z,junta_partes		;535d
	inc hl			;535f
	dec b			;5360
	jr nz,mira_hueco		;5361   ; hasta acabar
	jr nombre_listo		;5363
junta_partes:
	ex de,hl			;5365
	ld a,0dah		;5366
	ld (0e01ah),a		;5368
	ld (0e01bh),a		;536b
	ld hl,0e016h		;536e   ; el puesto
	ld bc,00006h		;5371   ; corre la segunda parte a la izquierda
	ldir		;5374   ; lo copia
nombre_listo:
	pop hl			;5376
	pop de			;5377
	pop bc			;5378
	pop af			;5379
	ret			;537a

; ----------------------------------------------------------------------
; DATOS t_nombres_1: Las 16 primeras partes de los nombres, cuatro letras
;   0x537b..0x53bb  (64 bytes)
DATA_t_nombres_1:
	defb 0b2h,092h,0c5h,0dah	; 537b
	defb 0a2h,0e6h,098h,0c9h	; 537f
	defb 091h,0b0h,0c4h,0dah	; 5383
	defb 090h,0e1h,0c4h,0dah	; 5387
	defb 0e3h,0b6h,089h,0dah	; 538b
	defb 0e5h,095h,098h,0dah	; 538f
	defb 0d4h,092h,0b4h,0dah	; 5393
	defb 080h,090h,0c3h,0dah	; 5397
	defb 089h,081h,0f0h,087h	; 539b
	defb 0a1h,097h,0e3h,081h	; 539f
	defb 0d4h,098h,0a2h,0dah	; 53a3
	defb 0c1h,0a1h,0c4h,0dah	; 53a7
	defb 0a9h,098h,087h,0c9h	; 53ab
	defb 0a1h,0f1h,0c5h,081h	; 53af
	defb 0d1h,090h,086h,0dah	; 53b3
	defb 0d0h,0a1h,0d5h,0dah	; 53b7

; ----------------------------------------------------------------------
; DATOS t_nombres_2: Las 16 segundas partes
;   0x53bb..0x53fb  (64 bytes)
DATA_t_nombres_2:
	defb 084h,0a3h,089h,0dah	; 53bb
	defb 0a1h,097h,0d9h,086h	; 53bf
	defb 090h,0b1h,0c9h,091h	; 53c3
	defb 0d4h,0e0h,088h,0dah	; 53c7
	defb 0e9h,081h,097h,0b4h	; 53cb
	defb 0d9h,098h,081h,0dah	; 53cf
	defb 092h,081h,097h,0dah	; 53d3
	defb 083h,098h,0a2h,0dah	; 53d7
	defb 091h,097h,0a7h,0dah	; 53db
	defb 0e5h,088h,098h,0c9h	; 53df
	defb 0b0h,093h,087h,0dah	; 53e3
	defb 084h,098h,0dah,0dah	; 53e7
	defb 0b4h,098h,0f4h,098h	; 53eb
	defb 0e7h,086h,097h,0a2h	; 53ef
	defb 0e9h,0c1h,090h,0dah	; 53f3
	defb 0c5h,098h,0d6h,098h	; 53f7

; ----------------------------------------------------------------------
; DATOS t_estilos: NIGE (escapado), SENKOU (delante), JIZAI (libre), OIKOMI
;   (remate)
;   0x53fb..0x540b  (16 bytes)
DATA_t_estilos:
	defb 0c1h,0a8h,0dah,0dah	; 53fb
	defb 0a3h,097h,094h,082h	; 53ff
	defb 0b6h,0b5h,081h,0dah	; 5403
	defb 084h,081h,094h,0e1h	; 5407

; ======================================================================
; CODIGO 0x540b..0x5468  (93 bytes)
; ======================================================================


texto_de_resultado:		; De un resultado a cinco letras: premio o distancia, cuantos corrian y el puesto
	ld hl,05468h		;540b
	or a			;540e
	jr nz,resultado		;540f   ; cero: no ha corrido
	ld de,0e012h		;5411   ; cinco guiones
	ld bc,00005h		;5414   ; 5 bytes
	ldir		;5417   ; lo copia
	ld hl,0e012h		;5419   ; el texto que se compone
	ret			;541c
resultado:
	ld hl,0546dh		;541d
	ld d,a			;5420
	rlc a		;5421   ; los tres bits altos: 2 Tsukuda, 3 Satsuki, 4 a 7 las distancias
	rlc a		;5423
	rlc a		;5425
	and 007h		;5427   ; de 0 a 7
	ld bc,00003h		;5429
busca_carrera:
	dec a			;542c
	jr z,copia_carrera		;542d
	add hl,bc			;542f
	jr busca_carrera		;5430
copia_carrera:
	push de			;5432
	ld de,0e012h		;5433   ; el texto que se compone
	ldir		;5436
	pop de			;5438
	ld a,d			;5439
	and 018h		;543a   ; los bits 4 y 3: cuantos corrian, menos cinco
	srl a		;543c
	srl a		;543e
	srl a		;5440
	ld b,035h		;5442   ; "5"
suma_corredores:
	or a			;5444
	jr z,copia_corredores		;5445
	inc b			;5447
	dec a			;5448
	jr suma_corredores		;5449
copia_corredores:
	ld a,b			;544b
	ld (0e015h),a		;544c   ; la cifra de los que corrian
	ld a,d			;544f
	and 007h		;5450   ; el puesto, de 0 a 7
	ld h,000h		;5452
	ld l,08bh		;5454   ; la cifra en un cuadro
	ld de,00010h		;5456
suma_puesto:
	or a			;5459
	jr z,copia_puesto		;545a
	add hl,de			;545c
	dec a			;545d
	jr suma_puesto		;545e
copia_puesto:
	ld a,l			;5460
	ld (0e016h),a		;5461   ; el puesto
	ld hl,0e012h		;5464   ; el texto que se compone
	ret			;5467

; ----------------------------------------------------------------------
; DATOS t_sin_resultado: Cinco guiones
;   0x5468..0x546d  (5 bytes)
DATA_t_sin_resultado:
	defb 098h,098h,098h,098h,098h	; 5468

; ----------------------------------------------------------------------
; DATOS t_resultados: Las carreras de un resultado: tres letras cada una; la
;   primera, en blanco, no la pide nadie
;   0x546d..0x5482  (21 bytes)
DATA_546D:
	defb 0dah,0dah,0dah	; 546d
	defb 0b2h,092h,0c5h	; 5470
	defb 0a0h,0b2h,091h	; 5473
	defb 031h,032h,08dh	; 5476
	defb 031h,036h,08dh	; 5479
	defb 032h,030h,08dh	; 547c
	defb 032h,034h,08dh	; 547f

; ======================================================================
; CODIGO 0x5482..0x54da  (88 bytes)
; ======================================================================


pinta_parejas:		; Los rotulos de la tabla de parejas, 1-2 a 7-8, y los textos de alrededor
	ld hl,054dah		;5482
	call pinta_lista		;5485   ; los textos
	ld hl,09d8ch		;5488   ; los caracteres de "1" y "-2"
	ld (0e00ah),hl		;548b   ; los dos caracteres de la pareja
pinta_grupo:
	ld a,001h		;548e   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5490   ; mientras, trabajan las otras
	ld hl,(0e00ah)		;5493   ; el grupo de un caballo: todas sus parejas
	ld a,l			;5496
	cp 0f0h		;5497   ; pasado el 7, fin
	ret nc			;5499
	ld (0e00ch),hl		;549a   ; los de ahora
	srl l		;549d   ; el caballo, por dos
	srl l		;549f
	srl l		;54a1
	srl l		;54a3
	ld a,l			;54a5
	sub 008h		;54a6
	add a,a			;54a8
	ld l,a			;54a9
	ld h,000h		;54aa
	ld de,05512h		;54ac   ; donde va ese grupo
	add hl,de			;54af
	ld e,(hl)			;54b0
	inc hl			;54b1
	ld d,(hl)			;54b2
pinta_pareja:
	ld a,(0e00dh)		;54b3   ; el segundo caballo
	cp 010h		;54b6   ; pasado el 8, el grupo siguiente
	jr nc,pinta_pareja_ya		;54b8
	ld hl,(0e00ah)		;54ba   ; los dos caracteres de la pareja
	ld de,01010h		;54bd   ; un caballo mas en los dos
	add hl,de			;54c0
	ld (0e00ah),hl		;54c1   ; los dos caracteres de la pareja
	jr pinta_grupo		;54c4
pinta_pareja_ya:
	ld hl,0e00ch		;54c6   ; los de ahora
	ld bc,00002h		;54c9   ; 2 caracteres
	call pinta		;54cc   ; a la pantalla
	ld a,(0e00dh)		;54cf   ; el del segundo caballo
	add a,010h		;54d2   ; el "-3", "-4"...
	ld (0e00dh),a		;54d4   ; el del segundo caballo
	inc d			;54d7   ; una fila mas abajo
	jr pinta_pareja		;54d8

; ----------------------------------------------------------------------
; DATOS t_apuestas: "RENSHOU BANGOU BAIRITSU TOUHYOU MAISUU (100 yenes)", C,
;   "MOCHIKIN ... yenes" y E
;   0x54da..0x5512  (56 bytes)
DATA_t_apuestas:
	defb 002h,00ch,01ch,000h,088h,097h,0a1h,0f5h,082h,0d5h,097h,0a9h,082h,0dah,0d5h,081h,086h,0b2h,0dah,0b4h,082h,0d1h,0f5h,082h,0e0h,081h,0a2h,082h,0bfh,0efh,0deh,0cfh	; 54da  ................................
	defb 01dh,015h,001h,000h,0eah	; 54fa
	defb 00bh,016h,004h,000h,0e4h,0b1h,091h,097h	; 54ff  ........
	defb 017h,016h,001h,000h,0deh	; 5507
	defb 01dh,016h,001h,000h,0fah,0ffh	; 550c

; ----------------------------------------------------------------------
; DATOS r_grupos: Columna y fila de cada grupo de parejas
;   0x5512..0x5520  (14 bytes)
DATA_r_grupos:
	defb 002h,00eh	; 5512
	defb 009h,00eh	; 5514
	defb 010h,00eh	; 5516
	defb 017h,00eh	; 5518
	defb 017h,012h	; 551a
	defb 010h,013h	; 551c
	defb 009h,014h	; 551e

; ======================================================================
; CODIGO 0x5520..0x56f3  (467 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LO QUE SE PAGA =====
; Sale de dos datos que el jugador no ve, la fuerza y el remate, y de la distancia. Ni el estilo ni su empeno ni la forma del dia entran en la cuenta. Todo en decimal, dos cifras por byte.
; ----------------------------------------------------------------------
calcula_cuotas:		; Una puntuacion por caballo, en 0xE224; cuanto mas alta, menos paga
	ld hl,0e224h		;5520   ; la puntuacion de cada caballo
	ld de,0e225h		;5523   ; ocho por dos bytes a cero
	ld bc,0000fh		;5526   ; 15 bytes
	ld (hl),000h		;5529
	ldir		;552b   ; lo repite hasta el final
	xor a			;552d
	ld (0e00ah),a		;552e   ; la suma de todos
	ld (0e00bh),a		;5531
	ld a,(0e007h)		;5534   ; cuantos corren, "5" a "8"
	and 00fh		;5537   ; de caracter a numero
	ld b,a			;5539
	ld ix,0e20dh		;553a
	ld de,0e224h		;553e   ; la puntuacion de cada caballo
puntua_caballo:
	push bc			;5541
	ld l,(ix+000h)		;5542   ; las dos cifras altas
	ld h,(ix+001h)		;5545   ; las dos bajas
	inc hl			;5548   ; su segundo byte: la fuerza
	ld a,(0e008h)		;5549   ; distancia y clase de la carrera
	and 00fh		;554c   ; solo en la carrera de debutantes...
	jr nz,fuerza_de_verdad		;554e
	ld a,(0e31ch)		;5550   ; el azar
	call azar		;5553   ; prepara el siguiente: se usa el de antes
	and 007h		;5556   ; ...una de cada cuatro veces...
	cp 006h		;5558   ; ...no se mira la fuerza de verdad...
	jr c,fuerza_de_verdad		;555a
	jr puntos_de_fuerza		;555c   ; ...y pasa por ser de 6 o de 7: un favorito falso
fuerza_de_verdad:
	ld a,(hl)			;555e
puntos_de_fuerza:
	and 007h		;555f   ; de 0 a 7
	add a,a			;5561   ; dos bytes cada una
	ld c,a			;5562
	ld b,000h		;5563   ; a 16 bits, para sumarlo
	push hl			;5565
	ld hl,056f3h		;5566   ; de 96 a 152
	add hl,bc			;5569
	ld c,(hl)			;556a
	inc hl			;556b
	ld b,(hl)			;556c
	pop hl			;556d
	inc hl			;556e   ; el cuarto byte: el remate
	inc hl			;556f
	ld a,(hl)			;5570
	and 007h		;5571   ; de 0 a 7
	push de			;5573
	ld e,a			;5574
	ld d,000h		;5575   ; a 16 bits, para sumarlo
	ld hl,05703h		;5577   ; de 0 a 21
	add hl,de			;557a
	ld e,(hl)			;557b
	ex de,hl			;557c
	pop de			;557d
	call suma_decimal		;557e   ; fuerza mas remate
	ld a,h			;5581
	ld (de),a			;5582
	inc de			;5583
	ld a,l			;5584
	ld (de),a			;5585
	inc de			;5586
	ld bc,(0e00ah)		;5587   ; la suma, y luego la media
	call suma_decimal		;558b   ; y a la suma
	ld (0e00ah),hl		;558e   ; la suma, y luego la media
	inc ix		;5591
	inc ix		;5593
	inc ix		;5595
	pop bc			;5597
	dec b			;5598
	jr nz,puntua_caballo		;5599
	ld a,(0e007h)		;559b   ; entre cuantos corren
	and 00fh		;559e   ; de caracter a numero
	ld c,a			;55a0
	ld b,000h		;55a1
	ld hl,(0e00ah)		;55a3   ; la suma, y luego la media
	ld de,00000h		;55a6
	or a			;55a9
media:
	call resta_decimal		;55aa   ; divide a base de restar
	ld a,h			;55ad
	or a			;55ae
	jr nz,media_mas_uno		;55af
	ld a,l			;55b1
	cp c			;55b2   ; queda menos de un caballo entero
	jr z,reparte_puntuacion		;55b3
	jr c,reparte_puntuacion		;55b5   ; ya no cabe otra
media_mas_uno:
	ld a,e			;55b7
	add a,001h		;55b8
	daa			;55ba   ; en decimal
	ld e,a			;55bb
	ld a,d			;55bc
	adc a,000h		;55bd   ; con lo que se lleva
	daa			;55bf   ; en decimal
	ld d,a			;55c0
	jr media		;55c1
reparte_puntuacion:
	ld (0e00ah),de		;55c3   ; la suma, y luego la media
	ld a,(0e007h)		;55c7   ; cuantos corren, "5" a "8"
	and 00fh		;55ca   ; de caracter a numero
	ld d,a			;55cc
	ld ix,0e224h		;55cd   ; desde el primero
puntuacion_final:
	ld h,(ix+000h)		;55d1   ; las dos cifras altas
	ld l,(ix+001h)		;55d4   ; las dos bajas
	ld bc,(0e00ah)		;55d7   ; la suma, y luego la media
	call resta_decimal		;55db   ; puntos menos la media
	push hl			;55de
	pop bc			;55df
	call suma_decimal		;55e0   ; el doble
	call curvas		;55e3   ; por las dos curvas
	ld (ix+000h),h		;55e6   ; las dos cifras altas
	ld (ix+001h),l		;55e9   ; las dos bajas
	inc ix		;55ec
	inc ix		;55ee
	dec d			;55f0
	jr nz,puntuacion_final		;55f1
	ret			;55f3
suma_decimal:		; HL += BC, cuatro cifras decimales
	push af			;55f4
	ld a,l			;55f5
	add a,c			;55f6
	daa			;55f7   ; en decimal
	ld l,a			;55f8
	ld a,h			;55f9
	adc a,b			;55fa   ; con lo que se lleva
	daa			;55fb   ; en decimal
	ld h,a			;55fc
	pop af			;55fd
	ret			;55fe
resta_decimal:		; HL -= BC, cuatro cifras decimales
	push af			;55ff
	ld a,l			;5600
	sub c			;5601
	daa			;5602   ; en decimal
	ld l,a			;5603
	ld a,h			;5604
	sbc a,b			;5605   ; con lo que se lleva
	daa			;5606   ; en decimal
	ld h,a			;5607
	pop af			;5608
	ret			;5609
cambia_signo:		; HL = -HL en decimal
	push af			;560a
	ld a,066h		;560b
	add a,h			;560d
	cpl			;560e
	ld h,a			;560f
	ld a,066h		;5610
	add a,l			;5612
	neg		;5613
	ld l,a			;5615
	pop af			;5616
	ret			;5617
curvas:		; La diferencia con la media pasa por dos rectas a trozos; la segunda cuenta tantas veces como largo es el recorrido
	push ix		;5618
	ld ix,0570bh		;561a
	bit 7,h		;561e   ; por debajo de la media?
	jr z,por_encima		;5620
	ld a,099h		;5622
	cp h			;5624   ; menos de cien?
	jr nz,curva_minimo		;5625
	ld a,040h		;5627
	cp l			;5629
	ld ix,05710h		;562a
	jr nc,primera_curva		;562e
	ld ix,05715h		;5630
	jr primera_curva		;5634
curva_minimo:
	ld hl,00000h		;5636   ; mucho peor: nada
	jr primera_curva		;5639
por_encima:
	ld ix,0571fh		;563b
	ld a,h			;563f
	jr nz,primera_curva		;5640   ; el "ld a,h" no cambia Z: este salto no se da nunca
	ld a,060h		;5642   ; hasta 60, y tambien de 100 a 160: solo mira las dos cifras de abajo
	cp l			;5644
	jr c,primera_curva		;5645
	ld ix,0571ah		;5647
primera_curva:
	call recta_a_trozos		;564b   ; por la recta de ese tramo
	ld (0e00ch),hl		;564e   ; lo que dio la primera curva
	ld ix,05724h		;5651
	ld a,h			;5655
	or a			;5656
	jr nz,mas_de_cien		;5657
	ld a,040h		;5659   ; hasta 40
	cp l			;565b
	jr nc,segunda_curva		;565c
	ld ix,05729h		;565e
	jr segunda_curva		;5662
mas_de_cien:
	ld ix,0572eh		;5664
	ld a,060h		;5668   ; hasta 160; solo mira las dos cifras de abajo, asi que de 200 a 260 tambien viene por aqui
	cp l			;566a
	jr nc,segunda_curva		;566b
	ld ix,05733h		;566d
segunda_curva:
	call recta_a_trozos		;5671   ; por la recta de ese tramo
	push hl			;5674
	pop bc			;5675
	ld hl,(0e00ch)		;5676   ; lo que dio la primera curva
	ld a,(0e008h)		;5679   ; la distancia, de 1 a 4
	srl a		;567c   ; la mitad alta del byte
	srl a		;567e
	srl a		;5680
	srl a		;5682
suma_por_distancia:
	dec a			;5684
	jr z,puntuacion_minima		;5685
	call suma_decimal		;5687   ; otra vez la segunda por cada 400 metros mas
	jr suma_por_distancia		;568a
puntuacion_minima:
	ld a,h			;568c
	or l			;568d
	jr z,puntuacion_uno		;568e
	bit 7,h		;5690   ; negativa
	jr z,curvas_fin		;5692
puntuacion_uno:
	ld hl,00001h		;5694   ; nunca menos de 1
curvas_fin:
	pop ix		;5697
	ret			;5699
recta_a_trozos:		; IX: desde donde, cuanto vale ahi y la pendiente (bit 7, divide; bit 6, baja)
	push de			;569a
	ld b,(ix+001h)		;569b   ; desde donde, las cifras altas
	ld c,(ix+000h)		;569e   ; desde donde
	call resta_decimal		;56a1   ; lo que pasa del principio del tramo
	ld a,h			;56a4
	or l			;56a5
	jr z,sin_pendiente		;56a6
	ld a,(ix+004h)		;56a8   ; pendiente cero
	or a			;56ab
	jr nz,con_pendiente		;56ac
sin_pendiente:
	ld hl,00000h		;56ae
	jr suma_base		;56b1
con_pendiente:
	res 6,a		;56b3
	bit 7,a		;56b5   ; multiplica o divide
	jr nz,divide		;56b7
	push hl			;56b9
	pop bc			;56ba
multiplica:
	dec a			;56bb
	jr z,suma_base		;56bc
	call suma_decimal		;56be   ; suma en decimal
	jr multiplica		;56c1
divide:
	res 7,a		;56c3
	ld c,a			;56c5   ; entre cuanto
	ld b,000h		;56c6
	ld de,00000h		;56c8
divide_restando:
	call resta_decimal		;56cb   ; resta en decimal
	bit 7,a		;56ce   ; A es el resto de antes: con 80 o mas en las dos cifras de abajo tambien se para
	jr nz,cociente		;56d0
	ld a,h			;56d2   ; el "ld a,h" no cambia Z: el "jr nz" no salta nunca, y con cien o mas por dividir acaba antes de tiempo
	jr nz,divide_mas_uno		;56d3
	ld a,l			;56d5
	cp c			;56d6
	jr c,cociente		;56d7
divide_mas_uno:
	inc de			;56d9   ; cuenta en binario lo que luego se suma en decimal
	jr divide_restando		;56da
cociente:
	push de			;56dc
	pop hl			;56dd
suma_base:
	ld a,(ix+004h)		;56de   ; la pendiente
	bit 6,a		;56e1   ; la recta baja?
	jr z,suma_base_ya		;56e3
	call cambia_signo		;56e5
suma_base_ya:
	ld b,(ix+003h)		;56e8   ; cuanto vale ahi, las cifras altas
	ld c,(ix+002h)		;56eb   ; cuanto vale ahi
	call suma_decimal		;56ee   ; suma en decimal
	pop de			;56f1
	ret			;56f2

; ----------------------------------------------------------------------
; DATOS r_puntos_fuerza: 96, 104, 112... 152, segun la fuerza
;   0x56f3..0x5703  (16 bytes)
DATA_r_puntos_fuerza:
	defw 00096h,00104h,00112h,00120h,00128h,00136h,00144h,00152h	; 56f3

; ----------------------------------------------------------------------
; DATOS r_puntos_remate: 0, 3, 6... 21, segun el remate
;   0x5703..0x570b  (8 bytes)
DATA_r_puntos_remate:
	defb 000h,003h,006h,009h,012h,015h,018h,021h	; 5703  .......!

; ----------------------------------------------------------------------
; DATOS r_curvas: Los nueve tramos de las dos curvas: desde (dos bytes), valor
;   (dos bytes) y pendiente
;   0x570b..0x5738  (45 bytes)
DATA_r_curvas:
	defb 000h,000h,020h,000h,000h	; 570b
	defb 000h,099h,020h,000h,042h	; 5710
	defb 040h,099h,040h,000h,001h	; 5715
	defb 000h,000h,000h,001h,002h	; 571a
	defb 060h,000h,020h,002h,003h	; 571f
	defb 060h,099h,000h,000h,062h	; 5724
	defb 080h,099h,080h,099h,000h	; 5729
	defb 000h,000h,080h,099h,083h	; 572e
	defb 020h,000h,000h,000h,082h	; 5733

; ======================================================================
; CODIGO 0x5738..0x58a3  (363 bytes)
; ======================================================================


calcula_parejas:		; Lo que paga cada pareja, en veces lo apostado
	call lista_parejas		;5738
	ld ix,0e234h		;573b   ; las 28 parejas
calcula_pareja:
	ld a,(ix+000h)		;573f   ; el primer caballo
	srl a		;5742   ; la mitad alta del byte
	srl a		;5744
	srl a		;5746
	srl a		;5748
	call puntuacion_de		;574a   ; su puntuacion
	or a			;574d
	jr z,pareja_siguiente		;574e   ; no corre: se queda en cero
	ld (0e00ah),de		;5750   ; la puntuacion del primero
	ld a,(ix+000h)		;5754   ; la pareja
	and 00fh		;5757   ; el segundo
	call puntuacion_de		;5759   ; su puntuacion
	or a			;575c
	jr z,pareja_siguiente		;575d
	ld (0e00ch),de		;575f   ; la del segundo
	call pago_de_pareja		;5763   ; cuanto mas altas las dos puntuaciones, menos paga
	ld bc,00002h		;5766   ; dos menos
	call resta_decimal		;5769   ; resta en decimal
	bit 7,h		;576c   ; negativo
	jr nz,paga_dos		;576e
	ld a,h			;5770
	or a			;5771
	jr nz,guarda_pago		;5772
	ld a,l			;5774
	cp 002h		;5775
	jr nc,guarda_pago		;5777
paga_dos:
	ld hl,00002h		;5779   ; y nunca menos de 2
guarda_pago:
	ld (ix+001h),h		;577c   ; lo que paga, cifras altas
	ld (ix+002h),l		;577f   ; lo que paga, cifras bajas
pareja_siguiente:
	ld a,(ix+000h)		;5782   ; la pareja
	cp 078h		;5785   ; la 7-8 es la ultima
	ret z			;5787
	inc ix		;5788
	inc ix		;578a
	inc ix		;578c
	jr calcula_pareja		;578e
lista_parejas:		; Las 28 parejas en 0xE234, con sus dos bytes a cero
	ld hl,0e234h		;5790   ; las 28 parejas
	ld b,012h		;5793
	ld c,000h		;5795
pone_pareja:
	ld (hl),b			;5797
	inc hl			;5798
	ld (hl),c			;5799
	inc hl			;579a
	ld (hl),c			;579b
	inc hl			;579c
	inc b			;579d
	ld a,b			;579e
	and 00fh		;579f   ; pasado el 8
	cp 009h		;57a1
	jr nz,pone_pareja		;57a3
	ld a,b			;57a5
	and 0f0h		;57a6   ; la mitad alta
	add a,010h		;57a8
	cp 080h		;57aa   ; 7-8: fin
	ret z			;57ac
	ld b,a			;57ad
	srl a		;57ae   ; la mitad alta del byte
	srl a		;57b0
	srl a		;57b2
	srl a		;57b4
	inc a			;57b6   ; el segundo empieza uno por encima del primero
	or b			;57b7
	ld b,a			;57b8
	jr pone_pareja		;57b9
puntuacion_de:		; DE = la puntuacion del caballo A (desde 1)
	dec a			;57bb
	add a,a			;57bc
	ld e,a			;57bd
	ld d,000h		;57be   ; a 16 bits, para sumarlo
	ld hl,0e224h		;57c0   ; la puntuacion de cada caballo
	add hl,de			;57c3
	ld d,(hl)			;57c4
	inc hl			;57c5
	ld e,(hl)			;57c6
	ld a,d			;57c7
	or e			;57c8
	ret			;57c9
pago_de_pareja:		; De dos puntuaciones a un pago: la alta, por la primera cifra de la baja, y del reves
	ld hl,(0e00ah)		;57ca   ; la puntuacion del primero
	ld de,(0e00ch)		;57cd   ; la del segundo
	ld a,h			;57d1
	cp d			;57d2
	jr z,compara_baja		;57d3   ; cual es la alta?
	jr nc,primera_cifra		;57d5
	jr la_alta_en_hl		;57d7
compara_baja:
	ld a,l			;57d9
	cp e			;57da
	jr nc,primera_cifra		;57db
la_alta_en_hl:
	ex de,hl			;57dd
primera_cifra:		; La primera cifra de la puntuacion baja; las demas no cuentan
	ld a,d			;57de
	ld b,002h		;57df   ; en B, cuantas cifras lleva detras
	or a			;57e1
	jr nz,multiplica_pago		;57e2
	dec b			;57e4   ; menos de cien
	ld a,e			;57e5
	srl a		;57e6   ; la mitad alta del byte
	srl a		;57e8
	srl a		;57ea
	srl a		;57ec
	or a			;57ee
	jr nz,multiplica_pago		;57ef
	dec b			;57f1   ; menos de diez
	ld a,e			;57f2
multiplica_pago:
	push bc			;57f3
	push hl			;57f4
	pop bc			;57f5
multiplica_pago_mas:
	dec a			;57f6
	jr z,tres_cifras		;57f7
	call suma_decimal		;57f9   ; suma en decimal
	jr multiplica_pago_mas		;57fc
tres_cifras:
	pop bc			;57fe
ajusta_cifras:		; Deja tres cifras y cuenta en B las que sobran o faltan
	ld a,h			;57ff
	cp 010h		;5800
	jr nc,cifra_de_mas		;5802
	or a			;5804
	jr nz,invierte		;5805
	dec b			;5807   ; una cifra menos
	ld a,l			;5808
	srl a		;5809   ; la mitad alta del byte
	srl a		;580b
	srl a		;580d
	srl a		;580f
	ld h,a			;5811
	sla l		;5812
	sla l		;5814
	sla l		;5816
	sla l		;5818
	jr ajusta_cifras		;581a
cifra_de_mas:
	inc b			;581c
	srl l		;581d
	srl l		;581f
	srl l		;5821
	srl l		;5823
	ld a,h			;5825
	sla a		;5826   ; por 16
	sla a		;5828
	sla a		;582a
	sla a		;582c
	or l			;582e
	ld l,a			;582f
	srl h		;5830
	srl h		;5832
	srl h		;5834
	srl h		;5836
invierte:		; 1100 menos las tres cifras: asi, a mas puntuacion, menos pago
	push bc			;5838
	push hl			;5839   ; el bucle siguiente gasta B: en BC solo quedan las dos cifras de abajo
	pop bc			;583a
	ld hl,058a3h		;583b
busca_resta:
	dec b			;583e
	jr z,resta_pago		;583f
	inc hl			;5841
	inc hl			;5842
	jr busca_resta		;5843
resta_pago:
	ld d,(hl)			;5845
	inc hl			;5846
	ld a,(hl)			;5847
	ld h,a			;5848
	ld l,d			;5849
	call resta_decimal		;584a   ; resta en decimal
	pop bc			;584d
	bit 7,b		;584e   ; por debajo de cero: lo maximo
	jr nz,pago_maximo		;5850   ; no hay mas
divide_por_diez:
	ld a,b			;5852
	or a			;5853
	jr z,ultimo_ajuste		;5854
	ld a,h			;5856
	and 00fh		;5857   ; una cifra a la derecha
	srl h		;5859
	srl h		;585b
	srl h		;585d
	srl h		;585f
	sla a		;5861   ; por 16
	sla a		;5863
	sla a		;5865
	sla a		;5867
	srl l		;5869
	srl l		;586b
	srl l		;586d
	srl l		;586f
	or l			;5871
	ld l,a			;5872
	dec b			;5873
	jr divide_por_diez		;5874
pago_maximo:
	ld hl,00999h		;5876   ; 999 veces
	ret			;5879
ultimo_ajuste:
	ld a,h			;587a
	cp 010h		;587b   ; mas de tres cifras
	jr nc,pago_maximo		;587d   ; no hay mas
	or a			;587f
	ret nz			;5880
	ld a,l			;5881
	cp 008h		;5882   ; con 8 o 9 justos, un poco de azar
	jr z,pago_al_azar		;5884
	cp 009h		;5886
	ret nz			;5888
pago_al_azar:
	ld a,(0e31ch)		;5889   ; el azar
	call azar		;588c   ; prepara el siguiente: se usa el de antes
	ld b,000h		;588f
	bit 3,a		;5891   ; la mitad de las veces sube, de 0 a 7
	jr z,pago_al_azar_baja		;5893
	and 007h		;5895   ; de 0 a 7
	ld c,a			;5897
	call suma_decimal		;5898   ; suma en decimal
	ret			;589b
pago_al_azar_baja:
	and 003h		;589c   ; y la otra mitad baja, de 0 a 3
	ld c,a			;589e
	call resta_decimal		;589f   ; resta en decimal
	ret			;58a2

; ----------------------------------------------------------------------
; DATOS r_restas: 1000, 900, 800... 200, segun la primera cifra
;   0x58a3..0x58b5  (18 bytes)
DATA_r_restas:
	defw 01000h,00900h,00800h,00700h,00600h,00500h,00400h,00300h,00200h	; 58a3

; ======================================================================
; CODIGO 0x58b5..0x5a27  (370 bytes)
; ======================================================================


guarda_pagos:		; Los pagos se guardan en la VRAM: la memoria se va a usar para las apuestas
	di			;58b5   ; no basta: la BIOS hace un "ei" al poner la direccion, y si llega la interrupcion la tarea 0 se la cambia
	ld hl,0e234h		;58b6   ; las 28 parejas
	ld de,07b00h		;58b9   ; VRAM 0x3B00, detras de la tabla de nombres
	ld bc,00080h		;58bc
	call a_la_vram		;58bf   ; lo que falte por copiar se pierde, y al cobrar valdran los pagos de otra carrera
	ei			;58c2   ; y ya pueden
	ret			;58c3
pinta_pagos:
	ld ix,0e234h		;58c4   ; las 28 parejas
	ld a,0dfh		;58c8   ; la marca de los pagos de tres cifras
	ld (0e011h),a		;58ca   ; la marca
pinta_pago:
	ld a,(ix+000h)		;58cd
	srl a		;58d0   ; la mitad alta del byte
	srl a		;58d2
	srl a		;58d4
	srl a		;58d6
	ld c,a			;58d8   ; el primer caballo
	dec a			;58d9
	add a,a			;58da
	ld e,a			;58db
	ld d,000h		;58dc   ; a 16 bits, para sumarlo
	ld hl,05512h		;58de   ; donde va su grupo
	add hl,de			;58e1
	ld e,(hl)			;58e2
	inc hl			;58e3
	ld d,(hl)			;58e4
	ld a,(ix+000h)		;58e5
	and 00fh		;58e8
	sub c			;58ea   ; la fila, segun el segundo
	dec a			;58eb
	add a,d			;58ec
	ld d,a			;58ed
	inc e			;58ee
	inc e			;58ef
	ld a,(ix+001h)		;58f0   ; cien o mas: no cabe
	or a			;58f3
	jr z,pago_de_dos_cifras		;58f4
	inc e			;58f6
	ld hl,0e011h		;58f7   ; y sale la marca en lugar del numero
	ld bc,00001h		;58fa   ; un caracter
	call pinta		;58fd   ; a la pantalla
	jr pago_siguiente		;5900
pago_de_dos_cifras:
	ld a,(ix+002h)		;5902
	or a			;5905
	jr z,pago_siguiente		;5906   ; cero: no corre
	push ix		;5908
	pop hl			;590a
	inc hl			;590b
	inc hl			;590c
	ld b,000h		;590d   ; sin ceros delante
	ld c,002h		;590f   ; 2 cifras
	call pinta_numero		;5911   ; a la pantalla, como numero
pago_siguiente:
	ld a,001h		;5914   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5916   ; mientras, trabajan las otras
	ld a,(ix+000h)		;5919
	cp 078h		;591c   ; la 7-8
	ret z			;591e
	ld de,00003h		;591f   ; tres bytes cada uno
	add ix,de		;5922
	jr pinta_pago		;5924
pinta_pronosticos:		; Ordena los caballos por su puntuacion y pone las cinco marcas del pronostico
	ld hl,0e224h		;5926   ; la puntuacion de cada caballo
	ld de,0e288h		;5929   ; numero y puntuacion, tres bytes
	ld b,000h		;592c
copia_puntuacion:
	ld a,b			;592e
	ld (de),a			;592f
	inc de			;5930
	ld a,(hl)			;5931
	ld (de),a			;5932
	inc hl			;5933
	inc de			;5934
	ld a,(hl)			;5935
	ld (de),a			;5936
	inc hl			;5937
	inc de			;5938
	inc b			;5939
	ld a,b			;593a
	cp 008h		;593b
	jr nz,copia_puntuacion		;593d
ordena_pronosticos:
	ld ix,0e288h		;593f   ; copia para ordenar los pronosticos
	ld b,000h		;5943
	ld a,(0e007h)		;5945   ; cuantos corren, "5" a "8"
	and 00fh		;5948   ; de caracter a numero
	dec a			;594a
	ld c,a			;594b   ; menos el ultimo
compara_pronosticos:
	ld a,(ix+001h)		;594c   ; cifras altas
	cp (ix+004h)		;594f   ; cifras altas del siguiente
	jr z,compara_unidades		;5952
	jr nc,pronostico_siguiente		;5954
	jr cambia_pronosticos		;5956
compara_unidades:
	ld a,(ix+002h)		;5958   ; cifras bajas
	cp (ix+005h)		;595b   ; cifras bajas del siguiente
	jr nc,pronostico_siguiente		;595e
cambia_pronosticos:
	push bc			;5960
	push ix		;5961
	pop hl			;5963
	ld de,0e2a0h		;5964   ; sitio para el cambio
	ld bc,00006h		;5967   ; 6 bytes
	ldir		;596a   ; lo copia
	push ix		;596c
	pop de			;596e
	ld hl,0e2a3h		;596f
	ld bc,00003h		;5972   ; 3 bytes
	ldir		;5975   ; lo copia
	ld hl,0e2a0h		;5977   ; sitio para el cambio
	ld bc,00003h		;597a   ; 3 bytes
	ldir		;597d   ; lo copia
	pop bc			;597f
	ld b,001h		;5980   ; hubo cambio
pronostico_siguiente:
	ld de,00003h		;5982   ; tres bytes cada uno
	add ix,de		;5985
	dec c			;5987
	jr nz,compara_pronosticos		;5988   ; hasta acabar
	ld a,b			;598a
	or a			;598b
	jr nz,ordena_pronosticos		;598c
	ld b,0f6h		;598e   ; doble circulo, circulo, triangulo y triangulo lleno
	ld c,004h		;5990
	ld hl,0e288h		;5992   ; copia para ordenar los pronosticos
pinta_marca:
	ld de,00303h		;5995   ; fila 3, columna 3
	ld a,(hl)			;5998
	push hl			;5999
	push bc			;599a
	ld hl,0e00ah		;599b   ; la marca que toca
	add a,d			;599e
	ld d,a			;599f
	ld (hl),b			;59a0
	ld bc,00001h		;59a1   ; un caracter
	call pinta		;59a4   ; a la pantalla
	pop bc			;59a7
	pop hl			;59a8
	inc hl			;59a9
	inc hl			;59aa
	inc hl			;59ab
	inc b			;59ac
	dec c			;59ad
	jr nz,pinta_marca		;59ae   ; hasta acabar
	ld a,(hl)			;59b0   ; el quinto lleva un aspa
	ld hl,0e00ah		;59b1   ; la marca que toca
	ld de,00303h		;59b4
	add a,d			;59b7
	ld d,a			;59b8
	inc b			;59b9
	inc b			;59ba
	inc b			;59bb
	inc b			;59bc
	ld (hl),b			;59bd
	ld bc,00001h		;59be   ; un caracter
	call pinta		;59c1   ; a la pantalla
	ret			;59c4
sortea_forma:		; La forma del dia de cada caballo, de 0 a 3. No se ve en ningun sitio
	ld hl,0e20ch		;59c5   ; los que corren
	ld b,008h		;59c8
forma_de_un_caballo:
	ld a,(hl)			;59ca
	or a			;59cb
	ret z			;59cc
	inc hl			;59cd
	ld e,(hl)			;59ce
	inc hl			;59cf
	ld d,(hl)			;59d0
	inc hl			;59d1
	push hl			;59d2
	ex de,hl			;59d3
	ld de,00003h		;59d4   ; tres bytes cada uno
	add hl,de			;59d7
	ld a,(0e31ch)		;59d8   ; el azar
	call azar		;59db   ; prepara el siguiente: se usa el de antes
	sla a		;59de
	sla a		;59e0
	sla a		;59e2
	and 018h		;59e4
	ld c,a			;59e6   ; los bits 4 y 3 de su cuarto byte
	ld a,(hl)			;59e7
	and 0e7h		;59e8
	or c			;59ea
	ld (hl),a			;59eb
	pop hl			;59ec
	dec b			;59ed
	jr nz,forma_de_un_caballo		;59ee
	ret			;59f0
borra_apuestas_vistas:		; Limpia las cuatro columnas de apuestas
	ld a,007h		;59f1   ; siete filas
	ld d,00eh		;59f3
borra_fila_apuestas:
	ld e,006h		;59f5
	ld hl,05a27h		;59f7
	ld bc,00003h		;59fa   ; 3 caracteres
	call pinta		;59fd   ; a la pantalla
	call siete_columnas_mas		;5a00   ; la columna de al lado
	call pinta		;5a03   ; a la pantalla
	call siete_columnas_mas		;5a06   ; la columna de al lado
	call pinta		;5a09   ; a la pantalla
	call siete_columnas_mas		;5a0c   ; la columna de al lado
	call pinta		;5a0f   ; a la pantalla
	push af			;5a12
	ld a,001h		;5a13   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5a15   ; mientras, trabajan las otras
	pop af			;5a18
	inc d			;5a19
	dec a			;5a1a
	jr nz,borra_fila_apuestas		;5a1b
	ret			;5a1d
siete_columnas_mas:
	push bc			;5a1e
	ex de,hl			;5a1f
	ld bc,00007h		;5a20
	add hl,bc			;5a23
	ex de,hl			;5a24
	pop bc			;5a25
	ret			;5a26

; ----------------------------------------------------------------------
; DATOS t_blancos: Cuatro espacios: se usan tres
;   0x5a27..0x5a2b  (4 bytes)
DATA_t_blancos:
	defb 0dah,0dah,0dah,0dah	; 5a27

; ======================================================================
; CODIGO 0x5a2b..0x5df6  (971 bytes)
; ======================================================================


pinta_jugador:		; Nombre y dinero del jugador 0xE00A (desde 0)
	ld a,(0e00ah)		;5a2b   ; el jugador
	ld hl,0e01ch		;5a2e   ; las fichas de los ocho jugadores
	ld de,0000eh		;5a31   ; 14 bytes por ficha
busca_jugador:
	or a			;5a34
	jr z,pinta_jugador_ya		;5a35
	add hl,de			;5a37
	dec a			;5a38
	jr busca_jugador		;5a39
pinta_jugador_ya:
	ld de,01602h		;5a3b   ; fila 22, columna 2
	ld bc,00008h		;5a3e   ; 8 caracteres
	call pinta		;5a41   ; a la pantalla
	add hl,bc			;5a44
	inc hl			;5a45
	ld de,0160fh		;5a46   ; columna 15
	ld b,000h		;5a49   ; sin ceros delante
	ld c,008h		;5a4b   ; las ocho cifras de abajo; las dos de arriba no se pintan
	call pinta_numero		;5a4d   ; a la pantalla, como numero
	dec hl			;5a50
	ld de,0e00bh		;5a51   ; su dinero
	ld bc,00005h		;5a54   ; una copia, para ir restando
	ldir		;5a57   ; lo copia
	ret			;5a59
salta_de_grupo:		; Al salirse por abajo o por arriba de un grupo de parejas, lleva el cursor al que toca. A = 0 si la pareja se puede apostar
	xor a			;5a5a
	ld (0e002h),a		;5a5b   ; 0 parado, 1 en marcha, 2 fijo
	ld a,(0e010h)		;5a5e   ; la pareja bajo el cursor
	ld b,a			;5a61
	and 00fh		;5a62
	ld c,a			;5a64
	srl b		;5a65
	srl b		;5a67
	srl b		;5a69
	srl b		;5a6b
	cp 009h		;5a6d   ; se paso del 8
	jp nz,hacia_arriba		;5a6f
	ld a,b			;5a72
	cp 001h		;5a73
	jr z,del_18		;5a75
	cp 002h		;5a77
	jr z,del_28		;5a79
	cp 003h		;5a7b
	jr z,del_38		;5a7d
	cp 004h		;5a7f
	jr z,del_48		;5a81
	cp 005h		;5a83
	jr z,del_58		;5a85
	cp 006h		;5a87
	jr z,del_68		;5a89
	ld a,034h		;5a8b   ; del 7-8 al 3-4
	ld hl,00e14h		;5a8d
	ld de,0b06fh		;5a90
	jr pon_cursor		;5a93   ; lo pone ahi
del_18:
	ld a,023h		;5a95   ; del 1-8 al 2-3
	ld hl,00e0dh		;5a97
	ld de,0786fh		;5a9a
	jr pon_cursor		;5a9d   ; lo pone ahi
del_28:
	ld a,078h		;5a9f   ; del 2-8 al 7-8
	ld hl,0140dh		;5aa1
	ld de,0789fh		;5aa4
	jr pon_cursor		;5aa7   ; lo pone ahi
del_38:
	ld a,067h		;5aa9   ; del 3-8 al 6-7
	ld hl,01314h		;5aab
	ld de,0b097h		;5aae
	jr pon_cursor		;5ab1   ; lo pone ahi
del_48:
	ld a,056h		;5ab3   ; del 4-8 al 5-6
	ld hl,0121bh		;5ab5
	ld de,0e88fh		;5ab8
	jr pon_cursor		;5abb   ; lo pone ahi
del_58:
	ld a,001h		;5abd   ; del 5-8 a la C
	ld hl,0151dh		;5abf
	ld de,0e8a7h		;5ac2
	jr pon_cursor		;5ac5   ; lo pone ahi
del_68:
	ld a,045h		;5ac7   ; del 6-8 al 4-5
	ld hl,00e1bh		;5ac9
	ld de,0e86fh		;5acc
pon_cursor:
	ld (0e010h),a		;5acf   ; la pareja bajo el cursor
	xor a			;5ad2
	ld (0e013h),a		;5ad3   ; otra vez en las unidades
	ld (0e011h),hl		;5ad6   ; donde se escribe la apuesta
	ld (0e2feh),de		;5ad9   ; Y, X del sprite
mira_si_corren:
	ld a,(0e010h)		;5add   ; la pareja bajo el cursor
	and 00fh		;5ae0
	ld b,a			;5ae2
	ld a,(0e007h)		;5ae3   ; cuantos corren, "5" a "8"
	and 00fh		;5ae6   ; de caracter a numero
	cp b			;5ae8   ; el segundo caballo no corre
	jr c,no_corren		;5ae9   ; esa pareja no se puede
	ld a,(0e010h)		;5aeb   ; la pareja bajo el cursor
	srl a		;5aee   ; la mitad alta del byte
	srl a		;5af0
	srl a		;5af2
	srl a		;5af4
	ld c,a			;5af6
	ld a,(0e007h)		;5af7   ; cuantos corren, "5" a "8"
	and 00fh		;5afa   ; de caracter a numero
	cp c			;5afc   ; ni el primero
	jr c,no_corren		;5afd   ; esa pareja no se puede
	xor a			;5aff
	ret			;5b00
no_corren:
	ld a,001h		;5b01
	ret			;5b03
hacia_arriba:
	ld a,(0e010h)		;5b04   ; la pareja bajo el cursor
	cp 011h		;5b07   ; por encima del 1-2: a la E
	jr z,a_la_e		;5b09
	cp 000h		;5b0b   ; por encima de la C: al 5-8
	jr z,al_58		;5b0d
	cp 003h		;5b0f   ; por debajo de la E: al 1-2
	jr z,al_12		;5b11
	cp 022h		;5b13   ; del 2-3 al 1-8
	jr z,al_18		;5b15
	cp 033h		;5b17   ; del 3-4 al 7-8
	jr z,al_78		;5b19
	cp 044h		;5b1b   ; del 4-5 al 6-8
	jr z,al_68		;5b1d
	cp 055h		;5b1f   ; del 5-6 al 4-8
	jr z,al_48		;5b21
	cp 066h		;5b23   ; del 6-7 al 3-8
	jr z,al_38		;5b25
	cp 077h		;5b27   ; del 7-8 al 2-8
	jr z,al_28		;5b29
	jr mueve_cursor		;5b2b
sin_uso_1:		; Detras de un salto y sin nadie que venga: no se ejecuta nunca
	ld (0e010h),a		;5b2d   ; la pareja bajo el cursor
mueve_cursor:
	dec d			;5b30   ; arriba o abajo
	jr z,mueve_cursor_abajo		;5b31
	ld a,(0e2feh)		;5b33   ; Y del cursor
	sub 008h		;5b36
	jr pon_y_cursor		;5b38
mueve_cursor_abajo:
	ld a,(0e2feh)		;5b3a   ; Y del cursor
	add a,008h		;5b3d
pon_y_cursor:
	ld (0e2feh),a		;5b3f   ; Y del cursor
	jr mira_si_corren		;5b42
a_la_e:
	ld a,002h		;5b44
	ld hl,0161dh		;5b46
	ld de,0e8afh		;5b49
	jp pon_cursor		;5b4c   ; lo pone ahi
al_58:
	ld a,058h		;5b4f
	ld hl,0141bh		;5b51
	ld de,0e89fh		;5b54
	jp pon_cursor		;5b57   ; lo pone ahi
al_12:
	ld a,012h		;5b5a
	ld hl,00e06h		;5b5c
	ld de,0406fh		;5b5f
	jp pon_cursor		;5b62   ; lo pone ahi
al_18:
	ld a,018h		;5b65
	ld hl,01406h		;5b67
	ld de,0409fh		;5b6a
	jp pon_cursor		;5b6d   ; lo pone ahi
al_78:
	ld a,078h		;5b70
	ld hl,0140dh		;5b72
	ld de,0789fh		;5b75
	jp pon_cursor		;5b78   ; lo pone ahi
al_68:
	ld a,068h		;5b7b
	ld hl,01414h		;5b7d
	ld de,0b09fh		;5b80
	jp pon_cursor		;5b83   ; lo pone ahi
al_48:
	ld a,048h		;5b86
	ld hl,0111bh		;5b88
	ld de,0e887h		;5b8b
	jp pon_cursor		;5b8e   ; lo pone ahi
al_38:
	ld a,038h		;5b91
	ld hl,01214h		;5b93
	ld de,0b08fh		;5b96
	jp pon_cursor		;5b99   ; lo pone ahi
al_28:
	ld a,028h		;5b9c
	ld hl,0130dh		;5b9e
	ld de,07897h		;5ba1
	jp pon_cursor		;5ba4   ; lo pone ahi

; ----------------------------------------------------------------------
; ===== TAREA 1: LA CARRERA =====
; ----------------------------------------------------------------------
tarea_carrera:		; Los caballos entran en los cajones, corren, y se paga
	ld a,(0e000h)		;5ba7   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	cp 002h		;5baa   ; solo en la fase 2
	jr z,carrera		;5bac
	call acaba_tarea		;5bae   ; fuera hasta la interrupcion siguiente
carrera:
	ld a,001h		;5bb1   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5bb3   ; mientras, trabajan las otras
	call borra_pantalla		;5bb6   ; en blanco
	ld c,007h		;5bb9   ; borde azul claro
	ld b,0f5h		;5bbb
	call 00047h		;5bbd   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,001h		;5bc0   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5bc2   ; mientras, trabajan las otras
	call pinta_encabezado		;5bc5   ; el encabezado, como en las apuestas
	ld a,001h		;5bc8   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5bca   ; mientras, trabajan las otras
	call pinta_carrera_arriba		;5bcd   ; el tiempo, los puestos, el paisaje y quien ha apostado que
	ld a,001h		;5bd0   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5bd2   ; mientras, trabajan las otras
	call pinta_pista		;5bd5   ; la pista y los cajones
	ld hl,07072h		;5bd8   ; los dieciseis sprites, dos por caballo
	ld de,0e2beh		;5bdb   ; los dieciseis sprites
	ld bc,00040h		;5bde   ; 64 bytes
	ldir		;5be1   ; lo copia
	ld a,(0e007h)		;5be3   ; cuantos corren, "5" a "8"
	and 00fh		;5be6   ; de caracter a numero
	ld b,a			;5be8
	push bc			;5be9
	ld a,008h		;5bea
	sub b			;5bec   ; de los ocho, los que no corren
	ld hl,0e2beh		;5bed   ; empieza por el octavo
quita_caballo:
	or a			;5bf0
	jr z,colores_de_caballo		;5bf1
	push hl			;5bf3
	pop de			;5bf4
	inc de			;5bf5
	ld bc,00007h		;5bf6   ; sus ocho bytes a cero
	ld (hl),000h		;5bf9
	ldir		;5bfb   ; lo repite hasta el final
	dec a			;5bfd
	jr quita_caballo		;5bfe
colores_de_caballo:
	pop bc			;5c00
pon_color:
	ld a,b			;5c01
	dec a			;5c02
	call sprites_de		;5c03   ; los sprites de ese caballo
	inc hl			;5c06   ; el color del primero
	inc hl			;5c07
	inc hl			;5c08
	push hl			;5c09
	ld hl,06f4ch		;5c0a   ; blanco, negro, rojo, azul, amarillo, verde, naranja y rosa
	ld e,a			;5c0d
	ld d,000h		;5c0e   ; a 16 bits, para sumarlo
	add hl,de			;5c10
	ld a,(hl)			;5c11
	pop hl			;5c12
	ld (hl),a			;5c13
	inc hl			;5c14
	inc hl			;5c15
	inc hl			;5c16
	inc hl			;5c17
	ld (hl),a			;5c18   ; y el del segundo
	dec b			;5c19
	jr nz,pon_color		;5c1a   ; hasta acabar
	ld hl,0e302h		;5c1c   ; reloj, llegada, diferencias y paisaje, a cero
	ld de,0e303h		;5c1f   ; los segundos
	ld bc,00018h		;5c22   ; 24 bytes
	ld (hl),000h		;5c25
	ldir		;5c27   ; lo repite hasta el final
	ld hl,00d19h		;5c29   ; el cartel, saliendo por la columna 25
	ld (0e315h),hl		;5c2c   ; y hay cartel: el de salida
	ld hl,06ebfh		;5c2f   ; las cuatro lineas de paisaje que se moveran
	ld de,0e234h		;5c32   ; las 28 parejas
	ld bc,00020h		;5c35   ; 32 bytes
	ldir		;5c38   ; lo copia
	ld hl,06ee3h		;5c3a
	ld bc,00020h		;5c3d   ; 32 bytes
	ldir		;5c40   ; lo copia
	ld hl,06f07h		;5c42
	ld bc,00020h		;5c45   ; 32 bytes
	ldir		;5c48   ; lo copia
	ld hl,06f2bh		;5c4a
	ld bc,00020h		;5c4d   ; 32 bytes
	ldir		;5c50   ; lo copia
	ld hl,06b50h		;5c52   ; el cartel "SUTAATO"
	ld bc,0000ah		;5c55   ; 10 bytes
	ldir		;5c58   ; lo copia
	ld a,003h		;5c5a   ; la musiquilla de la entrada
	ld (0e42eh),a		;5c5c   ; el sonido que se pide
entran_en_cajones:
	ld a,(0e007h)		;5c5f   ; cuantos corren, "5" a "8"
	and 00fh		;5c62   ; de caracter a numero
	ld b,a			;5c64
entra_un_caballo:
	ld a,b			;5c65
	dec a			;5c66
	call sprites_de		;5c67   ; sus sprites
	inc hl			;5c6a
	dec (hl)			;5c6b   ; dos puntos a la izquierda
	dec (hl)			;5c6c
	ld de,00004h		;5c6d   ; el sprite siguiente
	add hl,de			;5c70   ; el otro sprite
	dec (hl)			;5c71
	dec (hl)			;5c72
	ld a,003h		;5c73   ; 3 interrupciones
	call duerme		;5c75   ; tres interrupciones por caballo
	dec b			;5c78
	jr nz,entra_un_caballo		;5c79
	ld hl,0e2beh		;5c7b   ; los dieciseis, a la VRAM
	ld de,00000h		;5c7e
	ld c,040h		;5c81
	call pon_sprites		;5c83
	ld a,(0e2dfh)		;5c86
	cp 0dch		;5c89   ; hasta X = 0xDC
	jr nz,entran_en_cajones		;5c8b
	ld a,0ffh		;5c8d   ; 255 interrupciones, y 5 mas
	call duerme		;5c8f   ; mientras, trabajan las otras
	ld a,005h		;5c92   ; 5 interrupciones
	call duerme		;5c94   ; mientras, trabajan las otras
	ld a,(0e31ch)		;5c97   ; al azar, que caballo mueve primero
	and 007h		;5c9a   ; de 0 a 7
	ld (0e319h),a		;5c9c   ; el caballo que toca, de 0 a 7
	call azar		;5c9f   ; prepara el siguiente: se usa el de antes
	ld hl,0e00ah		;5ca2   ; en que paso del galope empieza cada uno
	ld b,008h		;5ca5
paso_de_salida:
	ld a,(0e31ch)		;5ca7   ; el azar
	call azar		;5caa   ; prepara el siguiente: se usa el de antes
	and 003h		;5cad   ; de 0 a 3
	cp 003h		;5caf   ; de 0 a 2
	jr nz,guarda_paso		;5cb1
	ld a,001h		;5cb3
guarda_paso:
	ld (hl),a			;5cb5
	inc hl			;5cb6
	dec b			;5cb7
	jr nz,paso_de_salida		;5cb8
	ld a,005h		;5cba   ; la melodia de la salida...
	ld (0e42eh),a		;5cbc   ; el sonido que se pide
	call abre_cajones		;5cbf   ; se abren los cajones
	ld a,004h		;5cc2   ; 4 interrupciones
	call duerme		;5cc4   ; mientras, trabajan las otras
	ld a,004h		;5cc7   ; ...que a las cuatro interrupciones se corta para el galope
	ld (0e42eh),a		;5cc9   ; el sonido que se pide
	ld a,001h		;5ccc   ; en marcha
	ld (0e002h),a		;5cce   ; 0 parado, 1 en marcha, 2 fijo
	jp pinta_carrera		;5cd1

; ----------------------------------------------------------------------
; Cada vuelta mueve los ocho caballos, uno por interrupcion, y luego otra para pintar.
; ----------------------------------------------------------------------
vuelta_de_carrera:
	xor a			;5cd4
	ld (0e012h),a		;5cd5   ; ocho por vuelta
mueve_caballo:
	ld a,(0e007h)		;5cd8   ; cuantos corren, "5" a "8"
	and 00fh		;5cdb   ; este no corre
	ld b,a			;5cdd
	ld a,(0e319h)		;5cde   ; el caballo que toca, de 0 a 7
	cp b			;5ce1
	jp nc,caballo_movido		;5ce2
	call dibujo_de_galope		;5ce5   ; que dibujo le toca
	call decide_avance		;5ce8   ; y cuanto avanza
	ld a,(0e319h)		;5ceb   ; el caballo que toca, de 0 a 7
	call sprites_de		;5cee   ; sus sprites
	ld a,(hl)			;5cf1   ; ya ha acabado
	or a			;5cf2
	jp z,mira_meta		;5cf3
	inc hl			;5cf6
	ld a,(0e013h)		;5cf7   ; el avance; con el bit 3, hacia atras
	ld b,a			;5cfa
	ld a,(hl)			;5cfb
	bit 3,b		;5cfc
	jr z,avanza		;5cfe
	res 3,b		;5d00   ; se queda atras: X aumenta
	add a,b			;5d02
	jr pon_x		;5d03
avanza:
	sub b			;5d05
pon_x:
	ld (hl),a			;5d06
	ld de,00004h		;5d07   ; el sprite siguiente
	add hl,de			;5d0a
	add a,010h		;5d0b   ; el segundo sprite, 16 puntos a la derecha
	ld (hl),a			;5d0d
	inc hl			;5d0e
	ld a,(0e015h)		;5d0f   ; su dibujo
	ld (hl),a			;5d12
	or a			;5d13
	sbc hl,de		;5d14
	ld a,(0e014h)		;5d16   ; y el del primero
	ld (hl),a			;5d19
	inc hl			;5d1a
	ld a,(hl)			;5d1b
	or a			;5d1c   ; color cero: estaba escondido
	jr z,estaba_escondido		;5d1d
	dec hl			;5d1f
	dec hl			;5d20
	ld a,(hl)			;5d21
	cp 0ech		;5d22   ; se sale por la derecha
	jr c,mira_meta		;5d24
	inc hl			;5d26
	inc hl			;5d27
	ld (hl),000h		;5d28   ; transparente
	ld de,00004h		;5d2a   ; el sprite siguiente
esconde_segundo:
	add hl,de			;5d2d
	ld (hl),000h		;5d2e
	jr mira_meta		;5d30
sin_uso_2:		; Detras de un salto y sin nadie que venga: no se ejecuta nunca
	ld de,00006h		;5d32
	jr esconde_segundo		;5d35
estaba_escondido:
	dec hl			;5d37
	dec hl			;5d38
	ld a,(hl)			;5d39
	cp 0e0h		;5d3a   ; ha vuelto a la pantalla?
	jr c,mira_meta		;5d3c
	cp 0ech		;5d3e
	jr nc,mira_meta		;5d40
	inc hl			;5d42
	inc hl			;5d43
	call color_del_caballo		;5d44   ; recupera su color
	ld de,00004h		;5d47   ; el sprite siguiente
	add hl,de			;5d4a
	call color_del_caballo		;5d4b   ; su color
mira_meta:
	call mira_llegada		;5d4e   ; ha llegado?
caballo_movido:
	ld a,(0e319h)		;5d51   ; el caballo que toca, de 0 a 7
	inc a			;5d54
	cp 008h		;5d55   ; despues del octavo, el primero
	jr nz,guarda_turno		;5d57
	xor a			;5d59
guarda_turno:
	ld (0e319h),a		;5d5a   ; el caballo que toca, de 0 a 7
	ld a,001h		;5d5d   ; una interrupcion por caballo
	call duerme		;5d5f   ; mientras, trabajan las otras
	ld a,(0e012h)		;5d62   ; cuantos van en esta vuelta
	inc a			;5d65
	ld (0e012h),a		;5d66   ; cuantos van en esta vuelta
	cp 008h		;5d69   ; los ocho?
	jp nz,mueve_caballo		;5d6b
	ld a,001h		;5d6e   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5d70   ; mientras, trabajan las otras
pinta_carrera:
	ld hl,0e2beh		;5d73   ; los dieciseis sprites
	ld de,00000h		;5d76
	ld c,040h		;5d79
	call pon_sprites		;5d7b
	call pinta_puestos		;5d7e   ; quien va delante
	ld a,(0e007h)		;5d81   ; cuantos corren, "5" a "8"
	and 00fh		;5d84   ; de caracter a numero
	ld c,a			;5d86
	ld de,00008h		;5d87
	xor a			;5d8a
	ld (0e312h),a		;5d8b   ; 1: la pista va al doble
cuenta_acabados:
	ld a,c			;5d8e
	dec a			;5d8f
	call sprites_de		;5d90   ; sus sprites
	ld a,(hl)			;5d93
	or a			;5d94   ; Y cero: ya no esta
	jr nz,mira_si_escapa		;5d95
	inc b			;5d97
mira_si_escapa:
	inc hl			;5d98
	inc hl			;5d99
	inc hl			;5d9a
	ld a,(hl)			;5d9b   ; escondido: no cuenta
	or a			;5d9c
	jr z,acabado_siguiente		;5d9d
	dec hl			;5d9f
	dec hl			;5da0
	ld a,(hl)			;5da1
	cp 048h		;5da2   ; ha pasado de X = 0x48, demasiado a la izquierda
	jr nc,acabado_siguiente		;5da4
	ld a,001h		;5da6   ; la pista, el doble de rapida
	ld (0e312h),a		;5da8   ; 1: la pista va al doble
acabado_siguiente:
	dec c			;5dab
	jr nz,cuenta_acabados		;5dac
	ld a,(0e007h)		;5dae   ; cuantos corren, "5" a "8"
	and 00fh		;5db1   ; de caracter a numero
	cp b			;5db3   ; falta alguno por llegar
	jp nz,vuelta_de_carrera		;5db4
	ld a,00fh		;5db7   ; silencio
	ld (0e42eh),a		;5db9   ; el sonido que se pide
	ld a,(0e30dh)		;5dbc   ; alguna llegada por una nariz?
	bit 7,a		;5dbf
	jr z,llegada_oficial		;5dc1   ; no
	ld b,005h		;5dc3   ; cinco parpadeos
foto:
	push bc			;5dc5
	ld hl,05df6h		;5dc6   ; "SHASHIN": foto
	call pinta_lista		;5dc9   ; los textos
	ld a,030h		;5dcc   ; 48 interrupciones
	call duerme		;5dce   ; mientras, trabajan las otras
	ld hl,05e08h		;5dd1   ; y en blanco
	call pinta_lista		;5dd4   ; los textos
	ld a,00fh		;5dd7   ; 15 interrupciones
	call duerme		;5dd9   ; mientras, trabajan las otras
	pop bc			;5ddc
	dec b			;5ddd
	jr nz,foto		;5dde
llegada_oficial:
	call puestos_de_llegada		;5de0   ; los cinco primeros
	ld hl,05dffh		;5de3   ; "KAKUTEI": resultado oficial
	call pinta_lista		;5de6   ; los textos
	ld a,060h		;5de9   ; un segundo y medio
	call duerme		;5deb   ; mientras, trabajan las otras
	ld a,060h		;5dee   ; 96 interrupciones
	call duerme		;5df0   ; mientras, trabajan las otras
	jp resultados		;5df3

; ----------------------------------------------------------------------
; DATOS t_foto: "SHASHIN", foto
;   0x5df6..0x5dff  (9 bytes)
DATA_t_foto:
	defb 00bh,003h,004h,000h	; 5df6
	defb 0a1h,0f1h,0a1h,097h	; 5dfa
	defb 0ffh	; 5dfe

; ----------------------------------------------------------------------
; DATOS t_oficial: "KAKUTEI", oficial
;   0x5dff..0x5e08  (9 bytes)
DATA_t_oficial:
	defb 00bh,003h,004h,000h	; 5dff
	defb 090h,092h,0b3h,081h	; 5e03
	defb 0ffh	; 5e07

; ----------------------------------------------------------------------
; DATOS t_sin_rotulo: Cuatro espacios encima
;   0x5e08..0x5e11  (9 bytes)
DATA_t_sin_rotulo:
	defb 00bh,003h,004h,000h	; 5e08
	defb 0dah,0dah,0dah,0dah	; 5e0c
	defb 0ffh	; 5e10

; ======================================================================
; CODIGO 0x5e11..0x60d4  (707 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LO QUE HA PASADO =====
; ----------------------------------------------------------------------
resultados:
	ld a,001h		;5e11   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5e13   ; mientras, trabajan las otras
	call borra_pantalla		;5e16   ; en blanco
	ld c,007h		;5e19   ; letra blanca sobre verde
	ld b,0fch		;5e1b
	call 00047h		;5e1d   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,001h		;5e20   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5e22   ; mientras, trabajan las otras
	call pinta_encabezado		;5e25   ; arriba, la carrera
	ld hl,06f54h		;5e28   ; los textos
	call pinta_lista		;5e2b   ; los textos
	call pinta_llegada		;5e2e   ; los cinco primeros, el tiempo y las diferencias
	call pareja_ganadora		;5e31   ; la pareja ganadora y lo que paga
	ld a,(0e001h)		;5e34   ; cuantos juegan; 0, demostracion
	or a			;5e37
	jr z,espera_resultados		;5e38   ; en la demostracion no hay a quien pagar
	call paga_a_todos		;5e3a   ; paga a cada jugador
	call pasa_factura		;5e3d   ; y cambia el valor de los caballos
espera_resultados:
	ld a,(0e001h)		;5e40   ; cuantos juegan; 0, demostracion
	or a			;5e43
	jr z,fin_de_demostracion		;5e44
suelta_resultados:
	call mira_mandos		;5e46   ; los mandos, y de paso remueve el azar
	or a			;5e49
	jr nz,suelta_resultados		;5e4a   ; sigue apretado
pulsa_resultados:
	call mira_mandos		;5e4c   ; los mandos, y de paso remueve el azar
	or a			;5e4f
	jr z,pulsa_resultados		;5e50   ; nada todavia
	ld a,006h		;5e52   ; el pitido
	ld (0e42eh),a		;5e54   ; el sonido que se pide
	ld a,(0e006h)		;5e57   ; la carrera siguiente
	inc a			;5e5a
	ld (0e006h),a		;5e5b   ; el numero de carrera, "1" a "8"
	cp 039h		;5e5e   ; pasada la octava...
	jr nz,otra_carrera		;5e60   ; sigue el dia
	ld a,031h		;5e62
	ld (0e006h),a		;5e64   ; el numero de carrera, "1" a "8"
	call cierra_el_dia		;5e67   ; ...se cierra el dia
	ld a,(0e004h)		;5e6a   ; el dia, "1" o "2"
	inc a			;5e6d
	ld (0e004h),a		;5e6e   ; el dia, "1" o "2"
	cp 033h		;5e71   ; pasado el segundo dia, otra reunion
	jr nz,otra_carrera		;5e73   ; sigue el dia
	ld a,031h		;5e75
	ld (0e004h),a		;5e77   ; el dia, "1" o "2"
	ld a,(0e005h)		;5e7a   ; la reunion, "1" a "3"
	inc a			;5e7d
	ld (0e005h),a		;5e7e   ; la reunion, "1" a "3"
	cp 034h		;5e81   ; pasada la tercera, se acabo la temporada
	jp nz,otra_carrera		;5e83   ; sigue el dia
	ld a,031h		;5e86
	ld (0e005h),a		;5e88   ; la reunion, "1" a "3"
	jp clasificacion_final		;5e8b
otra_carrera:
	ld a,001h		;5e8e   ; a las apuestas
	ld (0e000h),a		;5e90   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	call acaba_tarea		;5e93   ; fuera hasta la interrupcion siguiente
fin_de_demostracion:
	ld a,0ffh		;5e96   ; cuatro segundos
	call duerme		;5e98   ; mientras, trabajan las otras
	call monta_titulo		;5e9b   ; los dibujos del titulo
	ld hl,0e000h		;5e9e   ; y todo a cero, el azar incluido
	ld de,0e001h		;5ea1   ; cuantos juegan; 0, demostracion
	ld bc,0031fh		;5ea4   ; 0xE000 a 0xE31F
	ld (hl),000h		;5ea7
	ldir		;5ea9   ; lo repite hasta el final
	call acaba_tarea		;5eab   ; fuera hasta la interrupcion siguiente
clasificacion_final:		; El dinero con el que acaba cada uno, sin ordenar
	ld a,001h		;5eae   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5eb0   ; mientras, trabajan las otras
	call borra_pantalla		;5eb3   ; en blanco
	ld c,007h		;5eb6
	ld b,0f0h		;5eb8   ; letra blanca sobre fondo transparente
	call 00047h		;5eba   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,001h		;5ebd   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5ebf   ; mientras, trabajan las otras
	ld hl,0701dh		;5ec2   ; "GEEMU OOBAA" y quien lo firma
	call pinta_lista		;5ec5   ; los textos
	ld de,00907h		;5ec8   ; fila 9, columna 7
	ld hl,0e01ch		;5ecb   ; las fichas de los ocho jugadores
	ld a,(0e001h)		;5ece   ; cuantos juegan; 0, demostracion
	and 00fh		;5ed1   ; cuantos juegan
	ld (0e00ah),a		;5ed3   ; cuantos quedan por pintar
pinta_total:
	ld bc,00008h		;5ed6   ; 8 caracteres
	call pinta		;5ed9   ; a la pantalla
	add hl,bc			;5edc
	ld a,e			;5edd
	add a,c			;5ede
	ld e,a			;5edf
	ld b,000h		;5ee0   ; sin ceros delante
	ld c,00ah		;5ee2   ; las diez cifras, aqui si
	call pinta_numero		;5ee4   ; a la pantalla, como numero
	ld a,e			;5ee7
	add a,c			;5ee8
	ld e,a			;5ee9
	push hl			;5eea
	ld hl,06ffch		;5eeb   ; el signo del yen
	ld bc,00001h		;5eee   ; un caracter
	call pinta		;5ef1   ; a la pantalla
	pop hl			;5ef4
	ld bc,00006h		;5ef5
	add hl,bc			;5ef8
	inc d			;5ef9
	ld e,007h		;5efa   ; la fila siguiente
	ld a,(0e00ah)		;5efc   ; cuantos quedan por pintar
	dec a			;5eff
	ld (0e00ah),a		;5f00   ; cuantos quedan por pintar
	jr nz,pinta_total		;5f03
	ld a,060h		;5f05   ; un segundo y medio
	call duerme		;5f07   ; mientras, trabajan las otras
suelta_final:
	call mira_mandos		;5f0a   ; los mandos, y de paso remueve el azar
	or a			;5f0d
	jr nz,suelta_final		;5f0e   ; sigue apretado
pulsa_final:
	call mira_mandos		;5f10   ; los mandos, y de paso remueve el azar
	or a			;5f13
	jr z,pulsa_final		;5f14   ; nada todavia
	ld a,006h		;5f16
	ld (0e42eh),a		;5f18   ; el sonido que se pide
	jp temporada_nueva		;5f1b   ; otra temporada, con los mismos nombres

; ----------------------------------------------------------------------
; ===== LA PANTALLA DE LA CARRERA =====
; ----------------------------------------------------------------------
pinta_carrera_arriba:		; El tiempo, los puestos, el paisaje y, encima, lo que ha apostado cada jugador
	ld hl,06d7ah		;5f1e
	call pinta_lista		;5f21   ; los textos
	ld hl,0e01ch		;5f24   ; las fichas de los ocho jugadores
	ld de,00502h		;5f27   ; fila 5, columna 2
	ld a,(0e001h)		;5f2a   ; cuantos juegan; 0, demostracion
pinta_apostante:
	or a			;5f2d
	jr z,pinta_apuestas_de_todos		;5f2e
	push hl			;5f30
	pop ix		;5f31
	bit 0,(ix+00dh)		;5f33   ; no ha apostado
	jr z,apostante_siguiente		;5f37
	ld bc,00008h		;5f39   ; 8 caracteres
	call pinta		;5f3c   ; a la pantalla
	inc d			;5f3f
	ld e,002h		;5f40
apostante_siguiente:
	ld bc,0000eh		;5f42   ; 14 bytes por ficha
	add hl,bc			;5f45
	dec a			;5f46
	jr pinta_apostante		;5f47
pinta_apuestas_de_todos:
	ld a,(0e001h)		;5f49   ; cuantos juegan; 0, demostracion
pinta_apuestas_de_uno:
	or a			;5f4c
	jr z,pinta_paisaje		;5f4d
	call lee_y_ordena_apuestas		;5f4f
	push af			;5f52
	ld a,001h		;5f53   ; una interrupcion de descanso: deja sitio a las otras tareas
	call duerme		;5f55   ; mientras, trabajan las otras
	pop af			;5f58
	call pinta_parejas_apostadas		;5f59
	dec a			;5f5c
	jr pinta_apuestas_de_uno		;5f5d
pinta_paisaje:
	ld ix,0e01ch		;5f5f   ; las fichas de los ocho jugadores
	ld de,0000eh		;5f63
	ld hl,06d9ah		;5f66   ; el cielo, el monte y las gradas
	ld bc,00024h		;5f69   ; 36 bytes por fila
	ld a,(0e001h)		;5f6c   ; cuantos juegan; 0, demostracion
quita_fila:
	or a			;5f6f
	jr z,pinta_paisaje_ya		;5f70
	bit 0,(ix+00dh)		;5f72
	jr z,quita_fila_siguiente		;5f76
	res 0,(ix+00dh)		;5f78   ; y borra la marca de haber apostado
	add hl,bc			;5f7c   ; cada jugador que ha apostado se come una fila de paisaje
quita_fila_siguiente:
	add ix,de		;5f7d
	dec a			;5f7f
	jr quita_fila		;5f80
pinta_paisaje_ya:
	call pinta_lista		;5f82   ; los textos
	ret			;5f85
lee_y_ordena_apuestas:		; Las apuestas del jugador A, de mas a menos
	push af			;5f86
	ld hl,07c00h		;5f87   ; la VRAM donde se guardaron
	ld bc,00080h		;5f8a
suma_128:
	dec a			;5f8d
	jr z,lee_apuestas		;5f8e
	add hl,bc			;5f90
	jr suma_128		;5f91
lee_apuestas:
	di			;5f93   ; que ninguna otra tarea toque la VRAM a la vez
	ld de,0e234h		;5f94   ; las 28 parejas
	ld bc,00054h		;5f97
	call 00059h		;5f9a   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ei			;5f9d   ; y ya pueden
ordena_apuestas:
	ld ix,0e234h		;5f9e   ; las 28 parejas
	ld b,000h		;5fa2
	ld c,01bh		;5fa4   ; 27 comparaciones
compara_apuestas:
	ld d,(ix+004h)		;5fa6   ; cifras altas del siguiente
	ld e,(ix+005h)		;5fa9   ; cifras bajas del siguiente
	ld a,(ix+001h)		;5fac   ; cifras altas
	cp d			;5faf
	jr z,compara_bajo		;5fb0
	jr nc,apuesta_siguiente		;5fb2
	jr cambia_apuestas		;5fb4
compara_bajo:
	ld a,(ix+002h)		;5fb6   ; cifras bajas
	cp e			;5fb9
	jr z,apuesta_siguiente		;5fba
	jr nc,apuesta_siguiente		;5fbc
cambia_apuestas:
	ld a,(ix+001h)		;5fbe   ; cifras altas
	ld (ix+004h),a		;5fc1   ; cifras altas del siguiente
	ld (ix+001h),d		;5fc4   ; cifras altas
	ld a,(ix+002h)		;5fc7   ; cifras bajas
	ld (ix+005h),a		;5fca   ; cifras bajas del siguiente
	ld (ix+002h),e		;5fcd   ; cifras bajas
	ld d,(ix+003h)		;5fd0   ; el siguiente
	ld a,(ix+000h)		;5fd3   ; la pareja
	ld (ix+003h),a		;5fd6   ; el siguiente
	ld (ix+000h),d		;5fd9   ; la pareja
	ld b,001h		;5fdc   ; hubo cambio
apuesta_siguiente:
	inc ix		;5fde
	inc ix		;5fe0
	inc ix		;5fe2
	dec c			;5fe4
	jr nz,compara_apuestas		;5fe5   ; hasta acabar
	ld a,b			;5fe7
	or a			;5fe8
	jr nz,ordena_apuestas		;5fe9
	pop af			;5feb
	ret			;5fec
pinta_parejas_apostadas:		; Hasta diez parejas del jugador A, sin decir cuanto
	push af			;5fed
	ld hl,0e029h		;5fee   ; si apostaron los de antes, que ocupan fila
	ld bc,0000eh		;5ff1   ; 14 bytes por ficha
	ld ix,0e234h		;5ff4   ; las 28 parejas
	ld de,0040ah		;5ff8   ; fila 4, columna 10
cuenta_filas:
	bit 0,(hl)		;5ffb
	jr z,cuenta_filas_siguiente		;5ffd
	inc d			;5fff
cuenta_filas_siguiente:
	add hl,bc			;6000
	dec a			;6001
	jr nz,cuenta_filas		;6002
	ld hl,0e01ah		;6004   ; el primer caballo de la pareja
	ld b,00ah		;6007   ; diez como mucho
pinta_pareja_apostada:
	ld a,(ix+001h)		;6009   ; cifras altas
	ld c,a			;600c
	ld a,(ix+002h)		;600d   ; cifras bajas
	or c			;6010   ; sin apuesta: no hay mas
	jr nz,pareja_a_caracteres		;6011
	pop af			;6013
	ret			;6014
pareja_a_caracteres:
	ld a,(ix+000h)		;6015   ; la pareja
	srl a		;6018   ; la mitad alta del byte
	srl a		;601a
	srl a		;601c
	srl a		;601e
	ld c,a			;6020
	ld a,08ch		;6021   ; el "1"
suma_primero:
	dec c			;6023
	jr z,pon_primero		;6024
	add a,010h		;6026
	jr suma_primero		;6028
pon_primero:
	ld (0e01ah),a		;602a   ; el primer caballo de la pareja
	ld a,(ix+000h)		;602d   ; la pareja
	and 00fh		;6030
	ld c,a			;6032
	ld a,09dh		;6033   ; el "-2"
	dec c			;6035
suma_segundo:
	dec c			;6036
	jr z,pon_segundo		;6037
	add a,010h		;6039
	jr suma_segundo		;603b
pon_segundo:
	ld (0e01bh),a		;603d   ; el segundo
	push bc			;6040
	ld bc,00002h		;6041   ; 2 caracteres
	call pinta		;6044   ; a la pantalla
	pop bc			;6047
	inc ix		;6048
	inc ix		;604a
	inc ix		;604c
	inc e			;604e
	inc e			;604f
	dec b			;6050
	jr nz,pinta_pareja_apostada		;6051   ; hasta acabar
	pop af			;6053
	ret			;6054
pinta_pista:		; Las siete filas de pista, la valla y los cajones
	ld hl,0e234h		;6055   ; las 28 parejas
	ld de,0e235h		;6058
	ld bc,0001fh		;605b   ; 31 bytes
	ld (hl),068h		;605e   ; el cesped claro
	ldir		;6060   ; lo repite hasta el final
	ld hl,0e254h		;6062
	ld de,0e255h		;6065
	ld bc,0001fh		;6068   ; 31 bytes
	ld (hl),069h		;606b   ; y el oscuro
	ldir		;606d   ; lo repite hasta el final
	ld hl,0e234h		;606f   ; las 28 parejas
	ld de,00f00h		;6072   ; fila 15
	ld bc,00020h		;6075   ; 32 caracteres
	call pinta		;6078   ; a la pantalla
	ld de,01100h		;607b   ; fila 17, columna 0
	call pinta		;607e   ; a la pantalla
	ld de,01300h		;6081   ; fila 19, columna 0
	call pinta		;6084   ; a la pantalla
	ld de,01500h		;6087   ; fila 21, columna 0
	call pinta		;608a   ; a la pantalla
	ld hl,0e254h		;608d
	ld de,01000h		;6090   ; fila 16, columna 0
	call pinta		;6093   ; a la pantalla
	ld de,01200h		;6096   ; fila 18, columna 0
	call pinta		;6099   ; a la pantalla
	ld de,01400h		;609c   ; fila 20, columna 0
	call pinta		;609f   ; a la pantalla
	ld de,00f1bh		;60a2   ; los cajones, en la columna 27
	call pinta_raya		;60a5
	ld hl,06ebbh		;60a8   ; las cuatro filas que se moveran, a la memoria
	ld de,0e234h		;60ab   ; las 28 parejas
	ld bc,00089h		;60ae   ; 137 bytes
	ldir		;60b1   ; lo copia
	ld hl,06ebbh		;60b3
	call pinta_lista		;60b6   ; los textos
	ret			;60b9
pinta_meta:		; La raya de meta, en la columna 2
	ld de,00f02h		;60ba
pinta_raya:
	ld a,000h		;60bd
	ld bc,00001h		;60bf   ; un caracter
pinta_raya_fila:
	ld hl,060d4h		;60c2
	bit 0,a		;60c5
	jr z,pinta_raya_ya		;60c7
	inc hl			;60c9
pinta_raya_ya:
	call pinta		;60ca   ; a la pantalla
	inc d			;60cd
	inc a			;60ce
	cp 007h		;60cf   ; siete filas
	jr nz,pinta_raya_fila		;60d1
	ret			;60d3

; ----------------------------------------------------------------------
; DATOS r_raya: Los dos caracteres de la raya, uno por fila de cesped
;   0x60d4..0x60d6  (2 bytes)
DATA_r_raya:
	defb 06ah,06bh	; 60d4

; ======================================================================
; CODIGO 0x60d6..0x60f0  (26 bytes)
; ======================================================================


abre_cajones:		; Cesped donde estaban los cajones
	ld a,000h		;60d6
	ld bc,00001h		;60d8   ; un caracter
	ld de,00f1bh		;60db   ; fila 15, columna 27
abre_cajon:
	ld hl,060f0h		;60de
	bit 0,a		;60e1
	jr z,abre_cajon_ya		;60e3
	inc hl			;60e5
abre_cajon_ya:
	call pinta		;60e6   ; a la pantalla
	inc d			;60e9
	inc a			;60ea
	cp 007h		;60eb
	jr nz,abre_cajon		;60ed
	ret			;60ef

; ----------------------------------------------------------------------
; DATOS r_cesped: Los dos caracteres del cesped
;   0x60f0..0x60f2  (2 bytes)
DATA_r_cesped:
	defb 068h,069h	; 60f0

; ======================================================================
; CODIGO 0x60f2..0x631e  (556 bytes)
; ======================================================================


inscrito_de:		; HL = la ficha de inscrito del caballo A
	push af			;60f2
	push de			;60f3
	ld hl,0e20ch		;60f4   ; los que corren
	ld de,00003h		;60f7   ; tres bytes cada uno
inscrito_de_mas:
	or a			;60fa
	jr z,inscrito_de_fin		;60fb
	add hl,de			;60fd
	dec a			;60fe
	jr inscrito_de_mas		;60ff
inscrito_de_fin:
	pop de			;6101
	pop af			;6102
	ret			;6103
sprites_de:		; HL = los sprites del caballo A; el 7 lleva los primeros, asi que tapa a los demas
	push de			;6104
	ld hl,0e2beh		;6105   ; los dieciseis sprites
	ld de,00008h		;6108   ; ocho bytes por caballo
	cp 007h		;610b
	jr z,sprites_de_fin		;610d
	add hl,de			;610f
	cp 006h		;6110
	jr z,sprites_de_fin		;6112
	add hl,de			;6114
	cp 005h		;6115
	jr z,sprites_de_fin		;6117
	add hl,de			;6119
	cp 004h		;611a
	jr z,sprites_de_fin		;611c
	add hl,de			;611e
	cp 003h		;611f
	jr z,sprites_de_fin		;6121
	add hl,de			;6123
	cp 002h		;6124
	jr z,sprites_de_fin		;6126
	add hl,de			;6128
	cp 001h		;6129
	jr z,sprites_de_fin		;612b
	add hl,de			;612d
sprites_de_fin:
	pop de			;612e
	ret			;612f
dibujo_de_galope:		; El dibujo que toca segun el paso, de tres
	ld a,(0e319h)		;6130   ; el caballo que toca, de 0 a 7
	ld hl,0e00ah		;6133   ; el paso de galope de cada uno
	ld e,a			;6136
	ld d,000h		;6137   ; a 16 bits, para sumarlo
	add hl,de			;6139
	ld a,(hl)			;613a
	and 00fh		;613b   ; el paso, de 0 a 2
	ld b,000h		;613d
	or a			;613f
	jr z,guarda_dibujo		;6140
	ld b,008h		;6142   ; el segundo dibujo
	cp 001h		;6144
	jr z,guarda_dibujo		;6146
	ld b,010h		;6148   ; el tercero
guarda_dibujo:
	ld a,b			;614a
	ld (0e014h),a		;614b   ; el dibujo de delante
	inc a			;614e   ; el cuarto trasero va cuatro mas alla
	inc a			;614f
	inc a			;6150
	inc a			;6151
	ld (0e015h),a		;6152   ; el de detras
	ret			;6155
color_del_caballo:		; Devuelve su color a un caballo escondido
	push hl			;6156
	ld hl,06f4ch		;6157
	ld a,(0e319h)		;615a   ; el caballo que toca, de 0 a 7
	ld e,a			;615d
	ld d,000h		;615e   ; a 16 bits, para sumarlo
	add hl,de			;6160
	ld a,(hl)			;6161
	pop hl			;6162
	ld (hl),a			;6163
	ret			;6164

; ----------------------------------------------------------------------
; ===== CUANTO AVANZA UN CABALLO =====
; Aqui se decide la carrera. En cada vuelta cada caballo saca un numero de 0 a 255: si es menor que su probabilidad, avanza deprisa; si no, despacio. La probabilidad es la de su fuerza, mas tres veces la forma del dia, mas el remate si en ese momento esta en su terreno.
; ----------------------------------------------------------------------
decide_avance:		; Deja en 0xE013 los puntos que avanza el caballo 0xE319
	ld a,(0e319h)		;6165   ; el caballo que toca, de 0 a 7
	ld hl,0e00ah		;6168   ; su paso de galope
	ld e,a			;616b
	ld d,000h		;616c   ; a 16 bits, para sumarlo
	add hl,de			;616e
	push hl			;616f   ; para el final
	ld a,(0e319h)		;6170   ; el caballo que toca, de 0 a 7
	call inscrito_de		;6173   ; su ficha de inscrito
	inc hl			;6176   ; su ficha
	ld e,(hl)			;6177
	inc hl			;6178
	ld d,(hl)			;6179
	push de			;617a
	pop ix		;617b
	ld a,(ix+001h)		;617d   ; la fuerza
	and 007h		;6180   ; de 0 a 7
	ld e,a			;6182
	ld d,000h		;6183   ; a 16 bits, para sumarlo
	ld hl,0631eh		;6185   ; de 0x60 a 0x98
	add hl,de			;6188
	ld b,(hl)			;6189
	ld a,(ix+003h)		;618a   ; la forma del dia
	srl a		;618d
	srl a		;618f
	srl a		;6191
	and 003h		;6193   ; de 0 a 3
	ld c,a			;6195
	add a,c			;6196   ; por tres
	add a,c			;6197
	add a,b			;6198
	ld b,a			;6199   ; B = lo que tiene de salida
	ld a,(ix+003h)		;619a   ; el remate
	and 007h		;619d   ; de 0 a 7
	ld e,a			;619f
	ld d,000h		;61a0   ; a 16 bits, para sumarlo
	ld hl,06326h		;61a2   ; de 3 a 24
	add hl,de			;61a5
	ld c,(hl)			;61a6
	ld a,(0e319h)		;61a7   ; el caballo que toca, de 0 a 7
	call sprites_de		;61aa   ; sus sprites
	inc hl			;61ad
	ld a,(hl)			;61ae
	cpl			;61af   ; cuanto lleva: 255 menos X...
	srl a		;61b0   ; la mitad alta del byte
	srl a		;61b2
	srl a		;61b4
	srl a		;61b6
	ld d,a			;61b8   ; ...entre 16...
	ld a,(0e318h)		;61b9   ; ...mas lo que ha corrido la pista
	cp 00fh		;61bc   ; la comparacion no sirve de nada: nadie mira el resultado
	add a,d			;61be
	ld d,a			;61bf
	ld a,(ix+001h)		;61c0   ; el estilo
	rlc a		;61c3
	rlc a		;61c5
	and 003h		;61c7   ; de 0 a 3
	cp 001h		;61c9
	jp z,estilo_senkou		;61cb
	cp 002h		;61ce
	jp z,estilo_jizai		;61d0
	cp 003h		;61d3
	jp z,estilo_oikomi		;61d5
	ld a,(ix+001h)		;61d8   ; NIGE: el remate vale al principio
	srl a		;61db
	srl a		;61dd
	srl a		;61df
	and 007h		;61e1   ; su empeno, de 0 a 7
	ld e,a			;61e3
	ld h,032h		;61e4   ; hasta 50...
	ld l,00ah		;61e6   ; ...y diez mas por cada punto
suma_empeno:
	ld a,e			;61e8
	or a			;61e9
	jp z,mira_escapada		;61ea
	ld a,h			;61ed
	add a,l			;61ee
	ld h,a			;61ef
	dec e			;61f0
	jp suma_empeno		;61f1
mira_escapada:
	ld a,d			;61f4
	cp h			;61f5
	jp nc,sortea_avance		;61f6   ; ya se ha pasado
con_remate:
	ld a,b			;61f9
	add a,c			;61fa
	ld b,a			;61fb
sortea_avance:
	ld a,(0e31ch)		;61fc   ; el numero de 0 a 255
	call azar		;61ff   ; prepara el siguiente: se usa el de antes
	cp b			;6202   ; por debajo: deprisa
	jp c,avance_rapido		;6203
	ld a,(0e002h)		;6206   ; ya ha llegado alguno o esta la meta en pantalla?
	ld c,003h		;6209   ; con la pista quieta: 3
	cp 001h		;620b
	jp nz,cuadra_con_el_galope		;620d   ; a repartirlo entre los pasos
	ld c,000h		;6210   ; con la pista andando: se queda donde esta
	ld a,(0e312h)		;6212   ; 1: la pista va al doble
	or a			;6215
	jp z,cuadra_con_el_galope		;6216   ; a repartirlo entre los pasos
	ld c,00bh		;6219   ; con la pista deprisa: 3 hacia atras
	jp cuadra_con_el_galope		;621b   ; a repartirlo entre los pasos
avance_rapido:
	ld a,(0e002h)		;621e   ; 0 parado, 1 en marcha, 2 fijo
	ld c,006h		;6221   ; con la pista quieta: 6
	cp 001h		;6223
	jp nz,cuadra_con_el_galope		;6225   ; a repartirlo entre los pasos
	ld c,003h		;6228   ; con la pista andando: 3
	ld a,(0e312h)		;622a   ; 1: la pista va al doble
	or a			;622d
	jp z,cuadra_con_el_galope		;622e   ; a repartirlo entre los pasos
	ld c,000h		;6231   ; con la pista deprisa: se queda donde esta
	jp cuadra_con_el_galope		;6233   ; a repartirlo entre los pasos
estilo_senkou:		; SENKOU: el remate deberia valer mientras vaya delante; por un fallo vale toda la carrera
	push bc			;6236
	ld a,(0e319h)		;6237   ; su numero
	ld d,a			;623a
	ld e,000h		;623b
	ld b,0ffh		;623d   ; el mejor de los otros
	ld c,0ffh		;623f
mira_rival:
	ld a,e			;6241
	call sprites_de		;6242   ; sus sprites
	inc hl			;6245
	inc hl			;6246
	inc hl			;6247
	ld a,(hl)			;6248   ; escondido: no cuenta
	or a			;6249
	jp z,rival_siguiente		;624a
	ld a,e			;624d
	dec hl			;624e
	dec hl			;624f
	cp d			;6250   ; es el mismo
	jp z,es_el_mismo		;6251
	ld a,(hl)			;6254
	cp b			;6255   ; X mas baja: va por delante
	jp nc,rival_siguiente		;6256
	ld b,a			;6259
	jp rival_siguiente		;625a
es_el_mismo:		; Aqui el fallo: A trae su numero, de 0 a 7, y no su X
	ld c,a			;625d   ; la X estaba en (hl)
rival_siguiente:
	inc e			;625e
	ld a,e			;625f
	cp 008h		;6260
	jp nz,mira_rival		;6262
	ld a,c			;6265
	cp b			;6266   ; su numero contra la X del mejor: siempre es menor
	pop bc			;6267
	jp z,con_remate		;6268   ; empatados, tambien con remate
	jp nc,sortea_avance		;626b   ; por detras: sin remate; solo pasa si esta escondido
	jp con_remate		;626e   ; por delante, segun esta cuenta: con remate
estilo_jizai:		; JIZAI: el remate vale al azar, en cualquier momento
	ld a,(ix+001h)		;6271   ; estilo, empeno y fuerza
	srl a		;6274
	srl a		;6276
	srl a		;6278
	and 007h		;627a   ; su empeno
	inc a			;627c
	sla a		;627d   ; por cuatro
	sla a		;627f
	add a,020h		;6281   ; de 36 a 64 veces de cada 256
	ld d,a			;6283
	ld a,(0e31ch)		;6284   ; el azar
	call azar		;6287   ; prepara el siguiente: se usa el de antes
	cp d			;628a
	jp nc,sortea_avance		;628b   ; sin remate
	jp con_remate		;628e   ; con remate
estilo_oikomi:		; OIKOMI: el remate vale al final
	ld a,(0e008h)		;6291   ; la distancia de la carrera
	srl a		;6294   ; la mitad alta del byte
	srl a		;6296
	srl a		;6298
	srl a		;629a
	ld e,078h		;629c   ; la meta de los 1.200 metros
suma_distancia:
	dec a			;629e
	jp z,lo_que_falta		;629f
	push af			;62a2
	ld a,e			;62a3
	add a,028h		;62a4   ; 40 mas por cada 400 metros
	ld e,a			;62a6
	pop af			;62a7
	jp suma_distancia		;62a8
lo_que_falta:
	ld a,e			;62ab
	sub d			;62ac   ; menos lo que lleva
	ld d,a			;62ad
	ld a,(ix+001h)		;62ae   ; su empeno
	srl a		;62b1
	srl a		;62b3
	srl a		;62b5
	and 007h		;62b7   ; de 0 a 7
	ld e,014h		;62b9   ; los 20 ultimos...
suma_final:
	or a			;62bb
	jp z,mira_final		;62bc
	push af			;62bf
	ld a,e			;62c0
	add a,00ah		;62c1   ; ...y diez mas por cada punto
	ld e,a			;62c3
	pop af			;62c4
	dec a			;62c5
	jp suma_final		;62c6
mira_final:
	ld a,d			;62c9
	sub e			;62ca
	jp nc,sortea_avance		;62cb   ; aun falta mucho
	jp con_remate		;62ce   ; con remate
cuadra_con_el_galope:		; Reparte el avance entre los tres pasos del galope, para que el movimiento de tirones
	pop hl			;62d1
	ld a,(hl)			;62d2
	and 00fh		;62d3   ; el paso
	sla c		;62d5   ; el avance, a la mitad alta
	sla c		;62d7
	sla c		;62d9
	sla c		;62db
	or c			;62dd
	ld (hl),a			;62de
	inc (hl)			;62df   ; el paso siguiente
	ld a,(hl)			;62e0
	and 00fh		;62e1
	cp 003h		;62e3   ; despues del 2, el 0
	jp nz,avance_del_paso		;62e5
	ld a,(hl)			;62e8
	and 0f0h		;62e9   ; la mitad alta
	ld (hl),a			;62eb
avance_del_paso:
	ld a,(hl)			;62ec
	bit 7,(hl)		;62ed   ; hacia atras va aparte
	jp nz,avance_atras		;62ef
	and 00fh		;62f2
	cp 000h		;62f4   ; en el paso 0
	ld a,(hl)			;62f6
	jp nz,avance_negativo		;62f7
	sub 010h		;62fa   ; uno menos
avance_negativo:
	bit 7,a		;62fc
	jp z,guarda_avance		;62fe
	xor a			;6301   ; menos de cero: quieto
	jp guarda_avance		;6302
avance_atras:
	bit 0,a		;6305   ; en los pasos impares
	jp z,guarda_avance		;6307
	add a,010h		;630a   ; uno mas
guarda_avance:
	srl a		;630c   ; la mitad alta del byte
	srl a		;630e
	srl a		;6310
	srl a		;6312
	cp 005h		;6314   ; cinco: pasa a cuatro
	jp nz,guarda_avance_ya		;6316
	dec a			;6319
guarda_avance_ya:
	ld (0e013h),a		;631a   ; lo que avanza
	ret			;631d

; ----------------------------------------------------------------------
; DATOS r_fuerza: Probabilidad de avanzar deprisa, sobre 256, segun la fuerza:
;   de 0x60 (37 %) a 0x98 (59 %)
;   0x631e..0x6326  (8 bytes)
DATA_r_fuerza:
	defb 060h,068h,070h,078h,080h,088h,090h,098h	; 631e  `hpx....

; ----------------------------------------------------------------------
; DATOS r_remate: Lo que suma el remate: de 3 a 24
;   0x6326..0x632e  (8 bytes)
DATA_r_remate:
	defb 003h,006h,009h,00ch,00fh,012h,015h,018h	; 6326  ........

; ======================================================================
; CODIGO 0x632e..0x6b50  (2082 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA META =====
; ----------------------------------------------------------------------
mira_llegada:		; Apunta al caballo que pasa la meta y a que distancia venia el siguiente
	ld a,(0e319h)		;632e   ; el caballo que toca, de 0 a 7
	call sprites_de		;6331   ; sus sprites
	inc hl			;6334
	inc hl			;6335
	inc hl			;6336
	ld a,(hl)			;6337
	or a			;6338   ; escondido
	ret z			;6339
	ld de,00004h		;633a   ; el sprite siguiente
	add hl,de			;633d
	ld a,(hl)			;633e
	sbc hl,de		;633f
	or a			;6341
	ret z			;6342
	dec hl			;6343
	dec hl			;6344
	ld a,(hl)			;6345
	cp 006h		;6346   ; fuera de la pantalla
	jr nc,mira_raya		;6348
	push hl			;634a
	pop de			;634b
	dec hl			;634c
	ld bc,00007h		;634d   ; 7 bytes
	ld (hl),000h		;6350   ; lo borra entero
	ldir		;6352   ; lo repite hasta el final
	ret			;6354
mira_raya:
	cp 013h		;6355   ; aun no ha llegado
	ret nc			;6357
	ld a,(0e319h)		;6358   ; el caballo que toca, de 0 a 7
	ld b,a			;635b
	inc b			;635c   ; de 1 a 8
	ld hl,0e305h		;635d   ; el orden de llegada
	ld c,008h		;6360
busca_puesto:
	ld a,(hl)			;6362
	cp b			;6363   ; ya esta apuntado
	ret z			;6364
	or a			;6365
	jr z,apunta_llegada		;6366   ; el primer hueco es su puesto
	inc hl			;6368
	dec c			;6369
	jr nz,busca_puesto		;636a
	jr mide_diferencia		;636c
apunta_llegada:
	ld (hl),b			;636e
	ld a,c			;636f
	cp 008h		;6370   ; el primero: para el reloj y la pista
	jr nz,mide_diferencia		;6372
	xor a			;6374
	ld (0e002h),a		;6375   ; 0 parado, 1 en marcha, 2 fijo
mide_diferencia:
	dec b			;6378
	ld a,b			;6379
	call sprites_de		;637a   ; sus sprites
	inc hl			;637d
	ld a,(hl)			;637e
	ld c,a			;637f   ; su X
	ld de,000ffh		;6380   ; E = la distancia mas corta
mira_perseguidor:
	ld a,d			;6383
	cp b			;6384   ; el mismo
	jr z,perseguidor_siguiente		;6385
	call sprites_de		;6387   ; sus sprites
	inc hl			;638a
	inc hl			;638b
	inc hl			;638c
	ld a,(hl)			;638d
	or a			;638e
	jr z,perseguidor_siguiente		;638f   ; ya no esta
	dec hl			;6391
	dec hl			;6392
	ld a,(hl)			;6393
	sub c			;6394   ; cuanto le lleva
	cp e			;6395
	jr nc,perseguidor_siguiente		;6396
	ld e,a			;6398
perseguidor_siguiente:
	inc d			;6399
	ld a,(0e007h)		;639a   ; cuantos corren, "5" a "8"
	and 00fh		;639d   ; de caracter a numero
	cp d			;639f
	jr nz,mira_perseguidor		;63a0
	ld a,e			;63a2
	ld e,080h		;63a3   ; HANA, una nariz: menos de 3 puntos
	cp 003h		;63a5
	jr c,guarda_diferencia		;63a7
	ld e,040h		;63a9   ; ATAMA, una cabeza: menos de 5
	cp 005h		;63ab
	jr c,guarda_diferencia		;63ad
	ld e,020h		;63af   ; KUBI, un cuello: menos de 16
	cp 008h		;63b1
	jr c,guarda_diferencia		;63b3
	cp 010h		;63b5
	jr c,guarda_diferencia		;63b7
	ld e,010h		;63b9   ; TAISA, mucha diferencia
	bit 7,a		;63bb
	jr nz,guarda_diferencia		;63bd
	srl a		;63bf   ; en cuerpos: 16 puntos cada uno
	srl a		;63c1
	srl a		;63c3
	srl a		;63c5
	ld e,a			;63c7
guarda_diferencia:
	ld b,004h		;63c8   ; cuatro huecos: del primero al quinto
	ld hl,0e30eh		;63ca   ; las cuatro diferencias
busca_hueco:
	ld a,(hl)			;63cd
	or a			;63ce
	jr z,guarda_diferencia_ya		;63cf
	inc hl			;63d1
	dec b			;63d2
	jr nz,busca_hueco		;63d3
	ret			;63d5
guarda_diferencia_ya:
	ld (hl),e			;63d6
	ld a,e			;63d7
	bit 7,a		;63d8
	ret z			;63da   ; por una nariz
	ld (0e30dh),a		;63db   ; habra foto
	ret			;63de
pinta_puestos:		; Cada 20 pasos de pista, los cinco que van delante
	ld a,(0e305h)		;63df   ; el orden de llegada
	or a			;63e2   ; ya ha llegado alguno
	jr z,mira_punto_de_control		;63e3
	call borra_puestos		;63e5   ; fuera los puestos
	ret			;63e8
mira_punto_de_control:
	ld a,(0e318h)		;63e9   ; los caracteres que lleva corridos la pista
	ld b,014h		;63ec
	ld c,00ch		;63ee   ; doce puntos
busca_punto:
	cp b			;63f0
	jr z,puestos_ahora		;63f1
	push af			;63f3
	ld a,014h		;63f4
	add a,b			;63f6
	ld b,a			;63f7
	pop af			;63f8
	dec c			;63f9
	jr nz,busca_punto		;63fa
	ret			;63fc
puestos_ahora:
	ld hl,0e2bfh		;63fd
	ld de,0e224h		;6400   ; la puntuacion de cada caballo
	ld b,008h		;6403
copia_x:
	ld a,b			;6405
	ld (de),a			;6406
	inc de			;6407
	ld a,(hl)			;6408
	ld c,a			;6409
	inc hl			;640a
	inc hl			;640b
	ld a,(hl)			;640c
	dec hl			;640d
	dec hl			;640e
	or a			;640f   ; escondido: el ultimo
	jr nz,guarda_x		;6410
	ld c,0ffh		;6412
guarda_x:
	ld a,c			;6414
	ld (de),a			;6415
	inc de			;6416
	push bc			;6417
	ld bc,00008h		;6418
	add hl,bc			;641b
	pop bc			;641c
	dec b			;641d
	jr nz,copia_x		;641e   ; hasta acabar
	call ordena_puestos		;6420
	call pinta_cinco		;6423
	ret			;6426
borra_puestos:
	ld hl,0e01ah		;6427   ; un espacio
	ld de,00311h		;642a   ; fila 3, columna 17
	ld b,005h		;642d
	ld (hl),020h		;642f
borra_un_puesto:
	push bc			;6431
	ld bc,00001h		;6432   ; un caracter
	call pinta		;6435   ; a la pantalla
	pop bc			;6438
	inc e			;6439   ; tres columnas mas alla
	inc e			;643a
	inc e			;643b
	dec b			;643c
	jr nz,borra_un_puesto		;643d
	ret			;643f
ordena_puestos:		; De menos a mas X
	ld ix,0e224h		;6440   ; la puntuacion de cada caballo
	ld b,000h		;6444
	ld c,007h		;6446
compara_puestos:
	ld a,(ix+001h)		;6448   ; estilo, empeno y fuerza
	cp (ix+003h)		;644b   ; la X siguiente
	jr z,puesto_siguiente		;644e
	jr c,puesto_siguiente		;6450
	ld d,(ix+003h)		;6452   ; la X siguiente
	ld (ix+001h),d		;6455   ; su X
	ld (ix+003h),a		;6458   ; la X siguiente
	ld a,(ix+000h)		;645b   ; la ficha
	ld d,(ix+002h)		;645e   ; el dorsal siguiente
	ld (ix+000h),d		;6461   ; el dorsal
	ld (ix+002h),a		;6464   ; el dorsal siguiente
	ld b,001h		;6467
puesto_siguiente:
	inc ix		;6469
	inc ix		;646b
	dec c			;646d
	jr nz,compara_puestos		;646e   ; hasta acabar
	ld a,b			;6470
	or a			;6471
	jr nz,ordena_puestos		;6472
quita_ausentes:		; A cero los numeros de los que no corren
	ld hl,0e224h		;6474   ; la puntuacion de cada caballo
	ld a,(0e007h)		;6477   ; cuantos corren, "5" a "8"
	and 00fh		;647a   ; de caracter a numero
	ld b,008h		;647c
quita_ausente:
	cp (hl)			;647e
	jr nc,ausente_siguiente		;647f
	ld (hl),000h		;6481
ausente_siguiente:
	inc hl			;6483
	inc hl			;6484
	dec b			;6485
	jr nz,quita_ausente		;6486   ; hasta acabar
	ret			;6488
pinta_cinco:
	ld hl,0e224h		;6489   ; la puntuacion de cada caballo
	ld de,00311h		;648c   ; fila 3, columna 17
	ld b,005h		;648f
	ld c,001h		;6491
pinta_puesto:
	ld a,(hl)			;6493
	or a			;6494
	jr z,pinta_puesto_siguiente		;6495   ; no corre
	push bc			;6497
	ld b,000h		;6498   ; sin ceros delante
	call pinta_numero		;649a   ; a la pantalla, como numero
	pop bc			;649d
	inc e			;649e
	inc e			;649f
	inc e			;64a0
pinta_puesto_siguiente:
	inc hl			;64a1
	inc hl			;64a2
	dec b			;64a3
	jr nz,pinta_puesto		;64a4   ; hasta acabar
	ret			;64a6
puestos_de_llegada:		; Los cinco primeros, por orden de llegada
	ld hl,0e224h		;64a7   ; la puntuacion de cada caballo
	ld de,0e305h		;64aa   ; el orden de llegada
	ld b,008h		;64ad
copia_llegada:
	ld a,(de)			;64af
	ld (hl),a			;64b0
	inc hl			;64b1
	inc hl			;64b2
	inc de			;64b3
	dec b			;64b4
	jr nz,copia_llegada		;64b5   ; hasta acabar
	call quita_ausentes		;64b7
	call pinta_cinco		;64ba
	ret			;64bd
pinta_llegada:		; Los cinco primeros con su nombre, el tiempo y las diferencias
	ld hl,0e305h		;64be   ; el orden de llegada
	ld de,00307h		;64c1   ; fila 3, columna 7
	ld b,000h		;64c4   ; sin ceros delante
	ld c,001h		;64c6   ; una cifra
	ld a,005h		;64c8
pinta_dorsal:
	call pinta_numero		;64ca   ; a la pantalla, como numero
	inc hl			;64cd
	inc d			;64ce
	dec a			;64cf
	jr nz,pinta_dorsal		;64d0   ; hasta acabar
	ld hl,0e305h		;64d2   ; el orden de llegada
	ld de,0030bh		;64d5   ; fila 3, columna 11
	ld b,005h		;64d8
pinta_nombre_llegada:
	ld a,(hl)			;64da
	dec a			;64db   ; desde cero
	push hl			;64dc
	push bc			;64dd
	ld b,a			;64de   ; tres bytes por inscrito
	add a,b			;64df
	add a,b			;64e0
	ld c,a			;64e1
	ld b,000h		;64e2   ; a 16 bits, para sumarlo
	ld hl,0e20ch		;64e4   ; los que corren
	add hl,bc			;64e7
	ld a,(hl)			;64e8   ; su numero
	call nombre_de_caballo		;64e9   ; compone el nombre
	ld hl,0e012h		;64ec   ; el nombre
	ld bc,00008h		;64ef   ; 8 caracteres
	call pinta		;64f2   ; a la pantalla
	pop bc			;64f5
	pop hl			;64f6
	inc hl			;64f7
	inc d			;64f8
	dec b			;64f9
	jr nz,pinta_nombre_llegada		;64fa   ; hasta acabar
	ld hl,06fe9h		;64fc   ; "TAIMU"
	ld de,00314h		;64ff   ; fila 3, columna 20
	ld bc,00003h		;6502   ; 3 caracteres
	call pinta		;6505   ; a la pantalla
	ld hl,0e302h		;6508   ; los minutos
	ld de,00317h		;650b   ; fila 3, columna 23
	ld b,000h		;650e   ; sin ceros delante
	ld c,002h		;6510   ; 2 cifras
	call pinta_numero		;6512   ; a la pantalla, como numero
	ld hl,06ffbh		;6515
	ld de,00319h		;6518   ; fila 3, columna 25
	ld bc,00001h		;651b   ; un caracter
	call pinta		;651e   ; a la pantalla
	ld hl,0e303h		;6521   ; los segundos, con su cero delante
	ld de,0031ah		;6524   ; fila 3, columna 26
	ld b,002h		;6527   ; con su cero delante
	ld c,002h		;6529   ; 2 cifras
	call pinta_numero		;652b   ; a la pantalla, como numero
	ld hl,0e30eh		;652e   ; las cuatro diferencias
	ld b,004h		;6531
	ld de,00414h		;6533
pinta_diferencia:
	ld a,(hl)			;6536
	push hl			;6537
	push bc			;6538
	ld hl,06fech		;6539   ; "HANA"
	ld bc,00003h		;653c
	bit 7,a		;653f
	jr nz,pinta_diferencia_texto		;6541
	add hl,bc			;6543   ; "ATAMA"
	bit 6,a		;6544
	jr nz,pinta_diferencia_texto		;6546
	add hl,bc			;6548   ; "KUBI"
	bit 5,a		;6549
	jr nz,pinta_diferencia_texto		;654b
	add hl,bc			;654d   ; "TAISA"
	bit 4,a		;654e
	jr nz,pinta_diferencia_texto		;6550
	add hl,bc			;6552   ; "BASHIN": cuerpos
	inc e			;6553
	inc e			;6554
	call pinta		;6555   ; a la pantalla
	dec e			;6558
	dec e			;6559
	pop bc			;655a
	pop hl			;655b
	push hl			;655c
	push bc			;655d
	ld b,000h		;655e   ; y delante, cuantos
	ld c,001h		;6560   ; una cifra
	call pinta_numero		;6562   ; a la pantalla, como numero
	pop bc			;6565
	pop hl			;6566
	jr diferencia_siguiente		;6567
pinta_diferencia_texto:
	call pinta		;6569   ; a la pantalla
	pop bc			;656c
	pop hl			;656d
diferencia_siguiente:
	inc hl			;656e
	inc d			;656f
	dec b			;6570
	jr nz,pinta_diferencia		;6571   ; hasta acabar
	ret			;6573

; ----------------------------------------------------------------------
; ===== EL COBRO =====
; ----------------------------------------------------------------------
pareja_ganadora:		; Los dos primeros, en cualquier orden, y lo que paga
	ld a,(0e306h)		;6574   ; el segundo en llegar
	ld (0e00ch),a		;6577   ; el segundo; luego, lo que paga
	ld b,a			;657a
	ld a,(0e305h)		;657b   ; el orden de llegada
	ld (0e00bh),a		;657e   ; el primero de la pareja; luego, lo que paga
	cp b			;6581   ; el mas bajo va delante
	jr c,junta_pareja		;6582
	ld (0e00ch),a		;6584   ; el segundo; luego, lo que paga
	ld a,b			;6587
	ld (0e00bh),a		;6588   ; el primero de la pareja; luego, lo que paga
junta_pareja:
	ld a,(0e00bh)		;658b   ; el primero de la pareja; luego, lo que paga
	sla a		;658e   ; por 16
	sla a		;6590
	sla a		;6592
	sla a		;6594
	ld b,a			;6596
	ld a,(0e00ch)		;6597   ; el segundo; luego, lo que paga
	or b			;659a
	ld (0e00ah),a		;659b   ; en un byte, como en la tabla
	ld hl,0e00bh		;659e   ; fila 9, columna 17
	ld de,00911h		;65a1   ; fila 9, columna 17
	ld b,000h		;65a4   ; sin ceros delante
	ld c,001h		;65a6   ; una cifra
	call pinta_numero		;65a8   ; a la pantalla, como numero
	ld hl,0e00ch		;65ab   ; el segundo; luego, lo que paga
	ld de,00915h		;65ae   ; fila 9, columna 21
	call pinta_numero		;65b1   ; a la pantalla, como numero
	di			;65b4   ; que ninguna otra tarea toque la VRAM a la vez
	push ix		;65b5
	ld hl,07b00h		;65b7   ; los pagos, de la VRAM
	ld de,0e234h		;65ba   ; las 28 parejas
	ld bc,00080h		;65bd
	call 00059h		;65c0   ; BIOS LDIRMV - Block transfers to memory from VRAM
	pop ix		;65c3
	ei			;65c5   ; y ya pueden
	ld a,(0e00ah)		;65c6   ; la pareja ganadora
	ld hl,0e234h		;65c9   ; las 28 parejas
busca_pareja:
	cp (hl)			;65cc
	jr z,pinta_pago_ganador		;65cd
	inc hl			;65cf
	inc hl			;65d0
	inc hl			;65d1
	jr busca_pareja		;65d2
pinta_pago_ganador:
	inc hl			;65d4
	ld de,00918h		;65d5   ; fila 9, columna 24
	ld b,000h		;65d8   ; sin ceros delante
	ld c,004h		;65da   ; 4 cifras
	call pinta_numero		;65dc   ; a la pantalla, como numero
	ld a,(hl)			;65df
	ld (0e00bh),a		;65e0   ; el primero de la pareja; luego, lo que paga
	inc hl			;65e3
	ld a,(hl)			;65e4
	ld (0e00ch),a		;65e5   ; el segundo; luego, lo que paga
	ret			;65e8
paga_a_todos:
	xor a			;65e9
	ld (0e00dh),a		;65ea   ; el jugador que cobra
paga_a_uno:
	ld a,(0e00dh)		;65ed   ; el jugador que cobra
	ld hl,07c00h		;65f0   ; sus apuestas, de la VRAM
	ld de,00080h		;65f3
suma_128_mas:
	or a			;65f6
	jr z,lee_sus_apuestas		;65f7
	add hl,de			;65f9
	dec a			;65fa
	jr suma_128_mas		;65fb
lee_sus_apuestas:
	di			;65fd   ; que ninguna otra tarea toque la VRAM a la vez
	push ix		;65fe
	ld de,0e234h		;6600   ; las 28 parejas
	ld bc,00054h		;6603   ; las 28 parejas
	call 00059h		;6606   ; BIOS LDIRMV - Block transfers to memory from VRAM
	pop ix		;6609
	ei			;660b   ; y ya pueden
	ld hl,0e234h		;660c   ; las 28 parejas
	ld a,(0e00ah)		;660f   ; la pareja ganadora
busca_su_apuesta:
	cp (hl)			;6612
	jr z,apuesta_encontrada		;6613
	inc hl			;6615
	inc hl			;6616
	inc hl			;6617
	jr busca_su_apuesta		;6618
apuesta_encontrada:
	inc hl			;661a
	ld a,(hl)			;661b
	ld b,a			;661c
	inc hl			;661d
	ld a,(hl)			;661e
	or b			;661f   ; ha apostado algo a la ganadora?
	ld (0e01ah),a		;6620   ; si ha apostado a la ganadora
	dec hl			;6623
	ld (0e00eh),hl		;6624   ; donde esta su apuesta
	ld hl,0e012h		;6627   ; el cobro, a cero
	ld de,0e013h		;662a   ; el cobro
	ld bc,00004h		;662d   ; 4 bytes
	ld (hl),000h		;6630
	ldir		;6632   ; lo repite hasta el final
	ld hl,0e01ch		;6634   ; las fichas de los ocho jugadores
	ld de,0000eh		;6637   ; 14 bytes por ficha
	ld a,(0e00dh)		;663a   ; el jugador que cobra
busca_su_ficha:
	or a			;663d
	jr z,pinta_su_nombre		;663e
	add hl,de			;6640
	dec a			;6641
	jr busca_su_ficha		;6642
pinta_su_nombre:
	ld de,00c02h		;6644   ; fila 12, columna 2
	ld a,(0e00dh)		;6647   ; el jugador que cobra
baja_a_su_fila:
	or a			;664a
	jr z,pinta_su_nombre_ya		;664b
	inc d			;664d
	dec a			;664e
	jr baja_a_su_fila		;664f
pinta_su_nombre_ya:
	ld bc,00008h		;6651   ; 8 caracteres
	call pinta		;6654   ; a la pantalla
	add hl,bc			;6657
	ld a,(0e01ah)		;6658   ; si ha apostado a la ganadora
	or a			;665b
	jp z,pinta_su_dinero		;665c   ; nada: solo su dinero
	ld bc,00003h		;665f
	add hl,bc			;6662
	ld (0e010h),hl		;6663   ; el final de su dinero
	ld hl,(0e00eh)		;6666   ; donde esta su apuesta
	ld e,00ah		;6669
	ld b,000h		;666b   ; sin ceros delante
	ld c,003h		;666d   ; 3 cifras
	call pinta_numero		;666f   ; cuantos boletos
	inc hl			;6672
	push de			;6673
	ld c,000h		;6674
	ld a,(0e00bh)		;6676   ; lo que paga, dos bytes
	ld d,a			;6679
	ld a,(0e00ch)		;667a   ; el segundo; luego, lo que paga
	ld e,a			;667d
	ld a,(hl)			;667e
	and 00fh		;667f   ; multiplica cifra a cifra: las unidades
	ld b,a			;6681
paga_unidades:
	ld a,b			;6682
	or a			;6683
	jr z,paga_por_diez		;6684
	call suma_al_cobro		;6686   ; una vez lo que paga
	dec b			;6689
	daa			;668a   ; sin efecto: el "dec b" ya ha pisado los indicadores
	jr paga_unidades		;668b
paga_por_diez:
	call por_diez		;668d   ; el pago, por diez
	ld a,(hl)			;6690
	srl a		;6691   ; las decenas
	srl a		;6693
	srl a		;6695
	srl a		;6697
	ld b,a			;6699
paga_decenas:
	ld a,b			;669a
	or a			;669b
	jr z,paga_por_cien		;669c
	call suma_al_cobro		;669e   ; una vez lo que paga
	dec b			;66a1
	daa			;66a2   ; en decimal
	jr paga_decenas		;66a3
paga_por_cien:
	call por_diez		;66a5
	dec hl			;66a8
	ld a,(hl)			;66a9   ; las centenas
	and 00fh		;66aa
	ld b,a			;66ac
paga_centenas:
	ld a,b			;66ad
	or a			;66ae
	jr z,pinta_cobro		;66af
	call suma_al_cobro		;66b1   ; una vez lo que paga
	dec b			;66b4
	daa			;66b5   ; en decimal
	jr paga_centenas		;66b6
pinta_cobro:
	pop de			;66b8
	ld e,00dh		;66b9
	ld hl,0e013h		;66bb   ; ocho cifras: ya en yenes
	ld b,000h		;66be   ; sin ceros delante
	ld c,008h		;66c0   ; 8 cifras
	call pinta_numero		;66c2   ; a la pantalla, como numero
	ld e,015h		;66c5
	ld hl,06ffch		;66c7
	ld bc,00001h		;66ca   ; un caracter
	call pinta		;66cd   ; a la pantalla
	ld hl,(0e010h)		;66d0   ; y al dinero del jugador
	ld b,(hl)			;66d3
	ld a,(0e015h)		;66d4   ; el cobro, lo mas bajo
	add a,b			;66d7
	daa			;66d8   ; en decimal
	ld (hl),a			;66d9
	dec hl			;66da
	ld b,(hl)			;66db
	ld a,(0e014h)		;66dc   ; el cobro
	adc a,b			;66df   ; con lo que se lleva
	daa			;66e0   ; en decimal
	ld (hl),a			;66e1
	dec hl			;66e2
	ld b,(hl)			;66e3
	ld a,(0e013h)		;66e4   ; el cobro
	adc a,b			;66e7   ; con lo que se lleva
	daa			;66e8   ; en decimal
	ld (hl),a			;66e9
	dec hl			;66ea
	ld b,(hl)			;66eb
	ld a,(0e012h)		;66ec   ; el cobro
	adc a,b			;66ef   ; con lo que se lleva
	daa			;66f0   ; en decimal
	ld (hl),a			;66f1
pinta_su_dinero:
	inc hl			;66f2
	ld e,016h		;66f3
	ld b,000h		;66f5   ; las ocho cifras de abajo
	ld c,008h		;66f7   ; 8 cifras
	call pinta_numero		;66f9   ; a la pantalla, como numero
	ld e,01eh		;66fc
	ld hl,06ffch		;66fe   ; el signo del yen
	ld bc,00001h		;6701   ; un caracter
	call pinta		;6704   ; a la pantalla
	ld hl,0e00dh		;6707   ; el siguiente
	inc (hl)			;670a
	ld a,(0e001h)		;670b   ; cuantos juegan; 0, demostracion
	cp (hl)			;670e
	jp nz,paga_a_uno		;670f
	ret			;6712
suma_al_cobro:		; Suma CDE al cobro, 0xE012-0xE015
	ld a,(0e015h)		;6713   ; el cobro, lo mas bajo
	add a,e			;6716
	daa			;6717   ; en decimal
	ld (0e015h),a		;6718   ; el cobro, lo mas bajo
	ld a,(0e014h)		;671b   ; el cobro
	adc a,d			;671e   ; con lo que se lleva
	daa			;671f   ; en decimal
	ld (0e014h),a		;6720   ; el cobro
	ld a,(0e013h)		;6723   ; el cobro
	adc a,c			;6726
	daa			;6727   ; en decimal
	ld (0e013h),a		;6728   ; el cobro
	ld a,(0e012h)		;672b   ; el cobro
	adc a,000h		;672e   ; con lo que se lleva
	daa			;6730   ; en decimal
	ld (0e012h),a		;6731   ; el cobro
	ret			;6734
por_diez:		; CDE por diez, corriendo una cifra
	push bc			;6735
	ld a,c			;6736
	call a_la_cifra_alta		;6737   ; cuatro bits a la izquierda
	ld b,a			;673a
	ld a,d			;673b
	call a_la_cifra_baja		;673c   ; cuatro bits a la derecha
	or b			;673f
	ld c,a			;6740
	ld a,d			;6741
	call a_la_cifra_alta		;6742   ; cuatro bits a la izquierda
	ld b,a			;6745
	ld a,e			;6746
	call a_la_cifra_baja		;6747   ; cuatro bits a la derecha
	or b			;674a
	ld d,a			;674b
	ld a,e			;674c
	call a_la_cifra_alta		;674d   ; cuatro bits a la izquierda
	ld e,a			;6750
	ld a,c			;6751
	pop bc			;6752
	ld c,a			;6753
	ret			;6754
a_la_cifra_alta:
	sla a		;6755   ; por 16
	sla a		;6757
	sla a		;6759
	sla a		;675b
	ret			;675d
a_la_cifra_baja:
	srl a		;675e   ; la mitad alta del byte
	srl a		;6760
	srl a		;6762
	srl a		;6764
	ret			;6766

; ----------------------------------------------------------------------
; ===== LO QUE GANA O PIERDE CADA CABALLO =====
; ----------------------------------------------------------------------
pasa_factura:		; Premios, valor nuevo y resultado de cada caballo
	ld hl,0e305h		;6767   ; el orden de llegada
	ld a,(0e007h)		;676a   ; cuantos corren, "5" a "8"
	and 00fh		;676d   ; cuantos corrian
	ld b,a			;676f
	ld c,000h		;6770   ; C = el puesto, desde cero
factura_de_uno:
	xor a			;6772
	ld (0e00ah),a		;6773   ; que carrera ha sido
	ld a,(hl)			;6776
	push hl			;6777
	ld hl,0e20ch		;6778   ; los que corren
	dec a			;677b   ; su ficha de inscrito
	ld e,a			;677c
	add a,e			;677d
	add a,e			;677e
	ld d,000h		;677f   ; a 16 bits, para sumarlo
	ld e,a			;6781
	add hl,de			;6782
	inc hl			;6783
	ld e,(hl)			;6784
	inc hl			;6785
	ld d,(hl)			;6786
	push de			;6787
	pop ix		;6788
	ld a,c			;678a
	or a			;678b
	jr nz,mira_gran_premio		;678c   ; solo el primero...
	set 7,(ix+003h)		;678e   ; ...queda apuntado como ganador
mira_gran_premio:
	cp 002h		;6792   ; los dos primeros
	jr nc,resultado_normal		;6794   ; nada especial
	ld a,(0e006h)		;6796   ; el numero de carrera, "1" a "8"
	cp 038h		;6799   ; de la octava carrera del dia
	jr nz,resultado_normal		;679b   ; nada especial
	ld a,(0e005h)		;679d   ; la reunion, "1" a "3"
	cp 031h		;67a0   ; reunion 1
	jr nz,premio_reunion_2		;67a2
	ld a,(0e004h)		;67a4   ; el dia, "1" o "2"
	cp 032h		;67a7   ; dia 2: el premio Tsukuda
	jr nz,resultado_normal		;67a9   ; nada especial
	set 7,(ix+002h)		;67ab   ; los dos bits
	set 6,(ix+002h)		;67af
	ld a,002h		;67b3   ; su resultado lleva el nombre
	ld (0e00ah),a		;67b5   ; que carrera ha sido
	jr valor_nuevo		;67b8   ; y ahora el valor
premio_reunion_2:
	cp 032h		;67ba
	jr nz,premio_reunion_3		;67bc
	ld a,(0e004h)		;67be   ; el dia, "1" o "2"
	cp 031h		;67c1   ; dia 1: la abierta
	jr nz,premio_satsuki		;67c3
	set 6,(ix+002h)		;67c5   ; da entrada al Satsuki
	jr resultado_normal		;67c9   ; nada especial
premio_satsuki:
	set 7,(ix+002h)		;67cb   ; dia 2: el premio Satsuki
	set 6,(ix+002h)		;67cf
	ld a,003h		;67d3
	ld (0e00ah),a		;67d5   ; que carrera ha sido
	jr valor_nuevo		;67d8   ; y ahora el valor
premio_reunion_3:
	ld a,(0e004h)		;67da   ; el dia, "1" o "2"
	cp 031h		;67dd
	jr nz,resultado_normal		;67df   ; nada especial
	set 7,(ix+002h)		;67e1   ; dia 1: la abierta, que da entrada al Derby
resultado_normal:
	ld a,(0e008h)		;67e5   ; distancia y clase de la carrera
	srl a		;67e8   ; la mitad alta del byte
	srl a		;67ea
	srl a		;67ec
	srl a		;67ee
	dec a			;67f0
	add a,004h		;67f1   ; de 4 a 7, segun la distancia
	ld (0e00ah),a		;67f3   ; que carrera ha sido
valor_nuevo:
	ld hl,06ffdh		;67f6   ; el premio doble: debutantes, carreras grandes y, de paso, cuando el valor mas alto es 16, 32 o 48
	ld a,(0e009h)		;67f9   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	and 00fh		;67fc
	jr z,suma_premio		;67fe
	ld hl,07015h		;6800   ; esta, la de 0x700D y la de 0x7005 son la misma lista: da igual cual coja
	cp 003h		;6803
	jr nc,suma_premio		;6805
	ld hl,0700dh		;6807
	ld a,(0e009h)		;680a   ; el valor mas alto de los que corren; bit 7, si alguno ha ganado
	bit 7,a		;680d   ; nadie habia ganado
	jr z,suma_premio		;680f
	ld hl,07005h		;6811
suma_premio:
	ld d,000h		;6814   ; a 16 bits, para sumarlo
	ld e,c			;6816
	add hl,de			;6817   ; segun el puesto
	ld d,(hl)			;6818
	ld a,(ix+002h)		;6819   ; premios y valor
	and 03fh		;681c   ; sin los bits de los grandes premios
	bit 7,d		;681e
	jr z,premio_que_suma		;6820   ; bit 7: resta
	res 7,d		;6822
	sub d			;6824
	bit 7,a		;6825   ; por debajo de cero: retirado
	jr z,guarda_valor		;6827
	ld a,000h		;6829
	jr guarda_valor		;682b
premio_que_suma:
	add a,d			;682d
	bit 6,a		;682e   ; tope, 63
	jr z,guarda_valor		;6830
	ld a,03fh		;6832
guarda_valor:
	ld d,a			;6834
	ld a,(ix+002h)		;6835   ; premios y valor
	and 0c0h		;6838   ; los dos bits altos
	or d			;683a
	ld (ix+002h),a		;683b   ; premios y valor
	ld a,(ix+004h)		;683e   ; penultimo resultado
	or a			;6841   ; su primera carrera
	jr z,guarda_primero		;6842
	srl a		;6844   ; la mitad alta del byte
	srl a		;6846   ; la mitad alta del byte
	srl a		;6848
	srl a		;684a
	srl a		;684c
	cp 002h		;684e   ; un Tsukuda o un Satsuki se quedan a la vista
	jr z,guarda_ultimo		;6850
	cp 003h		;6852
	jr z,guarda_ultimo		;6854
	ld a,(ix+005h)		;6856   ; ultimo resultado
	or a			;6859
	jr z,guarda_ultimo		;685a
	ld (ix+004h),a		;685c   ; el ultimo pasa a penultimo
guarda_ultimo:
	call junta_resultado		;685f   ; en un solo byte
	ld (ix+005h),a		;6862   ; ultimo resultado
	jr caballo_facturado		;6865
guarda_primero:
	call junta_resultado		;6867   ; en un solo byte
	ld (ix+004h),a		;686a   ; penultimo resultado
caballo_facturado:
	pop hl			;686d
	inc hl			;686e
	inc c			;686f
	dec b			;6870
	jp nz,factura_de_uno		;6871
	ret			;6874
junta_resultado:		; Carrera, cuantos corrian y puesto, en un byte
	ld a,(0e00ah)		;6875   ; que carrera ha sido
	sla a		;6878   ; por 16
	sla a		;687a   ; por 16
	sla a		;687c
	sla a		;687e
	sla a		;6880
	ld d,a			;6882
	ld a,(0e007h)		;6883   ; cuantos corren, "5" a "8"
	and 00fh		;6886   ; de caracter a numero
	sub 005h		;6888   ; de 0 a 3
	sla a		;688a
	sla a		;688c
	sla a		;688e
	or d			;6890
	or c			;6891
	ret			;6892
cierra_el_dia:		; Ordena los 64 caballos por valor y cambia los 16 peores por nuevos, salvo en la ultima reunion
	call ordena_por_valor		;6893   ; de menos a mas
	ld a,(0e005h)		;6896   ; la reunion, "1" a "3"
	cp 033h		;6899   ; reunion 3: nadie se va
	jr z,olvida_inscripciones		;689b
	cp 032h		;689d
	jr nz,retira_a_los_peores		;689f
	ld a,(0e004h)		;68a1   ; el dia, "1" o "2"
	cp 032h		;68a4   ; ni al acabar el segundo dia de la 2
	jr nz,retira_a_los_peores		;68a6
	ld a,(0e006h)		;68a8   ; el numero de carrera, "1" a "8"
	cp 031h		;68ab
	jr z,olvida_inscripciones		;68ad
retira_a_los_peores:
	ld hl,0e08ch		;68af   ; los 64 caballos
	ld de,00006h		;68b2   ; seis bytes por caballo
	ld b,010h		;68b5   ; los 16 de abajo
vacia_ficha:
	ld (hl),000h		;68b7
	add hl,de			;68b9
	dec b			;68ba
	jr nz,vacia_ficha		;68bb
	call rellena_huecos		;68bd   ; y otros tantos nuevos, con otro nombre
olvida_inscripciones:
	ld hl,0e08fh		;68c0
	ld de,00006h		;68c3   ; seis bytes por caballo
	ld b,040h		;68c6
olvida_una:
	ld a,(hl)			;68c8
	and 09fh		;68c9   ; ni inscrito ni el bit 5, que nadie usa
	ld (hl),a			;68cb
	add hl,de			;68cc
	dec b			;68cd
	jr nz,olvida_una		;68ce
	ret			;68d0

; ----------------------------------------------------------------------
; ===== TAREA 0: EL CURSOR Y EL PAISAJE =====
; La que manda sobre las demas: empieza entera en cada interrupcion. En el titulo y en las apuestas hace parpadear el cursor; en la carrera lleva el reloj y mueve la pista.
; ----------------------------------------------------------------------
tarea_cursor:
	ld a,(0e002h)		;68d1   ; 0 parado, 1 en marcha, 2 fijo
	or a			;68d4   ; sin cursor, o carrera parada
	jr nz,cursor_o_carrera		;68d5
	ld a,(0e000h)		;68d7   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	cp 002h		;68da   ; en la carrera no hay cursor que esconder
	jr z,nada_que_hacer		;68dc
esconde_cursor:
	ld hl,07058h		;68de   ; Y = 0xD0: ni este ni los siguientes
	ld de,00000h		;68e1
	ld c,008h		;68e4
	call pon_sprites		;68e6
	call acaba_tarea		;68e9   ; fuera hasta la interrupcion siguiente
pon_cursor_en_vram:
	ld de,00000h		;68ec
	ld c,004h		;68ef
	call pon_sprites		;68f1
nada_que_hacer:
	call acaba_tarea		;68f4   ; fuera hasta la interrupcion siguiente
cursor_o_carrera:
	ld a,(0e000h)		;68f7   ; la fase: 0 titulo, 1 apuestas, 2 carrera
	cp 002h		;68fa
	jp z,reloj_de_carrera		;68fc
	ld a,(0e002h)		;68ff   ; 0 parado, 1 en marcha, 2 fijo
	cp 001h		;6902   ; 2: fijo
	jr z,parpadea		;6904
	xor a			;6906   ; empezara encendido
	ld (0e003h),a		;6907   ; cuenta del parpadeo
ensenia_cursor:
	ld hl,0e2feh		;690a   ; Y del cursor
	jr pon_cursor_en_vram		;690d
parpadea:
	ld a,(0e003h)		;690f   ; cuenta del parpadeo
	bit 7,a		;6912   ; apagado
	jr nz,parpadeo_apagado		;6914
	inc a			;6916
	cp 00fh		;6917   ; quince encendido
	jr nz,guarda_parpadeo		;6919
	ld a,080h		;691b
guarda_parpadeo:
	ld (0e003h),a		;691d   ; cuenta del parpadeo
	jr ensenia_cursor		;6920
parpadeo_apagado:
	inc a			;6922
	ld b,a			;6923
	and 07fh		;6924
	cp 005h		;6926   ; y cinco apagado
	ld a,b			;6928
	jr nz,guarda_apagado		;6929
	xor a			;692b
guarda_apagado:
	ld (0e003h),a		;692c   ; cuenta del parpadeo
	jr esconde_cursor		;692f

; ----------------------------------------------------------------------
; ===== EL RELOJ Y LA PISTA =====
; ----------------------------------------------------------------------
reloj_de_carrera:		; Sus segundos duran 36 interrupciones, seis decimas de los de verdad
	ld a,(0e304h)		;6931   ; las partes de segundo
	inc a			;6934
	ld (0e304h),a		;6935   ; las partes de segundo
	cp 024h		;6938   ; 36
	jr nz,mira_pista		;693a
	xor a			;693c
	ld (0e304h),a		;693d   ; las partes de segundo
	ld a,(0e303h)		;6940   ; los segundos
	inc a			;6943   ; los segundos, en decimal
	daa			;6944   ; en decimal
	ld (0e303h),a		;6945   ; los segundos
	cp 060h		;6948
	jr nz,pinta_reloj		;694a
	xor a			;694c
	ld (0e303h),a		;694d   ; los segundos
	ld a,(0e302h)		;6950   ; un minuto
	inc a			;6953
	daa			;6954   ; en decimal
	ld (0e302h),a		;6955   ; los minutos
pinta_reloj:
	ld hl,0e302h		;6958   ; los minutos
	ld de,00305h		;695b   ; fila 3, columna 5
	ld b,000h		;695e   ; sin ceros delante
	ld c,002h		;6960   ; 2 cifras
	call pinta_numero		;6962   ; a la pantalla, como numero
	inc hl			;6965
	ld e,008h		;6966   ; columna 8, con su cero
	ld b,002h		;6968   ; con su cero delante
	call pinta_numero		;696a   ; a la pantalla, como numero
mira_pista:
	ld a,(0e002h)		;696d   ; 0 parado, 1 en marcha, 2 fijo
	cp 002h		;6970   ; la meta ya esta puesta: la pista no se mueve mas
	jr nz,mueve_pista		;6972
	call acaba_tarea		;6974   ; fuera hasta la interrupcion siguiente
mueve_pista:
	ld hl,0e314h		;6977   ; cuenta de la pista
	inc (hl)			;697a
	dec hl			;697b   ; cuenta del cartel y la valla
	inc (hl)			;697c
	ld a,(0e312h)		;697d   ; 1: la pista va al doble
	or a			;6980
	jr nz,pista_rapida		;6981   ; alguno se escapa por la izquierda
	ld a,008h		;6983   ; la valla, un paso cada ocho interrupciones
	call mueve_valla		;6985
	ld a,004h		;6988   ; el publico, que esta mas cerca, cada cuatro
	inc hl			;698a
	call mueve_publico		;698b
	call acaba_tarea		;698e   ; fuera hasta la interrupcion siguiente
pista_rapida:
	ld a,004h		;6991   ; el doble de deprisa
	call mueve_valla		;6993
	ld a,002h		;6996
	inc hl			;6998
	call mueve_publico		;6999
	call acaba_tarea		;699c   ; fuera hasta la interrupcion siguiente
mueve_valla:
	push hl			;699f
	cp (hl)			;69a0
	jr z,mueve_valla_ya		;69a1
	jr c,mueve_valla_ya		;69a3
	pop hl			;69a5
	ret			;69a6
mueve_valla_ya:
	ld a,(0e317h)		;69a7   ; fases de la valla y del publico
	inc a			;69aa   ; dos puntos: un cuarto de caracter
	bit 2,a		;69ab   ; cuatro pasos hacen un caracter
	jp z,guarda_fase		;69ad
	and 0f0h		;69b0   ; la mitad alta
	push af			;69b2
	ld a,(0e318h)		;69b3   ; los caracteres que lleva corridos la pista
	inc a			;69b6
	ld (0e318h),a		;69b7   ; un caracter mas de carrera
	ld a,(0e2b4h)		;69ba   ; el cartel que esta pasando
	cp 060h		;69bd   ; la meta es el ultimo cartel
	jr z,fase_de_la_valla		;69bf
	ld a,(0e316h)		;69c1   ; hay cartel en pantalla
	or a			;69c4   ; aun se ve el anterior
	jr nz,fase_de_la_valla		;69c5
	ld a,(0e318h)		;69c7   ; los caracteres que lleva corridos la pista
	ld b,018h		;69ca   ; el cartel sale 24 caracteres antes de donde cuenta
	add a,b			;69cc
	cp 028h		;69cd   ; 400 metros: 40 caracteres
	jr z,cartel_400		;69cf
	cp 050h		;69d1   ; 800
	jr z,cartel_800		;69d3
	cp 078h		;69d5   ; 1.200
	jr z,cartel_1200		;69d7
	cp 0a0h		;69d9   ; 1.600
	jr z,cartel_1600		;69db
	cp 0c8h		;69dd   ; 2.000
	jr z,cartel_2000		;69df
	cp 0f0h		;69e1   ; 2.400
	jr nz,fase_de_la_valla		;69e3
cartel_de_meta:
	ld hl,06b8ch		;69e5
	jr pon_cartel		;69e8   ; a ponerlo
cartel_400:
	ld hl,06b5ah		;69ea
	jr pon_cartel		;69ed   ; a ponerlo
cartel_800:
	ld hl,06b64h		;69ef
	jr pon_cartel		;69f2   ; a ponerlo
cartel_1200:
	call distancia_de_la_carrera		;69f4
	cp 001h		;69f7   ; si la carrera es de 1.200, la meta
	jr z,cartel_de_meta		;69f9
	ld hl,06b6eh		;69fb
	jr pon_cartel		;69fe   ; a ponerlo
cartel_1600:
	call distancia_de_la_carrera		;6a00
	cp 002h		;6a03   ; de 1.600
	jr z,cartel_de_meta		;6a05
	ld hl,06b78h		;6a07
	jr pon_cartel		;6a0a   ; a ponerlo
cartel_2000:
	call distancia_de_la_carrera		;6a0c
	cp 003h		;6a0f   ; de 2.000
	jr z,cartel_de_meta		;6a11
	ld hl,06b82h		;6a13
pon_cartel:
	ld de,0e2b4h		;6a16   ; el cartel que esta pasando
	ld bc,0000ah		;6a19   ; 10 bytes
	ldir		;6a1c   ; lo copia
	ld hl,00dffh		;6a1e   ; entra por la izquierda
	ld (0e315h),hl		;6a21   ; columna del cartel
fase_de_la_valla:
	pop af			;6a24
guarda_fase:
	ld (0e317h),a		;6a25   ; fases de la valla y del publico
	and 00fh		;6a28   ; en que cuarto de caracter va
	or a			;6a2a
	jr z,valla_0		;6a2b
	cp 001h		;6a2d
	jr z,valla_1		;6a2f
	cp 002h		;6a31
	jr z,valla_2		;6a33
	ld a,04dh		;6a35   ; el cuarto dibujo de la valla
	jp pinta_valla		;6a37   ; a pintarla
valla_1:
	ld a,04bh		;6a3a
	jp pinta_valla		;6a3c   ; a pintarla
valla_0:
	ld a,(0e316h)		;6a3f   ; hay cartel en pantalla
	or a			;6a42
	ld a,04ah		;6a43
	jr z,pinta_valla		;6a45   ; a pintarla
	ld a,(0e315h)		;6a47   ; columna del cartel
	inc a			;6a4a   ; el cartel, una columna a la derecha
	ld (0e315h),a		;6a4b   ; columna del cartel
	ld hl,0e2b4h		;6a4e   ; el cartel que esta pasando
	ld a,04ah		;6a51
	jr pinta_cartel		;6a53
valla_2:
	ld a,(0e316h)		;6a55   ; hay cartel en pantalla
	or a			;6a58
	ld a,04ch		;6a59
	jr z,pinta_valla		;6a5b   ; a pintarla
	ld hl,0e2b9h		;6a5d   ; el cartel, corrido medio caracter
pinta_cartel:
	push af			;6a60
	push hl			;6a61
	ld hl,0e234h		;6a62   ; una fila en blanco
	ld de,0e235h		;6a65
	ld bc,0001fh		;6a68   ; 31 bytes
	ld (hl),067h		;6a6b
	ldir		;6a6d   ; lo repite hasta el final
	pop de			;6a6f
	ld hl,(0e315h)		;6a70   ; columna del cartel
	ld h,000h		;6a73
	ld bc,0e234h		;6a75   ; las 28 parejas
	add hl,bc			;6a78
	ld b,005h		;6a79   ; cinco caracteres
copia_cartel:
	ld a,(de)			;6a7b
	ld (hl),a			;6a7c
	inc l			;6a7d
	inc de			;6a7e
	ld a,l			;6a7f
	or a			;6a80
	jr z,cartel_copiado		;6a81   ; se sale por la derecha
	dec b			;6a83
	jr nz,copia_cartel		;6a84   ; hasta acabar
cartel_copiado:
	pop af			;6a86
pinta_valla:
	ld hl,0e254h		;6a87   ; la fila de la valla, toda igual
	ld de,0e255h		;6a8a
	ld bc,0001fh		;6a8d   ; 31 bytes
	ld (hl),a			;6a90
	ldir		;6a91   ; lo repite hasta el final
	ld hl,0e234h		;6a93   ; las 28 parejas
	ld de,00d00h		;6a96   ; filas 13 y 14
	ld bc,00040h		;6a99   ; 64 caracteres
	call pinta		;6a9c   ; a la pantalla
	ld a,(0e315h)		;6a9f   ; columna del cartel
	cp 01fh		;6aa2   ; el cartel ha salido de la pantalla
	jr nz,mira_si_es_la_meta		;6aa4
	xor a			;6aa6   ; no hay cartel
	ld (0e316h),a		;6aa7   ; hay cartel en pantalla
	ld a,067h		;6aaa
	ld (0e253h),a		;6aac
mira_si_es_la_meta:
	ld a,(0e2b4h)		;6aaf   ; el cartel que esta pasando
	cp 060h		;6ab2   ; empieza por "GO": la meta
	jr nz,valla_fin		;6ab4
	ld a,(0e315h)		;6ab6   ; columna del cartel
	cp 001h		;6ab9
	jr nz,valla_fin		;6abb
	call pinta_meta		;6abd   ; la raya en el cesped
	ld a,002h		;6ac0   ; y la pista se para: ahora corren ellos
	ld (0e002h),a		;6ac2   ; 0 parado, 1 en marcha, 2 fijo
valla_fin:
	pop hl			;6ac5
	ld (hl),000h		;6ac6
	ret			;6ac8
mueve_publico:
	cp (hl)			;6ac9
	jr z,mueve_publico_ya		;6aca
	jr c,mueve_publico_ya		;6acc
	ret			;6ace
mueve_publico_ya:
	ld (hl),000h		;6acf
	ld a,(0e317h)		;6ad1   ; fases de la valla y del publico
	add a,010h		;6ad4   ; cuatro pasos por caracter, en la mitad alta
	bit 6,a		;6ad6
	jr z,guarda_fase_publico		;6ad8
	and 00fh		;6ada
guarda_fase_publico:
	ld (0e317h),a		;6adc   ; fases de la valla y del publico
	srl a		;6adf   ; la mitad alta del byte
	srl a		;6ae1
	srl a		;6ae3
	srl a		;6ae5
	ld b,06ch		;6ae7   ; los cuatro dibujos de la baranda
	ld hl,06b96h		;6ae9   ; las cabezas del publico, enteras...
	or a			;6aec
	jr z,publico_un_caracter		;6aed
	ld b,06eh		;6aef
	cp 002h		;6af1
	jr z,publico_un_caracter		;6af3
	ld b,06dh		;6af5
	ld hl,06ba6h		;6af7   ; ...o corridas medio caracter
	cp 001h		;6afa
	jr z,publico_desde		;6afc
	ld b,06fh		;6afe
	jr publico_desde		;6b00
publico_un_caracter:
	ld a,(0e31ah)		;6b02   ; por que caracter empieza el publico
	inc a			;6b05   ; empezar un caracter mas alla mueve las cabezas a la izquierda, y la baranda va a la derecha: van y vienen
	ld (0e31ah),a		;6b06   ; por que caracter empieza el publico
publico_desde:
	ld a,(0e31ah)		;6b09   ; por que caracter empieza el publico
	and 007h		;6b0c   ; se repiten cada ocho
publico_empieza:
	or a			;6b0e
	jr z,pinta_publico		;6b0f
	inc hl			;6b11
	dec a			;6b12
	jr publico_empieza		;6b13
pinta_publico:
	push bc			;6b15
	ld a,004h		;6b16   ; cuatro veces ocho caracteres
	ld de,0e294h		;6b18
	ld bc,00008h		;6b1b   ; 8 bytes
copia_publico:
	ldir		;6b1e   ; lo copia
	ld bc,00008h		;6b20
	or a			;6b23
	sbc hl,bc		;6b24
	dec a			;6b26
	jr nz,copia_publico		;6b27   ; hasta acabar
	pop bc			;6b29
	ld a,b			;6b2a
	ld hl,0e274h		;6b2b
	ld de,0e275h		;6b2e
	ld bc,0001fh		;6b31   ; 31 bytes
	ld (hl),a			;6b34
	ldir		;6b35   ; lo repite hasta el final
	ld hl,0e274h		;6b37
	ld de,01600h		;6b3a   ; filas 22 y 23
	ld bc,00040h		;6b3d   ; 64 caracteres
	call pinta		;6b40   ; a la pantalla
	ret			;6b43
distancia_de_la_carrera:		; A = 1 a 4: 1.200, 1.600, 2.000, 2.400
	ld a,(0e008h)		;6b44   ; distancia y clase de la carrera
	srl a		;6b47   ; la mitad alta del byte
	srl a		;6b49
	srl a		;6b4b
	srl a		;6b4d
	ret			;6b4f

; ----------------------------------------------------------------------
; DATOS r_cartel_salida: El cartel de salida, dos veces: entero y corrido
;   medio caracter
;   0x6b50..0x6b5a  (10 bytes)
DATA_r_cartel_salida:
	defb 017h,018h,019h,01ah,067h	; 6b50
	defb 01bh,01ch,01dh,01eh,01fh	; 6b55

; ----------------------------------------------------------------------
; DATOS r_carteles: Los carteles: 400, 800, 1200, 1600, 2000 y la meta, cada
;   uno dos veces
;   0x6b5a..0x6b96  (60 bytes)
DATA_r_carteles:
	defb 051h,04eh,04eh,067h,067h,052h,053h,04fh,050h,067h	; 6b5a  QNNggRSOPg
	defb 054h,04eh,04eh,067h,067h,055h,056h,04fh,050h,067h	; 6b64  TNNggUVOPg
	defb 057h,05bh,04eh,04eh,067h,058h,059h,05ch,04fh,050h	; 6b6e  W[NNgXY\OP
	defb 057h,05dh,04eh,04eh,067h,058h,05ah,05eh,04fh,050h	; 6b78  W]NNgXZ^OP
	defb 05bh,04eh,04eh,04eh,067h,05fh,05ch,04fh,04fh,050h	; 6b82  [NNNg_\OOP
	defb 060h,061h,062h,067h,067h,063h,064h,065h,066h,067h	; 6b8c  `abggcdefg

; ----------------------------------------------------------------------
; DATOS r_publico: Las cabezas del publico, enteras y corridas medio caracter,
;   con ocho de mas para poder empezar en cualquiera
;   0x6b96..0x6bb6  (32 bytes)
DATA_r_publico:
	defb 070h,071h,072h,073h,074h,075h,076h,077h	; 6b96  pqrstuvw
	defb 070h,071h,072h,073h,074h,075h,076h,077h	; 6b9e  pqrstuvw
	defb 078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; 6ba6  xyz{|}~.
	defb 078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; 6bae  xyz{|}~.

; ======================================================================
; CODIGO 0x6bb6..0x6c3d  (135 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LISTAS DE TEXTO =====
; ----------------------------------------------------------------------
pinta_lista:		; Varios textos: columna, fila, cuantos (dos bytes) y los caracteres; 0xFF acaba
	ld a,(hl)			;6bb6
	cp 0ffh		;6bb7
	ret z			;6bb9
	ld e,(hl)			;6bba
	inc hl			;6bbb
	ld d,(hl)			;6bbc
	inc hl			;6bbd
	ld c,(hl)			;6bbe
	inc hl			;6bbf
	ld b,(hl)			;6bc0
	inc hl			;6bc1
	call pinta		;6bc2   ; a la pantalla
	add hl,bc			;6bc5
	jr pinta_lista		;6bc6   ; los textos
pinta_titulo:
	ld hl,06c3dh		;6bc8
	call pinta_lista		;6bcb   ; los textos
	ret			;6bce
pinta_cuadro_de_letras:		; Los numeros de los jugadores y las 88 letras con las que se escribe el nombre
	ld hl,06d11h		;6bcf
	call pinta_lista		;6bd2   ; los textos
	ld a,031h		;6bd5
	ld (0e01ah),a		;6bd7   ; la letra
	ld hl,0e01ah		;6bda   ; la letra
	ld de,00702h		;6bdd   ; fila 7, columna 2
	ld bc,00001h		;6be0   ; un caracter
pinta_numero_de_jugador:
	call pinta		;6be3   ; a la pantalla
	inc (hl)			;6be6
	inc d			;6be7   ; cada dos filas
	inc d			;6be8
	ld a,(0e001h)		;6be9   ; cuantos juegan; 0, demostracion
	or 030h		;6bec   ; a caracter
	cp (hl)			;6bee
	jr nc,pinta_numero_de_jugador		;6bef
	ld hl,0e00ah		;6bf1   ; una fila de letras
	ld de,0e00bh		;6bf4
	ld bc,0000fh		;6bf7   ; 15 bytes
	ld (hl),020h		;6bfa   ; espacios entre letra y letra
	ldir		;6bfc   ; lo repite hasta el final
	ld a,080h		;6bfe   ; la primera letra
	ld (0e01ah),a		;6c00   ; la letra
	ld a,00bh		;6c03   ; once filas
	ld (0e01bh),a		;6c05   ; las filas que quedan
	ld de,0020eh		;6c08
pinta_fila_de_letras:
	ld b,008h		;6c0b   ; ocho por fila
	ld hl,0e00ah		;6c0d   ; una fila de letras
	ld a,(0e01ah)		;6c10   ; la letra
pon_letra:
	ld (hl),a			;6c13
	add a,010h		;6c14   ; la columna siguiente
	inc hl			;6c16
	inc hl			;6c17
	dec b			;6c18
	jr nz,pon_letra		;6c19   ; hasta acabar
	and 00fh		;6c1b
	or 080h		;6c1d   ; la fila siguiente
	inc a			;6c1f
	ld (0e01ah),a		;6c20   ; la letra
	ld hl,0e00ah		;6c23   ; una fila de letras
	ld bc,00010h		;6c26   ; 16 caracteres
	call pinta		;6c29   ; a la pantalla
	ld a,001h		;6c2c   ; deja sitio a las otras tareas
	call duerme		;6c2e   ; mientras, trabajan las otras
	inc d			;6c31
	inc d			;6c32
	ld a,(0e01bh)		;6c33   ; las filas que quedan
	dec a			;6c36
	ld (0e01bh),a		;6c37   ; las filas que quedan
	jr nz,pinta_fila_de_letras		;6c3a
	ret			;6c3c

; ----------------------------------------------------------------------
; DATOS t_titulo: El rotulo, en cuatro filas; "(c) 1984 TSUKUDA ORIJINARU",
;   "(c) 1985 PONII", el logotipo de PONYCA y "NANNIN DE ASOBIMASU KA":
;   cuantos juegan
;   0x6c3d..0x6d11  (212 bytes)
DATA_t_titulo:
	defb 003h,004h,01bh,000h,000h,001h,002h,020h,020h,010h,020h,020h,020h,020h,020h,020h	; 6c3d  .......  .      
	defb 020h,017h,017h,020h,017h,017h,020h,020h,010h,020h,017h,017h,020h,020h,020h,003h	; 6c4d   .. ..  . ..   .
	defb 005h,01bh,000h,003h,004h,005h,00bh,020h,011h,020h,020h,016h,008h,018h,016h,008h	; 6c5d  ....... .  .....
	defb 018h,01bh,01ch,01dh,020h,020h,020h,023h,024h,025h,020h,020h,020h,020h,003h,006h	; 6c6d  ....   #$%    ..
	defb 01bh,000h,006h,007h,008h,00ch,00dh,012h,020h,013h,020h,020h,019h,016h,008h,019h	; 6c7d  ........ .  ....
	defb 01eh,01fh,021h,016h,029h,008h,012h,026h,020h,016h,029h,008h,020h,003h,007h,01bh	; 6c8d  ..!.)..& .). ...
	defb 000h,009h,00ah,020h,00eh,00fh,014h,015h,00ah,01ah,015h,00ah,01ah,015h,00ah,01ah	; 6c9d  ... ............
	defb 022h,00ah,020h,020h,020h,027h,028h,025h,020h,020h,02ah,02bh,009h,00bh,00eh,000h	; 6cad  ".   '(%  *+....
	defb 08fh,031h,039h,038h,034h,020h,0b2h,092h,0c5h,084h,086h,0b6h,0c0h,087h,009h,00dh	; 6cbd  .1984 ..........
	defb 009h,000h,08fh,031h,039h,038h,035h,020h,0e9h,0c1h,098h,00ch,00eh,003h,000h,03ah	; 6ccd  ...1985 .......:
	defb 03bh,03ch,00ch,00fh,003h,000h,03dh,03eh,03fh,00ah,014h,00ch,000h,0c0h,097h,0c1h	; 6cdd  ;<....=>?.......
	defb 097h,0c8h,020h,080h,0a4h,0d6h,0e0h,0a2h,090h,005h,016h,016h,000h,031h,020h,020h	; 6ced  .. ..........1  
	defb 032h,020h,020h,033h,020h,020h,034h,020h,020h,035h,020h,020h,036h,020h,020h,037h	; 6cfd  2  3  4  5  6  7
	defb 020h,020h,038h,0ffh	; 6d0d

; ----------------------------------------------------------------------
; DATOS t_nombres: "CHARENJI DAABII" y "ANATA NO ONAMAE WA": como se llama
;   0x6d11..0x6d2e  (29 bytes)
DATA_t_nombres:
	defb 002h,001h,00ah,000h,0b1h,0f1h,088h,097h,0b6h,020h,0c5h,098h,0d6h,098h,002h,004h	; 6d11  ......... ......
	defb 00ah,000h,080h,0c0h,0b0h,0c4h,020h,084h,0c0h,0e0h,083h,0d0h,0ffh	; 6d21  ...... ......

; ----------------------------------------------------------------------
; DATOS r_carreras: Las 48 carreras de la temporada, ocho por fila: distancia
;   (1 a 4; 0, a sorteo) y clase
;   0x6d2e..0x6d5e  (48 bytes)
DATA_r_carreras:
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 6d2e  ........
	defb 010h,010h,011h,011h,011h,022h,022h,025h	; 6d36  .....""%
	defb 010h,010h,011h,021h,021h,032h,032h,034h	; 6d3e  ...!!224
	defb 010h,010h,021h,021h,021h,032h,032h,036h	; 6d46  ..!!!226
	defb 003h,003h,001h,001h,001h,002h,002h,004h	; 6d4e  ........
	defb 003h,003h,001h,001h,001h,002h,002h,047h	; 6d56  .......G

; ----------------------------------------------------------------------
; DATOS r_suelto: Un byte que no lee nadie, entre las dos tablas
;   0x6d5e..0x6d5f  (1 bytes)
DATA_r_suelto:
	defb 002h	; 6d5e

; ----------------------------------------------------------------------
; DATOS r_tramos: De donde salen los caballos de cada clase: el ultimo del
;   tramo (dos bytes) y cuantos
;   0x6d5f..0x6d7a  (27 bytes)
DATA_r_tramos:
	defb 07ah,001h,040h	; 6d5f
	defb 05ah,000h,010h	; 6d62
	defb 0eah,000h,018h	; 6d65
	defb 04ah,001h,018h	; 6d68
	defb 05ah,000h,010h	; 6d6b
	defb 07ah,001h,030h	; 6d6e
	defb 07ah,001h,010h	; 6d71
	defb 07ah,001h,010h	; 6d74
	defb 07ah,001h,010h	; 6d77

; ----------------------------------------------------------------------
; DATOS t_carrera: "TAIMU 0'00" y los cinco puestos
;   0x6d7a..0x6d9a  (32 bytes)
DATA_t_carrera:
	defb 002h,003h,008h,000h,0b0h,081h,0e2h,0dah,030h,09fh,030h,030h,010h,003h,00fh,000h	; 6d7a  ........0.00....
	defb 08bh,0dah,0dah,09bh,0dah,0dah,0abh,0dah,0dah,0bbh,0dah,0dah,0cbh,0dah,0dah,0ffh	; 6d8a  ................

; ----------------------------------------------------------------------
; DATOS t_paisaje: Ocho filas de paisaje, 36 bytes cada una
;   0x6d9a..0x6ebb  (289 bytes)
DATA_t_paisaje:
	defb 000h,005h,020h,000h	; 6d9a
	defb 048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,03ah,03bh,03ch,03dh,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,022h,023h,048h	; 6d9e  HHHHHHHHHHHH:;<=HHHHHHHHHHHHH"#H
	defb 000h,006h,020h,000h,048h,048h,048h,048h,048h,048h,048h,048h,048h,048h,03ah,03fh,049h,049h,049h,02fh,03eh,03dh,048h,048h,03ah,03bh,03ch,03dh,048h,026h,026h,026h	; 6dbe  .. .HHHHHHHHHH:?III/>=HH:;<=H&&&
	defb 026h,024h,025h,026h,000h,007h,020h,000h,03ah,03bh,03ch,03dh,048h,048h,048h,048h,03ah,03fh,049h,049h,049h,049h,049h,02fh,049h,049h,03eh,03fh,049h,049h,049h,049h	; 6dde  &$%&.. .:;<=HHHH:?IIIII/II>?IIII
	defb 03eh,027h,027h,027h,027h,027h,027h,027h,000h,008h,020h,000h,049h,049h,049h,049h,03eh,03dh,03ah,03fh,049h,049h,049h,049h,049h,049h,049h,02fh,049h,049h,049h,049h	; 6dfe  >'''''''.. .IIII>=:?IIIIIII/IIII
	defb 049h,049h,049h,049h,049h,028h,028h,028h,028h,028h,028h,028h,000h,009h,020h,000h,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h	; 6e1e  IIIII(((((((.. .)*+)*+)*+)*+)*+)
	defb 02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,02bh,029h,02ah,000h,00ah,020h,000h,02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh	; 6e3e  *+)*+)*+)*+)*+)*.. .,-.-,-.-,-.-
	defb 02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh,02ch,02dh,02eh,02dh,000h,00bh,020h,000h,040h,041h,042h,043h,040h,041h,042h,043h	; 6e5e  ,-.-,-.-,-.-,-.-,-.-.. .@ABC@ABC
	defb 040h,041h,042h,043h,040h,041h,042h,043h,040h,041h,042h,043h,040h,041h,042h,043h,040h,041h,042h,043h,040h,041h,042h,043h,000h,00ch,020h,000h,044h,045h,046h,047h	; 6e7e  @ABC@ABC@ABC@ABC@ABC@ABC.. .DEFG
	defb 044h,045h,046h,047h,044h,045h,046h,047h,044h,045h,046h,047h,044h,045h,046h,047h,044h,045h,046h,047h,044h,045h,046h,047h,044h,045h,046h,047h,0ffh	; 6e9e  DEFGDEFGDEFGDEFGDEFGDEFGDEFG.

; ----------------------------------------------------------------------
; DATOS t_pista: Las cuatro filas que se mueven: cartel, valla, baranda y
;   publico
;   0x6ebb..0x6f4c  (145 bytes)
DATA_t_pista:
	defb 000h,00dh,020h,000h	; 6ebb
	defb 067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,067h,01bh,01ch,01dh,01eh,01fh,067h,067h	; 6ebf  ggggggggggggggggggggggggg.....gg
	defb 000h,00eh,020h,000h,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah	; 6edf  .. .JJJJJJJJJJJJJJJJJJJJJJJJJJJJ
	defb 04ah,04ah,04ah,04ah,000h,016h,020h,000h,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch	; 6eff  JJJJ.. .llllllllllllllllllllllll
	defb 06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,000h,017h,020h,000h,070h,071h,072h,073h,074h,075h,076h,077h,070h,071h,072h,073h,074h,075h,076h,077h,070h,071h,072h,073h	; 6f1f  llllllll.. .pqrstuvwpqrstuvwpqrs
	defb 074h,075h,076h,077h,070h,071h,072h,073h,074h,075h,076h,077h,0ffh	; 6f3f  tuvwpqrstuvw.

; ----------------------------------------------------------------------
; DATOS r_colores: El color de cada dorsal: blanco, negro, rojo, azul,
;   amarillo, verde, naranja y rosa
;   0x6f4c..0x6f54  (8 bytes)
DATA_r_colores:
	defb 00fh,001h,006h,004h,00bh,003h,009h,00dh	; 6f4c  ........

; ----------------------------------------------------------------------
; DATOS t_resultados: Los textos de la pantalla de resultados
;   0x6f54..0x6fe9  (149 bytes)
DATA_6F54:
	defb 002h,003h,008h,000h,031h,0b1h,0f1h,092h,0dah,0dah,0d5h,097h,002h,004h,008h,000h	; 6f54  ....1...........
	defb 032h,0b1h,0f1h,092h,0dah,0dah,0d5h,097h,002h,005h,008h,000h,033h,0b1h,0f1h,092h	; 6f64  2...........3...
	defb 0dah,0dah,0d5h,097h,002h,006h,008h,000h,034h,0b1h,0f1h,092h,0dah,0dah,0d5h,097h	; 6f74  ........4.......
	defb 002h,007h,008h,000h,035h,0b1h,0f1h,092h,0dah,0dah,0d5h,097h,002h,009h,01ch,000h	; 6f84  ....5...........
	defb 080h,0b0h,086h,0dah,0dah,088h,097h,0a1h,0f5h,082h,0d2h,092h,0a1h,091h,0dah,0dah	; 6f94  ................
	defb 0d5h,097h,098h,0dah,0d5h,097h,0dah,0dah,0dah,0dah,0d5h,081h,002h,00bh,005h,000h	; 6fa4  ................
	defb 0e7h,088h,081h,0f0h,098h,00bh,00bh,002h,000h,0e0h,081h,012h,00bh,004h,000h,0d0h	; 6fb4  ................
	defb 081h,0b4h,082h,01bh,00bh,004h,000h,0a9h,082h,093h,081h,002h,015h,015h,000h,0b2h	; 6fc4  ................
	defb 0a6h,0c4h,088h,098h,0a2h,0d0h,0dah,0a2h,081h,099h,0b1h,096h,0dah,084h,0a1h,0b3h	; 6fd4  ................
	defb 092h,0c5h,0a0h,081h,0ffh	; 6fe4

; ----------------------------------------------------------------------
; DATOS t_diferencias: "TAIMU", "HANA", "ATAMA", "KUBI", "TAISA" y "BASHIN"
;   0x6fe9..0x6ffb  (18 bytes)
DATA_t_diferencias:
	defb 0b0h,081h,0e2h	; 6fe9
	defb 0d0h,0c0h,0dah	; 6fec
	defb 080h,0b0h,0e0h	; 6fef
	defb 092h,0d6h,0dah	; 6ff2
	defb 0b0h,081h,0a0h	; 6ff5
	defb 0d5h,0a1h,097h	; 6ff8

; ----------------------------------------------------------------------
; DATOS t_signos: Los minutos y el yen
;   0x6ffb..0x6ffd  (2 bytes)
DATA_t_signos:
	defb 09fh,0deh	; 6ffb

; ----------------------------------------------------------------------
; DATOS r_premios: Lo que cambia el valor segun el puesto, cuatro listas de
;   ocho, las tres ultimas iguales; con el bit 7, resta
;   0x6ffd..0x701d  (32 bytes)
DATA_r_premios:
	defb 010h,008h,004h,002h,001h,000h,081h,082h	; 6ffd  ........
	defb 008h,004h,002h,001h,000h,081h,082h,084h	; 7005  ........
	defb 008h,004h,002h,001h,000h,081h,082h,084h	; 700d  ........
	defb 008h,004h,002h,001h,000h,081h,082h,084h	; 7015  ........

; ----------------------------------------------------------------------
; DATOS t_final: "GEEMU OOBAA", "HASHIBA KIKAKU 1984 NENDO SAKUHIN" y como
;   volver a jugar
;   0x701d..0x7058  (59 bytes)
DATA_t_final:
	defb 00ch,006h,008h,000h,0a8h,098h,0e2h,0dah,084h,098h,0d5h,098h,007h,012h,012h,000h	; 701d  ................
	defb 0d0h,0a1h,0d5h,091h,090h,092h,0dah,031h,039h,038h,034h,0c3h,097h,0c9h,0a0h,092h	; 702d  .......1984.....
	defb 0d1h,097h,006h,016h,014h,000h,0a0h,081h,0a8h,098h,0e2h,0d0h,0dah,0a2h,081h,099h	; 703d  ................
	defb 0b1h,096h,0dah,084h,0a1h,0b3h,092h,0c5h,0a0h,081h,0ffh	; 704d  ...........

; ----------------------------------------------------------------------
; DATOS r_sin_sprites: Y = 0xD0: ningun sprite
;   0x7058..0x7060  (8 bytes)
DATA_r_sin_sprites:
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; 7058  ........

; ----------------------------------------------------------------------
; DATOS r_cursores: Los cursores: jugadores (el 1 y el 8), donde empieza el
;   nombre, letras y apuestas
;   0x7060..0x7072  (18 bytes)
DATA_r_cursores:
	defb 0abh,024h,018h,00fh	; 7060
	defb 0abh,0cch,018h,00fh	; 7064
	defb 004h,007h	; 7068
	defb 0abh,0dch,018h,00fh	; 706a
	defb 06fh,040h,01ch,00fh	; 706e

; ----------------------------------------------------------------------
; DATOS r_caballos: Los dieciseis sprites de la carrera: del caballo 8 al 1,
;   con Y de ocho en ocho y X = 0xF0
;   0x7072..0x70b2  (64 bytes)
DATA_r_caballos:
	defb 0a3h,0f0h,000h,000h,0a3h,000h,004h,000h	; 7072  ........
	defb 09bh,0f0h,000h,000h,09bh,000h,004h,000h	; 707a  ........
	defb 093h,0f0h,000h,000h,093h,000h,004h,000h	; 7082  ........
	defb 08bh,0f0h,000h,000h,08bh,000h,004h,000h	; 708a  ........
	defb 083h,0f0h,000h,000h,083h,000h,004h,000h	; 7092  ........
	defb 07bh,0f0h,000h,000h,07bh,000h,004h,000h	; 709a  {...{...
	defb 073h,0f0h,000h,000h,073h,000h,004h,000h	; 70a2  s...s...
	defb 06bh,0f0h,000h,000h,06bh,000h,004h,000h	; 70aa  k...k...

; ======================================================================
; CODIGO 0x70b2..0x7138  (134 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AZAR =====
; ----------------------------------------------------------------------
azar:		; Dos bytes: el segundo, por cinco y cambiado de signo, se suma al primero. A sale como entro: todos leen 0xE31C antes de llamar y usan el numero anterior
	push af			;70b2
	push bc			;70b3
	ld a,(0e31dh)		;70b4   ; el otro byte del azar
	ld b,a			;70b7
	rlc a		;70b8   ; por cuatro, dando la vuelta
	rlc a		;70ba
	add a,b			;70bc   ; y uno mas
	neg		;70bd
	ld (0e31dh),a		;70bf   ; el otro byte del azar
	ld b,a			;70c2   ; lo suma al otro byte
	ld a,(0e31ch)		;70c3   ; el azar
	add a,b			;70c6
	ld (0e31ch),a		;70c7   ; el azar
	or a			;70ca   ; cualquiera de los dos a cero...
	jr z,azar_del_reloj		;70cb
	ld a,b			;70cd
	or a			;70ce
	jr nz,azar_fin		;70cf
azar_del_reloj:
	ld bc,(0e408h)		;70d1   ; ...y los dos se cogen de la cuenta de interrupciones
	ld (0e31ch),bc		;70d5   ; el azar
azar_fin:
	pop bc			;70d9
	pop af			;70da
	ret			;70db
ordena_por_valor:		; Los 64 caballos, de menos a mas valor; con los bits de los grandes premios incluidos
	ld ix,0e08ch		;70dc   ; los 64 caballos
	ld b,000h		;70e0
	ld c,03fh		;70e2   ; 63 comparaciones
compara_valor:
	ld a,(ix+002h)		;70e4
	cp (ix+008h)		;70e7   ; el de la ficha siguiente
	jr z,valor_siguiente		;70ea
	jr c,valor_siguiente		;70ec
	ld b,001h		;70ee
	push bc			;70f0
	push ix		;70f1
	pop hl			;70f3
	ld de,0e00ah		;70f4   ; sitio para el cambio
	ld bc,0000ch		;70f7   ; los dos, a un lado
	ldir		;70fa   ; lo copia
	push ix		;70fc
	pop de			;70fe
	ld hl,0e010h		;70ff   ; la segunda ficha
	ld bc,00006h		;7102   ; 6 bytes
	ldir		;7105   ; y de vuelta, cambiados
	ld hl,0e00ah		;7107   ; sitio para el cambio
	ld bc,00006h		;710a   ; 6 bytes
	ldir		;710d   ; lo copia
	pop bc			;710f
valor_siguiente:
	ld de,00006h		;7110   ; seis bytes por caballo
	add ix,de		;7113
	dec c			;7115
	jr nz,compara_valor		;7116   ; hasta acabar
	ld a,b			;7118
	or a			;7119
	jr nz,ordena_por_valor		;711a
	ret			;711c
mira_mandos:		; Lee los mandos y remueve el azar: cuanto se tarda en pulsar cambia lo que saldra
	push hl			;711d
	ld hl,(0e31ch)		;711e   ; el azar
	inc h			;7121   ; 257 mas cada vez
	inc hl			;7122
	ld (0e31ch),hl		;7123   ; el azar
	call lee_mandos		;7126
	ld a,(0e400h)		;7129   ; lo que hay pulsado
	or a			;712c
	jr nz,mira_mandos_fin		;712d   ; el teclado o el mando 1
	ld a,(0e401h)		;712f   ; o el mando 2 y los cursores
	ld (0e400h),a		;7132   ; lo que hay pulsado
mira_mandos_fin:
	or a			;7135
	pop hl			;7136
	ret			;7137

; ----------------------------------------------------------------------
; DATOS s_error: Sonido 1: no se puede
;   0x7138..0x713d  (5 bytes)
DATA_s_error:
	defb 050h,028h	; 7138
	defb 0afh,028h	; 713a
	defb 0ffh	; 713c

; ----------------------------------------------------------------------
; DATOS s_entrada: Sonidos 2 y 3: la entrada en los cajones
;   0x713d..0x71c0  (131 bytes)
DATA_s_entrada:
	defb 090h,023h	; 713d
	defb 04fh,000h	; 713f
	defb 092h,028h	; 7141
	defb 04fh,000h	; 7143
	defb 092h,030h	; 7145
	defb 04fh,000h	; 7147
	defb 090h,033h	; 7149
	defb 04fh,000h	; 714b
	defb 042h,033h	; 714d
	defb 02fh,000h	; 714f
	defb 052h,033h	; 7151
	defb 02fh,000h	; 7153
	defb 090h,033h	; 7155
	defb 04fh,000h	; 7157
	defb 090h,030h	; 7159
	defb 04fh,000h	; 715b
	defb 042h,030h	; 715d
	defb 02fh,000h	; 715f
	defb 052h,030h	; 7161
	defb 02fh,000h	; 7163
	defb 090h,030h	; 7165
	defb 04fh,000h	; 7167
	defb 090h,028h	; 7169
	defb 04fh,000h	; 716b
	defb 090h,030h	; 716d
	defb 04fh,000h	; 716f
	defb 090h,028h	; 7171
	defb 04fh,000h	; 7173
	defb 0f0h,023h	; 7175
	defb 0f0h,023h	; 7177
	defb 0a0h,023h	; 7179
	defb 0cfh,000h	; 717b
	defb 0cfh,000h	; 717d
	defb 080h,023h	; 717f
	defb 04fh,000h	; 7181
	defb 082h,028h	; 7183
	defb 04fh,000h	; 7185
	defb 082h,030h	; 7187
	defb 04fh,000h	; 7189
	defb 080h,033h	; 718b
	defb 04fh,000h	; 718d
	defb 042h,033h	; 718f
	defb 02fh,000h	; 7191
	defb 042h,033h	; 7193
	defb 02fh,000h	; 7195
	defb 080h,033h	; 7197
	defb 04fh,000h	; 7199
	defb 080h,030h	; 719b
	defb 04fh,000h	; 719d
	defb 080h,030h	; 719f
	defb 05fh,000h	; 71a1
	defb 080h,030h	; 71a3
	defb 05fh,000h	; 71a5
	defb 080h,023h	; 71a7
	defb 06fh,000h	; 71a9
	defb 080h,023h	; 71ab
	defb 06fh,000h	; 71ad
	defb 080h,023h	; 71af
	defb 07fh,000h	; 71b1
	defb 0f0h,028h	; 71b3
	defb 0a1h,028h	; 71b5
	defb 0a2h,028h	; 71b7
	defb 0a3h,028h	; 71b9
	defb 0a4h,028h	; 71bb
	defb 0a5h,028h	; 71bd
	defb 0ffh	; 71bf

; ----------------------------------------------------------------------
; DATOS s_galope: Sonido 4: el galope
;   0x71c0..0x71c5  (5 bytes)
DATA_s_galope:
	defb 020h,000h	; 71c0
	defb 01fh,000h	; 71c2
	defb 0ffh	; 71c4

; ----------------------------------------------------------------------
; DATOS s_salida: Sonido 5: la salida. El juego la corta a las cuatro
;   interrupciones
;   0x71c5..0x721e  (89 bytes)
DATA_s_salida:
	defb 063h,00ah	; 71c5
	defb 04fh,000h	; 71c7
	defb 063h,00ah	; 71c9
	defb 04fh,000h	; 71cb
	defb 0c2h,00ah	; 71cd
	defb 08fh,000h	; 71cf
	defb 063h,00ah	; 71d1
	defb 04fh,000h	; 71d3
	defb 063h,00ah	; 71d5
	defb 04fh,000h	; 71d7
	defb 0c2h,00ah	; 71d9
	defb 08fh,000h	; 71db
	defb 0f1h,010h	; 71dd
	defb 05fh,000h	; 71df
	defb 062h,010h	; 71e1
	defb 04fh,000h	; 71e3
	defb 062h,010h	; 71e5
	defb 04fh,000h	; 71e7
	defb 0f1h,00ah	; 71e9
	defb 0e1h,00ah	; 71eb
	defb 011h,00ah	; 71ed
	defb 0afh,000h	; 71ef
	defb 0a1h,010h	; 71f1
	defb 0afh,000h	; 71f3
	defb 0a1h,010h	; 71f5
	defb 0afh,000h	; 71f7
	defb 063h,00ah	; 71f9
	defb 04fh,000h	; 71fb
	defb 0f1h,00ah	; 71fd
	defb 05fh,000h	; 71ff
	defb 063h,007h	; 7201
	defb 04fh,000h	; 7203
	defb 062h,005h	; 7205
	defb 04fh,000h	; 7207
	defb 063h,005h	; 7209
	defb 04fh,000h	; 720b
	defb 062h,007h	; 720d
	defb 04fh,000h	; 720f
	defb 063h,005h	; 7211
	defb 04fh,000h	; 7213
	defb 0f1h,00ah	; 7215
	defb 0f1h,00ah	; 7217
	defb 052h,00ah	; 7219
	defb 05fh,000h	; 721b
	defb 0f8h	; 721d

; ----------------------------------------------------------------------
; DATOS s_cursor: Sonido 6: el cursor
;   0x721e..0x7223  (5 bytes)
DATA_s_cursor:
	defb 040h,018h	; 721e
	defb 0afh,018h	; 7220
	defb 0ffh	; 7222

; ----------------------------------------------------------------------
; DATOS s_vacio: Sonidos 7 a 9: nada
;   0x7223..0x7224  (1 bytes)
DATA_s_vacio:
	defb 0ffh	; 7223

; ----------------------------------------------------------------------
; DATOS relleno_3: Relleno. Nada lo lee
;   0x7224..0x7800  (1500 bytes)
DATA_relleno_3:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,020h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7224  ...... .........
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,010h,0ffh	; 7234  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7244  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7254  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7264  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7274  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7284  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7294  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 72a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 72b4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 72c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 72d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 72e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 72f4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7304  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7314  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7324  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7334  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7344  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7354  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7364  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7374  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7384  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7394  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 73a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 73b4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 73c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 73d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 73e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 73f4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7404  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7414  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7424  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7434  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7444  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7454  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7464  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7474  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7484  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7494  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 74a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 74b4  ................
	defb 002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 74c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 74d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0efh,000h	; 74e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 74f4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7504  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7514  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7524  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7534  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7544  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7554  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7564  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7574  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7584  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7594  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 75a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 75b4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 75c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 75d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 75e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 75f4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7604  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7614  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,020h,0ffh,0ffh,000h,0ffh,000h	; 7624  .......... .....
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7634  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7644  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7654  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7664  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7674  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7684  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7694  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 76a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 76b4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 76c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 76d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 76e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 76f4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7704  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7714  ................
	defb 000h,0ffh,000h,0ffh,000h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7724  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,010h,0ffh,000h,0ffh	; 7734  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7744  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7754  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7764  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7774  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 7784  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 7794  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 77a4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 77b4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 77c4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 77d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h	; 77e4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 77f4  ............

; ----------------------------------------------------------------------
; DATOS g_rotulo: Caracteres 0x00 a 0x7F: el rotulo del titulo, cifras,
;   carteles, valla, cesped y publico
;   0x7800..0x7c00  (1024 bytes)
DATA_g_rotulo:
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; 7800  ........
	defb 000h,000h,000h,000h,000h,000h,003h,0ffh	; 7808  ........
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; 7810  ........
	defb 07fh,03fh,01fh,00fh,007h,003h,000h,000h	; 7818  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,03fh,03fh	; 7820  .....???
	defb 0e0h,0f0h,0f8h,0fch,000h,000h,000h,000h	; 7828  ........
	defb 0ffh,07fh,03fh,01fh,00fh,007h,000h,000h	; 7830  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh	; 7838  ........
	defb 0e0h,0f0h,0f8h,0fch,0feh,0ffh,000h,000h	; 7840  ........
	defb 001h,007h,0ffh,07fh,03fh,01fh,00fh,007h	; 7848  ....?...
	defb 0feh,0feh,0fch,0fch,0f8h,0f0h,0c0h,000h	; 7850  ........
	defb 000h,000h,000h,010h,018h,01ch,01eh,01fh	; 7858  ........
	defb 0ffh,07fh,03fh,01fh,00fh,00fh,00fh,00fh	; 7860  ..?.....
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0fch	; 7868  ........
	defb 00fh,00fh,007h,003h,001h,000h,000h,000h	; 7870  ........
	defb 0f8h,0f0h,0e0h,0e0h,0e0h,0e0h,060h,020h	; 7878  ......` 
	defb 000h,000h,000h,000h,000h,000h,020h,030h	; 7880  ...... 0
	defb 038h,03ch,03eh,03fh,03fh,03fh,03fh,03fh	; 7888  8<>?????
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; 7890  ????????
	defb 020h,030h,038h,03ch,03eh,07fh,07fh,0ffh	; 7898   08<>...
	defb 03fh,03fh,03fh,03fh,03fh,03fh,01fh,00fh	; 78a0  ??????..
	defb 001h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78a8  ........
	defb 03fh,01fh,00fh,007h,003h,001h,000h,000h	; 78b0  ?.......
	defb 080h,0c0h,0e0h,070h,038h,01ch,00ch,004h	; 78b8  ...p8...
	defb 020h,030h,038h,03ch,03eh,03fh,03fh,03fh	; 78c0   08<>???
	defb 03fh,03fh,03fh,03fh,03fh,07fh,07fh,0ffh	; 78c8  ?????...
	defb 000h,000h,03fh,01fh,00fh,007h,003h,001h	; 78d0  ..?.....
	defb 001h,003h,007h,00fh,01fh,03fh,03fh,03fh	; 78d8  .....???
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0e0h,0f0h	; 78e0  ........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,03fh,03fh	; 78e8  ......??
	defb 03fh,03fh,03fh,039h,030h,020h,000h,000h	; 78f0  ???90 ..
	defb 0f8h,0fch,0feh,0ffh,0ffh,07fh,03fh,01fh	; 78f8  ......?.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7900  ........
	defb 03fh,03fh,03fh,03fh,0bfh,0ffh,0ffh,0ffh	; 7908  ????....
	defb 00fh,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7910  ........
	defb 038h,03ch,03fh,03fh,03fh,03fh,03fh,03fh	; 7918  8<??????
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7920  ........
	defb 000h,000h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 7928  ........
	defb 000h,000h,000h,000h,000h,080h,080h,0c0h	; 7930  ........
	defb 01fh,01fh,00fh,00fh,007h,003h,000h,000h	; 7938  ........
	defb 0e0h,0f8h,0ffh,0ffh,0ffh,0ffh,0ffh,03fh	; 7940  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; 7948  ........
	defb 000h,000h,000h,000h,01fh,004h,004h,004h	; 7950  ........
	defb 000h,000h,000h,000h,07ch,054h,054h,054h	; 7958  ....|TTT
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7960  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7968  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7970  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7978  ........
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; 7980  ..&ccc2.
	defb 000h,018h,038h,018h,018h,018h,018h,07eh	; 7988  ..8....~
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; 7990  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; 7998  .?....c>
	defb 000h,00eh,01eh,036h,066h,046h,07fh,006h	; 79a0  ...6fF..
	defb 000h,07fh,060h,07eh,003h,003h,063h,03eh	; 79a8  ..`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; 79b0  ..0`~cc>
	defb 000h,03fh,063h,006h,00ch,018h,018h,018h	; 79b8  .?c.....
	defb 000h,03eh,061h,079h,03eh,04fh,043h,03eh	; 79c0  .>ay>OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; 79c8  .>cc?..<
	defb 000h,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 79d0  .?......
	defb 000h,001h,083h,0e7h,0e7h,0e7h,083h,001h	; 79d8  ........
	defb 000h,0fch,0feh,0ffh,0c0h,0ffh,0feh,0fch	; 79e0  ........
	defb 000h,0eeh,0aah,0eah,08ah,08eh,000h,000h	; 79e8  ........
	defb 000h,095h,0d5h,0b7h,092h,092h,000h,000h	; 79f0  ........
	defb 000h,077h,045h,045h,047h,075h,000h,000h	; 79f8  .wEEGu..
	defb 000h,000h,000h,000h,034h,0ach,043h,040h	; 7a00  ....4.C@
	defb 001h,003h,007h,00fh,01fh,00ch,000h,003h	; 7a08  ........
	defb 000h,000h,000h,001h,0c0h,000h,000h,000h	; 7a10  ........
	defb 000h,080h,0e0h,060h,080h,0f8h,0fch,0cch	; 7a18  ...`....
	defb 000h,000h,000h,00ch,07fh,0ffh,0ffh,0ffh	; 7a20  ........
	defb 0e0h,0c0h,0e0h,080h,018h,0e0h,0c1h,0feh	; 7a28  ........
	defb 01eh,001h,000h,000h,000h,000h,080h,000h	; 7a30  ........
	defb 00fh,000h,007h,01bh,001h,000h,000h,007h	; 7a38  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7a40  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7a48  ........
	defb 0ffh,0ffh,081h,081h,081h,081h,081h,081h	; 7a50  ........
	defb 0ffh,0ffh,060h,060h,060h,060h,060h,060h	; 7a58  ..``````
	defb 0ffh,0ffh,018h,018h,018h,018h,018h,018h	; 7a60  ........
	defb 0ffh,0ffh,006h,006h,006h,006h,006h,006h	; 7a68  ........
	defb 0ffh,0ffh,0c3h,099h,0bdh,0bdh,099h,0c3h	; 7a70  ........
	defb 0ffh,0ffh,03ch,099h,0dbh,0dbh,099h,03ch	; 7a78  ..<....<
	defb 0f0h,0f0h,030h,090h,0d0h,0d0h,090h,030h	; 7a80  ..0....0
	defb 0ffh,0ffh,0f3h,0e3h,0cbh,09bh,081h,0fbh	; 7a88  ........
	defb 00fh,00fh,00fh,00eh,00ch,009h,008h,00fh	; 7a90  ........
	defb 0ffh,0ffh,03ch,039h,0bbh,0bbh,019h,0bch	; 7a98  ..<9....
	defb 0ffh,0ffh,0c3h,099h,0c3h,099h,099h,0c3h	; 7aa0  ........
	defb 00fh,00fh,00ch,009h,00ch,009h,009h,00ch	; 7aa8  ........
	defb 0ffh,0ffh,03ch,099h,03bh,09bh,099h,03ch	; 7ab0  ..<.;..<
	defb 0ffh,0ffh,0f7h,0e7h,0f7h,0f7h,0f7h,0e3h	; 7ab8  ........
	defb 00fh,00fh,00fh,00eh,00fh,00fh,00fh,00eh	; 7ac0  ........
	defb 0ffh,0ffh,07ch,079h,07fh,07eh,07ch,038h	; 7ac8  ..|y.~|8
	defb 0ffh,0ffh,07ch,079h,078h,07bh,079h,03ch	; 7ad0  ..|yx{y<
	defb 0ffh,0ffh,0c3h,099h,0f3h,0e7h,0cfh,081h	; 7ad8  ........
	defb 0ffh,0ffh,03ch,099h,03bh,07bh,0f9h,01ch	; 7ae0  ..<.;{..
	defb 0ffh,0ffh,0c3h,08fh,083h,0b9h,099h,0c3h	; 7ae8  ........
	defb 0ffh,0ffh,03ch,0f9h,03bh,09bh,099h,03ch	; 7af0  ..<.;..<
	defb 00fh,00fh,00ch,009h,00fh,00eh,00ch,008h	; 7af8  ........
	defb 0ffh,0feh,0feh,081h,0fdh,0fdh,0fdh,081h	; 7b00  ........
	defb 0ffh,0bfh,0bfh,0ffh,0ffh,081h,0ffh,0ffh	; 7b08  ........
	defb 0ffh,0ffh,0d7h,0d7h,0d7h,095h,0b1h,033h	; 7b10  .......3
	defb 00fh,00fh,00fh,008h,00fh,00fh,00fh,008h	; 7b18  ........
	defb 0ffh,0ebh,0ebh,01fh,0dfh,0d8h,0dfh,01fh	; 7b20  ........
	defb 0ffh,0ffh,0fdh,0fdh,0fdh,019h,0fbh,0f3h	; 7b28  ........
	defb 0f0h,0f0h,070h,070h,070h,050h,010h,030h	; 7b30  ..pppP.0
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7b38  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7b40  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7b48  ........
	defb 0ffh,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0ffh	; 7b50  ........
	defb 0ffh,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0ffh	; 7b58  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,081h,081h	; 7b60  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,060h,060h	; 7b68  ......``
	defb 000h,000h,000h,000h,0ffh,0ffh,018h,018h	; 7b70  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,006h,006h	; 7b78  ........
	defb 0c3h,0e7h,0efh,0efh,0cfh,027h,0a8h,0bfh	; 7b80  .....'..
	defb 0c3h,0e7h,0f7h,0f7h,0f7h,0e5h,015h,0fdh	; 7b88  ........
	defb 083h,0c7h,0cfh,0cfh,0cfh,057h,054h,055h	; 7b90  .....WTU
	defb 083h,0c7h,0e7h,0e4h,0e3h,0d7h,04fh,05fh	; 7b98  ......O_
	defb 087h,0cfh,0dfh,01fh,0dfh,0efh,0f7h,0fah	; 7ba0  ........
	defb 083h,0c7h,0efh,0efh,0e7h,0cbh,0ach,0a5h	; 7ba8  ........
	defb 083h,0c7h,0efh,0efh,0cfh,0afh,06fh,047h	; 7bb0  ......oG
	defb 0e1h,0f3h,0fbh,0fbh,0f9h,0fah,0fah,0f2h	; 7bb8  ........
	defb 01ch,03eh,0beh,0beh,09ch,0a2h,0a2h,01bh	; 7bc0  .>......
	defb 03ch,07eh,0ffh,0ffh,0ffh,07eh,081h,0ffh	; 7bc8  <~...~..
	defb 038h,07ch,07ch,07ch,07ch,055h,055h,0d5h	; 7bd0  8||||UU.
	defb 038h,07ch,0feh,0feh,0feh,07dh,044h,055h	; 7bd8  8|...}DU
	defb 038h,07ch,07dh,041h,03dh,07eh,0ffh,0ffh	; 7be0  8|}A=~..
	defb 078h,0fch,0feh,0feh,0feh,0fch,07ah,0aah	; 7be8  x.....z.
	defb 038h,07ch,0feh,0feh,07ch,0bah,0cch,054h	; 7bf0  8|..|..T
	defb 03eh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; 7bf8  >.......

; ----------------------------------------------------------------------
; DATOS g_letras: Caracteres 0x80 a 0xFF: katakana, dorsales en cuadro, signos
;   y marcas del pronostico
;   0x7c00..0x8000  (1024 bytes)
DATA_g_letras:
	defb 000h,000h,07fh,011h,013h,01eh,030h,060h	; 7c00  ......0`
	defb 000h,003h,00eh,038h,068h,008h,008h,008h	; 7c08  ...8h...
	defb 000h,008h,07fh,041h,001h,003h,006h,03ch	; 7c10  ...A...<
	defb 000h,000h,03eh,008h,008h,008h,008h,07fh	; 7c18  ..>.....
	defb 000h,002h,07fh,006h,00eh,01ah,032h,062h	; 7c20  ......2b
	defb 000h,03eh,000h,07fh,001h,003h,006h,07ch	; 7c28  .>.....|
	defb 000h,000h,041h,041h,041h,001h,003h,03eh	; 7c30  ..AAA..>
	defb 000h,014h,014h,014h,034h,025h,067h,046h	; 7c38  ....4%gF
	defb 000h,040h,040h,040h,041h,043h,046h,07ch	; 7c40  .@@@ACF|
	defb 000h,000h,07fh,041h,041h,041h,041h,07fh	; 7c48  ...AAAA.
	defb 000h,000h,000h,07ch,024h,02ch,038h,060h	; 7c50  ...|$,8`
	defb 000h,03eh,077h,077h,077h,077h,077h,03eh	; 7c58  .>wwwww>
	defb 000h,002h,006h,002h,002h,002h,002h,007h	; 7c60  ........
	defb 000h,041h,063h,077h,05dh,049h,041h,041h	; 7c68  .Acw]IAA
	defb 000h,07fh,041h,05dh,055h,05dh,041h,07fh	; 7c70  ..A]U]A.
	defb 000h,03eh,041h,05dh,051h,05dh,041h,03eh	; 7c78  .>A]Q]A>
	defb 000h,010h,07fh,011h,011h,011h,031h,063h	; 7c80  ......1c
	defb 000h,008h,07fh,008h,008h,07fh,008h,008h	; 7c88  ........
	defb 000h,000h,01fh,031h,061h,003h,006h,03ch	; 7c90  ...1a..<
	defb 000h,020h,03fh,062h,042h,006h,00ch,018h	; 7c98  . ?bB...
	defb 000h,000h,07fh,001h,001h,001h,001h,07fh	; 7ca0  ........
	defb 000h,000h,07fh,041h,041h,001h,003h,03eh	; 7ca8  ...AA..>
	defb 000h,000h,07fh,001h,07fh,003h,006h,07ch	; 7cb0  .......|
	defb 000h,000h,071h,001h,001h,003h,006h,07ch	; 7cb8  ..q....|
	defb 000h,000h,000h,000h,07fh,000h,000h,000h	; 7cc0  ........
	defb 000h,000h,000h,054h,054h,004h,00ch,038h	; 7cc8  ...TT..8
	defb 000h,000h,000h,00ch,038h,070h,010h,010h	; 7cd0  ....8p..
	defb 000h,03eh,063h,07bh,063h,06fh,063h,03eh	; 7cd8  .>c{coc>
	defb 000h,006h,009h,001h,002h,004h,008h,00fh	; 7ce0  ........
	defb 000h,006h,009h,001h,062h,004h,008h,00fh	; 7ce8  ....b...
	defb 000h,07fh,041h,041h,07fh,041h,041h,07fh	; 7cf0  ..AA.AA.
	defb 000h,020h,060h,040h,000h,000h,000h,000h	; 7cf8  . `@....
	defb 000h,022h,07fh,022h,022h,006h,00ch,038h	; 7d00  .".""..8
	defb 000h,000h,079h,001h,079h,003h,006h,07ch	; 7d08  ..y.y..|
	defb 000h,000h,07fh,006h,00ch,01ch,036h,063h	; 7d10  ......6c
	defb 000h,020h,07fh,021h,023h,026h,030h,01fh	; 7d18  . .!#&0.
	defb 000h,000h,041h,061h,031h,013h,006h,07ch	; 7d20  ..Aa1..|
	defb 005h,015h,07fh,011h,011h,011h,031h,063h	; 7d28  ......1c
	defb 005h,00dh,07fh,008h,008h,07fh,008h,008h	; 7d30  ........
	defb 005h,005h,01fh,031h,061h,003h,006h,03ch	; 7d38  ...1a..<
	defb 005h,025h,03fh,062h,042h,006h,00ch,018h	; 7d40  .%?bB...
	defb 005h,005h,07fh,001h,001h,001h,001h,07fh	; 7d48  ........
	defb 000h,000h,010h,07ch,044h,004h,00ch,038h	; 7d50  ...|D..8
	defb 000h,03eh,063h,07bh,063h,07bh,063h,03eh	; 7d58  .>c{c{c>
	defb 000h,006h,009h,001h,002h,001h,009h,006h	; 7d60  ........
	defb 000h,006h,009h,001h,062h,001h,009h,006h	; 7d68  ....b...
	defb 000h,07fh,041h,07fh,041h,07fh,041h,07fh	; 7d70  ..A.A.A.
	defb 000h,03eh,063h,043h,00eh,008h,000h,008h	; 7d78  .>cC....
	defb 000h,000h,01fh,031h,079h,00fh,006h,03ch	; 7d80  ...1y..<
	defb 000h,03eh,004h,07fh,004h,004h,00ch,038h	; 7d88  .>.....8
	defb 000h,000h,049h,069h,029h,003h,006h,03ch	; 7d90  ..Ii)..<
	defb 000h,03eh,000h,07fh,004h,004h,00ch,078h	; 7d98  .>.....x
	defb 000h,020h,020h,020h,03fh,020h,020h,020h	; 7da0  .   ?   
	defb 005h,027h,07fh,022h,022h,006h,00ch,038h	; 7da8  .'.""..8
	defb 005h,005h,078h,001h,079h,003h,006h,07ch	; 7db0  ..x.y..|
	defb 005h,005h,07fh,006h,00ch,01ch,036h,063h	; 7db8  ......6c
	defb 005h,025h,07fh,021h,023h,026h,030h,01fh	; 7dc0  .%.!#&0.
	defb 005h,005h,040h,061h,031h,013h,006h,07ch	; 7dc8  ..@a1..|
	defb 000h,000h,000h,038h,010h,010h,010h,07ch	; 7dd0  ...8...|
	defb 000h,03eh,06bh,06bh,06bh,063h,07bh,03eh	; 7dd8  .>kkkc{>
	defb 000h,003h,003h,005h,005h,009h,00fh,001h	; 7de0  ........
	defb 000h,003h,003h,005h,065h,009h,00fh,001h	; 7de8  ....e...
	defb 000h,07fh,010h,01fh,031h,061h,003h,00eh	; 7df0  ....1a..
	defb 000h,006h,00ch,018h,010h,018h,00ch,006h	; 7df8  ........
	defb 000h,004h,07fh,004h,004h,00ch,018h,070h	; 7e00  .......p
	defb 000h,000h,03eh,000h,000h,000h,000h,07fh	; 7e08  ..>.....
	defb 000h,000h,07fh,003h,036h,01ch,01eh,073h	; 7e10  ....6..s
	defb 000h,008h,07fh,006h,00ch,01eh,03bh,069h	; 7e18  ......;i
	defb 000h,000h,001h,001h,001h,003h,006h,07ch	; 7e20  .......|
	defb 005h,005h,01fh,031h,069h,00fh,006h,03ch	; 7e28  ...1i..<
	defb 005h,005h,03eh,004h,07fh,004h,00ch,038h	; 7e30  ..>....8
	defb 005h,005h,048h,069h,029h,003h,006h,03ch	; 7e38  ..Hi)..<
	defb 005h,005h,03eh,000h,07fh,004h,00ch,038h	; 7e40  ..>....8
	defb 005h,025h,020h,020h,03fh,020h,020h,020h	; 7e48  .%  ?   
	defb 000h,000h,008h,07ch,018h,038h,068h,048h	; 7e50  ...|.8hH
	defb 000h,03eh,063h,06fh,063h,07bh,063h,03eh	; 7e58  .>coc{c>
	defb 000h,00fh,008h,00eh,001h,001h,009h,006h	; 7e60  ........
	defb 000h,00fh,008h,00eh,061h,001h,009h,006h	; 7e68  ....a...
	defb 000h,07fh,008h,00eh,00bh,008h,008h,008h	; 7e70  ........
	defb 000h,030h,018h,00ch,004h,00ch,018h,030h	; 7e78  .0.....0
	defb 000h,014h,014h,036h,022h,022h,063h,041h	; 7e80  ...6""cA
	defb 000h,040h,07fh,040h,040h,060h,030h,01fh	; 7e88  .@.@@`0.
	defb 000h,000h,07fh,001h,001h,003h,006h,07ch	; 7e90  .......|
	defb 000h,008h,01ch,036h,062h,043h,001h,001h	; 7e98  ...6bC..
	defb 000h,008h,07fh,008h,02ah,06bh,049h,049h	; 7ea0  ....*kII
	defb 005h,015h,010h,014h,036h,022h,063h,041h	; 7ea8  ....6"cA
	defb 005h,045h,07fh,040h,040h,060h,030h,01fh	; 7eb0  .E.@@`0.
	defb 005h,005h,07fh,001h,001h,003h,006h,07ch	; 7eb8  .......|
	defb 005h,005h,018h,01ch,036h,062h,043h,001h	; 7ec0  ....6bC.
	defb 005h,00dh,07fh,008h,02ah,06bh,049h,049h	; 7ec8  ....*kII
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7ed0  ........
	defb 000h,03eh,06fh,06fh,063h,06bh,063h,03eh	; 7ed8  .>oockc>
	defb 000h,006h,008h,008h,00eh,009h,009h,006h	; 7ee0  ........
	defb 000h,006h,008h,008h,06eh,009h,009h,006h	; 7ee8  ....n...
	defb 000h,07fh,049h,049h,07fh,041h,041h,043h	; 7ef0  ..II.AAC
	defb 000h,008h,01ch,07fh,03eh,01ch,036h,022h	; 7ef8  ....>.6"
	defb 000h,000h,07fh,001h,003h,06eh,038h,01ch	; 7f00  .....n8.
	defb 000h,078h,00eh,073h,01ch,067h,038h,00fh	; 7f08  .x.s.g8.
	defb 000h,010h,010h,030h,022h,063h,041h,07fh	; 7f10  ...0"cA.
	defb 000h,001h,061h,033h,01eh,00ch,01eh,073h	; 7f18  ..a3...s
	defb 000h,000h,07fh,010h,07fh,010h,018h,00fh	; 7f20  ........
	defb 007h,015h,017h,014h,036h,022h,063h,041h	; 7f28  ....6"cA
	defb 007h,045h,07fh,040h,040h,060h,030h,01fh	; 7f30  .E.@@`0.
	defb 007h,005h,07fh,001h,001h,003h,006h,07ch	; 7f38  .......|
	defb 007h,005h,00fh,01ch,036h,062h,043h,001h	; 7f40  ....6bC.
	defb 007h,00dh,07fh,008h,02ah,06bh,049h,049h	; 7f48  ....*kII
	defb 000h,03eh,063h,040h,040h,040h,063h,03eh	; 7f50  .>c@@@c>
	defb 000h,03eh,063h,07bh,07bh,07bh,07bh,03eh	; 7f58  .>c{{{{>
	defb 000h,00fh,009h,001h,002h,002h,004h,004h	; 7f60  ........
	defb 000h,00fh,009h,001h,062h,002h,004h,004h	; 7f68  ....b...
	defb 000h,03eh,063h,060h,03eh,003h,063h,03eh	; 7f70  .>c`>.c>
	defb 000h,07fh,008h,07fh,041h,07fh,041h,07fh	; 7f78  ....A.A.
	defb 000h,020h,07fh,031h,013h,01eh,008h,008h	; 7f80  . .1....
	defb 000h,000h,020h,07ch,024h,03ch,010h,010h	; 7f88  .. |$<..
	defb 000h,000h,07eh,002h,006h,004h,004h,07fh	; 7f90  ..~.....
	defb 000h,000h,000h,078h,008h,018h,010h,07ch	; 7f98  ...x...|
	defb 000h,000h,07fh,001h,03fh,001h,001h,07fh	; 7fa0  ....?...
	defb 000h,000h,000h,07ch,004h,03ch,004h,07ch	; 7fa8  ...|.<.|
	defb 000h,03eh,063h,05dh,055h,05dh,063h,03eh	; 7fb0  .>c]U]c>
	defb 000h,03eh,063h,041h,041h,041h,063h,03eh	; 7fb8  .>cAAAc>
	defb 000h,008h,01ch,014h,036h,022h,063h,07fh	; 7fc0  ....6"c.
	defb 000h,008h,01ch,01ch,03eh,03eh,07fh,07fh	; 7fc8  ....>>..
	defb 000h,07fh,040h,040h,07eh,040h,040h,07fh	; 7fd0  ..@@~@@.
	defb 000h,03eh,063h,06bh,063h,06bh,063h,03eh	; 7fd8  .>ckckc>
	defb 000h,07eh,043h,043h,07eh,04ch,046h,043h	; 7fe0  .~CC~LFC
	defb 000h,006h,009h,009h,066h,009h,009h,006h	; 7fe8  ....f...
	defb 000h,041h,063h,036h,01ch,036h,063h,041h	; 7ff0  .Ac6.6cA
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7ff8  ........

; ----------------------------------------------------------------------
; DATOS g_juego: Los 64 caracteres que cambian al empezar: cifras, cartel de
;   salida, arboles, gradas y montes
;   0x8000..0x8200  (512 bytes)
DATA_g_juego:
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; 8000  ..&ccc2.
	defb 000h,018h,038h,018h,018h,018h,018h,07eh	; 8008  ..8....~
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; 8010  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; 8018  .?....c>
	defb 000h,00eh,01eh,036h,066h,046h,07fh,006h	; 8020  ...6fF..
	defb 000h,07fh,060h,07eh,003h,003h,063h,03eh	; 8028  ..`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; 8030  ..0`~cc>
	defb 000h,03fh,063h,006h,00ch,018h,018h,018h	; 8038  .?c.....
	defb 000h,03eh,061h,079h,03eh,04fh,043h,03eh	; 8040  .>ay>OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; 8048  .>cc?..<
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8050  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8058  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8060  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8068  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8070  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8078  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8080  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8088  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8090  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8098  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 80a0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 80a8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 80b0  ........
	defb 0ffh,0ffh,080h,0f9h,0f3h,0e3h,0c9h,09ch	; 80b8  ........
	defb 0ffh,0ffh,070h,0ceh,016h,0f0h,0f9h,0c3h	; 80c0  ..p.....
	defb 0ffh,0ffh,0ffh,0ffh,080h,0ffh,0ffh,0ffh	; 80c8  ........
	defb 0ffh,0ffh,0bfh,0bfh,081h,0bfh,0bfh,0bfh	; 80d0  ........
	defb 00fh,00fh,008h,00fh,00fh,00eh,00ch,009h	; 80d8  ........
	defb 0ffh,0ffh,00eh,09ch,038h,03fh,09fh,0cch	; 80e0  ....8?..
	defb 0ffh,0ffh,00fh,0efh,068h,00fh,09fh,03fh	; 80e8  ....h..?
	defb 0ffh,0ffh,0fbh,0fbh,008h,0fbh,0fbh,0fbh	; 80f0  ........
	defb 0f0h,0f0h,0f0h,0f0h,010h,0f0h,0f0h,0f0h	; 80f8  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 8100  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 8108  ........
	defb 000h,000h,000h,007h,00ch,018h,013h,016h	; 8110  ........
	defb 000h,000h,000h,0e0h,030h,018h,0cch,004h	; 8118  ....0...
	defb 013h,010h,013h,018h,00ch,007h,000h,000h	; 8120  ........
	defb 0c8h,068h,0c8h,018h,030h,0e0h,000h,000h	; 8128  .h..0...
	defb 000h,000h,000h,000h,0aah,0ffh,0ffh,0ffh	; 8130  ........
	defb 000h,000h,066h,066h,066h,066h,066h,066h	; 8138  ..ffffff
	defb 066h,066h,066h,066h,066h,066h,066h,066h	; 8140  ffffffff
	defb 000h,0ffh,000h,0ffh,000h,0ffh,0ffh,0ffh	; 8148  ........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,0ffh,0ffh	; 8150  ........
	defb 003h,0ffh,003h,0ffh,003h,0ffh,0ffh,0ffh	; 8158  ........
	defb 000h,000h,000h,000h,000h,000h,01ch,0feh	; 8160  ........
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 8168  ........
	defb 000h,000h,000h,018h,03ch,01ch,03eh,078h	; 8170  ....<.>x
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 8178  ........
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; 8180  ..&ccc2.
	defb 000h,018h,038h,018h,018h,018h,018h,07eh	; 8188  ..8....~
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; 8190  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; 8198  .?....c>
	defb 000h,00eh,01eh,036h,066h,046h,07fh,006h	; 81a0  ...6fF..
	defb 000h,07fh,060h,07eh,003h,003h,063h,03eh	; 81a8  ..`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; 81b0  ..0`~cc>
	defb 000h,03fh,063h,006h,00ch,018h,018h,018h	; 81b8  .?c.....
	defb 000h,03eh,061h,079h,03eh,04fh,043h,03eh	; 81c0  .>ay>OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; 81c8  .>cc?..<
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 81d0  ......?.
	defb 000h,000h,01fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 81d8  ........
	defb 000h,000h,0f8h,0ffh,0ffh,0ffh,0ffh,0ffh	; 81e0  ........
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,0ffh	; 81e8  ........
	defb 0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; 81f0  ........
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 81f8  ..?.....

; ----------------------------------------------------------------------
; DATOS relleno_4: Relleno. Nada lo lee
;   0x8200..0x8800  (1536 bytes)
DATA_relleno_4:
	defb 06ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8200  l...............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8210  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8220  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8230  ................
	defb 0c0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8240  ................
	defb 0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8250  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8260  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8270  ................
	defb 011h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8280  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8290  .......@........
	defb 002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 82a0  ................
	defb 0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 82b0  ................
	defb 082h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 82c0  ................
	defb 0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; 82d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 82e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 82f0  ................
	defb 088h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh	; 8300  ................
	defb 0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8310  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8320  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8330  ................
	defb 093h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8340  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8350  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8360  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8370  ................
	defb 08ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8380  ................
	defb 0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8390  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 83a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 83b0  ................
	defb 012h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 83c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 83d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 83e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 83f0  ................
	defb 041h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8400  A...............
	defb 0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8410  .@..............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8420  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8430  ................
	defb 0a6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8440  ................
	defb 0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8450  .@..............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8460  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8470  ................
	defb 099h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8480  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8490  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 84a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 84b0  ................
	defb 08ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 84c0  ................
	defb 0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 84d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 84e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 84f0  ................
	defb 013h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8500  ................
	defb 0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8510  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8520  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8530  ................
	defb 08eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8540  ................
	defb 0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8550  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8560  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8570  ................
	defb 045h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; 8580  E...............
	defb 0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8590  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 85a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 85b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 85c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 85d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 85e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 85f0  ................
	defb 051h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,004h,0ffh,000h,0ffh	; 8600  Q...............
	defb 0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8610  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8620  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8630  ................
	defb 088h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8640  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8650  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8660  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8670  ................
	defb 058h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8680  X...............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8690  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; 86a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 86b0  ................
	defb 012h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 86c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 86d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 86e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 86f0  ................
	defb 097h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8700  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8710  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8720  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8730  ................
	defb 04ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8740  J...............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8750  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8760  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8770  ................
	defb 088h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8780  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8790  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 87a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 87b0  ................
	defb 0b4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 87c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 87d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 87e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 87f0  ................

; ----------------------------------------------------------------------
; DATOS c_titulo: El color de cada caracter en el titulo, uno por caracter
;   0x8800..0x8900  (256 bytes)
DATA_c_titulo:
	defb 030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h	; 8800  0000000000000000
	defb 030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h	; 8810  0000000000000000
	defb 000h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,037h,04dh,069h,0abh	; 8820  .000000000007Mi.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h	; 8830  ..........``````
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8840  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8850  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8860  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8870  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8880  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8890  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88a0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88b0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88c0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88d0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 88e0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 88f0  ................

; ----------------------------------------------------------------------
; DATOS c_juego: Los colores de los caracteres 0x00 a 0x7F durante el juego,
;   uno por linea
;   0x8900..0x8d00  (1024 bytes)
DATA_c_juego:
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8900  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8908  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8910  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8918  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8920  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8928  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8930  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8938  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8940  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 8948  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8950  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8958  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8960  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8968  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8970  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8978  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8980  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8988  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8990  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8998  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 89a0  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 89a8  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 89b0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89b8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89c0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89c8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89d0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89d8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89e0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89e8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89f0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 89f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8a00  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8a08  ........
	defb 055h,055h,04eh,04eh,04eh,04eh,04eh,04eh	; 8a10  UUNNNNNN
	defb 055h,055h,04eh,04eh,04eh,04eh,04eh,04eh	; 8a18  UUNNNNNN
	defb 04eh,04eh,04eh,04eh,04eh,04eh,04eh,0ffh	; 8a20  NNNNNNN.
	defb 04eh,04eh,04eh,04eh,04eh,04eh,04eh,0ffh	; 8a28  NNNNNNN.
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0ffh	; 8a30  ........
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 8a38  ........
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 8a40  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 8a48  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 8a50  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 8a58  ........
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 8a60  11111111
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 8a68  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 8a70  ........
	defb 0fch,0fch,09ch,09ch,09ch,09ch,0fch,0fch	; 8a78  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a80  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a88  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a90  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a98  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8aa0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8aa8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ab0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ab8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ac0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ac8  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8ad0  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8ad8  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8ae0  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8ae8  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8af0  ........
	defb 0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h,0c5h	; 8af8  ........
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h	; 8b00  ........
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h	; 8b08  ........
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 8b10  <<<<<<<<
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h	; 8b18  ........
	defb 023h,023h,023h,023h,023h,023h,023h,023h	; 8b20  ########
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 8b28  <<<<<<<<
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 8b30  <<<<<<<<
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 8b38  <<<<<<<<
	defb 055h,055h,055h,055h,055h,055h,055h,055h	; 8b40  UUUUUUUU
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 8b48  ........
	defb 0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech	; 8b50  ........
	defb 0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech	; 8b58  ........
	defb 0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech	; 8b60  ........
	defb 0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech	; 8b68  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b70  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b78  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b80  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b88  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b90  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8b98  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8ba0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8ba8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bb0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bb8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bc0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bc8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bd0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bd8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8be0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8be8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bf0  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8bf8  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c00  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c08  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c10  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c18  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c20  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c28  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c30  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c38  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,022h,022h	; 8c40  ......""
	defb 0cch,0cch,0cch,0cch,0cch,0cch,022h,022h	; 8c48  ......""
	defb 0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,02fh,02fh	; 8c50  ......//
	defb 0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,02fh,02fh	; 8c58  ......//
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c60  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c68  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c70  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 8c78  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8c80  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8c88  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8c90  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8c98  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8ca0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8ca8  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cb0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cb8  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cc0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cc8  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cd0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cd8  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8ce0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8ce8  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cf0  ........
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cf8  ........

; ----------------------------------------------------------------------
; DATOS relleno_5: Relleno. Nada lo lee
;   0x8d00..0x9800  (2816 bytes)
DATA_relleno_5:
	defb 0e6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8d00  ................
	defb 0ffh,008h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8d10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8d20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8d30  ................
	defb 081h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8d40  ................
	defb 0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8d50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8d60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8d70  ................
	defb 030h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8d80  0...............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8d90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8da0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8db0  ................
	defb 08bh,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8dc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8dd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8de0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8df0  ................
	defb 030h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8e00  0...............
	defb 0fah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8e10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8e20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8e30  ................
	defb 0d9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8e40  ................
	defb 0ffh,004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8e50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8e60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8e70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8e80  ................
	defb 0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8e90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8ea0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8eb0  ................
	defb 00ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8ec0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8ed0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8ee0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8ef0  ................
	defb 0dch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f00  ................
	defb 0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8f10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8f30  ................
	defb 084h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8f50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8f70  ................
	defb 07dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f80  }...............
	defb 0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8f90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8fa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8fb0  ................
	defb 055h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8fc0  U...............
	defb 07dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8fd0  }...............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8fe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 8ff0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9000  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9010  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9020  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9030  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9040  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9050  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9060  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9070  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9080  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9090  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 90a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 90b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 90c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 90d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 90e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 90f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9100  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9110  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9120  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9130  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9140  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9150  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9160  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9170  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9180  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9190  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 91a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 91b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 91c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 91d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 91e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 91f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9200  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9210  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9220  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9230  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9240  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9250  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9260  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9270  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9280  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9290  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 92b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 92d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 92f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9300  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9310  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9320  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9330  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9340  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9350  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9360  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9370  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9380  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9390  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 93a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 93b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 93c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 93d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 93e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 93f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9400  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9410  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9420  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9430  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9440  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9450  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9460  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9470  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9480  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9490  ................
	defb 000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 94a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 94c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 94e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh	; 9500  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9510  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9520  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9530  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9540  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9550  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9560  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9570  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9580  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9590  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 95a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95b0  ................
	defb 000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; 95c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; 95e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9600  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9610  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9620  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9630  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9640  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9650  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0feh,000h,0ffh,000h,0ffh	; 9660  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9670  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9680  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9690  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 96a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 96b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; 96c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 96d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 96e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 96f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9700  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9710  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9720  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9730  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9740  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h	; 9750  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9760  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h	; 9770  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9780  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9790  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 97a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 97b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 97c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 97d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 97e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 97f0  ................

; ----------------------------------------------------------------------
; DATOS g_sprites: Ocho dibujos de 16x16: tres pasos de galope en dos mitades
;   y los cursores
;   0x9800..0x9900  (256 bytes)
DATA_g_sprites:
	defb 000h,00ch,01eh,03fh,07fh,0e7h,001h,000h	; 9800  ...?....
	defb 000h,000h,001h,007h,00fh,01ch,038h,030h	; 9808  ......80
	defb 0e7h,0ffh,03fh,0a7h,0ffh,0ffh,0ffh,0ffh	; 9810  ..?.....
	defb 0ffh,0ffh,0ffh,0fch,000h,000h,000h,000h	; 9818  ........
	defb 000h,080h,080h,000h,0fch,0ffh,0ffh,0ffh	; 9820  ........
	defb 0ffh,0ffh,01fh,01fh,01eh,007h,001h,000h	; 9828  ........
	defb 000h,000h,000h,000h,000h,0c0h,07fh,01eh	; 9830  ........
	defb 000h,000h,000h,0e0h,060h,038h,088h,0cch	; 9838  ....`8..
	defb 001h,007h,00fh,01fh,00dh,001h,000h,000h	; 9840  ........
	defb 001h,001h,000h,000h,001h,001h,000h,000h	; 9848  ........
	defb 08ch,0cfh,0efh,0e5h,0ffh,0ffh,0ffh,0ffh	; 9850  ........
	defb 0ffh,0ffh,0feh,0e0h,0e0h,0fch,078h,01ch	; 9858  ......x.
	defb 0e0h,0e0h,0c0h,0fch,0feh,0ffh,0ffh,0ffh	; 9860  ........
	defb 0feh,0fch,03eh,00eh,01ch,01ch,03ch,020h	; 9868  ..>...< 
	defb 000h,000h,000h,000h,000h,080h,0f8h,01fh	; 9870  ........
	defb 006h,000h,000h,000h,000h,000h,000h,000h	; 9878  ........
	defb 006h,01fh,03fh,03fh,003h,003h,001h,001h	; 9880  ..??....
	defb 01fh,03fh,031h,013h,01bh,017h,000h,000h	; 9888  .?1.....
	defb 039h,03fh,08fh,0d9h,0ffh,0ffh,0ffh,0ffh	; 9890  9?......
	defb 0ffh,0ffh,0fch,081h,021h,0e3h,00eh,01ah	; 9898  ....!...
	defb 0c0h,0e0h,0e0h,0f8h,0feh,0ffh,0ffh,0ffh	; 98a0  ........
	defb 0ffh,0ffh,0feh,0f0h,0e0h,0c0h,000h,000h	; 98a8  ........
	defb 000h,000h,000h,000h,000h,080h,0fch,0bfh	; 98b0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 98b8  ........
	defb 000h,07fh,07fh,07fh,070h,070h,070h,070h	; 98c0  ....pppp
	defb 070h,070h,070h,070h,070h,07fh,07fh,07fh	; 98c8  ppppp...
	defb 000h,0ffh,0ffh,0ffh,007h,007h,007h,007h	; 98d0  ........
	defb 007h,007h,007h,007h,007h,0ffh,0ffh,0ffh	; 98d8  ........
	defb 0ffh,080h,080h,080h,080h,080h,080h,080h	; 98e0  ........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; 98e8  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 98f0  ........
	defb 080h,000h,000h,000h,000h,000h,000h,000h	; 98f8  ........

; ----------------------------------------------------------------------
; DATOS relleno_6: Relleno, aunque se copia a la VRAM con los sprites
;   0x9900..0x9c00  (768 bytes)
DATA_relleno_6:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9900  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9910  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9920  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9930  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh	; 9940  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9950  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9960  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9970  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9980  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9990  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 99a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh	; 99c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 99e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9aa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ab0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ac0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ad0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ae0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9af0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh	; 9b20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b30  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ba0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9bb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9bc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9bd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9be0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9bf0  ................

; ----------------------------------------------------------------------
; DATOS relleno_7: Relleno hasta el final. Nada lo lee
;   0x9c00..0xc000  (9216 bytes)
DATA_relleno_7:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ca0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9cb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9cc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9cd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ce0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9cf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d30  ................
	defb 000h,0ffh,000h,0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9da0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9db0  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9dc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9dd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; 9de0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9df0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ea0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9eb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ec0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ed0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ee0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ef0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ff0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a000  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a010  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a020  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a030  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a040  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a050  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a060  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a070  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a080  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a090  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a100  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a110  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a120  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a130  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a140  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a150  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh	; a160  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a170  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a180  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a190  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; a1a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h	; a1b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a1d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a1f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a200  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a210  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a220  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a230  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a240  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a250  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a260  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a270  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a280  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a290  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a2b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a2d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a2f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a300  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a310  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh	; a320  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a330  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a340  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a350  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a360  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a370  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a380  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a390  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a3a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a3b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a3c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a3d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a3e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a3f0  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a400  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a410  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a420  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a430  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a440  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a450  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh	; a460  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0feh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a470  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a480  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a490  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a4a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h	; a4b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a4c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a4d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a4e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a4f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a500  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a510  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh	; a520  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a530  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a540  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a550  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a560  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a570  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a580  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a590  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a5a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a5b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a5c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a5d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; a5e0  ................
	defb 0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a5f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a600  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a610  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a620  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a630  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a640  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a650  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a660  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a670  ................
	defb 000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a680  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a690  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a700  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a710  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh	; a720  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a730  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a740  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a750  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a760  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a770  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a780  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a790  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a7a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a7b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a7c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a7d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a7e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a7f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a800  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a810  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a820  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a830  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a840  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h	; a850  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a860  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a870  ................
	defb 002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a880  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a890  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh	; a8a0  ..............@.
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a8b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a8c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a8d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a8e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a8f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a900  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a910  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a920  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a930  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a940  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a950  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a960  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a970  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a980  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a990  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a9a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a9b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a9c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a9d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a9e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a9f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh	; aa60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aaa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aab0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aac0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aad0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh	; aae0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aaf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h	; ab10  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh	; ab20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab50  ................
	defb 000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aba0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; abb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; abc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; abd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; abe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; abf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac30  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; ac90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aca0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; acb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; acc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; acd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ace0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; acf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ada0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; adc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; add0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; ade0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h	; ae50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae60  ................
	defb 0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aea0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aeb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aec0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aed0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aee0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aef0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh	; af00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh	; af20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; afa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; afc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; afe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aff0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b000  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b010  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b020  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b030  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b040  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b050  ................
	defb 000h,0ffh,000h,0feh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b060  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b070  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b080  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b090  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b0a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b0b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b0c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b0d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b0e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b0f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b100  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b110  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b120  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b130  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b140  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b150  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b160  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b170  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b180  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h	; b190  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b1a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b1b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b1c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b1d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b1e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b1f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b200  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b210  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b220  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b230  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b240  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b250  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b260  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b270  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b280  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b290  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b2b0  ................
	defb 000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h	; b2d0  .....@..........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b2f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b300  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b310  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b320  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b330  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b340  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b350  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b360  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b370  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b380  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b390  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b3b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b3d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b3f0  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b400  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b410  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b420  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b430  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b440  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b450  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b460  ................
	defb 0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b470  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b480  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b490  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b4a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b4b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b4c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b4d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b4e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b4f0  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b500  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b510  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b520  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b530  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0feh	; b540  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b550  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b560  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b570  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b580  ........@.......
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b590  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b5a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b5b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b5c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b5d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; b5e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b5f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b600  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b610  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b620  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b630  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b640  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b650  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b660  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b670  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh	; b680  ............@...
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b690  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b6a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; b6b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b6c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; b6d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b6e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b6f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b700  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b710  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b720  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b730  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b740  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b750  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b760  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b770  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b780  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b790  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b7a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b7c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b7e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7f0  ................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b800  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b810  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh	; b820  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b830  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b840  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b850  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b860  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b870  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b880  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b890  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh	; b8a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b8b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b8c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b8d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh	; b8e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b8f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b900  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b910  ................
	defb 000h,0ffh,004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b920  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b930  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b940  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b950  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b960  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b970  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b980  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b990  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b9a0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b9b0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b9c0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b9d0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b9e0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b9f0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h	; ba30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; baa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bab0  ................
	defb 000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bac0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bad0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bae0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; baf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bba0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bbb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bbc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bbd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bbe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bbf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bca0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bcb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,001h,0ffh	; bcc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bcd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bce0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bcf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd20  ................
	defb 0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bda0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bdb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bdc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bdd0  ................
	defb 000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bde0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; bdf0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h	; be10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be80  ................
	defb 0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bea0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; beb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bec0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bed0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bee0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bef0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf10  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf30  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf50  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf70  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf90  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bfa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bfb0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bfc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bfd0  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bfe0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bff0  ................
