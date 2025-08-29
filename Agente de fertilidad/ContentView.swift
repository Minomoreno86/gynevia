//
//  ContentView.swift
//  Agente de fertilidad
//
//  Created by Jorge Vasquez rodriguez on 24/8/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainTabView(selectedTab: $selectedTab)
            } else {
                OnboardingView()
            }
        }
        .sheet(isPresented: $appState.showMedicalDisclaimer) {
            MedicalDisclaimerView()
        }
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Inicio", systemImage: "house.fill")
                }
                .tag(0)
            
            ChatView()
                .tabItem {
                    Label("Asistente", systemImage: "message.fill")
                }
                .tag(1)
            
            MoodView()
                .tabItem {
                    Label("Estado de Ánimo", systemImage: "heart.fill")
                }
                .tag(2)
            
            MindfulnessView()
                .tabItem {
                    Label("Mindfulness", systemImage: "leaf.fill")
                }
                .tag(3)
            
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(4)
            
            SettingsView()
                .tabItem {
                    Label("Configuración", systemImage: "gear")
                }
                .tag(5)
        }
        .accentColor(.pink)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
