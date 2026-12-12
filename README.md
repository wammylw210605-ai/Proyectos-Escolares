# Proyectos Escolares — Actuaría y Ciencia de Datos

Repositorio de trabajos académicos, scripts en Python y memorias técnicas desarrollados a lo largo de la carrera en Actuaría y Ciencia de Datos. Cada proyecto combina fundamentación teórica con implementación numérica, validación computacional y documentación de resultados.

## Enfoque general del repositorio

* **Modelación cuantitativa y estocástica:** Simulación Monte Carlo, ecuaciones diferenciales estocásticas, análisis de riesgo financiero, métodos numéricos y econometría.
* **Flujo de trabajo reproducible:** Scripts y cuadernos en Python (principalmente en Google Colab con `numpy`, `scipy`, `pandas` y `matplotlib`) acompañados de reportes técnicos y apoyos visuales para exposición.
* **Rigurosidad y transparencia:** Contraste de aproximaciones numéricas frente a resultados analíticos o teóricos, revisión de supuestos y explicitación de alcances y limitaciones.

## Proyectos incluidos

* **Dinámica de tasas de interés y valoración de bonos y derivados (`tasas-interes-bonos-derivados/`):** Simulación bajo la medida neutral al riesgo $\mathbb{Q}$ en Google Colab mediante Euler-Maruyama y variables antitéticas para los modelos de Vasicek y CIR, valoración de bonos cupón cero y con cupón, opciones europeas sobre bono (Jamshidian) y opciones europeas y asiáticas sobre acción en tres regímenes de volatilidad. Incluye el cuaderno `.ipynb` y la memoria en `.docx`.
* **Modelación de riesgo financiero y portafolios:** Análisis cuantitativo en Google Colab integrando series como el tipo de cambio FIX de Banxico y precios de materias primas del Banco Mundial para evaluar VaR, correlaciones, diversificación y exposición al mercado mexicano across distintos portafolios, junto con reporte escrito y presentación.
* **Métodos numéricos y álgebra lineal:** Implementaciones en Python para factorización LU, sustitución hacia adelante y hacia atrás, y visualización de eigenvalores y eigenvectores.
* **Econometría y administración financiera:** Material de estudio, síntesis teórica y presentaciones sobre temas como autocorrelación y fundamentos de administración financiera.

> **Nota:** Varios trabajos utilizan datos históricos o parámetros ilustrativos con fines académicos y de validación metodológica; no constituyen asesoría financiera ni pronósticos de mercado.

## Estructura sugerida del repositorio

* `tasas-interes-bonos-derivados/`: Cuaderno de Google Colab, documento en Word y figuras generadas al ejecutar.
* `riesgo-financiero-portafolios/`: Scripts de análisis, insumos de datos y entregables de reporte y exposición.
* `metodos-numéricos-algebra-lineal/`: Scripts de cálculo numérico y visualización.
* `econometria-finanzas/`: Notas, resúmenes y presentaciones del curso.

## Entorno y ejecución

La mayoría de los proyectos en Python están pensados para ejecutarse en **Google Colab** utilizando librerías científicas estándar (`numpy`, `scipy`, `pandas` y `matplotlib`). Para reproducir un cuaderno, basta con abrir el archivo `.ipynb` correspondiente y ejecutar sus celdas en orden (o usar **Entorno de ejecución > Ejecutar todo**).
