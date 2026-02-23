package com.teralab.core

import org.junit.Test
import org.junit.Assert.*

class AnalysisEngineTest {

    @Test
    fun testBalancedSoil() {
        val sample = SampleInput(depthCM = 20.0, cropType = "Corn")
        val env = EnvironmentalData(
            clayPercentage = 20.0,
            sandPercentage = 40.0,
            precipitation7d = 10.0,
            precipitation30d = 40.0,
            evapotranspiration30d = 35.0,
            organicMatterPercentage = 3.0
        )
        
        val result = AnalysisEngine.run(sample, env, null)
        
        // Texture: Clay 20, Sand 40 -> Loam (Balanced)
        assertEquals("Loam (Balanced)", result.texture)
        
        // Water Balance: 40 - 35 = 5 -> Balanced (<= 20)
        assertEquals(5.0, result.waterBalanceMM, 0.01)
        assertEquals("Balanced", result.balanceClassification)
        
        // SSI should be calculated. Just checking it's within range.
        assertTrue(result.soilHealthIndex in 0.0..100.0)
    }

    @Test
    fun testClayeySoilRisk() {
        val sample = SampleInput(depthCM = 20.0)
        val env = EnvironmentalData(
            clayPercentage = 50.0, // High Clay
            sandPercentage = 10.0,
            precipitation7d = 60.0, // Heavy Rain
            precipitation30d = 100.0,
            evapotranspiration30d = 20.0
        )
        
        val result = AnalysisEngine.run(sample, env, null)
        
        assertEquals("Clayey (Heavy)", result.texture)
        assertEquals("High", result.compactionRisk) // Clay > 40 && Rain7d > 50
    }
}
