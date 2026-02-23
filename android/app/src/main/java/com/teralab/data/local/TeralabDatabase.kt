package com.teralab.data.local

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import com.teralab.data.local.dao.AnalysisDao
import com.teralab.data.local.entity.AnalysisEntity

@Database(entities = [AnalysisEntity::class], version = 1, exportSchema = false)
@TypeConverters(Converters::class)
abstract class TeralabDatabase : RoomDatabase() {
    abstract val analysisDao: AnalysisDao
}
