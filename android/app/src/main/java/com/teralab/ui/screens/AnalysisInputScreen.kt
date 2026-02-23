package com.teralab.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.navigation.NavController
import com.teralab.ui.navigation.Screen
import com.teralab.ui.viewmodel.AnalysisViewModel

@Composable
fun AnalysisInputScreen(
    navController: NavController,
    imageUri: String?,
    viewModel: AnalysisViewModel = hiltViewModel()
) {
    val clay by viewModel.clay.collectAsState()
    val sand by viewModel.sand.collectAsState()
    val depth by viewModel.depthCM.collectAsState()
    val precip30 by viewModel.precip30d.collectAsState()
    val et0 by viewModel.et0.collectAsState()
    
    val analysisId by viewModel.analysisIdC.collectAsState()

    LaunchedEffect(analysisId) {
        analysisId?.let { id ->
            navController.navigate("${Screen.Results.route}/$id") {
                popUpTo(Screen.AnalysisInput.route) { inclusive = true }
            }
            viewModel.clearResult()
        }
    }

    Box(modifier = Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp)
                .verticalScroll(rememberScrollState()),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text("Soil Analysis Inputs", style = MaterialTheme.typography.titleLarge)
            Spacer(modifier = Modifier.height(16.dp))
            
            OutlinedTextField(
                value = clay, 
                onValueChange = { viewModel.clay.value = it }, 
                label = { Text("Clay (%)") },
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(8.dp))
            
            OutlinedTextField(
                value = sand, 
                onValueChange = { viewModel.sand.value = it }, 
                label = { Text("Sand (%)") },
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(8.dp))
            
            OutlinedTextField(
                value = depth, 
                onValueChange = { viewModel.depthCM.value = it }, 
                label = { Text("Depth (cm)") },
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(8.dp))
            
            OutlinedTextField(
                value = precip30, 
                onValueChange = { viewModel.precip30d.value = it }, 
                label = { Text("Monthly Precipitation (mm)") },
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(8.dp))
            
            OutlinedTextField(
                value = et0, 
                onValueChange = { viewModel.et0.value = it }, 
                label = { Text("Monthly Evapotranspiration (mm)") },
                modifier = Modifier.fillMaxWidth()
            )
            
            Spacer(modifier = Modifier.height(24.dp))
            
            Button(
                onClick = { viewModel.runAnalysis(imageUri) },
                modifier = Modifier.fillMaxWidth()
            ) {
                Text("Analyze Soil Health") 
            }
        }
    }
}
