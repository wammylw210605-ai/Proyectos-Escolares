# Dinámica de tasas de interés y valoración de bonos y opciones con ecuaciones diferenciales estocásticas

Proyecto de matemáticas financieras y actuariales enfocado en modelar la tasa de interés de corto plazo mediante ecuaciones diferenciales estocásticas y emplear dichas dinámicas para valorar bonos y opciones bajo distintos regímenes de volatilidad[cite: 8, 9]. El trabajo contrasta estimaciones obtenidas por simulación Monte Carlo bajo la medida neutral al riesgo $\mathbb{Q}$ (mediante el esquema de Euler-Maruyama) frente a fórmulas analíticas cerradas para verificar el comportamiento numérico del simulador[cite: 8, 9].

> **Nota sobre alcance y datos:** Los parámetros son supuestos ilustrativos de magnitud similar a la de las tasas nominales mexicanas (tasa corta cercana a $7\,\%$) y no corresponden a una calibración a una curva observada[cite: 8, 9]. Este proyecto no pronostica tasas ni representa precios de mercado; su propósito es validar la simulación estocástica y analizar sensibilidades de valoración[cite: 8, 9].

## Alcance y modelos implementados

El repositorio reúne el documento técnico (`Proyecto_Tasas_Interes_Bonos_Derivados.docx`) y el cuaderno de ejecución (`Proyecto_Tasas_Interes_Bonos_Derivados.ipynb`), cubriendo los siguientes componentes[cite: 8, 9]:

* **Valoración neutral al riesgo ($\mathbb{Q}$):** Cálculo del precio en $t=0$ de un pago futuro $X$ en $T$ mediante el factor de descuento estocástico $\exp\big(-\int_0^T r_s\,ds\big)$, con precio del bono cupón cero $P(0,T)$ y rendimiento continuo $y(T) = -\ln P(0,T)/T$[cite: 8, 9].
* **Modelo de Vasicek:** Dinámica gaussiana con reversión a la media $dr_t = \kappa(\theta - r_t)\,dt + \sigma\,dW_t$, momentos teóricos conocidos y solución exponencial afín para el bono cupón cero (con posibilidad de tasas negativas)[cite: 8, 9].
* **Modelo Cox-Ingersoll-Ross (CIR):** Dinámica con volatilidad proporcional a $\sqrt{r_t}$ dada por $dr_t = \kappa(\theta - r_t)\,dt + \sigma\sqrt{r_t}\,dW_t$, evaluando el cumplimiento de la condición de Feller ($2\kappa\theta \ge \sigma^2$) y contraste con su fórmula cerrada[cite: 8, 9].
* **Movimiento browniano geométrico y derivados:** Dinámica de acción $dS_t = rS_t\,dt + \sigma S_t\,dW_t$ para valorar calls y puts europeas y delta frente a Black-Scholes, una call europea sobre bono cupón cero frente a la fórmula de Jamshidian, y una call asiática con promedio aritmético diario (sin fórmula cerrada)[cite: 8, 9].
* **Discretización y reducción de varianza:** Esquema de Euler-Maruyama con regla del trapecio para la integral de descuento, truncamiento total de Lord et al. en CIR ($\max(r, 0)$) y pares de variables antitéticas ($Z$ y $-Z$)[cite: 8, 9].

## Parámetros y escenarios de volatilidad

Los experimentos utilizan $r_0 = 7\,\%$, nivel de largo plazo $\theta = 8\,\%$, velocidad de reversión $\kappa = 0.30$, paso semanal ($52$ pasos por año), $100\,000$ trayectorias ($50\,000$ parejas antitéticas) y semilla fija[cite: 8, 9]. Para la acción se fijan $S_0 = K = 100$, tasa constante $r = 7\,\%$ y vencimiento de un año[cite: 8, 9].

| Régimen | $\sigma$ Vasicek | $\sigma$ CIR | $\sigma$ Acción |
| :--- | :---: | :---: | :---: |
| Calma | $0.005$ | $0.020$ | $0.15$ |
| Normal | $0.010$ | $0.040$ | $0.30$ |
| Estrés | $0.020$ | $0.080$ | $0.60$ |

## Verificaciones y análisis incluidos

* **Momentos y precios de cupón cero:** Comparación de media y desviación estándar de la tasa de Vasicek a dos años y del precio de un cupón cero a cinco años en Vasicek y CIR across los tres regímenes[cite: 8, 9].
* **Orden de convergencia:** Medición empírica del orden fuerte ($\approx 0.49$, teórico $0.5$) sobre el movimiento browniano geométrico y del orden débil / sesgo de discretización ($\approx 1.01$, teórico $1$) para pasos de $1$ año hasta $1/52$ de año[cite: 8, 9].
* **Estructura temporal, bono con cupón y opciones:** Construcción de curvas de rendimiento continuo a distintos plazos y tasas iniciales, valoración de un bono a cinco años con cupón anual de $8\,\%$ semestral (incluyendo duración modificada, convexidad y distribución a un año bajo $\mathbb{Q}$), opción sobre bono (Jamshidian) y opciones europeas y asiática sobre acción[cite: 8, 9].

## Estructura del proyecto y ejecución

* `Proyecto_Tasas_Interes_Bonos_Derivados.ipynb`: Cuaderno de Google Colab con toda la implementación y reproducción de tablas y gráficas[cite: 8, 9].
* `Proyecto_Tasas_Interes_Bonos_Derivados.docx`: Memoria del proyecto con marco teórico, metodología, resultados, limitaciones y referencias[cite: 8].
* `figuras/`: Carpeta generada automáticamente al ejecutar el cuaderno donde se almacenan las figuras producidas[cite: 9].

**Dependencias y reproducción:** Requiere `numpy`, `scipy`, `pandas` y `matplotlib`[cite: 8, 9]. En Google Colab se reproduce de principio a fin seleccionando **Entorno de ejecución > Ejecutar todo**[cite: 9].

## Limitaciones y líneas futuras

Al estar formulados bajo $\mathbb{Q}$ sin calibración empírica, ser modelos de un solo factor y emplear tasa constante en el activo subyacente sin correlación con la tasa corta, los resultados no representan pronósticos ni precios de mercado[cite: 8]. Como extensión natural se plantea calibrar a una curva observada de tasas en México y explorar modelos ajustados exactamente a la curva inicial o de dos factores[cite: 8].
