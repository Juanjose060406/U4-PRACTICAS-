/* ============================================================================
 * MainHibrido.c
 * Tecnologico Nacional de Mexico - Campus Culiacan
 * Asignatura: Lenguajes de Interfaz (SCC-1014) - Unidad 4
 * Docente: Dr. Jose Luis Medina Jimenez
 * Alumno: Angulo Martinez Juan Jose (24170471)
 *
 * Practica 2: Programacion hibrida entre C y Ensamblador MASM x86 (32 bits)
 *   - El modulo en C gestiona la entrada/salida estandar, los arreglos de
 *     datos y la presentacion final.
 *   - El modulo en Ensamblador (OperacionesHibrido.asm) ejecuta el calculo
 *     aritmetico sobre el arreglo y el control directo de colores en consola
 *     mediante convencion de llamada __cdecl.
 * ============================================================================ */

#include <stdio.h>

/* Prototipos de procedimientos definidos en OperacionesHibrido.asm (__cdecl) */
extern void __cdecl MostrarEncabezadoASM(const char* titulo, unsigned long colorAttr);
extern int  __cdecl SumarArregloASM(const int* datos, int cantidad);
extern int  __cdecl ObtenerMaximoASM(const int* datos, int cantidad);
extern void __cdecl RestaurarColorASM(void);

/* Funcion en C invocada desde Ensamblador (callback hibrido __cdecl) */
void __cdecl NotificarResultadoDesdeC(int suma, int maximo, int totalElementos)
{
    double promedio = (totalElementos > 0) ? ((double)suma / totalElementos) : 0.0;
    printf("[Callback C] Elementos procesados : %d\n", totalElementos);
    printf("[Callback C] Suma total (MASM)    : %d\n", suma);
    printf("[Callback C] Valor maximo (MASM)  : %d\n", maximo);
    printf("[Callback C] Promedio calculado   : %.2f\n", promedio);
}

int main(void)
{
    int lecturas[] = { 24, 26, 25, 29, 27, 23 };
    int n = (int)(sizeof(lecturas) / sizeof(lecturas[0]));
    int i;
    int sumaTotal = 0;
    int valorMaximo = 0;

    /* 0x1E = texto amarillo (14) sobre fondo azul (1 * 16) */
    MostrarEncabezadoASM("PRACTICA 2: PROGRAMACION HIBRIDA C + MASM x86 (__cdecl)", 0x1E);

    printf("Arreglo enviado desde C hacia Ensamblador:\n  ");
    for (i = 0; i < n; i++) {
        printf("[%d]=%d  ", i, lecturas[i]);
    }
    printf("\n\n");

    /* Invocar rutinas en Ensamblador x86 */
    sumaTotal   = SumarArregloASM(lecturas, n);
    valorMaximo = ObtenerMaximoASM(lecturas, n);

    printf("Resultados devueltos a C por los registros EAX de MASM:\n");
    printf("  -> Suma devuelta por SumarArregloASM     : %d\n", sumaTotal);
    printf("  -> Maximo devuelto por ObtenerMaximoASM  : %d\n\n", valorMaximo);

    RestaurarColorASM();
    printf("Presione Enter para finalizar...");
    getchar();
    return 0;
}
