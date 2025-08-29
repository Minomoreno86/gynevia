import SwiftUI
import SwiftData
import Charts

struct MoodView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moodEntries: [MoodEntryEntity]
    @State private var showingAddMood = false
    @State private var selectedTimeRange: TimeRange = .week
    
    enum TimeRange: String, CaseIterable {
        case week = "week"
        case month = "month"
        case threeMonths = "threeMonths"
        
        var title: String {
            switch self {
            case .week: return "Semana"
            case .month: return "Mes"
            case .threeMonths: return "3 Meses"
            }
        }
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Mood score input
                    MoodScoreInputCard()
                    
                    // Time range selector
                    TimeRangeSelector(selectedRange: $selectedTimeRange)
                    
                    // Chart
                    MoodChartCard(moodEntries: filteredMoodEntries)
                    
                    // Recent entries
                    RecentMoodEntriesCard(moodEntries: recentMoodEntries)
                }
                .padding()
            }
            .navigationTitle("Estado de Ánimo")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddMood = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.pink)
                    }
                }
            }
            .sheet(isPresented: $showingAddMood) {
                AddMoodView()
            }
        }
    }
    
    private var filteredMoodEntries: [MoodEntryEntity] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return moodEntries
            .filter { $0.date >= startDate }
            .sorted { $0.date < $1.date }
    }
    
    private var recentMoodEntries: [MoodEntryEntity] {
        Array(moodEntries.sorted { $0.date > $1.date }.prefix(5))
    }
}

struct MoodScoreInputCard: View {
    @State private var selectedScore = 3
    @State private var selectedTags: Set<MoodTag> = []
    @State private var note = ""
    @State private var breathMinutes = 0
    @State private var sleepHours: Double = 7.0
    @State private var cycleDay: Int = 1
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Title
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
                Text("¿Cómo te sientes hoy?")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            // Mood score
            VStack(alignment: .leading, spacing: 12) {
                Text("Puntuación (1-5)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 16) {
                    ForEach(1...5, id: \.self) { score in
                        Button(action: { selectedScore = score }) {
                            VStack(spacing: 8) {
                                Text("\(score)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(selectedScore == score ? .white : .primary)
                                
                                Text(moodEmoji(for: score))
                                    .font(.title)
                            }
                            .frame(width: 60, height: 80)
                            .background(selectedScore == score ? Color.pink : Color(.systemGray6))
                            .cornerRadius(16)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Tags
            VStack(alignment: .leading, spacing: 12) {
                Text("Etiquetas")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(MoodTag.allCases, id: \.self) { tag in
                        TagButton(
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
            
            // Additional info
            VStack(alignment: .leading, spacing: 16) {
                // Breathing
                HStack {
                    Text("Minutos de respiración:")
                        .font(.subheadline)
                    Spacer()
                    Stepper("\(breathMinutes) min", value: $breathMinutes, in: 0...60)
                }
                
                // Sleep
                HStack {
                    Text("Horas de sueño:")
                        .font(.subheadline)
                    Spacer()
                    Stepper(String(format: "%.1f h", sleepHours), value: $sleepHours, in: 0...24, step: 0.5)
                }
                
                // Cycle day
                HStack {
                    Text("Día del ciclo:")
                        .font(.subheadline)
                    Spacer()
                    Stepper("\(cycleDay)", value: $cycleDay, in: 1...60)
                }
            }
            
            // Note
            VStack(alignment: .leading, spacing: 8) {
                Text("Nota (opcional)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("¿Algo más que quieras anotar?", text: $note, axis: .vertical)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .lineLimit(3...6)
            }
            
            // Save button
            Button(action: saveMoodEntry) {
                Text("Guardar entrada")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.pink)
                    .cornerRadius(12)
            }
            .disabled(selectedScore < 1 || selectedScore > 5)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
    }
    
    private func moodEmoji(for score: Int) -> String {
        switch score {
        case 1: return "😢"
        case 2: return "😕"
        case 3: return "😐"
        case 4: return "🙂"
        case 5: return "😊"
        default: return "😐"
        }
    }
    
    private func saveMoodEntry() {
        let entry = MoodEntryEntity(
            score: selectedScore,
            tags: Array(selectedTags),
            note: note.isEmpty ? nil : note,
            breathMinutes: breathMinutes,
            sleepHours: sleepHours,
            cycleDay: cycleDay
        )
        
        // Save to SwiftData
        // modelContext.insert(entry)
        
        // Reset form
        selectedScore = 3
        selectedTags.removeAll()
        note = ""
        breathMinutes = 0
        sleepHours = 7.0
        cycleDay = 1
    }
}

struct TagButton: View {
    let tag: MoodTag
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(tag.rawValue)
                .font(.caption)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.pink : Color(.systemGray6))
                .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TimeRangeSelector: View {
    @Binding var selectedRange: MoodView.TimeRange
    
    var body: some View {
        HStack {
            ForEach(MoodView.TimeRange.allCases, id: \.self) { range in
                Button(action: { selectedRange = range }) {
                    Text(range.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(selectedRange == range ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(selectedRange == range ? Color.pink : Color(.systemGray6))
                        .cornerRadius(20)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct MoodChartCard: View {
    let moodEntries: [MoodEntryEntity]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.blue)
                Text("Tendencias")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if moodEntries.count >= 2 {
                Chart(moodEntries) { entry in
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
                .frame(height: 200)
                .chartYScale(domain: 1...5)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        if let date = value.as(Date.self) {
                            AxisValueLabel(format: .dateTime.day().month())
                        }
                    }
                }
            } else {
                Text("Necesitas más datos para ver tendencias")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

struct RecentMoodEntriesCard: View {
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
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(moodEntries) { entry in
                        MoodEntryRow(entry: entry)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

struct MoodEntryRow: View {
    let entry: MoodEntryEntity
    
    var body: some View {
        HStack(spacing: 16) {
            // Mood score
            VStack(spacing: 4) {
                Text("\(entry.score)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.pink)
                Text(moodEmoji(for: entry.score))
                    .font(.title3)
            }
            .frame(width: 50)
            
            // Date and details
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
                
                HStack(spacing: 8) {
                    if entry.breathMinutes > 0 {
                        Label("\(entry.breathMinutes) min", systemImage: "lungs.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    if let sleepHours = entry.sleepHours {
                        Label(String(format: "%.1f h", sleepHours), systemImage: "bed.double.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func moodEmoji(for score: Int) -> String {
        switch score {
        case 1: return "😢"
        case 2: return "😕"
        case 3: return "😐"
        case 4: return "🙂"
        case 5: return "😊"
        default: return "😐"
        }
    }
}

struct AddMoodView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            MoodScoreInputCard()
                .navigationTitle("Nueva entrada")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancelar") {
                            dismiss()
                        }
                    }
                }
        }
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
