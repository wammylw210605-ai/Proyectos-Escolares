# Proyección de regímenes estocásticos y de mercado

Repositorio enfocado en el modelado, la proyección y el análisis de regímenes para series financieras y dinámicas estocásticas. El proyecto examina cómo cambian la volatilidad, la persistencia y el comportamiento del riesgo entre distintos estados o regímenes, integrando simulación computacional y evaluación cuantitativa para respaldar decisiones y pruebas de sensibilidad.

> **Alcance y supuestos:** Los escenarios, parámetros o muestras utilizadas en este repositorio tienen fines académicos, metodológicos y de análisis cuantitativo. No constituyen asesoría financiera, recomendación de inversión ni pronóstico de mercado garantizado.

## Objetivo y enfoque técnico

El objetivo del proyecto es estructurar un flujo reproducible para proyectar comportamientos bajo distintos regímenes y contrastar cómo responden las métricas de riesgo o las trayectorias simuladas ante cambios de estado.

* **Identificación y proyección de regímenes:** Caracterización de estados de mercado o volatilidad (por ejemplo, baja volatilidad/calma, transición/normal y alta volatilidad/estrés) y proyección de trayectorias o métricas condicionadas al régimen.
* **Simulación y cuantificación de riesgo:** Generación de escenarios estocásticos, evaluación de dispersión, colas o métricas de riesgo y análisis de sensibilidad entre regímenes.
* **Reproducibilidad y validación:** Organización modular del código, control de semilla aleatoria cuando aplica, uso de rutas relativas y contraste frente a referencias o supuestos base.

## Requisitos del entorno y software

Para ejecutar el proyecto en **Google Colab** o en un entorno local de Python se requieren las siguientes herramientas y librerías:

* **Entorno:** Google Colab o Python 3 compatible con los scripts o cuadernos del repositorio.
* **Librerías de Python:** `numpy`, `pandas`, `scipy` y `matplotlib` (instalar en entorno local con `pip install numpy pandas scipy matplotlib` si no están disponibles).
* **Archivos del proyecto:** Código principal (`.ipynb` o `.py`), documento teórico/metodológico y carpeta o referencia de datos/salidas.

## Estructura del repositorio

* `src/` o cuaderno principal (`.ipynb` / `.py`): Implementación de la proyección de regímenes, simulaciones y cálculo de métricas.
* `docs/` o documento teórico: Fundamentación conceptual, justificación del problema, metodología paso a paso y análisis de resultados.
* `data/` (o enlace/muestra si aplica): Insumos de datos utilizados o documentación de origen y extracción.
* `outputs/` o `figuras/`: Gráficas, tablas o resultados generados al ejecutar el proyecto.

## Guía paso a paso de ejecución

1. **Obtener el repositorio:** Clona o descarga el repositorio en tu máquina o ábrelo en Google Colab.
2. **Preparar el entorno:** Verifica que estén instaladas `numpy`, `pandas`, `scipy` y `matplotlib` (en Google Colab suelen venir preinstaladas).
3. **Configurar rutas y datos:** Asegúrate de trabajar desde la raíz del repositorio usando rutas relativas (por ejemplo, `./data/...`) para evitar errores por rutas locales absolutas.
4. **Ejecutar el código:** Corre las celdas o el script principal en orden (en Google Colab: **Entorno de ejecución > Ejecutar todo**).
5. **Revisar salidas:** Inspecciona las gráficas, tablas y métricas generadas y compáralas con el desarrollo metodológico del documento teórico.

## Datos y fuentes de insumos

Si el proyecto emplea series históricas o conjuntos de datos externos, colócalos en la carpeta correspondiente del repositorio o documenta aquí su fuente oficial, fecha de corte y script o procedimiento de extracción. Si la base de datos supera el límite de `100 MB` de GitHub, incluye una muestra representativa en el repositorio y agrega el enlace directo de descarga (Drive, portal oficial o fuente correspondiente). Si utiliza parámetros o series simuladas/sintéticas, indícalo expresamente en esta sección.

## Limitaciones y trabajo futuro

Los modelos de regímenes dependen de la definición de estados, el periodo muestral, la frecuencia de los datos y los supuestos de transición o simulación elegidos; cambios estructurales abruptos o supuestos simplificadores pueden limitar su validez fuera de muestra. Como líneas futuras se contemplan la ampliación a más regímenes o variables, la validación fuera de muestra y el refinamiento de la calibración o de las métricas de riesgo.
