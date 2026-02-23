package com.teralab.data.local

import androidx.room.TypeConverter
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken
import com.teralab.core.ExtendedDiagnosis
import com.teralab.core.HydricForecast
import com.teralab.core.Recommendation
import com.teralab.core.SoilHealthBreakdown

class Converters {
    private val gson = Gson()

    @TypeConverter
    fun fromRecommendationList(value: List<Recommendation>?): String? {
        if (value == null) return null
        val type = object : TypeToken<List<Recommendation>>() {}.type
        return gson.toJson(value, type)
    }

    @TypeConverter
    fun toRecommendationList(value: String?): List<Recommendation>? {
        if (value == null) return null
        val type = object : TypeToken<List<Recommendation>>() {}.type
        return gson.fromJson(value, type)
    }

    @TypeConverter
    fun fromSoilHealthBreakdown(value: SoilHealthBreakdown?): String? {
        return value?.let { gson.toJson(it) }
    }

    @TypeConverter
    fun toSoilHealthBreakdown(value: String?): SoilHealthBreakdown? {
        return value?.let { gson.fromJson(it, SoilHealthBreakdown::class.java) }
    }

    @TypeConverter
    fun fromHydricForecast(value: HydricForecast?): String? {
        return value?.let { gson.toJson(it) }
    }

    @TypeConverter
    fun toHydricForecast(value: String?): HydricForecast? {
        return value?.let { gson.fromJson(it, HydricForecast::class.java) }
    }

    @TypeConverter
    fun fromExtendedDiagnosis(value: ExtendedDiagnosis?): String? {
        return value?.let { gson.toJson(it) }
    }

    @TypeConverter
    fun toExtendedDiagnosis(value: String?): ExtendedDiagnosis? {
        return value?.let { gson.fromJson(it, ExtendedDiagnosis::class.java) }
    }
}
