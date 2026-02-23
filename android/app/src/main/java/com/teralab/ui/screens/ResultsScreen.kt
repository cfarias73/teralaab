package com.teralab.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import com.teralab.core.AnalysisResult
import com.teralab.ui.viewmodel.ResultsViewModel

@Composable
fun ResultsScreen(viewModel: ResultsViewModel = hiltViewModel()) {
    val analysis by viewModel.analysis.collectAsState()
    val isPro by viewModel.isPro.collectAsState()

    Box(modifier = Modifier.fillMaxSize()) {
        if (analysis == null) {
            CircularProgressIndicator(modifier = Modifier.align(Alignment.Center))
        } else {
            val result = analysis!!.result
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .verticalScroll(rememberScrollState())
                    .padding(16.dp)
            ) {
                Text(
                    text = "Soil Analysis Results",
                    style = MaterialTheme.typography.titleLarge,
                    modifier = Modifier.padding(bottom = 16.dp)
                )

                ResultCard(title = "Texture", value = result.texture)
                ResultCard(title = "Water Balance", value = "${result.waterBalanceMM.toInt()} mm (${result.balanceClassification})")
                
                if (isPro) {
                    ResultCard(title = "Soil Health Index (SSI)", value = "${result.soilHealthIndex.toInt()}/100")
                } else {
                    LockedResultCard(title = "Soil Health Index (SSI)")
                }
                
                ResultCard(title = "Compaction Risk", value = result.compactionRisk)
                ResultCard(title = "Leaching Risk", value = result.leachingRisk)
                
                Spacer(modifier = Modifier.height(16.dp))
                
                Text("Recommendations", style = MaterialTheme.typography.titleMedium)
                result.recommendationsGeneral.forEach { rec ->
                    Card(modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
                        Column(modifier = Modifier.padding(12.dp)) {
                            Text(text = rec.title, style = MaterialTheme.typography.titleSmall)
                            Text(text = rec.description, style = MaterialTheme.typography.bodyMedium)
                        }
                    }
                }
                
                result.recommendationsCrop?.forEach { rec ->
                     Card(modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
                        Column(modifier = Modifier.padding(12.dp)) {
                            Text(text = rec.title, style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.primary)
                            Text(text = rec.description, style = MaterialTheme.typography.bodyMedium)
                        }
                    }
                }
                
                if (!isPro) {
                    Spacer(modifier = Modifier.height(24.dp))
                    Button(onClick = { /* TODO: Trigger purchase flow */ }, modifier = Modifier.fillMaxWidth()) {
                        Text("Upgrade to PRO for Full Analysis")
                    }
                }
            }
        }
    }
}

@Composable
fun LockedResultCard(title: String) {
    Card(modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
        Column(modifier = Modifier.padding(12.dp)) {
            Text(text = title, style = MaterialTheme.typography.labelSmall)
            Text(text = "🔒 PRO Feature", style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.secondary)
        }
    }
}

@Composable
fun ResultCard(title: String, value: String) {
    Card(modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
        Column(modifier = Modifier.padding(12.dp)) {
            Text(text = title, style = MaterialTheme.typography.labelSmall)
            Text(text = value, style = MaterialTheme.typography.bodyLarge)
        }
    }
}
