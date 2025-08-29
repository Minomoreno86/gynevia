import SwiftUI
import SwiftData
import Charts

struct MoodView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoodEntryEntity.date, order: .reverse) private var moodEntries: [MoodEntryEntity]
    @State private var showingAddMood = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Today's mood summary
                    TodayMoodSummary(moodEntries: moodEntries)
                    
                    // Mood trends chart
                    MoodTrendsChart(moodEntries: moodEntries)
                    
                    // Recent entries
                    RecentMoodEntries(moodEntries: moodEntries)
                }
                .padding(.vertical)
            }
            .navigationTitle("Estado de Ánimo")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Agregar") {
                        showingAddMood = true
                    }
                }
            }
            .sheet(isPresented: $showingAddMood) {
                AddMoodView()
            }
        }
    }
}

struct TodayMoodSummary: View {
    let moodEntries: [MoodEntryEntity]
    
    private var todayMood: MoodEntryEntity? {
        let today = Calendar.current.startOfDay(for: Date())
        return moodEntries.first { entry in
            Calendar.current.isDate(entry.date, inSameDayAs: today)
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
                Text("¿Cómo te sientes hoy?")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if let mood = todayMood {
                VStack(spacing: 12) {
                    HStack {
                        Text("Puntuación:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(mood.score)/5")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.pink)
                    }
                    
                    if let note = mood.note, !note.isEmpty {
                        Text(note)
                            .font(.body)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                }
            } else {
                Text("No has registrado tu estado de ánimo hoy")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct MoodTrendsChart: View {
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
                    
                    AreaMark(
                        x: .value("date", entry.date),
                        y: .value("mood", entry.score)
                    )
                    .foregroundStyle(.blue.opacity(0.1))
                }
                .frame(height: 150)
                .chartYScale(domain: 1...5)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        if let date = value.as(Date.self) {
                            AxisValueLabel(format: .dateTime.day())
                        }
                    }
                }
            } else {
                Text("Necesitas al menos 2 entradas para ver tendencias")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct RecentMoodEntries: View {
    let moodEntries: [MoodEntryEntity]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.orange)
                Text("Entradas recientes")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if moodEntries.isEmpty {
                Text("No hay entradas de estado de ánimo")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(moodEntries.prefix(5)) { entry in
                        MoodEntryRow(entry: entry)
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

struct MoodEntryRow: View {
    let entry: MoodEntryEntity
    
    var body: some View {
        HStack(spacing: 16) {
            // Mood score circle
            ZStack {
                Circle()
                    .fill(moodColor(for: entry.score))
                    .frame(width: 40, height: 40)
                
                Text("\(entry.score)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // Entry details
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date, style: .date)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 12) {
                    if entry.breathMinutes > 0 {
                        Label("\(entry.breathMinutes)m", systemImage: "lungs.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    if let sleepHours = entry.sleepHours {
                        Label(String(format: "%.1fh", sleepHours), systemImage: "bed.double.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    
                    if let cycleDay = entry.cycleDay {
                        Label("Día \(cycleDay)", systemImage: "calendar")
                            .font(.caption)
                            .foregroundColor(.purple)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func moodColor(for score: Int) -> Color {
        switch score {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        case 4: return .green
        case 5: return .blue
        default: return .gray
        }
    }
}

struct AddMoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var moodScore = 3
    @State private var selectedTags: Set<MoodTag> = []
    @State private var note = ""
    @State private var breathMinutes = 0
    @State private var sleepHours = 8.0
    @State private var cycleDay = 1
    
    var body: some View {
        NavigationView {
            Form {
                Section("Estado de ánimo") {
                    VStack(spacing: 16) {
                        Text("¿Cómo te sientes hoy?")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HStack(spacing: 20) {
                            ForEach(1...5, id: \.self) { score in
                                Button(action: { moodScore = score }) {
                                    VStack(spacing: 8) {
                                        Circle()
                                            .fill(moodScore == score ? .pink : .gray.opacity(0.3))
                                            .frame(width: 50, height: 50)
                                            .overlay(
                                                Text("\(score)")
                                                    .font(.title2)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(moodScore == score ? .white : .primary)
                                            )
                                        
                                        Text(moodLabel(for: score))
                                            .font(.caption)
                                            .foregroundColor(.primary)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.vertical)
                }
                
                Section("Etiquetas") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(MoodTag.allCases, id: \.self) { tag in
                            TagToggleButton(
                                tag: tag,
                                isSelected: selectedTags.contains(tag)
                            ) {
                                if selectedTags.contains(tag) {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                            }
                        }
                    }
                }
                
                Section("Notas") {
                    TextField("¿Algo más que quieras compartir?", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Factores adicionales") {
                    HStack {
                        Text("Minutos de respiración")
                        Spacer()
                        Stepper("\(breathMinutes)", value: $breathMinutes, in: 0...60)
                    }
                    
                    HStack {
                        Text("Horas de sueño")
                        Spacer()
                        Stepper(String(format: "%.1f", sleepHours), value: $sleepHours, in: 0...24, step: 0.5)
                    }
                    
                    HStack {
                        Text("Día del ciclo")
                        Spacer()
                        Stepper("\(cycleDay)", value: $cycleDay, in: 1...60)
                    }
                }
            }
            .navigationTitle("Registrar Estado de Ánimo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        saveMoodEntry()
                    }
                }
            }
        }
    }
    
    private func moodLabel(for score: Int) -> String {
        switch score {
        case 1: return "Muy mal"
        case 2: return "Mal"
        case 3: return "Regular"
        case 4: return "Bien"
        case 5: return "Excelente"
        default: return ""
        }
    }
    
    private func saveMoodEntry() {
        let newEntry = MoodEntryEntity(
            score: moodScore,
            tags: Array(selectedTags),
            note: note.isEmpty ? nil : note,
            breathMinutes: breathMinutes,
            sleepHours: sleepHours,
            cycleDay: cycleDay
        )
        
        modelContext.insert(newEntry)
        dismiss()
    }
}

struct TagToggleButton: View {
    let tag: MoodTag
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(tag.rawValue.capitalized)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .pink)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? .pink : .pink.opacity(0.1))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? .clear : .pink.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MoodView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
