TITLE Practica 3 - Consulta de unidades y deteccion de nueva unidad USB
; ============================================================================
; Tecnologico Nacional de Mexico - Campus Culiacan
; Asignatura: Lenguajes de Interfaz (SCC-1014) - Unidad 4
; Docente: Dr. Jose Luis Medina Jimenez
; Alumno: Angulo Martinez Juan Jose (24170471)
;
; Practica 3:
;   Consulta el mapa de bits de unidades logicas del sistema mediante la API
;   Win32 GetLogicalDrives (bits 0..25 correspondientes a A:..Z:).
;   1) Lista todas las unidades activas al iniciar.
;   2) Monitorea continuamente cambios en la mascara usando operaciones a nivel
;      de bits:
;        nuevasUnidades    = mascaraActual AND (NOT mascaraPrevia)
;        unidadesRetiradas = mascaraPrevia AND (NOT mascaraActual)
;      para identificar al instante la letra de una nueva memoria USB.
; ============================================================================

INCLUDE Irvine32.inc

IFNDEF GetLogicalDrives
    GetLogicalDrives PROTO STDCALL
ENDIF

POLL_MS          = 350
COLOR_TITLE      = cyan + (black * 16)
COLOR_NORMAL     = lightGray + (black * 16)
COLOR_NEW_DRIVE  = lightGreen + (black * 16)
COLOR_REMOVED    = lightRed + (black * 16)

.data
msgHeader        BYTE "=== PRACTICA 3: CONSULTA Y DETECCION DE UNIDADES DE ALMACENAMIENTO ===", 0
msgActiveList    BYTE "Unidades detectadas actualmente en el equipo: ", 0
msgMaskHex       BYTE "Mascara de bits GetLogicalDrives (HEX): ", 0
msgWaiting       BYTE "Monitoreando puertos... Conecte o desconecte una USB (Ctrl+C para salir).", 0
msgNewFound      BYTE "[+] Nueva unidad conectada detectada: ", 0
msgRemovedFound  BYTE "[-] Unidad desconectada del sistema   : ", 0
driveLabel       BYTE "X:\ ", 0

prevMask         DWORD 0
currMask         DWORD 0
diffBits         DWORD 0

.code

; ============================================================================
; MostrarUnidadesDesdeMascara
; Entrada: EAX = mascara de 32 bits (bit 0 = A: .. bit 25 = Z:)
; Recorre los 26 bits con la instruccion BT e imprime cada letra activa.
; ============================================================================
MostrarUnidadesDesdeMascara PROC USES eax ebx ecx edx
    mov  ebx, eax
    xor  ecx, ecx                   ; Indice de bit 0 ('A') .. 25 ('Z')

recorrer_bits:
    cmp  ecx, 26
    jge  fin_recorrido

    bt   ebx, ecx                   ; Copia el bit ECX en la bandera Carry (CF)
    jnc  siguiente_bit

    mov  al, 'A'
    add  al, cl
    mov  driveLabel[0], al

    mov  edx, OFFSET driveLabel
    call WriteString

siguiente_bit:
    inc  ecx
    jmp  recorrer_bits

fin_recorrido:
    call Crlf
    ret
MostrarUnidadesDesdeMascara ENDP

; ============================================================================
; Procedimiento principal
; ============================================================================
main PROC
    call Clrscr

    mov  eax, COLOR_TITLE
    call SetTextColor
    mov  edx, OFFSET msgHeader
    call WriteString
    call Crlf
    call Crlf

    ; Consultar estado inicial de unidades mediante API de Windows
    call GetLogicalDrives
    mov  prevMask, eax

    mov  eax, COLOR_NORMAL
    call SetTextColor
    mov  edx, OFFSET msgMaskHex
    call WriteString
    mov  eax, prevMask
    call WriteHex
    call Crlf

    mov  edx, OFFSET msgActiveList
    call WriteString
    mov  eax, prevMask
    call MostrarUnidadesDesdeMascara
    call Crlf

    mov  edx, OFFSET msgWaiting
    call WriteString
    call Crlf
    call Crlf

; ---------------- Bucle de deteccion de insercion / retiro ----------------
monitorear_loop:
    mov  eax, POLL_MS
    call Delay

    call GetLogicalDrives
    mov  currMask, eax

    ; 1. Detectar unidades que pasaron de 0 a 1 (nueva conexion)
    ;    diffBits = currMask AND (NOT prevMask)
    mov  ebx, prevMask
    not  ebx
    and  eax, ebx
    mov  diffBits, eax

    cmp  diffBits, 0
    je   verificar_retiro

    mov  eax, COLOR_NEW_DRIVE
    call SetTextColor
    mov  edx, OFFSET msgNewFound
    call WriteString
    mov  eax, diffBits
    call MostrarUnidadesDesdeMascara

verificar_retiro:
    ; 2. Detectar unidades que pasaron de 1 a 0 (desconexion)
    ;    diffBits = prevMask AND (NOT currMask)
    mov  eax, currMask
    not  eax
    and  eax, prevMask
    mov  diffBits, eax

    cmp  diffBits, 0
    je   actualizar_mascara

    mov  eax, COLOR_REMOVED
    call SetTextColor
    mov  edx, OFFSET msgRemovedFound
    call WriteString
    mov  eax, diffBits
    call MostrarUnidadesDesdeMascara

actualizar_mascara:
    mov  eax, currMask
    mov  prevMask, eax

    mov  eax, COLOR_NORMAL
    call SetTextColor
    jmp  monitorear_loop

    exit
main ENDP

END main
