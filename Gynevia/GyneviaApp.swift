import SwiftUI
import SwiftData
import UserNotifications

@main
struct GyneviaApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .modelContainer(for: [
                    ChatMessageEntity.self,
                    MoodEntryEntity.self,
                    MindfulnessSessionEntity.self
                ])
                .onAppear {
                    setupNotifications()
                }
        }
    }
    
    private func setupNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notificaciones autorizadas")
            } else if let error = error {
                print("Error al solicitar notificaciones: \(error)")
            }
        }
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
