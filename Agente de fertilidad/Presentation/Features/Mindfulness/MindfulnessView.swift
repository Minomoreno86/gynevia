import SwiftUI
import SwiftData

struct MindfulnessView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [MindfulnessSessionEntity]
    @State private var selectedSession: MindfulnessSessionEntity?
    
    private let sessionTypes: [SessionType] = SessionType.allCases
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mindfulness & Bienestar")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Ejercicios para reducir el estrés y mejorar tu bienestar emocional")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Session categories
                    ForEach(sessionTypes, id: \.self) { sessionType in
                        SessionCategoryView(
                            sessionType: sessionType,
                            sessions: sessionsForType(sessionType),
                            onSessionSelected: { session in
                                selectedSession = session
                            }
                        )
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Mindfulness")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedSession) { session in
                MindfulnessSessionView(session: session)
            }
            .onAppear {
                if sessions.isEmpty {
                    createDefaultSessions()
                }
            }
        }
    }
    
    private func sessionsForType(_ type: SessionType) -> [MindfulnessSessionEntity] {
        return sessions.filter { $0.type == type.rawValue }
    }
    
    private func createDefaultSessions() {
        let defaultSessions: [MindfulnessSessionEntity] = [
            MindfulnessSessionEntity(
                type: .breathing,
                titleKey: "Respiración 4-7-8",
                durationMin: 5,
                difficulty: "beginner"
            ),
            MindfulnessSessionEntity(
                type: .breathing,
                titleKey: "Respiración Abdominal",
                durationMin: 10,
                difficulty: "beginner"
            ),
            MindfulnessSessionEntity(
                type: .breathing,
                titleKey: "Respiración Cuadrada",
                durationMin: 8,
                difficulty: "intermediate"
            ),
            MindfulnessSessionEntity(
                type: .bodyScan,
                titleKey: "Escaneo Corporal Rápido",
                durationMin: 15,
                difficulty: "beginner"
            ),
            MindfulnessSessionEntity(
                type: .bodyScan,
                titleKey: "Escaneo Corporal Completo",
                durationMin: 25,
                difficulty: "intermediate"
            ),
            MindfulnessSessionEntity(
                type: .grounding,
                titleKey: "5-4-3-2-1",
                durationMin: 5,
                difficulty: "beginner"
            ),
            MindfulnessSessionEntity(
                type: .grounding,
                titleKey: "Anclaje en el Presente",
                durationMin: 12,
                difficulty: "intermediate"
            ),
            MindfulnessSessionEntity(
                type: .visualization,
                titleKey: "Lugar Seguro",
                durationMin: 15,
                difficulty: "beginner"
            ),
            MindfulnessSessionEntity(
                type: .visualization,
                titleKey: "Jardín Interior",
                durationMin: 20,
                difficulty: "intermediate"
            )
        ]
        
        for session in defaultSessions {
            modelContext.insert(session)
        }
    }
}

struct SessionCategoryView: View {
    let sessionType: SessionType
    let sessions: [MindfulnessSessionEntity]
    let onSessionSelected: (MindfulnessSessionEntity) -> Void
    
    private var typeInfo: (title: String, icon: String, color: Color, description: String) {
        switch sessionType {
        case .breathing:
            return ("Respiración", "lungs.fill", .green, "Técnicas de respiración para calmar la mente")
        case .bodyScan:
            return ("Escaneo Corporal", "figure.walk", .blue, "Atención plena al cuerpo")
        case .grounding:
            return ("Anclaje", "anchor", .orange, "Conecta con el momento presente")
        case .visualization:
            return ("Visualización", "eye.fill", .purple, "Imágenes mentales para relajación")
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: typeInfo.icon)
                    .foregroundColor(typeInfo.color)
                Text(typeInfo.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            Text(typeInfo.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if sessions.isEmpty {
                Text("No hay sesiones disponibles")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(sessions) { session in
                        SessionCard(
                            session: session,
                            color: typeInfo.color
                        ) {
                            onSessionSelected(session)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct SessionCard: View {
    let session: MindfulnessSessionEntity
    let color: Color
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Session icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: iconForSessionType(session.type))
                        .font(.title2)
                        .foregroundColor(color)
                }
                
                // Session details
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.titleKey)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 12) {
                        Label("\(session.durationMin) min", systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Label(session.difficulty.capitalized, systemImage: "star.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(color)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForSessionType(_ type: String) -> String {
        switch type {
        case "breathing": return "lungs.fill"
        case "bodyScan": return "figure.walk"
        case "grounding": return "anchor"
        case "visualization": return "eye.fill"
        default: return "leaf.fill"
        }
    }
}

struct MindfulnessSessionView: View {
    let session: MindfulnessSessionEntity
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var isPlaying = false
    @State private var currentTime: TimeInterval = 0
    @State private var totalTime: TimeInterval = 0
    @State private var audioPlayer: AudioPlayerManager?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Session header
                VStack(spacing: 16) {
                    Image(systemName: iconForSessionType(session.type))
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    
                    Text(session.titleKey)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("\(session.durationMin) minutos • \(session.difficulty.capitalized)")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                // Timer display
                VStack(spacing: 16) {
                    Text(timeString(from: currentTime))
                        .font(.system(size: 60, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)
                    
                    ProgressView(value: currentTime, total: totalTime)
                        .progressViewStyle(LinearProgressViewStyle(tint: .green))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                }
                
                // Control buttons
                HStack(spacing: 32) {
                    Button(action: resetSession) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title)
                            .foregroundColor(.orange)
                    }
                    
                    Button(action: togglePlayPause) {
                        Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                    }
                    
                    Button(action: skipSession) {
                        Image(systemName: "forward.fill")
                            .font(.title)
                            .foregroundColor(.blue)
                    }
                }
                
                // Session instructions
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Instrucciones:")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(instructionsForSession(session))
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .frame(maxHeight: 200)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Sesión")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                setupSession()
            }
            .onDisappear {
                cleanupSession()
            }
        }
    }
    
    private func setupSession() {
        totalTime = TimeInterval(session.durationMin * 60)
        audioPlayer = AudioPlayerManager()
    }
    
    private func cleanupSession() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
    
    private func togglePlayPause() {
        if isPlaying {
            pauseSession()
        } else {
            startSession()
        }
    }
    
    private func startSession() {
        isPlaying = true
        // Simulate session progress
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if currentTime < totalTime {
                currentTime += 1
            } else {
                timer.invalidate()
                completeSession()
            }
        }
    }
    
    private func pauseSession() {
        isPlaying = false
    }
    
    private func resetSession() {
        currentTime = 0
        isPlaying = false
    }
    
    private func skipSession() {
        currentTime = totalTime
        completeSession()
    }
    
    private func completeSession() {
        isPlaying = false
        // Save session completion
        // You can add logic here to track completed sessions
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func iconForSessionType(_ type: String) -> String {
        switch type {
        case "breathing": return "lungs.fill"
        case "bodyScan": return "figure.walk"
        case "grounding": return "anchor"
        case "visualization": return "eye.fill"
        default: return "leaf.fill"
        }
    }
    
    private func instructionsForSession(_ session: MindfulnessSessionEntity) -> String {
        switch session.type {
        case "breathing":
            return "Encuentra una posición cómoda. Cierra los ojos suavemente. Respira naturalmente, observando tu respiración sin intentar cambiarla. Nota cómo el aire entra y sale de tu cuerpo."
        case "bodyScan":
            return "Acuéstate cómodamente. Comienza desde la punta de los dedos de los pies y lentamente mueve tu atención hacia arriba por todo tu cuerpo, notando sensaciones sin juzgarlas."
        case "grounding":
            return "Observa 5 cosas que puedes ver, 4 que puedes tocar, 3 que puedes oír, 2 que puedes oler y 1 que puedes saborear. Esto te ayuda a conectar con el momento presente."
        case "visualization":
            return "Cierra los ojos y crea una imagen mental de un lugar que te haga sentir seguro y tranquilo. Permítete estar allí, sintiendo la paz y la calma."
        default:
            return "Encuentra una posición cómoda y permite que tu mente se calme. Observa tus pensamientos sin juzgarlos, dejándolos pasar como nubes en el cielo."
        }
    }
}

// Placeholder for AudioPlayerManager - you'll implement this with AVFoundation
class AudioPlayerManager: ObservableObject {
    func stop() {
        // Implement audio stopping
    }
}

#Preview {
    MindfulnessView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
