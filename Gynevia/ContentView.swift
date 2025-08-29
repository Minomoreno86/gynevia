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
                    Label("home", systemImage: "house.fill")
                }
                .tag(0)
            
            ChatView()
                .tabItem {
                    Label("chat", systemImage: "message.fill")
                }
                .tag(1)
            
            MoodView()
                .tabItem {
                    Label("mood", systemImage: "heart.fill")
                }
                .tag(2)
            
            MindfulnessView()
                .tabItem {
                    Label("mindfulness", systemImage: "leaf.fill")
                }
                .tag(3)
            
            InsightsView()
                .tabItem {
                    Label("insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(4)
            
            SettingsView()
                .tabItem {
                    Label("settings", systemImage: "gear")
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
