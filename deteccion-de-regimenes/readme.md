# Detección de regímenes de mercado y anomalías en series financieras con modelos ocultos de Markov

Proyecto de Ciencia de Datos y Actuaría enfocado en la modelación de cambios de régimen y detección de observaciones atípicas en series de rendimientos financieros mediante un **Modelo Oculto de Markov (HMM)** con emisiones gaussianas estimado con el algoritmo **Esperanza-Maximización (Baum-Welch)**[cite: 7, 8].

## Descripción general

Los modelos estadísticos ajustados sobre periodos de baja volatilidad suelen perder validez cuando cambia la estructura del mercado[cite: 7]. Siguiendo el enfoque de cadenas de Markov con cambios de régimen y asignación de activos, este proyecto separa estados latentes de calma y crisis y evalúa su comportamiento frente a anomalías y riesgo de cola[cite: 7].

El trabajo se divide en tres bloques principales[cite: 7, 8]:
1. **Experimento sintético con verdad conocida:** Simulación de series de 2,500 días (~10 años) con dos regímenes y 25 anomalías inyectadas de $\pm 6\sigma$ del régimen vigente para evaluar recuperación de parámetros, clasificación de estados, estabilidad en 100 réplicas y tratamiento de atípicos como datos faltantes[cite: 7, 8].
2. **Datos reales (S&P 500, 1999–2018):** Análisis de 5,030 rendimientos logarítmicos diarios en porcentaje del S&P 500 (incluyendo la burbuja puntocom y la crisis de 2008), comparación con recesiones del NBER, selección de número de estados con **BIC** ($K=1,2,3$) y análisis de días con menor valor $p$ predictivo[cite: 7, 8].
3. **Prueba de utilidad:** Comparación del **Valor en Riesgo (VaR)** diario al 99 % y prueba de cobertura incondicional de **Kupiec** entre especificaciones normales y HMM (fijos y reestimados anualmente) en 2007–2009 y 2010–2018, además de una regla simple de alerta de régimen fuera de muestra (2007–2018)[cite: 7, 8].

## Metodología y componentes clave

* **Estimación y decodificación:** Cálculo de log-verosimilitud con algoritmo hacia adelante escalado, probabilidades suavizadas con hacia atrás, estimación de parámetros $(\pi, A, \mu, \sigma)$ por Baum-Welch con múltiples inicios aleatorios y trayectoria más probable mediante Viterbi[cite: 7, 8].
* **Detección y manejo de anomalías:**
  * *Detector en línea (causal):* Marca observaciones con valor $p$ predictivo bilateral $< 0.001$ a partir de la mezcla predictiva a un paso[cite: 7, 8].
  * *Detector fuera de línea:* Identifica excursiones aisladas de un día a crisis en Viterbi o residuos estandarizados $> 4$ respecto del estado suavizado, marginalizando los días marcados (`B[mask, :] = 1.0`) y excluyéndolos del paso M al reestimar[cite: 7, 8].
* **Evaluación actuarial / de riesgo:** Cuantil del 1 % de la distribución predictiva para VaR al 99 %, contraste estadístico $LR \sim \chi^2_1$ de Kupiec y comparación de estrategia de salida a efectivo (`P(alta vol.) > 0.5`) frente a comprar y mantener (sin costos de transacción ni rendimiento del efectivo)[cite: 7, 8].

## Estructura del repositorio

* `Proyecto_Deteccion_Regimenes_HMM.docx` — Documento académico con marco teórico, metodología, resultados, discusión, limitaciones y referencias[cite: 7].
* `Proyecto_Deteccion_Regimenes_HMM.ipynb` — Cuaderno de Google Colab con la implementación propia en NumPy/Numba, validación frente a `hmmlearn`, experimentos sintéticos, análisis del S&P 500 y pruebas de VaR/alerta[cite: 7, 8].
* `figuras/` — Directorio generado automáticamente al ejecutar el cuaderno para almacenar las gráficas producidas[cite: 8].

## Reproducibilidad y ejecución

* **Datos:** La serie diaria del S&P 500 (4 de enero de 1999 al 31 de diciembre de 2018) proviene del paquete `arch`, por lo que no requiere descargas externas manuales[cite: 7, 8]. Las simulaciones utilizan semillas fijas[cite: 7, 8].
* **Dependencias principales:** `numpy`, `pandas`, `matplotlib`, `scipy`, `arch`, `hmmlearn` y `numba` (opcional, acelera los bucles compilados con `@njit`)[cite: 7, 8].
* **En Google Colab:** Abre `Proyecto_Deteccion_Regimenes_HMM.ipynb` y ejecuta *Entorno de ejecución > Ejecutar todo*; la celda inicial instala `arch` y `hmmlearn` si no están disponibles y crea la carpeta `figuras/`[cite: 8].

## Limitaciones y extensiones futuras

Entre las limitaciones señaladas en el estudio se encuentran las emisiones gaussianas con parámetros constantes por ventana, probabilidades de transición homogéneas en el tiempo, el corte temporal de la muestra real en 2018 y la ausencia de costos de transacción en la regla de alerta[cite: 7]. Como extensiones naturales se plantean distribuciones de colas pesadas (como $t$ de Student), transiciones dependientes de variables macroeconómicas/financieras y aplicaciones a mercados o series de México[cite: 7].
