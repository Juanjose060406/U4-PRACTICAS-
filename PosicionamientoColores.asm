TITLE Practica 1 - Posicionamiento del cursor y cambio de colores en consola
; ============================================================================
; Tecnologico Nacional de Mexico - Campus Culiacan
; Asignatura: Lenguajes de Interfaz (SCC-1014) - Unidad 4
; Docente: Dr. Jose Luis Medina Jimenez
; Alumno: Angulo Martinez Juan Jose (24170471)
;
; Practica 1:
;   Uso de Gotoxy para ubicar coordenadas exactas (fila/columna) en consola,
;   SetTextColor para aplicar combinaciones de color de texto y fondo, y
;   limpieza completa de renglon fijo (80 columnas) para evitar caracteres
;   residuales al sobrescribir mensajes de distinta longitud.
; ============================================================================

INCLUDE Irvine32.inc

; ---------------- Constantes de coordenadas y formato ----------------
BANNER_ROW       = 2
STATUS_ROW       = 7
DETAIL_ROW       = 9
LINE_WIDTH       = 80
PAUSE_STEP_MS    = 1400

; Combinaciones de color Irvine32: foreground + (background * 16)
COLOR_HEADER     = yellow + (blue * 16)
COLOR_WAIT       = lightGray + (black * 16)
COLOR_DETECT     = cyan + (black * 16)
COLOR_PROCESS    = white + (blue * 16)
COLOR_SUCCESS    = lightGreen + (black * 16)
COLOR_ALERT      = lightRed + (black * 16)
COLOR_DEFAULT    = lightGray + (black * 16)

.data
bannerTop        BYTE "================================================================================", 0
bannerTitle      BYTE "   TECNOLOGICO NACIONAL DE MEXICO - CAMPUS CULIACAN | PRACTICA 1 (UNIDAD 4)     ", 0
bannerSub        BYTE "   Control de Posicion de Cursor (Gotoxy) y Atributos de Color (SetTextColor)   ", 0

lblFixed         BYTE "Renglon fijo de estado (Fila 7, Columna 0):", 0
lblPalette       BYTE "Muestra de estados visuales aplicados en la misma coordenada:", 0

msgState1        BYTE "[ESTADO 1 - ESPERA]  Sistema en reposo esperando evento...", 0
msgState2        BYTE "[ESTADO 2 - DETECTADO] Dispositivo identificado en puerto.", 0
msgState3        BYTE "[ESTADO 3 - LECTURA] Leyendo bloque de datos en memoria...", 0
msgState4        BYTE "[ESTADO 4 - EXITO]   Operacion finalizada correctamente.", 0
msgState5        BYTE "[ESTADO 5 - ALERTA]  Prueba de advertencia en rojo claro.", 0
msgDone          BYTE "Demostracion de Gotoxy y SetTextColor completada.", 0

paddedLine       BYTE LINE_WIDTH + 1 DUP(0)

.code

; ============================================================================
; EscribirEnRenglonFijo
; Entrada:
;   DH = fila (0..24)
;   EAX = atributo de color (foreground + background * 16)
;   EDX = direccion de cadena terminada en 00h
; Funcionamiento:
;   Rellena un buffer de 80 columnas con espacios, copia el texto recibido,
;   posiciona el cursor con Gotoxy en (0, DH), aplica SetTextColor y escribe
;   la linea completa sin dejar residuos de mensajes anteriores.
; ============================================================================
EscribirEnRenglonFijo PROC USES eax ebx ecx edx esi edi
    mov  bl, dh                     ; Respaldar fila destino
    push eax                        ; Respaldar atributo de color
    mov  esi, edx                   ; Respaldar puntero a la cadena

    ; Llenar buffer de 80 caracteres con espacios en blanco
    mov  edi, OFFSET paddedLine
    mov  ecx, LINE_WIDTH
    mov  al, ' '
    cld
    rep  stosb
    mov  BYTE PTR [edi], 0

    ; Copiar caracteres de la cadena hasta encontrar 00h o llegar a 80
    mov  edi, OFFSET paddedLine
    mov  ecx, LINE_WIDTH
copiar_texto:
    mov  al, [esi]
    test al, al
    jz   imprimir_linea
    mov  [edi], al
    inc  esi
    inc  edi
    loop copiar_texto

imprimir_linea:
    mov  dh, bl                     ; Fila
    mov  dl, 0                      ; Columna 0
    call Gotoxy

    pop  eax                        ; Recuperar color
    call SetTextColor

    mov  edx, OFFSET paddedLine
    call WriteString

    ; Restaurar color estandar de consola
    mov  eax, COLOR_DEFAULT
    call SetTextColor
    ret
EscribirEnRenglonFijo ENDP

; ============================================================================
; Procedimiento principal
; ============================================================================
main PROC
    call Clrscr

    ; 1. Dibujar encabezado superior con fondo azul y texto amarillo
    mov  dh, BANNER_ROW
    mov  eax, COLOR_HEADER
    mov  edx, OFFSET bannerTop
    call EscribirEnRenglonFijo

    mov  dh, BANNER_ROW + 1
    mov  eax, COLOR_HEADER
    mov  edx, OFFSET bannerTitle
    call EscribirEnRenglonFijo

    mov  dh, BANNER_ROW + 2
    mov  eax, COLOR_HEADER
    mov  edx, OFFSET bannerSub
    call EscribirEnRenglonFijo

    mov  dh, BANNER_ROW + 3
    mov  eax, COLOR_HEADER
    mov  edx, OFFSET bannerTop
    call EscribirEnRenglonFijo

    ; 2. Etiqueta descriptiva en fila 6
    mov  dh, STATUS_ROW - 1
    mov  dl, 0
    call Gotoxy
    mov  eax, COLOR_DEFAULT
    call SetTextColor
    mov  edx, OFFSET lblFixed
    call WriteString

    ; 3. Secuencia de estados sobrescribiendo exactamente la misma fila (STATUS_ROW)
    mov  dh, STATUS_ROW
    mov  eax, COLOR_WAIT
    mov  edx, OFFSET msgState1
    call EscribirEnRenglonFijo
    mov  eax, PAUSE_STEP_MS
    call Delay

    mov  dh, STATUS_ROW
    mov  eax, COLOR_DETECT
    mov  edx, OFFSET msgState2
    call EscribirEnRenglonFijo
    mov  eax, PAUSE_STEP_MS
    call Delay

    mov  dh, STATUS_ROW
    mov  eax, COLOR_PROCESS
    mov  edx, OFFSET msgState3
    call EscribirEnRenglonFijo
    mov  eax, PAUSE_STEP_MS
    call Delay

    mov  dh, STATUS_ROW
    mov  eax, COLOR_SUCCESS
    mov  edx, OFFSET msgState4
    call EscribirEnRenglonFijo
    mov  eax, PAUSE_STEP_MS
    call Delay

    mov  dh, STATUS_ROW
    mov  eax, COLOR_ALERT
    mov  edx, OFFSET msgState5
    call EscribirEnRenglonFijo
    mov  eax, PAUSE_STEP_MS
    call Delay

    ; 4. Tabla de coordenadas escalonadas mostrando varios colores simultaneos
    mov  dh, DETAIL_ROW
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET lblPalette
    call WriteString

    mov  dh, DETAIL_ROW + 2
    mov  dl, 4
    call Gotoxy
    mov  eax, COLOR_WAIT
    call SetTextColor
    mov  edx, OFFSET msgState1
    call WriteString

    mov  dh, DETAIL_ROW + 3
    mov  dl, 8
    call Gotoxy
    mov  eax, COLOR_DETECT
    call SetTextColor
    mov  edx, OFFSET msgState2
    call WriteString

    mov  dh, DETAIL_ROW + 4
    mov  dl, 12
    call Gotoxy
    mov  eax, COLOR_PROCESS
    call SetTextColor
    mov  edx, OFFSET msgState3
    call WriteString

    mov  dh, DETAIL_ROW + 5
    mov  dl, 16
    call Gotoxy
    mov  eax, COLOR_SUCCESS
    call SetTextColor
    mov  edx, OFFSET msgState4
    call WriteString

    mov  dh, DETAIL_ROW + 6
    mov  dl, 20
    call Gotoxy
    mov  eax, COLOR_ALERT
    call SetTextColor
    mov  edx, OFFSET msgState5
    call WriteString

    ; 5. Restaurar color por defecto y posicionar cursor final
    mov  dh, DETAIL_ROW + 9
    mov  dl, 0
    call Gotoxy
    mov  eax, COLOR_DEFAULT
    call SetTextColor
    mov  edx, OFFSET msgDone
    call WriteString
    call Crlf
    call Crlf

    call WaitMsg
    exit
main ENDP

END main
