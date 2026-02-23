package com.teralab.data.local.entity

import androidx.room.Embedded
import androidx.room.Entity
import androidx.room.PrimaryKey
import com.teralab.core.AnalysisResult
import com.teralab.core.SampleInput
import com.teralab.core.EnvironmentalData

@Entity(tableName = "analysis_history")
data class AnalysisEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,
    val timestamp: Long = System.currentTimeMillis(),
    
    // Inputs (Stored to reproduce or display context)
    @Embedded(prefix = "input_")
    val sampleInput: SampleInput,
    
    @Embedded(prefix = "env_")
    val environmentalData: EnvironmentalData,

    // Results (Using Converters for complex types)
    @Embedded
    val result: AnalysisResult
)
