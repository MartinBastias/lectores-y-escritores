# Tarea 2: Lectores y escritores

**Políticas de prioridad: monitores y operaciones atómicas**  
*Sistemas Operativos, 2026 — Universidad de Concepción*  
*Profesora: Cecilia Paola Hernández Rivas*

## Integrantes

- Pablo Bascuñán Espina
- Martin Bastias Neira
- Javiera Díaz Grandón
- Cristobal Valenzuela Escobar

## Estructura del proyecto

| Archivo / Carpeta | Descripción |
| :--- | :--- |
| `control_rw.hpp` | Interfaz base abstracta `ControlRW`, enumeración `Politica`, estructura compartida `Registro` y declaración de `thread_local int id_hebra`. |
| `monitor_rw.hpp` / `monitor_rw.cpp` | Implementación de `MonitorRW` con `std::mutex` y `std::condition_variable` para las políticas `Lectores`, `Escritores` y `Fifo`, junto con el registro de la traza de admisión. |
| `verificador.hpp` / `verificador.cpp` | Estructuras de traza (`AnotacionTraza`, `ResultadoVerificacion`) y función `verificar_traza()` para comprobar exclusión mutua, reglas de prioridad e indicador de evidencia. |
| `control_atomico_rw.hpp` / `control_atomico_rw.cpp` | Implementación de `ControlAtomicoRW` con prioridad de escritores en una única palabra `std::atomic<std::uint64_t>` mediante CAS y contadores `thread_local` por causa de fallo. |
| `rw.cpp` | Programa principal: validación de argumentos, creación y `join()` de hebras, verificación de invariantes, medición de tiempos de pared/CPU/espera y resumen de salida. |
| `Makefile` | Reglas de compilación estándar (`make`), con ThreadSanitizer (`make tsan`) y limpieza (`make clean`). |
| `run_e1.sh` | Script para ejecutar las 100 corridas del experimento E1 (4 casos × 5 configuraciones × 5 repeticiones) y generar tablas resumen. |
| `resultados/` | Salidas completas (`e1_resultados.txt`), CSV (`e1_resumen.csv`) y tablas (`e1_tablas.md`) de E1. |
| `readme.txt` | Instrucciones de compilación, ejecución y reproducción de resultados. |

## Compilación

En Linux o WSL con `g++` (C++17) y `pthreads`:

```bash
make        # Genera el ejecutable principal ./rw
make tsan   # Genera ./rw_tsan instrumentado con ThreadSanitizer
make clean  # Elimina binarios generados
```

Compilación manual equivalente:

```bash
g++ -std=c++17 -O2 -Wall -Wextra -pthread rw.cpp monitor_rw.cpp control_atomico_rw.cpp verificador.cpp -o rw
```

## Ejecución y reproducción de resultados

Formato general:

```bash
./rw <modo> <politica> <L> <E> <K> <dur_lec_us> <dur_esc_us> [notraza]
```

- **Ejemplos básicos:**
  ```bash
  ./rw cond lectores 6 2 100 200 500
  ./rw cond escritores 6 2 100 200 500
  ./rw cond fifo 6 2 100 200 500
  ./rw atomic escritores 6 2 100 200 500
  ./rw cond escritores 6 2 100 200 500 notraza
  ```
- **Reproducir E1:**
  ```bash
  chmod +x run_e1.sh
  ./run_e1.sh
  ```
- **Reproducir E2 (política `escritores`, 5 repeticiones por caso):** ejecutar `cond escritores ... notraza` y `atomic escritores ...` en las configuraciones `1 1 20 500 500`, `6 2 100 200 500`, `2 6 100 500 200`, `8 8 10000 0 0` y `8 1 200 1000 100` (detalle completo en `readme.txt`).
- **Verificar con ThreadSanitizer:** ejecutar `./rw_tsan` tras `make tsan` sobre las cuatro variantes (`cond lectores`, `cond escritores`, `cond fifo` y `atomic escritores`).
