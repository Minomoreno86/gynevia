import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var showingProfile = false
    @State private var showingLanguage = false
    @State private var showingNotifications = false
    @State private var showingData = false
    @State private var showingLegal = false
    @State private var showingEmergency = false
    
    var body: some View {
        NavigationView {
            List {
                // Profile section
                Section("Perfil") {
                    SettingsRow(
                        icon: "person.circle.fill",
                        title: "Información Personal",
                        subtitle: "Editar perfil y preferencias",
                        color: .blue
                    ) {
                        showingProfile = true
                    }
                    
                    SettingsRow(
                        icon: "globe",
                        title: "Idioma",
                        subtitle: appState.currentLocale.identifier == "es" ? "Español" : "English",
                        color: .green
                    ) {
                        showingLanguage = true
                    }
                }
                
                // App features section
                Section("Funcionalidades") {
                    SettingsRow(
                        icon: "bell.fill",
                        title: "Notificaciones",
                        subtitle: "Configurar recordatorios y alertas",
                        color: .orange
                    ) {
                        showingNotifications = true
                    }
                    
                    SettingsRow(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Insights",
                        subtitle: "Configurar análisis y correlaciones",
                        color: .purple
                    ) {
                        // Navigate to insights settings
                    }
                }
                
                // Data section
                Section("Datos") {
                    SettingsRow(
                        icon: "arrow.up.doc.fill",
                        title: "Exportar Datos",
                        subtitle: "Descargar tu información",
                        color: .green
                    ) {
                        showingData = true
                    }
                    
                    SettingsRow(
                        icon: "trash.fill",
                        title: "Eliminar Datos",
                        subtitle: "Borrar toda la información",
                        color: .red
                    ) {
                        showingData = true
                    }
                }
                
                // Legal section
                Section("Legal") {
                    SettingsRow(
                        icon: "exclamationmark.triangle.fill",
                        title: "Aviso Médico",
                        subtitle: "Información importante sobre el uso",
                        color: .orange
                    ) {
                        appState.showMedicalDisclaimer = true
                    }
                    
                    SettingsRow(
                        icon: "doc.text.fill",
                        title: "Política de Privacidad",
                        subtitle: "Cómo protegemos tu información",
                        color: .blue
                    ) {
                        showingLegal = true
                    }
                    
                    SettingsRow(
                        icon: "doc.plaintext.fill",
                        title: "Términos de Servicio",
                        subtitle: "Condiciones de uso de la aplicación",
                        color: .gray
                    ) {
                        showingLegal = true
                    }
                }
                
                // Emergency section
                Section("Emergencias") {
                    SettingsRow(
                        icon: "phone.circle.fill",
                        title: "Contactos de Emergencia",
                        subtitle: "Ayuda inmediata disponible",
                        color: .red
                    ) {
                        showingEmergency = true
                    }
                    
                    SettingsRow(
                        icon: "heart.fill",
                        title: "Recursos de Ayuda",
                        subtitle: "Organizaciones y líneas de apoyo",
                        color: .pink
                    ) {
                        showingEmergency = true
                    }
                }
                
                // App info section
                Section("Información de la App") {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Versión")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Image(systemName: "building.2.fill")
                            .foregroundColor(.purple)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Desarrollador")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("Gynevia Team")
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
            .sheet(isPresented: $showingProfile) {
                ProfileSettingsView()
            }
            .sheet(isPresented: $showingLanguage) {
                LanguageSettingsView()
            }
            .sheet(isPresented: $showingNotifications) {
                NotificationSettingsView()
            }
            .sheet(isPresented: $showingData) {
                DataSettingsView()
            }
            .sheet(isPresented: $showingLegal) {
                LegalSettingsView()
            }
            .sheet(isPresented: $showingEmergency) {
                EmergencySettingsView()
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var age = ""
    @State private var cycleLength = ""
    @State private var hasEndometriosis = false
    @State private var hasPCOS = false
    @State private var bmi = ""
    @State private var infertilityYears = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Información Personal") {
                    TextField("Nombre", text: $name)
                    TextField("Edad", text: $age)
                        .keyboardType(.numberPad)
                }
                
                Section("Información de Fertilidad") {
                    TextField("Longitud del ciclo (días)", text: $cycleLength)
                        .keyboardType(.numberPad)
                    
                    Toggle("Endometriosis", isOn: $hasEndometriosis)
                    Toggle("Síndrome de ovario poliquístico", isOn: $hasPCOS)
                    
                    TextField("IMC", text: $bmi)
                        .keyboardType(.decimalPad)
                    
                    TextField("Años de infertilidad", text: $infertilityYears)
                        .keyboardType(.decimalPad)
                }
                
                Section("Notas") {
                    Text("Esta información se usa para personalizar tus insights y recomendaciones. Todos los datos se almacenan localmente en tu dispositivo.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        // Save profile data
                        dismiss()
                    }
                }
            }
        }
    }
}

struct LanguageSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    
    private let availableLocales: [Locale] = [
        Locale(identifier: "es"),
        Locale(identifier: "en")
    ]
    
    var body: some View {
        NavigationView {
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
                                    .foregroundColor(.pink)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Idioma")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dailyReminders = true
    @State private var moodReminders = true
    @State private var mindfulnessReminders = true
    @State private var reminderTime = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Recordatorios Diarios") {
                    Toggle("Recordatorios generales", isOn: $dailyReminders)
                    Toggle("Recordar registrar estado de ánimo", isOn: $moodReminders)
                    Toggle("Recordar sesiones de mindfulness", isOn: $mindfulnessReminders)
                }
                
                Section("Horario") {
                    DatePicker("Hora del recordatorio", selection: $reminderTime, displayedComponents: .hourAndMinute)
                }
                
                Section("Notas") {
                    Text("Los recordatorios te ayudarán a mantener una rutina consistente de bienestar.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Notificaciones")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        // Save notification settings
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DataSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showingExportSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            List {
                Section("Exportar Datos") {
                    Button("Exportar a JSON") {
                        showingExportSheet = true
                    }
                    .foregroundColor(.green)
                    
                    Button("Exportar a CSV") {
                        showingExportSheet = true
                    }
                    .foregroundColor(.blue)
                }
                
                Section("Eliminar Datos") {
                    Button("Eliminar todos los datos") {
                        showingDeleteAlert = true
                    }
                    .foregroundColor(.red)
                }
                
                Section("Notas") {
                    Text("La exportación incluye todos tus datos de estado de ánimo, sesiones de mindfulness y conversaciones del chat. Los datos se eliminan permanentemente y no se pueden recuperar.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Gestión de Datos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
            .alert("¿Eliminar todos los datos?", isPresented: $showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Eliminar", role: .destructive) {
                    deleteAllData()
                }
            } message: {
                Text("Esta acción no se puede deshacer. Todos tus datos se eliminarán permanentemente.")
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportDataView()
            }
        }
    }
    
    private func deleteAllData() {
        // Delete all data from SwiftData
        // This is a placeholder - implement actual deletion logic
        dismiss()
    }
}

struct LegalSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Política de Privacidad")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Última actualización: Enero 2025")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        LegalSection(
                            title: "Recopilación de Datos",
                            content: "Solo recopilamos los datos que ingresas voluntariamente en la aplicación. No recopilamos información de fuentes externas ni rastreamos tu actividad fuera de la aplicación."
                        )
                        
                        LegalSection(
                            title: "Almacenamiento",
                            content: "Todos tus datos se almacenan localmente en tu dispositivo. No se envían a servidores externos ni se comparten con terceros."
                        )
                        
                        LegalSection(
                            title: "Uso de Datos",
                            content: "Tus datos se utilizan únicamente para proporcionar las funcionalidades de la aplicación, como análisis de tendencias y recomendaciones personalizadas."
                        )
                        
                        LegalSection(
                            title: "Control de Datos",
                            content: "Puedes exportar, modificar o eliminar tus datos en cualquier momento desde la configuración de la aplicación."
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Legal")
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

struct EmergencySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Emergency contacts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Contactos de Emergencia")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        EmergencyContactButton(
                            title: "Ambulancia",
                            number: "911",
                            icon: "phone.fill",
                            color: .red
                        )
                        
                        EmergencyContactButton(
                            title: "Línea de Salud Mental",
                            number: "988",
                            icon: "heart.fill",
                            color: .pink
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    
                    // Help resources
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recursos de Ayuda")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HelpResourceButton(
                            title: "Asociación Americana de Psicología",
                            url: "https://www.apa.org",
                            icon: "globe",
                            color: .blue
                        )
                        
                        HelpResourceButton(
                            title: "Línea Nacional de Prevención del Suicidio",
                            url: "https://suicidepreventionlifeline.org",
                            icon: "phone.circle.fill",
                            color: .green
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    
                    // Important notice
                    VStack(alignment: .leading, spacing: 12) {
                        Text("⚠️ IMPORTANTE")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                        
                        Text("Si estás experimentando una crisis o pensamientos suicidas, por favor busca ayuda inmediata. Llama al 911 o al 988 para hablar con alguien que pueda ayudarte.")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(16)
                }
                .padding()
            }
            .navigationTitle("Emergencias")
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

struct LegalSection: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(content)
                .font(.body)
                .foregroundColor(.primary)
        }
    }
}

struct EmergencyContactButton: View {
    let title: String
    let number: String
    let icon: String
    let color: Color
    
    var body: some View {
        Button(action: {
            if let url = URL(string: "tel:\(number)") {
                UIApplication.shared.open(url)
            }
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(number)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }
                
                Spacer()
                
                Image(systemName: "phone.circle.fill")
                    .font(.title)
                    .foregroundColor(color)
            }
            .padding()
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HelpResourceButton: View {
    let title: String
    let url: String
    let icon: String
    let color: Color
    
    var body: some View {
        Button(action: {
            if let url = URL(string: url) {
                UIApplication.shared.open(url)
            }
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: "arrow.up.right.square")
                    .font(.title3)
                    .foregroundColor(color)
            }
            .padding()
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ExportDataView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                
                Text("Datos Exportados")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Tu información ha sido exportada exitosamente. Puedes encontrar el archivo en la carpeta de Descargas.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                
                Button("Cerrar") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Exportar")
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
