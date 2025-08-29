import SwiftUI
import SwiftData

struct ChatView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChatMessageEntity.createdAt) private var messages: [ChatMessageEntity]
    @State private var newMessageText = ""
    @State private var isTyping = false
    
    private let suggestionChips = [
        "¿Cómo puedo mejorar mi fertilidad?",
        "¿Qué ejercicios de respiración me recomiendas?",
        "¿Cómo manejar el estrés durante la TTC?",
        "¿Cuáles son los síntomas normales del ciclo?"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                            }
                            
                            if isTyping {
                                TypingIndicator()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _, _ in
                        scrollToBottom(proxy: proxy)
                    }
                }
                
                // Suggestion chips
                if messages.isEmpty {
                    SuggestionChipsView(suggestions: suggestionChips) { suggestion in
                        sendMessage(suggestion)
                    }
                    .padding(.horizontal)
                }
                
                // Input area
                MessageInputView(
                    text: $newMessageText,
                    onSend: sendMessage
                )
            }
            .navigationTitle("Asistente")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Aviso Médico") {
                        // Mostrar aviso médico
                    }
                }
            }
        }
    }
    
    private func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        // Add user message
        let userMessage = ChatMessageEntity(
            role: .user,
            content: text,
            locale: "es"
        )
        modelContext.insert(userMessage)
        
        // Clear input
        newMessageText = ""
        
        // Simulate assistant response
        simulateAssistantResponse(to: text)
    }
    
    private func simulateAssistantResponse(to userMessage: String) {
        isTyping = true
        
        // Simulate typing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let response = generateAssistantResponse(to: userMessage)
            let assistantMessage = ChatMessageEntity(
                role: .assistant,
                content: response,
                locale: "es"
            )
            modelContext.insert(assistantMessage)
            isTyping = false
        }
    }
    
    private func generateAssistantResponse(to userMessage: String) -> String {
        let lowercased = userMessage.lowercased()
        
        if lowercased.contains("fertilidad") || lowercased.contains("mejorar") {
            return "Para mejorar la fertilidad, te recomiendo:\n\n• Mantener un peso saludable\n• Hacer ejercicio regular moderado\n• Reducir el estrés con técnicas de mindfulness\n• Seguir una dieta equilibrada rica en antioxidantes\n• Evitar el alcohol y tabaco\n\nRecuerda que cada persona es diferente. Siempre consulta con tu médico para recomendaciones personalizadas."
        } else if lowercased.contains("respiración") || lowercased.contains("ejercicios") {
            return "Los ejercicios de respiración pueden ayudar mucho con el estrés:\n\n• Respiración 4-7-8: Inhala 4 segundos, mantén 7, exhala 8\n• Respiración abdominal: Respira profundamente desde el diafragma\n• Respiración cuadrada: 4 segundos para cada fase\n\nTe recomiendo empezar con 5-10 minutos al día. ¿Te gustaría que te guíe en una sesión?"
        } else if lowercased.contains("estrés") || lowercased.contains("ttc") {
            return "El estrés durante el proceso TTC es muy común y comprensible:\n\n• Practica mindfulness diariamente\n• Mantén una rutina de sueño consistente\n• Conecta con tu pareja y seres queridos\n• Considera grupos de apoyo\n• Recuerda que es un proceso, no una carrera\n\n¿Te gustaría que exploremos juntas técnicas específicas para tu situación?"
        } else if lowercased.contains("síntomas") || lowercased.contains("ciclo") {
            return "Los síntomas del ciclo menstrual pueden variar mucho entre mujeres:\n\n• Cambios de humor y energía son normales\n• Sensibilidad en los senos antes del período\n• Calambres leves son comunes\n• Cambios en el flujo vaginal\n\nSi experimentas síntomas severos o inusuales, consulta con tu médico. ¿Hay algún síntoma específico que te preocupe?"
        } else {
            return "Gracias por tu pregunta. Como asistente educativo, puedo proporcionarte información general sobre fertilidad, bienestar emocional y técnicas de mindfulness. Sin embargo, recuerda que no puedo dar diagnósticos médicos ni reemplazar la consulta con un profesional de la salud.\n\n¿Hay algún tema específico sobre el que te gustaría aprender más?"
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        if let lastMessage = messages.last {
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessageEntity
    
    private var isUser: Bool {
        message.role == "user"
    }
    
    var body: some View {
        HStack {
            if isUser { Spacer() }
            
            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(isUser ? Color.pink : Color(.systemGray5))
                    .foregroundColor(isUser ? .white : .primary)
                    .cornerRadius(18)
                
                Text(message.createdAt, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            if !isUser { Spacer() }
        }
    }
}

struct TypingIndicator: View {
    @State private var animationOffset = 0.0
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 8, height: 8)
                            .scaleEffect(animationOffset == Double(index) ? 1.2 : 1.0)
                            .animation(
                                .easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                                value: animationOffset
                            )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray5))
                .cornerRadius(18)
                
                Text("Escribiendo...")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .onAppear {
            animationOffset = 1.0
        }
    }
}

struct SuggestionChipsView: View {
    let suggestions: [String]
    let onSuggestionTapped: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preguntas sugeridas:")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(suggestions, id: \.self) { suggestion in
                    Button(action: { onSuggestionTapped(suggestion) }) {
                        Text(suggestion)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.pink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.pink.opacity(0.1))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.pink.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct MessageInputView: View {
    @Binding var text: String
    let onSend: (String) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            TextField("Escribe tu mensaje...", text: $text, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(1...4)
            
            Button(action: { onSend(text) }) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundColor(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .pink)
            }
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .background(Color(.systemBackground))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.systemGray4)),
            alignment: .top
        )
    }
}

#Preview {
    ChatView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
