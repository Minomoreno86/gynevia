import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moodEntries: [MoodEntryEntity]
    @Query private var mindfulnessSessions: [MindfulnessSessionEntity]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("¡Hola! 👋")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Tu asistente de fertilidad y bienestar emocional")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Estado de ánimo hoy
                    MoodTodayCard(moodEntries: moodEntries)
                    
                    // Última sesión de mindfulness
                    LastMindfulnessCard(sessions: mindfulnessSessions)
                    
                    // Tendencias rápidas
                    QuickTrendsCard(moodEntries: moodEntries)
                    
                    // Acciones rápidas
                    QuickActionsCard()
                }
                .padding(.vertical)
            }
            .navigationTitle("Inicio")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct MoodTodayCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var todayMood: MoodEntryEntity? {
        let today = Calendar.current.startOfDay(for: Date())
        return moodEntries.first { entry in
            Calendar.current.isDate(entry.date, inSameDayAs: today)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
                Text("Tu estado de ánimo hoy")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if let mood = todayMood {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Puntuación")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(mood.score)/5")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Respiración")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(mood.breathMinutes) min")
                            .font(.subheadline)
                    }
                }
            } else {
                Text("No has registrado tu estado de ánimo hoy")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct LastMindfulnessCard: View {
    let sessions: [MindfulnessSessionEntity]
    
    private var lastSession: MindfulnessSessionEntity? {
        sessions.sorted { $0.id.uuidString > $1.id.uuidString }.first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundColor(.green)
                Text("Última sesión de mindfulness")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if let session = lastSession {
                VStack(alignment: .leading, spacing: 8) {
                    Text(session.titleKey)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text("\(session.durationMin) min • \(session.difficulty)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("Aún no has completado sesiones")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct QuickTrendsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var weeklyMood: [MoodEntryEntity] {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return moodEntries.filter { $0.date >= weekAgo }.sorted { $0.date < $1.date }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.blue)
                Text("Tendencias de la semana")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if weeklyMood.count >= 2 {
                Chart(weeklyMood) { entry in
                    LineMark(
                        x: .value("date", entry.date),
                        y: .value("mood", entry.score)
                    )
                    .foregroundStyle(.blue)
                    .interpolationMethod(.catmullRom)
                }
                .frame(height: 100)
                .chartYScale(domain: 1...5)
            } else {
                Text("Necesitas más datos para ver tendencias")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct QuickActionsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                Text("Acciones rápidas")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                QuickActionButton(
                    title: "Registrar ánimo",
                    icon: "heart.fill",
                    color: .pink
                ) {
                    // Navegar a MoodView
                }
                
                QuickActionButton(
                    title: "Iniciar sesión",
                    icon: "leaf.fill",
                    color: .green
                ) {
                    // Navegar a MindfulnessView
                }
                
                QuickActionButton(
                    title: "Chatear",
                    icon: "message.fill",
                    color: .blue
                ) {
                    // Navegar a ChatView
                }
                
                QuickActionButton(
                    title: "Ver insights",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .purple
                ) {
                    // Navegar a InsightsView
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

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
