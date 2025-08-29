import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moodEntries: [MoodEntryEntity]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Overview card
                    OverviewCard(moodEntries: moodEntries)
                    
                    // Correlations
                    CorrelationsCard(moodEntries: moodEntries)
                    
                    // Weekly patterns
                    WeeklyPatternsCard(moodEntries: moodEntries)
                    
                    // Recommendations
                    RecommendationsCard(moodEntries: moodEntries)
                }
                .padding(.vertical)
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct OverviewCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var averageMood: Double {
        guard !moodEntries.isEmpty else { return 0 }
        let total = moodEntries.reduce(0) { $0 + $1.score }
        return Double(total) / Double(moodEntries.count)
    }
    
    private var totalEntries: Int {
        moodEntries.count
    }
    
    private var streakDays: Int {
        guard !moodEntries.isEmpty else { return 0 }
        let sortedEntries = moodEntries.sorted { $0.date > $1.date }
        var streak = 0
        let calendar = Calendar.current
        
        for i in 0..<sortedEntries.count {
            if i == 0 {
                streak = 1
                continue
            }
            
            let currentDate = calendar.startOfDay(for: sortedEntries[i].date)
            let previousDate = calendar.startOfDay(for: sortedEntries[i-1].date)
            
            if calendar.dateComponents([.day], from: previousDate, to: currentDate).day == 1 {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.purple)
                Text("Resumen General")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Promedio",
                    value: String(format: "%.1f", averageMood),
                    subtitle: "/5",
                    color: .blue
                )
                
                StatCard(
                    title: "Total",
                    value: "\(totalEntries)",
                    subtitle: "entradas",
                    color: .green
                )
                
                StatCard(
                    title: "Racha",
                    value: "\(streakDays)",
                    subtitle: "días",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct CorrelationsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var sleepCorrelation: Double {
        calculateCorrelation(
            values1: moodEntries.compactMap { $0.sleepHours },
            values2: moodEntries.compactMap { $0.sleepHours != nil ? Double($0.score) : nil }
        )
    }
    
    private var breathingCorrelation: Double {
        calculateCorrelation(
            values1: moodEntries.map { Double($0.breathMinutes) },
            values2: moodEntries.map { Double($0.score) }
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "link")
                    .foregroundColor(.blue)
                Text("Correlaciones")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 16) {
                CorrelationRow(
                    title: "Sueño y Estado de Ánimo",
                    correlation: sleepCorrelation,
                    description: "Relación entre horas de sueño y tu puntuación diaria"
                )
                
                CorrelationRow(
                    title: "Respiración y Estado de Ánimo",
                    correlation: breathingCorrelation,
                    description: "Relación entre minutos de respiración y tu puntuación diaria"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
    
    private func calculateCorrelation(values1: [Double], values2: [Double]) -> Double {
        guard values1.count == values2.count && values1.count > 1 else { return 0 }
        
        let n = Double(values1.count)
        let sum1 = values1.reduce(0, +)
        let sum2 = values2.reduce(0, +)
        let sum1Sq = values1.map { $0 * $0 }.reduce(0, +)
        let sum2Sq = values2.map { $0 * $0 }.reduce(0, +)
        let sum1x2 = zip(values1, values2).map { $0 * $1 }.reduce(0, +)
        
        let numerator = n * sum1x2 - sum1 * sum2
        let denominator = sqrt((n * sum1Sq - sum1 * sum1) * (n * sum2Sq - sum2 * sum2))
        
        guard denominator != 0 else { return 0 }
        return numerator / denominator
    }
}

struct WeeklyPatternsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var weeklyData: [(day: String, average: Double)] {
        let calendar = Calendar.current
        let weekdays = ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"]
        
        var dayAverages: [Int: [Int]] = [:]
        
        for entry in moodEntries {
            let weekday = calendar.component(.weekday, from: entry.date) - 1
            if dayAverages[weekday] == nil {
                dayAverages[weekday] = []
            }
            dayAverages[weekday]?.append(entry.score)
        }
        
        return weekdays.enumerated().map { index, day in
            let scores = dayAverages[index] ?? []
            let average = scores.isEmpty ? 0 : Double(scores.reduce(0, +)) / Double(scores.count)
            return (day: day, average: average)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.green)
                Text("Patrones Semanales")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if weeklyData.contains(where: { $0.average > 0 }) {
                Chart(weeklyData, id: \.day) { data in
                    BarMark(
                        x: .value("Día", data.day),
                        y: .value("Promedio", data.average)
                    )
                    .foregroundStyle(.green.gradient)
                }
                .frame(height: 150)
                .chartYScale(domain: 0...5)
            } else {
                Text("Necesitas más datos para ver patrones semanales")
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

struct RecommendationsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var recommendations: [String] {
        var recs: [String] = []
        
        let recentEntries = moodEntries.prefix(7)
        let averageMood = recentEntries.isEmpty ? 0 : Double(recentEntries.reduce(0) { $0 + $1.score }) / Double(recentEntries.count)
        
        if averageMood < 3.0 {
            recs.append("Tu estado de ánimo promedio está bajo. Considera practicar más mindfulness y ejercicios de respiración.")
        }
        
        let lowBreathingEntries = recentEntries.filter { $0.breathMinutes < 5 }
        if lowBreathingEntries.count > 3 {
            recs.append("Has estado practicando poca respiración consciente. Intenta dedicar al menos 10 minutos al día.")
        }
        
        let lowSleepEntries = recentEntries.compactMap { $0.sleepHours }.filter { $0 < 7.0 }
        if lowSleepEntries.count > 3 {
            recs.append("Tu sueño parece estar por debajo de lo recomendado. Intenta mantener un horario consistente.")
        }
        
        if recs.isEmpty {
            recs.append("¡Excelente trabajo! Estás manteniendo buenos hábitos de bienestar.")
        }
        
        return recs
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Recomendaciones Personalizadas")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(recommendations, id: \.self) { recommendation in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                        
                        Text(recommendation)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        
                        Spacer()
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

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct CorrelationRow: View {
    let title: String
    let correlation: Double
    let description: String
    
    private var correlationStrength: String {
        let absCorr = abs(correlation)
        switch absCorr {
        case 0.0..<0.1: return "Sin correlación"
        case 0.1..<0.3: return "Débil"
        case 0.3..<0.5: return "Moderada"
        case 0.5..<0.7: return "Fuerte"
        case 0.7..<0.9: return "Muy fuerte"
        case 0.9...1.0: return "Extremadamente fuerte"
        default: return "Sin correlación"
        }
    }
    
    private var correlationColor: Color {
        let absCorr = abs(correlation)
        switch absCorr {
        case 0.0..<0.1: return .gray
        case 0.1..<0.3: return .orange
        case 0.3..<0.5: return .yellow
        case 0.5..<0.7: return .green
        case 0.7..<0.9: return .blue
        case 0.9...1.0: return .purple
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                Text("Correlación: \(String(format: "%.2f", correlation))")
                    .font(.caption)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(correlationStrength)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(correlationColor)
            }
            
            ProgressView(value: abs(correlation), total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: correlationColor))
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    InsightsView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
