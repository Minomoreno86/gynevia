import SwiftUI
import SwiftData

struct ChatView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var messages: [ChatMessageEntity]
    @State private var messageText = ""
    @State private var isTyping = false
    
    private let suggestions = [
        "chat.suggestion.amh",
        "chat.suggestion.breathing",
        "chat.suggestion.cycle",
        "chat.suggestion.ovulation"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if messages.isEmpty {
                                EmptyChatView()
                            } else {
                                ForEach(messages) { message in
                                    ChatMessageView(message: message)
                                }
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
                
                // Suggestions
                if messages.isEmpty {
                    SuggestionsView(suggestions: suggestions) { suggestion in
                        sendMessage(suggestion)
                    }
                    .padding(.horizontal)
                }
                
                // Input area
                ChatInputView(
                    messageText: $messageText,
                    onSend: sendMessage
                )
            }
            .navigationTitle("chat.navigation.title")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: showMedicalDisclaimer) {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(.orange)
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
            locale: Locale.current.identifier
        )
        modelContext.insert(userMessage)
        
        // Clear input
        messageText = ""
        
        // Simulate assistant response
        isTyping = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let response = generateResponse(to: text)
            let assistantMessage = ChatMessageEntity(
                role: .assistant,
                content: response,
                locale: Locale.current.identifier
            )
            modelContext.insert(assistantMessage)
            isTyping = false
        }
    }
    
    private func generateResponse(to message: String) -> String {
        let lowercased = message.lowercased()
        
        if lowercased.contains("amh") {
            return "AMH (Hormona Antimülleriana) es una proteína producida por las células de los folículos ováricos. Es un marcador importante de la reserva ovárica y puede ayudar a evaluar la fertilidad. Los niveles normales varían según la edad, pero en general:\n\n• > 3.0 ng/mL: Reserva ovárica normal\n• 1.0-3.0 ng/mL: Reserva ovárica moderada\n• < 1.0 ng/mL: Reserva ovárica baja\n\nRecuerda que solo un médico puede interpretar estos valores en el contexto de tu situación específica."
        } else if lowercased.contains("respiración") || lowercased.contains("breathing") {
            return "El ejercicio de respiración 4-7-8 es una técnica excelente para reducir el estrés y la ansiedad:\n\n1. Inhala por la nariz contando hasta 4\n2. Mantén la respiración contando hasta 7\n3. Exhala por la boca contando hasta 8\n\nRepite este ciclo 4 veces. Esta técnica activa tu sistema nervioso parasimpático, ayudando a calmar tu mente y cuerpo. Es especialmente útil durante momentos de estrés o antes de dormir."
        } else if lowercased.contains("ciclo") || lowercased.contains("cycle") {
            return "Para calcular tu ciclo menstrual:\n\n1. Marca el primer día de tu período (día 1)\n2. Cuenta hasta el día anterior a tu siguiente período\n3. Este número es la duración de tu ciclo\n\nLa mayoría de las mujeres tienen ciclos de 21-35 días, siendo 28 días el promedio. La ovulación generalmente ocurre 14 días antes del siguiente período. Por ejemplo, en un ciclo de 28 días, la ovulación sería alrededor del día 14.\n\nRecuerda que cada mujer es diferente y los ciclos pueden variar."
        } else if lowercased.contains("ovulación") || lowercased.contains("ovulation") {
            return "La ovulación es cuando un óvulo maduro se libera del ovario. Para estimar cuándo ocurre:\n\n• Ciclo de 28 días: Ovulación alrededor del día 14\n• Ciclo de 30 días: Ovulación alrededor del día 16\n• Ciclo de 26 días: Ovulación alrededor del día 12\n\nSeñales de ovulación:\n• Moco cervical elástico y transparente\n• Aumento de la temperatura basal\n• Dolor leve en un lado del abdomen\n• Aumento del deseo sexual\n\nLos días más fértiles son 2-3 días antes y 1 día después de la ovulación."
        } else {
            return "Gracias por tu pregunta. Como asistente educativo, puedo proporcionarte información general sobre fertilidad, bienestar emocional y mindfulness. Sin embargo, recuerda que no puedo diagnosticar, tratar o dar consejos médicos específicos.\n\nPara preguntas sobre tu salud personal, siempre consulta con tu médico. ¿Hay algo específico sobre fertilidad o bienestar que te gustaría saber?"
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewReader) {
        if let lastMessage = messages.last {
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
    
    private func showMedicalDisclaimer() {
        // Show medical disclaimer
    }
}

struct ChatMessageView: View {
    let message: ChatMessageEntity
    
    private var isUser: Bool {
        message.role == ChatRole.user.rawValue
    }
    
    var body: some View {
        HStack {
            if isUser {
                Spacer()
                MessageBubble(
                    text: message.content,
                    isUser: true
                )
            } else {
                MessageBubble(
                    text: message.content,
                    isUser: false
                )
                Spacer()
            }
        }
    }
}

struct MessageBubble: View {
    let text: String
    let isUser: Bool
    
    var body: some View {
        VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
            Text(text)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(isUser ? Color.pink : Color(.systemGray5))
                .foregroundColor(isUser ? .white : .primary)
                .cornerRadius(20)
                .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: isUser ? .trailing : .leading)
            
            Text(messageTime)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
    
    private var messageTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: Date())
    }
}

struct EmptyChatView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundColor(.pink)
            
            VStack(spacing: 16) {
                Text("¡Hola! Soy tu asistente educativo")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
                Text("Puedo ayudarte con información sobre fertilidad, bienestar emocional y mindfulness. ¿En qué puedo ayudarte hoy?")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct SuggestionsView: View {
    let suggestions: [String]
    let onSuggestionTapped: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("chat.suggestions.title")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(suggestions, id: \.self) { suggestion in
                    Button(action: {
                        onSuggestionTapped(NSLocalizedString(suggestion, comment: ""))
                    }) {
                        Text(NSLocalizedString(suggestion, comment: ""))
                            .font(.caption)
                            .foregroundColor(.pink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.pink.opacity(0.1))
                            .cornerRadius(16)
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

struct ChatInputView: View {
    @Binding var messageText: String
    let onSend: (String) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            TextField("chat.input.placeholder", text: $messageText, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(1...4)
            
            Button(action: {
                onSend(messageText)
            }) {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(12)
                    .background(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.pink)
                    .cornerRadius(25)
            }
            .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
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

struct TypingIndicator: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 8, height: 8)
                        .scaleEffect(animationOffset == CGFloat(index) ? 1.2 : 0.8)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: animationOffset
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray5))
            .cornerRadius(20)
            
            Spacer()
        }
        .onAppear {
            animationOffset = 2
        }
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
