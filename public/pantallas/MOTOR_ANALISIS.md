# Motor de Análisis de Suelo TeraLab

Este documento explica el funcionamiento técnico del motor de análisis de suelo de TeraLab, su integración con la API de Google Gemini y las diversas fuentes de datos geoespaciales y climáticos externos.

## 1. Arquitectura del Sistema

El motor de análisis funciona mediante un modelo de **Inteligencia Artificial Multimodal** que combina información visual (fotografías del terreno) con datos contextuales provenientes de sensores remotos y bases de datos edafológicas globales.

### Componentes Clave:
*   **Cerebro de Análisis (Google Gemini):** Utiliza modelos de última generación (Gemini 1.5/2.0 Flash) para procesar imágenes de suelo y correlacionarlas con el contexto geográfico.
*   **Agregador de Geodatos:** Un servicio intermedio que consulta múltiples APIs externas antes de realizar la inferencia de IA.
*   **Base de Datos de Cultivos:** Un catálogo interno que parametriza las necesidades específicas de cada cultivo según la FAO y la NOM-021.

---

## 2. Interacción con APIs Externas

Para que el análisis sea preciso, el motor "enriquece" la solicitud de IA con datos en tiempo real de las siguientes fuentes:

### A. Geodata Edáfica (SoilGrids - ISRIC)
Proporciona una línea de base histórica del suelo a diferentes profundidades (0-5cm, 5-15cm):
*   **Textura:** Porcentajes de arcilla, arena y limo.
*   **Carbono Orgánico:** Contenido de materia orgánica a nivel de suelo profundo.
*   **Densidad Aparente:** Indicador de la porosidad natural del suelo.

### B. Datos Climáticos (Open-Meteo)
Analiza las condiciones hidrometeorológicas de los últimos 30 días y el pronóstico a 7 días:
*   **Precipitación Acumulada:** (3d, 7d, 30d) para entender el estado de humedad actual.
*   **Evapotranspiración (ET0):** Vital para calcular el balance hídrico (superávit o déficit).
*   **Temperaturas Extremeas:** Impacto en la actividad biológica y evaporación.

### C. Teledetección Satelital (AgroMonitoring / Sentinel-2)
Proporciona la visión desde el espacio del vigor vegetal en el punto exacto:
*   **NDVI (Índice de Vegetación de Diferencia Normalizada):** Salud actual de la planta.
*   **Anomalía de NDVI:** Comparativa del estado actual vs. el promedio histórico de la zona.
*   **Estrés Vegetativo:** Detección temprana de problemas antes de ser visibles al ojo humano.

### D. Topografía (Open-Elevation)
*   **Elevación y Pendiente:** Crucial para determinar riesgos de erosión y escurrimiento de agua.

---

## 3. El Rol de Google Gemini

Contrario a un modelo de visión simple, TeraLab utiliza a Gemini como un **Agrónomo Experto Virtual**. El proceso es el siguiente:

1.  **Prompt de Ingenería Contextual:** Se envía un "System Instruction" masivo que incluye los datos de las APIs externas, el tipo de cultivo y las fotos.
2.  **Validación Cruzada:** Se instruye a la IA a comparar lo que ve en las fotos con lo que dicen los satélites. *Ejemplo: Si SoilGrids dice que el suelo es arenoso pero la IA ve grietas de contracción en la foto, prioriza el análisis visual por ser de mayor resolución temporal.*
3.  **Razonamiento Agronómico:** La IA genera recomendaciones basadas en principios científicos (como la ley del mínimo de Liebig) adaptadas al contexto mexicano.

---

## 4. Listado de Indicadores Factibles

A continuación, se listan todos los indicadores que el motor es capaz de generar mediante esta integración:

### Indicadores Físicos (Visual + Geodata)
*   **Clase de Textura:** (Franco, Arcilloso, Arenoso, etc.)
*   **Nivel de Compactación:** Estimación de resistencia mecánica.
*   **Pedregosidad:** Porcentaje de cobertura de piedras y tamaño.
*   **Costra Superficial:** Presencia y severidad de sellado del suelo.
*   **Estructura del Suelo:** Tipos de agregados visibles.
*   **Signos de Erosión:** Tipo (hídrica/eólica) y severidad.

### Indicadores Químicos (Inferencia + Geodata)
*   **pH Estimado:** Clasificación de acidez o alcalinidad con rangos numéricos.
*   **Materia Orgánica:** Estimación porcentual (%) y nivel (Bajo/Medio/Alto).
*   **Salinidad:** Detección de eflorescencias salinas y severidad.
*   **Carbono Orgánico del Suelo:** Referencia de almacenamiento de carbono.

### Indicadores Hídricos y Climáticos
*   **Estado de Humedad:** (Seco, Húmedo, Saturado).
*   **Capacidad de Retención de Agua:** Basada en textura y materia orgánica.
*   **Tasa de Infiltración:** Estimación de velocidad de absorción.
*   **Balance Hídrico (7d/30d):** Diferencia entre lluvia y evapotranspiración.
*   **Alertas de Sequía/Inundación:** Basadas en pronóstico y datos pasados.

### Indicadores Biológicos
*   **Actividad Biológica:** Presencia de fauna (lombrices, insectos) y galerías.
*   **Raíces Activas:** Observación de desarrollo radicular en perfiles.

### Indicadores de Desempeño (Vigor)
*   **NDVI Actual:** Índice de salud fotosintética.
*   **Variabilidad Intra-Parcelaria:** Diferencias de vigor entre zonas.
*   **ROI Estimado:** Retorno de inversión basado en la mejora esperada por las recomendaciones.

---

## 5. Salidas del Motor
El motor consolida todo lo anterior en tres formatos:
1.  **Ficha de Punto de Muestreo:** Análisis detallado de una coordenada específica.
2.  **Informe Global de Campo:** Mapa de calor de variabilidad y plan de acción por zonas.
3.  **Programa de Fertirriego:** Plan nutricional de 30/60/90 días optimizado para el balance hídrico y el pH detectado.
