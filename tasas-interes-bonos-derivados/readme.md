# Dinámica de tasas de interés y valoración de bonos y derivados bajo $\mathbb{Q}$

Proyecto de modelación estocástica y simulación Monte Carlo centrado en la dinámica de la tasa corta de interés y la valoración de bonos y opciones bajo la medida neutral al riesgo $\mathbb{Q}$. El trabajo contrasta estimaciones obtenidas con el esquema numérico de Euler-Maruyama y variables antitéticas frente a soluciones analíticas cerradas bajo distintos regímenes de volatilidad[cite: 8, 9].

> **Alcance y supuestos:** Los parámetros son ilustrativos, inspirados en el orden de magnitud de tasas nominales en México (tasa inicial cercana al $7\,\%$), sin calibración a una curva observada de mercado. Este repositorio tiene fines académicos y de validación numérica; no constituye pronóstico de tasas, valoración de mercado ni asesoría financiera[cite: 8, 9].

## Objetivo y enfoque técnico

El objetivo del proyecto es evaluar el comportamiento de discretizaciones estocásticas y simulaciones Monte Carlo en la valoración de instrumentos de renta fija y derivados sobre tasa o acción subyacente. Se comparan trayectorias simuladas con resultados teóricos conocidos para verificar consistencia, sesgo y orden de convergencia en tres escenarios (calma, normal y estrés)[cite: 8, 9].

* **Dinámica neutral al riesgo ($\mathbb{Q}$):** Descuento estocástico $\exp\big(-\int_0^T r_s\,ds\big)$, cálculo de precios de bonos cupón cero $P(0,T)$ y rendimientos continuos $y(T) = -\ln P(0,T)/T$
* **Modelos de tasa corta:** Formulación de Vasicek (gaussiana con reversión a la media y posible negatividad) y Cox-Ingersoll-Ross (CIR, volatilidad proporcional a $\sqrt{r_t}$, revisión de la condición de Feller $2\kappa\theta \ge \sigma^2$ y truncamiento de Lord et al. $\max(r, 0)$)
* **Derivados y activo subyacente:** Movimiento browniano geométrico para opciones europeas (frente a Black-Scholes y su delta) y asiática con promedio aritmético diario, además de opción europea sobre bono cupón cero contrastada con la fórmula de Jamshidian
* **Métodos numéricos y varianza:** Discretización de Euler-Maruyama con regla del trapecio para la integral de descuento, reducción de varianza mediante variables antitéticas ($Z$ y $-Z$) y pruebas de convergencia fuerte y débil[cite: 8, 9]

## Requisitos del entorno y software

Para ejecutar el proyecto completo en **Google Colab** o en un entorno local de Python se requieren las siguientes dependencias y recursos:

* **Plataforma:** Google Colab o entorno de Python 3 compatible con cuadernos `.ipynb`
* **Librerías de Python:** `numpy`, `scipy`, `pandas` y `matplotlib` (instalar o verificar mediante `pip install numpy scipy pandas matplotlib` si ejecutas en entorno local)
* **Archivos del proyecto:** `Proyecto_Tasas_Interes_Bonos_Derivados.ipynb` y la memoria técnica `Proyecto_Tasas_Interes_Bonos_Derivados.docx`[cite: 8, 9]

## Estructura del repositorio

* `Proyecto_Tasas_Interes_Bonos_Derivados.ipynb`: Cuaderno principal con la simulación, tablas comparativas, pruebas de convergencia y generación de gráficas
* `Proyecto_Tasas_Interes_Bonos_Derivados.docx`: Documento teórico y metodológico con marco conceptual, supuestos, resultados, limitaciones y referencias
* `figuras/`: Directorio creado automáticamente al correr el cuaderno para guardar las imágenes generadas[cite: 8, 9]

## Guía paso a paso de ejecución

1. **Obtener el repositorio:** Clona o descarga los archivos del repositorio en tu equipo o sube el cuaderno `Proyecto_Tasas_Interes_Bonos_Derivados.ipynb` a Google Colab.
2. **Verificar dependencias:** En Google Colab las librerías científicas suelen estar disponibles; si trabajas en local, instala `numpy`, `scipy`, `pandas` y `matplotlib` antes de abrir el cuaderno.
3. **Ejecutar el cuaderno:** Abre `Proyecto_Tasas_Interes_Bonos_Derivados.ipynb` y corre todas las celdas en orden (en Google Colab: **Entorno de ejecución > Ejecutar todo**). El código emplea semilla fija y rutas relativas o generación local de salidas, por lo que no depende de rutas absolutas de disco.
4. **Revisar resultados y figuras:** Tras finalizar la ejecución, inspecciona las salidas numéricas y tablas en el cuaderno y consulta las gráficas guardadas en la carpeta `figuras/`, junto con el desarrollo formal en `Proyecto_Tasas_Interes_Bonos_Derivados.docx`[cite: 8, 9].

## Datos y fuentes de insumos

Este proyecto no depende de bases de datos externas ni archivos pesados (por encima de 100 MB); los parámetros de simulación (como $r_0 = 7\,\%$, $\theta = 8\,\%$, $\kappa = 0.30$, $52$ pasos anuales, $100\,000$ trayectorias en $50\,000$ pares antitéticos y regímenes de volatilidad) se definen directamente dentro del código[cite: 8, 9]. En caso de que en una extensión futura incorpores series históricas externas, documenta aquí su origen y coloca los archivos o enlaces correspondientes dentro del repositorio[cite: 8, 9].

## Limitaciones y trabajo futuro

Al trabajar bajo $\mathbb{Q}$ sin calibración empírica, con modelos de un solo factor y tasa constante en la dinámica del activo subyacente sin correlación con la tasa corta, los resultados no reflejan cotizaciones reales ni pronósticos de mercado. Como siguientes pasos se propone calibrar a una curva observada de tasas en México y explorar modelos ajustados exactamente a la estructura a plazo inicial o de dos factores[cite: 8].
