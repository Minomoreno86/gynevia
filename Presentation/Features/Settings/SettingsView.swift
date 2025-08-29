import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var showingMedicalDisclaimer = false
    @State private var showingPrivacyPolicy = false
    @State private var showingTermsOfService = false
    @State private var showingExportSheet = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            List {
                // Profile section
                Section("Perfil") {
                    NavigationLink(destination: ProfileSettingsView()) {
                        SettingsRow(
                            icon: "person.circle.fill",
                            iconColor: .blue,
                            title: "Información personal",
                            subtitle: "Editar perfil de fertilidad"
                        )
                    }
                }
                
                // App settings
                Section("Aplicación") {
                    NavigationLink(destination: LocaleSettingsView()) {
                        SettingsRow(
                            icon: "globe",
                            iconColor: .green,
                            title: "Idioma",
                            subtitle: currentLocaleDisplay
                        )
                    }
                    
                    NavigationLink(destination: NotificationSettingsView()) {
                        SettingsRow(
                            icon: "bell.fill",
                            iconColor: .orange,
                            title: "Notificaciones",
                            subtitle: "Recordatorios y alertas"
                        )
                    }
                }
                
                // Data & Privacy
                Section("Datos y Privacidad") {
                    Button(action: { showingExportSheet = true }) {
                        SettingsRow(
                            icon: "square.and.arrow.up",
                            iconColor: .purple,
                            title: "Exportar datos",
                            subtitle: "Descargar toda tu información"
                        )
                    }
                    
                    Button(action: { showingDeleteConfirmation = true }) {
                        SettingsRow(
                            icon: "trash.fill",
                            iconColor: .red,
                            title: "Eliminar todos los datos",
                            subtitle: "Eliminar permanentemente"
                        )
                    }
                }
                
                // Legal & Support
                Section("Legal y Soporte") {
                    Button(action: { showingMedicalDisclaimer = true }) {
                        SettingsRow(
                            icon: "exclamationmark.triangle.fill",
                            iconColor: .orange,
                            title: "Aviso médico",
                            subtitle: "Información importante"
                        )
                    }
                    
                    Button(action: { showingPrivacyPolicy = true }) {
                        SettingsRow(
                            icon: "hand.raised.fill",
                            iconColor: .blue,
                            title: "Política de privacidad",
                            subtitle: "Cómo protegemos tus datos"
                        )
                    }
                    
                    Button(action: { showingTermsOfService = true }) {
                        SettingsRow(
                            icon: "doc.text.fill",
                            iconColor: .gray,
                            title: "Términos de servicio",
                            subtitle: "Condiciones de uso"
                        )
                    }
                    
                    Button(action: { showEmergencyContacts() }) {
                        SettingsRow(
                            icon: "phone.fill",
                            iconColor: .red,
                            title: "Contactos de emergencia",
                            subtitle: "Ayuda inmediata"
                        )
                    }
                }
                
                // About
                Section("Acerca de") {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Gynevia")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Text("Versión 1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingMedicalDisclaimer) {
                MedicalDisclaimerView()
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingTermsOfService) {
                TermsOfServiceView()
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportDataView()
            }
            .alert("Eliminar todos los datos", isPresented: $showingDeleteConfirmation) {
                Button("Cancelar", role: .cancel) { }
                Button("Eliminar", role: .destructive) {
                    deleteAllData()
                }
            } message: {
                Text("Esta acción eliminará permanentemente todos tus datos. No se puede deshacer.")
            }
        }
    }
    
    private var currentLocaleDisplay: String {
        switch appState.currentLocale.identifier {
        case "es": return "Español"
        case "en": return "English"
        default: return "Sistema"
        }
    }
    
    private func showEmergencyContacts() {
        // Show emergency contacts
    }
    
    private func deleteAllData() {
        // Delete all data from SwiftData
        do {
            try modelContext.delete(model: ChatMessageEntity.self)
            try modelContext.delete(model: MoodEntryEntity.self)
            try modelContext.delete(model: MindfulnessSessionEntity.self)
            try modelContext.save()
        } catch {
            print("Error deleting data: \(error)")
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var age = ""
    @State private var cycleLength = ""
    @State private var hasEndometriosis = false
    @State private var hasPCOS = false
    @State private var bmi = ""
    @State private var infertilityYears = ""
    
    var body: some View {
        Form {
            Section("Información básica") {
                HStack {
                    Text("Edad")
                    Spacer()
                    TextField("Años", text: $age)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("Longitud del ciclo")
                    Spacer()
                    TextField("Días", text: $cycleLength)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
            }
            
            Section("Condiciones médicas") {
                Toggle("Endometriosis", isOn: $hasEndometriosis)
                Toggle("Síndrome de ovario poliquístico", isOn: $hasPCOS)
            }
            
            Section("Información adicional") {
                HStack {
                    Text("IMC")
                    Spacer()
                    TextField("kg/m²", text: $bmi)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("Años de infertilidad")
                    Spacer()
                    TextField("Años", text: $infertilityYears)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .navigationTitle("Perfil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Guardar") {
                    saveProfile()
                    dismiss()
                }
            }
        }
    }
    
    private func saveProfile() {
        // Save profile to UserDefaults or SwiftData
    }
}

struct LocaleSettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    
    private let availableLocales: [Locale] = [
        Locale(identifier: "es"),
        Locale(identifier: "en")
    ]
    
    var body: some View {
        List {
            ForEach(availableLocales, id: \.identifier) { locale in
                Button(action: {
                    appState.updateLocale(locale)
                    dismiss()
                }) {
                    HStack {
                        Text(locale.identifier == "es" ? "Español" : "English")
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if appState.currentLocale.identifier == locale.identifier {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle("Idioma")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct NotificationSettingsView: View {
    @State private var dailyReminders = true
    @State private var moodTrackingReminders = true
    @State private var mindfulnessReminders = true
    @State private var reminderTime = Date()
    
    var body: some View {
        Form {
            Section("Recordatorios diarios") {
                Toggle("Recordatorios generales", isOn: $dailyReminders)
                Toggle("Seguimiento de ánimo", isOn: $moodTrackingReminders)
                Toggle("Sesiones de mindfulness", isOn: $mindfulnessReminders)
            }
            
            Section("Hora de recordatorios") {
                DatePicker("Hora", selection: $reminderTime, displayedComponents: .hourAndMinute)
            }
            
            Section("Configuración avanzada") {
                Button("Solicitar permisos") {
                    requestNotificationPermissions()
                }
            }
        }
        .navigationTitle("Notificaciones")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notificaciones autorizadas")
            } else if let error = error {
                print("Error al solicitar notificaciones: \(error)")
            }
        }
    }
}

struct ExportDataView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var moodEntries: [MoodEntryEntity]
    @Query private var chatMessages: [ChatMessageEntity]
    @Query private var mindfulnessSessions: [MindfulnessSessionEntity]
    @State private var exportFormat: ExportFormat = .json
    @State private var isExporting = false
    
    enum ExportFormat: String, CaseIterable {
        case json = "JSON"
        case csv = "CSV"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Export options
                VStack(alignment: .leading, spacing: 16) {
                    Text("Formato de exportación")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Picker("Formato", selection: $exportFormat) {
                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // Data summary
                VStack(alignment: .leading, spacing: 16) {
                    Text("Resumen de datos")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    VStack(spacing: 12) {
                        DataSummaryRow(title: "Entradas de ánimo", count: moodEntries.count)
                        DataSummaryRow(title: "Mensajes de chat", count: chatMessages.count)
                        DataSummaryRow(title: "Sesiones de mindfulness", count: mindfulnessSessions.count)
                    }
                }
                
                // Export button
                Button(action: exportData) {
                    HStack {
                        if isExporting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "square.and.arrow.up")
                        }
                        
                        Text(isExporting ? "Exportando..." : "Exportar datos")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.pink)
                    .cornerRadius(12)
                }
                .disabled(isExporting)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Exportar datos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // Simulate export
            isExporting = false
            dismiss()
        }
    }
}

struct DataSummaryRow: View {
    let title: String
    let count: Int
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(count)")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.pink)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Política de Privacidad")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Última actualización: \(Date(), style: .date)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recopilación de datos")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Gynevia recopila solo los datos que ingresas voluntariamente en la aplicación. Esto incluye tu estado de ánimo, síntomas, sesiones de mindfulness y mensajes del chat.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Almacenamiento")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Todos tus datos se almacenan localmente en tu dispositivo. No enviamos información personal a servidores externos ni compartimos datos con terceros.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Uso de datos")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Utilizamos tus datos únicamente para proporcionar las funcionalidades de la aplicación, como análisis de tendencias, recomendaciones personalizadas y seguimiento de tu bienestar.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Tus derechos")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Puedes exportar, modificar o eliminar tus datos en cualquier momento desde la configuración de la aplicación.")
                            .font(.body)
                    }
                }
                .padding()
            }
            .navigationTitle("Política de Privacidad")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TermsOfServiceView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Términos de Servicio")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Última actualización: \(Date(), style: .date)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Uso de la aplicación")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Gynevia es una aplicación educativa diseñada para proporcionar información sobre fertilidad y herramientas de bienestar emocional. No sustituye la consulta médica profesional.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Limitaciones")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("La aplicación no proporciona diagnósticos médicos, tratamientos o consejos médicos específicos. Siempre consulta con tu médico para cualquier problema de salud.")
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Responsabilidad")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("El uso de la aplicación es bajo tu propia responsabilidad. Gynevia no se hace responsable de las decisiones médicas basadas en la información proporcionada.")
                            .font(.body)
                    }
                }
                .padding()
            }
            .navigationTitle("Términos de Servicio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
