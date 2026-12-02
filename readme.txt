Tarea 2: Lectores y escritores
Políticas de prioridad: monitores y operaciones atómicas
Sistemas Operativos, 2026 — Universidad de Concepción

Integrantes
-----------
- Pablo Bascuñán Espina
- Martin Bastias Neira
- Javiera Díaz Grandón
- Cristobal Valenzuela Escobar

1. Requisitos y compilación
---------------------------
Se requiere g++ con soporte para C++17 y pthreads en entorno Linux (o WSL).

Para compilar el ejecutable principal `rw` utilizando Make:

    make

O directamente con g++:

    g++ -std=c++17 -O2 -Wall -Wextra -pthread rw.cpp monitor_rw.cpp control_atomico_rw.cpp verificador.cpp -o rw

Para compilar la versión instrumentada con ThreadSanitizer (`rw_tsan`):

    make tsan

Para eliminar los binarios generados:

    make clean

2. Uso general
--------------
Formato de invocación:

    ./rw <modo> <politica> <L> <E> <K> <dur_lec_us> <dur_esc_us> [notraza]

Parámetros:
  - <modo>       : cond | atomic
  - <politica>   : lectores | escritores | fifo  (atomic solo admite escritores)
  - <L>          : número de hebras lectoras (L >= 1)
  - <E>          : número de hebras escritoras (E >= 1, L + E <= 1000)
  - <K>          : operaciones por hebra (K >= 1)
  - <dur_lec_us> : duración simulada de cada lectura en microsegundos (>= 0)
  - <dur_esc_us> : duración simulada de cada escritura en microsegundos (>= 0)
  - [notraza]    : parámetro opcional para desactivar el registro de traza (E2)

Códigos de salida:
  - 0 : ejecución válida (invariantes y verificación de política correctas)
  - 1 : error en los argumentos de entrada o en la creación de hebras
  - 2 : incumplimiento de alguna invariante o regla de prioridad

Ejemplos básicos:
    ./rw cond lectores 6 2 100 200 500
    ./rw cond escritores 6 2 100 200 500
    ./rw cond fifo 6 2 100 200 500
    ./rw atomic escritores 6 2 100 200 500
    ./rw cond escritores 6 2 100 200 500 notraza

3. Reproducción de resultados
-----------------------------
3.1. Experimentos E1 (corrección y prioridades)
Ejecutar el script incluido (corre los 4 casos × 5 configuraciones × 5 repeticiones):

    chmod +x run_e1.sh
    ./run_e1.sh

El script genera `e1_resultados.txt`, `e1_resumen.csv` y `e1_tablas.md`.
Los resultados completos obtenidos para el informe se encuentran guardados en la
carpeta `resultados/`.

3.2. Experimentos E2 (comparación de costo: cond con notraza vs. atomic)
Ejecutar 5 repeticiones de cada configuración en política `escritores` para ambos modos
(usando K = 10000 en la configuración sin pausas):

    ./rw cond escritores 1 1 20 500 500 notraza
    ./rw atomic escritores 1 1 20 500 500

    ./rw cond escritores 6 2 100 200 500 notraza
    ./rw atomic escritores 6 2 100 200 500

    ./rw cond escritores 2 6 100 500 200 notraza
    ./rw atomic escritores 2 6 100 500 200

    ./rw cond escritores 8 8 10000 0 0 notraza
    ./rw atomic escritores 8 8 10000 0 0

    ./rw cond escritores 8 1 200 1000 100 notraza
    ./rw atomic escritores 8 1 200 1000 100

3.3. Verificación con ThreadSanitizer (carreras de datos)
Tras compilar con `make tsan`, ejecutar las variantes con `./rw_tsan`, por ejemplo:

    ./rw_tsan cond lectores 6 2 100 200 500
    ./rw_tsan cond escritores 6 2 100 200 500
    ./rw_tsan cond fifo 6 2 100 200 500
    ./rw_tsan atomic escritores 6 2 100 200 500
    ./rw_tsan atomic escritores 8 8 2000 0 0

4. Estructura del proyecto
--------------------------
- control_rw.hpp               : Interfaz común ControlRW, enum Politica y struct Registro.
- monitor_rw.hpp / .cpp        : MonitorRW (Lectores, Escritores, FIFO y registro de traza).
- verificador.hpp / .cpp       : Estructuras de traza y función verificar_traza().
- control_atomico_rw.hpp / .cpp: ControlAtomicoRW (palabra atómica, CAS y contadores locales).
- rw.cpp                       : Programa principal (argumentos, hebras, invariantes y métricas).
- Makefile                     : Reglas all (rw), tsan (rw_tsan) y clean.
- run_e1.sh                    : Script para ejecutar las 100 corridas de E1.
- resultados/                  : Salidas, CSV y tablas generadas para E1.
- readme.txt                   : Instrucciones de compilación y reproducción de resultados.
