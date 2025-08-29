import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var currentStep = 0
    @State private var selectedLocale: Locale = .current
    @State private var hasAcceptedTerms = false
    @State private var hasAcceptedPrivacy = false
    @State private var hasAcceptedMedical = false
    
    private let totalSteps = 4
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress indicator
                ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                    .progressViewStyle(LinearProgressViewStyle(tint: .pink))
                    .padding()
                
                // Content
                TabView(selection: $currentStep) {
                    WelcomeStepView()
                        .tag(0)
                    
                    LocaleSelectionStepView(selectedLocale: $selectedLocale)
                        .tag(1)
                    
                    TermsAndPrivacyStepView(
                        hasAcceptedTerms: $hasAcceptedTerms,
                        hasAcceptedPrivacy: $hasAcceptedPrivacy,
                        hasAcceptedMedical: $hasAcceptedMedical
                    )
                        .tag(2)
                    
                    CompletionStepView()
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Navigation buttons
                HStack {
                    if currentStep > 0 {
                        Button("Atrás") {
                            withAnimation {
                                currentStep -= 1
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    
                    Spacer()
                    
                    Button(currentStep == totalSteps - 1 ? "Finalizar" : "Siguiente") {
                        if currentStep == totalSteps - 1 {
                            completeOnboarding()
                        } else {
                            withAnimation {
                                currentStep += 1
                            }
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!canProceed)
                }
                .padding()
            }
            .navigationTitle("Bienvenida a Gynevia")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarHidden(true)
        }
    }
    
    private var canProceed: Bool {
        switch currentStep {
        case 0: return true
        case 1: return true
        case 2: return hasAcceptedTerms && hasAcceptedPrivacy && hasAcceptedMedical
        case 3: return true
        default: return false
        }
    }
    
    private func completeOnboarding() {
        appState.updateLocale(selectedLocale)
        appState.completeOnboarding()
    }
}

struct WelcomeStepView: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "heart.fill")
                .font(.system(size: 80))
                .foregroundColor(.pink)
            
            VStack(spacing: 16) {
                Text("¡Bienvenida a Gynevia!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Tu compañera en el viaje de la fertilidad y el bienestar emocional")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                FeatureRow(icon: "brain.head.profile", text: "Asistente educativo con IA para responder tus preguntas")
                FeatureRow(icon: "heart.fill", text: "Seguimiento del estado de ánimo y síntomas")
                FeatureRow(icon: "leaf.fill", text: "Sesiones de mindfulness y ejercicios de respiración")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Análisis y correlaciones de tus datos")
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct LocaleSelectionStepView: View {
    @Binding var selectedLocale: Locale
    
    private let availableLocales: [Locale] = [
        Locale(identifier: "es"),
        Locale(identifier: "en")
    ]
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("Elige tu idioma")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Selecciona el idioma en el que prefieres usar la aplicación")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack(spacing: 16) {
                ForEach(availableLocales, id: \.identifier) { locale in
                    LocaleOptionButton(
                        locale: locale,
                        isSelected: selectedLocale.identifier == locale.identifier
                    ) {
                        selectedLocale = locale
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct TermsAndPrivacyStepView: View {
    @Binding var hasAcceptedTerms: Bool
    @Binding var hasAcceptedPrivacy: Bool
    @Binding var hasAcceptedMedical: Bool
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 16) {
                    Text("Términos y Privacidad")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("Por favor, lee y acepta los siguientes términos")
                        .font(.title3)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                VStack(spacing: 20) {
                    TermsCheckbox(
                        title: "Acepto los términos y condiciones de uso",
                        isChecked: $hasAcceptedTerms
                    )
                    
                    TermsCheckbox(
                        title: "Acepto la política de privacidad",
                        isChecked: $hasAcceptedPrivacy
                    )
                    
                    TermsCheckbox(
                        title: "He leído y entiendo el aviso médico",
                        isChecked: $hasAcceptedMedical
                    )
                }
                .padding(.horizontal)
                
                VStack(spacing: 16) {
                    Text("Esta aplicación no sustituye la consulta médica profesional. Siempre consulta con tu médico para cualquier problema de salud.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}

struct CompletionStepView: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            VStack(spacing: 16) {
                Text("¡Todo listo!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Ya puedes comenzar a usar Gynevia")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack(spacing: 12) {
                Text("Funcionalidades disponibles")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("• Chat educativo • Seguimiento de ánimo • Mindfulness • Insights y análisis")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.pink)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
            
            Spacer()
        }
    }
}

struct LocaleOptionButton: View {
    let locale: Locale
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(locale.identifier == "es" ? "Español" : "English")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.pink)
                }
            }
            .padding()
            .background(isSelected ? Color.pink.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.pink : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TermsCheckbox: View {
    let title: String
    @Binding var isChecked: Bool
    
    var body: some View {
        Button(action: { isChecked.toggle() }) {
            HStack(spacing: 16) {
                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                    .font(.title2)
                    .foregroundColor(isChecked ? .pink : .secondary)
                
                Text(title)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.pink)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.pink)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.pink.opacity(0.1))
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}
