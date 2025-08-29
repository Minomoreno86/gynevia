//
//  Agente_de_fertilidadApp.swift
//  Agente de fertilidad
//
//  Created by Jorge Vasquez rodriguez on 24/8/25.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct Agente_de_fertilidadApp: App {
    @StateObject private var appState = AppState()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
        .modelContainer(sharedModelContainer)
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var currentLocale: Locale = .current
    @Published var hasCompletedOnboarding = false
    @Published var showMedicalDisclaimer = false
    
    init() {
        loadAppState()
    }
    
    private func loadAppState() {
        // Cargar estado guardado
        if let savedLocale = UserDefaults.standard.string(forKey: "app_locale") {
            currentLocale = Locale(identifier: savedLocale)
        }
        
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "has_completed_onboarding")
    }
    
    func updateLocale(_ locale: Locale) {
        currentLocale = locale
        UserDefaults.standard.set(locale.identifier, forKey: "app_locale")
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "has_completed_onboarding")
    }
}
