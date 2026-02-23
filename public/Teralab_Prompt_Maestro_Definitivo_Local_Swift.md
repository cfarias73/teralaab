# Teralab --- Prompt Maestro Definitivo

## Arquitectura 100% Local en Swift (Sin Backend)

------------------------------------------------------------------------

# 1. Definición Absoluta del Proyecto

Teralab es una aplicación iOS desarrollada en:

-   Swift
-   SwiftUI
-   Arquitectura MVVM
-   100% procesamiento local
-   Sin backend propio
-   Sin base de datos remota
-   Sin microservicios
-   Sin infraestructura servidor

La app puede consumir APIs públicas directamente desde el dispositivo.

Toda la lógica de análisis corre en el dispositivo.

------------------------------------------------------------------------

# 2. Objetivo del Producto

Permitir que un usuario:

1.  Capture o cargue una imagen de muestra de suelo.
2.  Obtenga automáticamente su ubicación.
3.  Consulte APIs públicas ambientales.
4.  Ejecute un motor de análisis agronómico local.
5.  Visualice resultados estructurados.
6.  Guarde historial local (solo versión PRO).
7.  Exporte reporte PDF (solo PRO).

------------------------------------------------------------------------

# 3. Stack Técnico Obligatorio

## UI

-   SwiftUI

## Arquitectura

-   MVVM
-   Separación por capas

## Persistencia Local

-   SwiftData (iOS 17+)\
    o CoreData si se requiere compatibilidad anterior

## Red

-   URLSession
-   async/await
-   Codable

## Suscripciones

-   StoreKit 2

## PDF

-   PDFKit

------------------------------------------------------------------------

# 4. Arquitectura Interna

Separación clara:

Presentation Layer (SwiftUI Views) ↓ ViewModels ↓ UseCases ↓ Services
(APIs externas) ↓ Analysis Engine (Cálculo puro) ↓ Local Storage
(SwiftData/CoreData)

El AnalysisEngine NO debe depender de UI ni de red.

------------------------------------------------------------------------

# 5. Modelo de Datos

## SampleInput

struct SampleInput { imageData: Data latitude: Double longitude: Double
depthCM: Double cropType: String date: Date }

## EnvironmentalData

struct EnvironmentalData { precipitation30d: Double
evapotranspiration30d: Double clayPercentage: Double sandPercentage:
Double siltPercentage: Double slope: Double }

## AnalysisResult

struct AnalysisResult { texture: String rawMM: Double waterBalanceMM:
Double balanceClassification: String compactionRisk: String
leachingRisk: String recommendations: \[Recommendation\]
confidenceScore: Double }

------------------------------------------------------------------------

# 6. Servicios de API Externos

Implementar protocolos:

protocol ClimateService protocol SoilService protocol ElevationService

Cada servicio debe:

-   Usar URLSession
-   Manejar errores
-   Implementar timeout
-   Retornar Result\<T, Error\>

No debe haber servidor intermedio.

------------------------------------------------------------------------

# 7. Motor de Análisis (Local)

Clase independiente:

struct AnalysisEngine {

    func run(sample: SampleInput,
             env: EnvironmentalData) -> AnalysisResult {

        let texture = estimateTexture(env)

        let raw = calculateRAW(
            clay: env.clayPercentage,
            depth: sample.depthCM
        )

        let balance = env.precipitation30d - env.evapotranspiration30d

        let compaction = calculateCompaction(
            clay: env.clayPercentage,
            rain: env.precipitation30d
        )

        let leaching = calculateLeaching(
            sand: env.sandPercentage,
            rain: env.precipitation30d,
            slope: env.slope
        )

        let recommendations = RuleEngine.generate(
            crop: sample.cropType,
            raw: raw,
            balance: balance,
            compaction: compaction,
            leaching: leaching
        )

        return AnalysisResult(
            texture: texture,
            rawMM: raw,
            waterBalanceMM: balance,
            balanceClassification: classifyBalance(balance),
            compactionRisk: compaction,
            leachingRisk: leaching,
            recommendations: recommendations,
            confidenceScore: calculateConfidence(env)
        )
    }

}

------------------------------------------------------------------------

# 8. Fórmulas Iniciales

RAW ≈ (FieldCapacity - WiltingPoint) \* Depth

Balance = Precipitation - Evapotranspiration

Reglas heurísticas iniciales aceptadas.

Diseñar para permitir reemplazo futuro por modelo ML.

------------------------------------------------------------------------

# 9. Modelo Freemium

## FREE

-   Sin historial persistente
-   Sin exportación PDF
-   Riesgos simplificados
-   Recomendaciones limitadas

## PRO

-   Historial ilimitado (SwiftData/CoreData)
-   Exportación PDF
-   Motor completo
-   Comparación entre muestras

Validación con StoreKit 2.

No depende de servidor.

------------------------------------------------------------------------

# 10. Persistencia Local

Entidad SampleRecord:

-   id
-   date
-   latitude
-   longitude
-   cropType
-   depth
-   serializedResult (JSON)
-   confidenceScore

Solo guardar si usuario es PRO.

------------------------------------------------------------------------

# 11. Manejo de Errores

Si una API falla:

-   Mostrar alerta al usuario
-   Ejecutar análisis parcial
-   Reducir confidenceScore
-   Nunca inventar datos

------------------------------------------------------------------------

# 12. Principios Innegociables

-   Todo cálculo en dispositivo
-   Código modular y testeable
-   AnalysisEngine desacoplado
-   No lógica de negocio en Views
-   No dependencias innecesarias
-   Preparado para futura expansión

------------------------------------------------------------------------

# 13. Meta Estratégica

Teralab es una app móvil inteligente local.

Debe sentirse profesional, rápida y robusta, sin depender de
infraestructura externa propia.

------------------------------------------------------------------------

FIN --- Prompt Maestro Definitivo Teralab
