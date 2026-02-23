package com.teralab.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.teralab.core.AnalysisEngine
import com.teralab.core.AnalysisResult
import com.teralab.core.EnvironmentalData
import com.teralab.core.ImageAdjustment
import com.teralab.core.SampleInput
import com.teralab.core.TextureEstimate
import com.teralab.data.local.dao.AnalysisDao
import com.teralab.data.local.entity.AnalysisEntity
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AnalysisViewModel @Inject constructor(
    private val analysisDao: AnalysisDao
) : ViewModel() {

    // Input States
    val depthCM = MutableStateFlow("20.0")
    val cropType = MutableStateFlow("")
    val clay = MutableStateFlow("20.0")
    val sand = MutableStateFlow("40.0")
    val precip7d = MutableStateFlow("10.0")
    val precip30d = MutableStateFlow("40.0")
    val et0 = MutableStateFlow("35.0")
    
    // Result State
    private val _analysisIdC = MutableStateFlow<Long?>(null)
    val analysisIdC = _analysisIdC.asStateFlow()

    fun runAnalysis(imageUri: String?) {
        val sample = SampleInput(
            depthCM = depthCM.value.toDoubleOrNull() ?: 20.0,
            cropType = cropType.value
        )
        
        val env = EnvironmentalData(
            clayPercentage = clay.value.toDoubleOrNull() ?: 20.0,
            sandPercentage = sand.value.toDoubleOrNull() ?: 40.0,
            precipitation7d = precip7d.value.toDoubleOrNull() ?: 10.0,
            precipitation30d = precip30d.value.toDoubleOrNull() ?: 40.0,
            evapotranspiration30d = et0.value.toDoubleOrNull() ?: 35.0
        )
        
        // Mock Image Adjustment for now
        val imageAdj = if (imageUri != null) {
            ImageAdjustment(TextureEstimate.UNKNOWN, organicMatterPresent = false)
        } else null

        val result = AnalysisEngine.run(sample, env, imageAdj)

        // Save to History
        viewModelScope.launch {
            val id = analysisDao.insertAnalysis(
                AnalysisEntity(
                    sampleInput = sample,
                    environmentalData = env,
                    result = result
                )
            )
            _analysisIdC.value = id
        }
    }

    fun clearResult() {
        _analysisIdC.value = null
    }
}
