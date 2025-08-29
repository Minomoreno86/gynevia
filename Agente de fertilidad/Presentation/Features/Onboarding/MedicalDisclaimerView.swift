import SwiftUI

struct MedicalDisclaimerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .center, spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("Aviso Médico Importante")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Important notice
                    VStack(alignment: .leading, spacing: 16) {
                        Text("⚠️ INFORMACIÓN IMPORTANTE")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                        
                        Text("Esta aplicación está diseñada para proporcionar información educativa y herramientas de bienestar. NO es un sustituto de la atención médica profesional.")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    
                    // What this app provides
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Lo que SÍ proporciona esta aplicación:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "Información educativa sobre fertilidad y salud reproductiva")
                            BulletPoint(text: "Seguimiento de síntomas y estado de ánimo")
                            BulletPoint(text: "Ejercicios de mindfulness y respiración")
                            BulletPoint(text: "Apoyo emocional y recursos de bienestar")
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                    
                    // What this app does NOT provide
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Lo que NO proporciona esta aplicación:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "Diagnósticos médicos o evaluaciones clínicas")
                            BulletPoint(text: "Tratamientos médicos o prescripciones")
                            BulletPoint(text: "Consejos médicos específicos para tu caso")
                            BulletPoint(text: "Atención de emergencia o urgencias médicas")
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                    
                    // When to seek medical help
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Cuándo buscar ayuda médica:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Si experimentas alguno de estos síntomas, busca atención médica inmediatamente:")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "Dolor severo o inusual en el área pélvica")
                            BulletPoint(text: "Sangrado anormal o excesivo")
                            BulletPoint(text: "Cambios drásticos en el estado de ánimo o pensamientos suicidas")
                            BulletPoint(text: "Cualquier otra preocupación médica o síntoma inusual")
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Emergency contacts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Contactos de Emergencia:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            EmergencyContact(
                                title: "Ambulancia",
                                number: "911",
                                icon: "phone.fill"
                            )
                            
                            EmergencyContact(
                                title: "Línea de Salud Mental",
                                number: "988",
                                icon: "heart.fill"
                            )
                        }
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Privacy and data
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Privacidad y Datos:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Todos tus datos se almacenan localmente en tu dispositivo. No compartimos información personal con terceros. Puedes exportar o eliminar tus datos en cualquier momento desde la configuración.")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Aviso Médico")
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

struct BulletPoint: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "circle.fill")
                .font(.caption)
                .foregroundColor(.pink)
                .padding(.top, 4)
            
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

struct EmergencyContact: View {
    let title: String
    let number: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.red)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(number)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            Button(action: {
                if let url = URL(string: "tel:\(number)") {
                    UIApplication.shared.open(url)
                }
            }) {
                Image(systemName: "phone.circle.fill")
                    .font(.title)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    MedicalDisclaimerView()
        .environmentObject(AppState())
}
