TITLE Practica 2 - Modulo Ensamblador MASM x86 para Programacion Hibrida con C
; ============================================================================
; Tecnologico Nacional de Mexico - Campus Culiacan
; Asignatura: Lenguajes de Interfaz (SCC-1014) - Unidad 4
; Docente: Dr. Jose Luis Medina Jimenez
; Alumno: Angulo Martinez Juan Jose (24170471)
;
; Practica 2:
;   Procedimientos en Ensamblador MASM x86 (32 bits) exportados a C mediante
;   convencion __cdecl (PROC C). Incluye una llamada inversa (callback) desde
;   Ensamblador hacia una funcion escrita en C (PROTO C).
;   Nota: El punto de entrada main() reside en MainHibrido.c.
; ============================================================================

INCLUDE Irvine32.inc

; Prototipo de funcion escrita en C (convencion __cdecl)
NotificarResultadoDesdeC PROTO C,
    suma:SDWORD,
    maximo:SDWORD,
    totalElementos:SDWORD

.data
sepLine          BYTE "========================================================================", 0
msgAsmCall       BYTE "[MASM x86] Ejecutando callback hacia funcion en C...", 0
lastMax          SDWORD 0

.code

; ============================================================================
; MostrarEncabezadoASM (invocada desde C)
; Despliega un banner con el color indicado por C utilizando SetTextColor.
; ============================================================================
MostrarEncabezadoASM PROC C USES eax edx,
    pTitulo:PTR BYTE,
    colorAttr:DWORD

    call Clrscr
    mov  eax, colorAttr
    call SetTextColor

    mov  edx, OFFSET sepLine
    call WriteString
    call Crlf

    mov  edx, pTitulo
    call WriteString
    call Crlf

    mov  edx, OFFSET sepLine
    call WriteString
    call Crlf

    ; Restaurar gris claro sobre negro
    mov  eax, lightGray + (black * 16)
    call SetTextColor
    call Crlf
    ret
MostrarEncabezadoASM ENDP

; ============================================================================
; SumarArregloASM (invocada desde C)
; Recorre un arreglo de enteros de 32 bits en ESI y retorna la suma en EAX.
; ============================================================================
SumarArregloASM PROC C USES ecx esi,
    pDatos:PTR SDWORD,
    cantidad:SDWORD

    xor  eax, eax                   ; Acumulador = 0
    mov  esi, pDatos
    mov  ecx, cantidad
    cmp  ecx, 0
    jle  fin_suma

bucle_suma:
    add  eax, [esi]
    add  esi, TYPE SDWORD
    loop bucle_suma

fin_suma:
    ret                             ; El valor de retorno C (int) va en EAX
SumarArregloASM ENDP

; ============================================================================
; ObtenerMaximoASM (invocada desde C)
; Encuentra el entero mayor del arreglo, invoca a NotificarResultadoDesdeC
; para demostrar llamada ASM -> C, y devuelve el maximo en EAX.
; ============================================================================
ObtenerMaximoASM PROC C USES ebx ecx edx esi,
    pDatos:PTR SDWORD,
    cantidad:SDWORD

    mov  esi, pDatos
    mov  ecx, cantidad
    cmp  ecx, 0
    jle  sin_datos

    mov  eax, [esi]                 ; Primer elemento como maximo inicial
    xor  ebx, ebx                   ; Acumular suma tambien para el callback
    add  ebx, eax
    add  esi, TYPE SDWORD
    dec  ecx
    jz   hacer_callback

bucle_max:
    mov  edx, [esi]
    add  ebx, edx
    cmp  edx, eax
    jle  siguiente_elem
    mov  eax, edx
siguiente_elem:
    add  esi, TYPE SDWORD
    loop bucle_max

hacer_callback:
    mov  lastMax, eax
    push eax                        ; Preservar maximo antes de llamar a C

    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET msgAsmCall
    call WriteString
    call Crlf
    mov  eax, lightGray + (black * 16)
    call SetTextColor

    INVOKE NotificarResultadoDesdeC, ebx, lastMax, cantidad
    call Crlf

    pop  eax                        ; Restaurar maximo en EAX para retornarlo a C
    ret

sin_datos:
    xor  eax, eax
    ret
ObtenerMaximoASM ENDP

; ============================================================================
; RestaurarColorASM (invocada desde C)
; ============================================================================
RestaurarColorASM PROC C USES eax
    mov  eax, lightGray + (black * 16)
    call SetTextColor
    ret
RestaurarColorASM ENDP

END
