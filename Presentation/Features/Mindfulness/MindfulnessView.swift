import SwiftUI
import SwiftData
import AVFoundation

struct MindfulnessView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [MindfulnessSessionEntity]
    @State private var selectedCategory: SessionType = .breathing
    @State private var showingSession = false
    @State private var selectedSession: MindfulnessSessionEntity?
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mindfulness & Bienestar")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Encuentra tu momento de paz y calma")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Category selector
                    CategorySelector(selectedCategory: $selectedCategory)
                    
                    // Sessions grid
                    SessionsGrid(
                        sessions: filteredSessions,
                        onSessionTapped: { session in
                            selectedSession = session
                            showingSession = true
                        }
                    )
                    
                    // Quick start
                    QuickStartCard()
                }
                .padding(.vertical)
            }
            .navigationTitle("Mindfulness")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingSession) {
                if let session = selectedSession {
                    MindfulnessSessionView(session: session)
                }
            }
        }
    }
    
    private var filteredSessions: [MindfulnessSessionEntity] {
        sessions.filter { $0.type == selectedCategory.rawValue }
    }
}

struct CategorySelector: View {
    @Binding var selectedCategory: SessionType
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(SessionType.allCases, id: \.self) { category in
                    CategoryButton(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct CategoryButton: View {
    let category: SessionType
    let isSelected: Bool
    let action: () -> Void
    
    private var categoryInfo: (title: String, icon: String, color: Color) {
        switch category {
        case .breathing:
            return ("Respiración", "lungs.fill", .blue)
        case .bodyScan:
            return ("Escaneo Corporal", "figure.stand", .green)
        case .grounding:
            return ("Enraizamiento", "leaf.fill", .brown)
        case .visualization:
            return ("Visualización", "eye.fill", .purple)
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: categoryInfo.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : categoryInfo.color)
                
                Text(categoryInfo.title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? categoryInfo.color : Color(.systemGray6))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? categoryInfo.color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SessionsGrid: View {
    let sessions: [MindfulnessSessionEntity]
    let onSessionTapped: (MindfulnessSessionEntity) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Sesiones disponibles")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            
            if sessions.isEmpty {
                EmptySessionsView()
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(sessions) { session in
                        SessionCard(session: session) {
                            onSessionTapped(session)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct SessionCard: View {
    let session: MindfulnessSessionEntity
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: sessionIcon)
                        .font(.title2)
                        .foregroundColor(sessionColor)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(session.durationMin) min")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        Text(session.difficulty)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(difficultyColor.opacity(0.2))
                            .foregroundColor(difficultyColor)
                            .cornerRadius(8)
                    }
                }
                
                Text(session.titleKey)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundColor(sessionColor)
                    
                    Text("Iniciar")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(sessionColor)
                    
                    Spacer()
                }
            }
            .padding()
            .frame(height: 140)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(radius: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var sessionIcon: String {
        switch SessionType(rawValue: session.type) ?? .breathing {
        case .breathing: return "lungs.fill"
        case .bodyScan: return "figure.stand"
        case .grounding: return "leaf.fill"
        case .visualization: return "eye.fill"
        }
    }
    
    private var sessionColor: Color {
        switch SessionType(rawValue: session.type) ?? .breathing {
        case .breathing: return .blue
        case .bodyScan: return .green
        case .grounding: return .brown
        case .visualization: return .purple
        }
    }
    
    private var difficultyColor: Color {
        switch session.difficulty {
        case "beginner": return .green
        case "intermediate": return .orange
        case "advanced": return .red
        default: return .gray
        }
    }
}

struct EmptySessionsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("No hay sesiones disponibles")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Las sesiones de mindfulness se cargarán pronto")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

struct QuickStartCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                Text("Inicio rápido")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            Text("¿Necesitas un momento de calma? Prueba esta sesión rápida de respiración:")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(action: {
                // Start quick breathing session
            }) {
                HStack {
                    Image(systemName: "lungs.fill")
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Respiración 4-7-8")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("5 minutos • Principiante")
                            .font(.caption)
                            .opacity(0.8)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct MindfulnessSessionView: View {
    let session: MindfulnessSessionEntity
    @Environment(\.dismiss) private var dismiss
    @StateObject private var audioPlayer = AudioPlayerManager()
    @State private var isPlaying = false
    @State private var progress: Double = 0
    @State private var remainingTime: TimeInterval = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Session info
                VStack(spacing: 16) {
                    Image(systemName: sessionIcon)
                        .font(.system(size: 80))
                        .foregroundColor(sessionColor)
                    
                    VStack(spacing: 8) {
                        Text(session.titleKey)
                            .font(.title)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("\(session.durationMin) minutos • \(session.difficulty)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Progress and controls
                VStack(spacing: 24) {
                    // Progress circle
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 8)
                            .frame(width: 200, height: 200)
                        
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(sessionColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 200, height: 200)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 8) {
                            Text(timeString(from: remainingTime))
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(sessionColor)
                            
                            Text("Restante")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Control buttons
                    HStack(spacing: 32) {
                        Button(action: skipBackward) {
                            Image(systemName: "gobackward.15")
                                .font(.title)
                                .foregroundColor(.primary)
                        }
                        
                        Button(action: togglePlayPause) {
                            Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(sessionColor)
                        }
                        
                        Button(action: skipForward) {
                            Image(systemName: "goforward.15")
                                .font(.title)
                                .foregroundColor(.primary)
                        }
                    }
                }
                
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
                audioPlayer.stop()
            }
        }
    }
    
    private var sessionIcon: String {
        switch SessionType(rawValue: session.type) ?? .breathing {
        case .breathing: return "lungs.fill"
        case .bodyScan: return "figure.stand"
        case .grounding: return "leaf.fill"
        case .visualization: return "eye.fill"
        }
    }
    
    private var sessionColor: Color {
        switch SessionType(rawValue: session.type) ?? .breathing {
        case .breathing: return .blue
        case .bodyScan: return .green
        case .grounding: return .brown
        case .visualization: return .purple
        }
    }
    
    private func setupSession() {
        remainingTime = TimeInterval(session.durationMin * 60)
        // Setup audio player if audio asset exists
    }
    
    private func togglePlayPause() {
        isPlaying.toggle()
        if isPlaying {
            audioPlayer.play()
        } else {
            audioPlayer.pause()
        }
    }
    
    private func skipBackward() {
        // Skip 15 seconds backward
    }
    
    private func skipForward() {
        // Skip 15 seconds forward
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

class AudioPlayerManager: ObservableObject {
    private var audioPlayer: AVAudioPlayer?
    
    func play() {
        audioPlayer?.play()
    }
    
    func pause() {
        audioPlayer?.pause()
    }
    
    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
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
