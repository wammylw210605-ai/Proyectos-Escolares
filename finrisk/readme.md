# FINRISK: Sistema de Análisis y Gestión del Riesgo de Volatilidad de Materias Primas en el Mercado Financiero Mexicano

## 1. Resumen Ejecutivo y Objetivo
Este proyecto implementa un sistema de base de datos relacional y un flujo analítico en Python para almacenar, estructurar y consultar series históricas de precios de materias primas (*commodities*) y variables financieras del mercado mexicano.

El objetivo principal es garantizar la integridad, trazabilidad y reproducibilidad de los insumos de riesgo mediante un modelo relacional normalizado, conectado con Python para su consulta, validación y análisis de volatilidad.

---

## 2. Estructura de la Carpeta
* `FINRISK_DB_Colab.ipynb`: Notebook en Python con la conexión a la base de datos, carga de series históricas, consultas analíticas y validación de resultados.
* `FINRISK_DB.sql`: Script SQL con la definición del esquema relacional (tablas, llaves primarias y foráneas) y consultas estructuradas.
* `finrisk.db`: Base de datos SQLite poblada y lista para consulta directa.
* `ER_FINRISK_DB.png`: Diagrama Entidad-Relación (ER) que muestra la arquitectura y relaciones entre tablas.
* `Sistema de análisis y gestión de...` *(documento teórico)*: Documento teórico y metodológico con la justificación del proyecto (porqué y para qué), modelo de datos y desarrollo paso a paso (cómo).
* `CMO-Historical-Data-Monthly.xlsx`: Fuente de datos histórica mensual de precios de materias primas del Banco Mundial.

---

## 3. Requisitos del Entorno
El proyecto está diseñado para ejecutarse en **Google Colab** o en un entorno local con **Python 3.10+** y soporte para **SQLite**.

### Librerías necesarias
* `sqlite3` (incluida en la librería estándar de Python)
* `pandas`
* `numpy`
* `matplotlib`
* `openpyxl`
* `requests`

*(Si ejecutas el notebook en Google Colab, estas librerías ya vienen preinstaladas. En un entorno local, puedes instalar las dependencias externas con `pip install pandas numpy matplotlib openpyxl requests`).*

---

## 4. Fuentes de Datos y Configuración
Para mantener la reproducibilidad del proyecto sin depender de rutas locales de una computadora específica:
1. **Banco de México (Banxico - SIE API):** Series históricas del tipo de cambio FIX (`SF43718`). Para ejecutar consultas en vivo se requiere un **Token de consulta de la API de Banxico** configurado en la celda inicial del notebook.
2. **Banco Mundial (World Bank Commodity Price Data):** Archivo histórico mensual `CMO-Historical-Data-Monthly.xlsx` incluido directamente en esta carpeta mediante ruta relativa (`./`).

---

## 5. Instrucciones de Ejecución (Paso a Paso)
1. **Descargar o clonar los archivos:** Descarga el contenido de la carpeta `finrisk` manteniendo el notebook, la base de datos `finrisk.db`, el script `FINRISK_DB.sql` y `CMO-Historical-Data-Monthly.xlsx` en el mismo directorio (`./`).
2. **Revisar la estructura relacional:** Inspecciona `ER_FINRISK_DB.png` y `FINRISK_DB.sql` para conocer las tablas, llaves y consultas definidas.
3. **Abrir el notebook:** Carga `FINRISK_DB_Colab.ipynb` en **Google Colab** o **Jupyter Notebook**, asegurándote de tener disponibles en la carpeta de trabajo `finrisk.db` y `CMO-Historical-Data-Monthly.xlsx`.
4. **Ejecutar el análisis:** Corre todas las celdas en orden secuencial (`Entorno de ejecución` → `Ejecutar todas`) para validar la conexión a SQLite, la carga de datos y la ejecución de las consultas y visualizaciones.

---

## 6. Metodología Aplicada
* **Modelado y persistencia relacional:** Diseño del esquema en SQL (`FINRISK_DB.sql`), generación del diagrama ER (`ER_FINRISK_DB.png`) y carga de datos estructurados en `finrisk.db`.
* **Integración y validación en Python:** Extracción/lectura de series históricas, consultas SQL desde el notebook y revisión de consistencia de los datos para el análisis de riesgo de mercado.
