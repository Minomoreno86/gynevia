import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var moodEntries: [MoodEntryEntity]
    @State private var selectedTimeRange: TimeRange = .month
    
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
                LazyVStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Insights & Análisis")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Descubre patrones en tu bienestar")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    // Time range selector
                    TimeRangeSelector(selectedRange: $selectedTimeRange)
                    
                    // Mood overview
                    MoodOverviewCard(moodEntries: filteredMoodEntries)
                    
                    // Correlations
                    CorrelationsCard(moodEntries: filteredMoodEntries)
                    
                    // Patterns
                    PatternsCard(moodEntries: filteredMoodEntries)
                    
                    // Recommendations
                    RecommendationsCard(moodEntries: filteredMoodEntries)
                }
                .padding(.vertical)
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var filteredMoodEntries: [MoodEntryEntity] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return moodEntries
            .filter { $0.date >= startDate }
            .sorted { $0.date < $1.date }
    }
}

struct TimeRangeSelector: View {
    @Binding var selectedRange: InsightsView.TimeRange
    
    var body: some View {
        HStack {
            ForEach(InsightsView.TimeRange.allCases, id: \.self) { range in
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
        .padding(.horizontal)
    }
}

struct MoodOverviewCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var averageMood: Double {
        guard !moodEntries.isEmpty else { return 0 }
        let sum = moodEntries.reduce(0) { $0 + $1.score }
        return Double(sum) / Double(moodEntries.count)
    }
    
    private var moodTrend: String {
        guard moodEntries.count >= 2 else { return "Insuficientes datos" }
        
        let recent = Array(moodEntries.suffix(3))
        let older = Array(moodEntries.prefix(3))
        
        let recentAvg = recent.reduce(0) { $0 + $1.score } / recent.count
        let olderAvg = older.reduce(0) { $0 + $1.score } / older.count
        
        if recentAvg > olderAvg + 0.5 {
            return "Mejorando"
        } else if recentAvg < olderAvg - 0.5 {
            return "Disminuyendo"
        } else {
            return "Estable"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.blue)
                Text("Resumen del estado de ánimo")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if moodEntries.isEmpty {
                Text("No hay datos para mostrar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(
                        title: "Promedio",
                        value: String(format: "%.1f", averageMood),
                        subtitle: "de 5",
                        color: .blue
                    )
                    
                    StatCard(
                        title: "Tendencia",
                        value: moodTrend,
                        subtitle: "últimos días",
                        color: .green
                    )
                    
                    StatCard(
                        title: "Entradas",
                        value: "\(moodEntries.count)",
                        subtitle: "registradas",
                        color: .orange
                    )
                    
                    StatCard(
                        title: "Mejor día",
                        value: bestMoodDay,
                        subtitle: "puntuación",
                        color: .pink
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
    
    private var bestMoodDay: String {
        guard let bestEntry = moodEntries.max(by: { $0.score < $1.score }) else { return "N/A" }
        return "\(bestEntry.score)"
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
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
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
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct CorrelationsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var sleepCorrelation: Double {
        calculateCorrelation(
            x: moodEntries.map { $0.score },
            y: moodEntries.compactMap { $0.sleepHours }
        )
    }
    
    private var breathingCorrelation: Double {
        calculateCorrelation(
            x: moodEntries.map { $0.score },
            y: moodEntries.map { $0.breathMinutes }
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(.purple)
                Text("Correlaciones")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if moodEntries.count < 5 {
                Text("Necesitas al menos 5 entradas para ver correlaciones")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                VStack(spacing: 16) {
                    CorrelationRow(
                        title: "Sueño y estado de ánimo",
                        correlation: sleepCorrelation,
                        description: correlationDescription(sleepCorrelation)
                    )
                    
                    CorrelationRow(
                        title: "Respiración y estado de ánimo",
                        correlation: breathingCorrelation,
                        description: correlationDescription(breathingCorrelation)
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
    
    private func calculateCorrelation(x: [Int], y: [Double]) -> Double {
        guard x.count == y.count && x.count > 1 else { return 0 }
        
        let n = Double(x.count)
        let sumX = Double(x.reduce(0, +))
        let sumY = y.reduce(0, +)
        let sumXY = zip(x, y).map { Double($0) * $1 }.reduce(0, +)
        let sumX2 = x.map { Double($0 * $0) }.reduce(0, +)
        let sumY2 = y.map { $0 * $0 }.reduce(0, +)
        
        let numerator = n * sumXY - sumX * sumY
        let denominator = sqrt((n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY))
        
        guard denominator != 0 else { return 0 }
        return numerator / denominator
    }
    
    private func correlationDescription(_ correlation: Double) -> String {
        let absCorr = abs(correlation)
        if absCorr < 0.1 {
            return "Sin correlación"
        } else if absCorr < 0.3 {
            return "Correlación débil"
        } else if absCorr < 0.5 {
            return "Correlación moderada"
        } else if absCorr < 0.7 {
            return "Correlación fuerte"
        } else {
            return "Correlación muy fuerte"
        }
    }
}

struct CorrelationRow: View {
    let title: String
    let correlation: Double
    let description: String
    
    private var correlationColor: Color {
        let absCorr = abs(correlation)
        if absCorr < 0.1 { return .gray }
        if absCorr < 0.3 { return .blue }
        if absCorr < 0.5 { return .orange }
        return .red
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            HStack {
                Text(String(format: "%.2f", correlation))
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(correlationColor)
                
                Spacer()
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Correlation bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 4)
                    
                    Rectangle()
                        .fill(correlationColor)
                        .frame(width: geometry.size.width * abs(correlation), height: 4)
                }
            }
            .frame(height: 4)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct PatternsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var weeklyPattern: [Int: Double] {
        let calendar = Calendar.current
        var pattern: [Int: Double] = [:]
        
        for entry in moodEntries {
            let weekday = calendar.component(.weekday, from: entry.date)
            pattern[weekday, default: 0] += Double(entry.score)
        }
        
        // Convert to averages
        for weekday in pattern.keys {
            let count = moodEntries.filter { calendar.component(.weekday, from: $0.date) == weekday }.count
            if count > 0 {
                pattern[weekday] = pattern[weekday]! / Double(count)
            }
        }
        
        return pattern
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.orange)
                Text("Patrones semanales")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if weeklyPattern.isEmpty {
                Text("No hay suficientes datos para mostrar patrones")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                Chart(Array(weeklyPattern.keys.sorted()), id: \.self) { weekday in
                    BarMark(
                        x: .value("weekday", weekdayName(weekday)),
                        y: .value("mood", weeklyPattern[weekday] ?? 0)
                    )
                    .foregroundStyle(.orange.gradient)
                }
                .frame(height: 150)
                .chartYScale(domain: 1...5)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
    
    private func weekdayName(_ weekday: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.shortWeekdaySymbols[weekday - 1]
    }
}

struct RecommendationsCard: View {
    let moodEntries: [MoodEntryEntity]
    
    private var recommendations: [String] {
        var recs: [String] = []
        
        if let lastEntry = moodEntries.last {
            if lastEntry.score <= 2 {
                recs.append("Tu estado de ánimo está bajo. Considera una sesión de mindfulness o respiración.")
            }
            
            if lastEntry.sleepHours ?? 0 < 7 {
                recs.append("Dormir más puede mejorar tu estado de ánimo. Intenta 7-9 horas por noche.")
            }
            
            if lastEntry.breathMinutes < 5 {
                recs.append("Los ejercicios de respiración pueden ayudar. Intenta 5-10 minutos diarios.")
            }
        }
        
        if recs.isEmpty {
            recs.append("¡Mantén tus buenos hábitos! Continúa registrando tu estado de ánimo.")
        }
        
        return recs
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Recomendaciones")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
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

#Preview {
    InsightsView()
        .modelContainer(for: [
            ChatMessageEntity.self,
            MoodEntryEntity.self,
            MindfulnessSessionEntity.self
        ], inMemory: true)
}
