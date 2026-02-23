package com.teralab.ui.viewmodel

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.teralab.data.local.dao.AnalysisDao
import com.teralab.data.local.entity.AnalysisEntity
import com.teralab.service.BillingService
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class ResultsViewModel @Inject constructor(
    private val analysisDao: AnalysisDao,
    private val savedStateHandle: SavedStateHandle,
    private val billingService: BillingService
) : ViewModel() {

    private val _analysis = MutableStateFlow<AnalysisEntity?>(null)
    val analysis = _analysis.asStateFlow()
    
    val isPro = billingService.isPro
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5000), false)

    init {
        val id = savedStateHandle.get<String>("analysisId")?.toLongOrNull()
        if (id != null) {
            loadAnalysis(id)
        }
    }

    private fun loadAnalysis(id: Long) {
        viewModelScope.launch {
            val result = analysisDao.getAnalysisById(id)
            _analysis.value = result
        }
    }
}
