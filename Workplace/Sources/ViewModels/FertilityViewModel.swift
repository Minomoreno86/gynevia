import Foundation

class ModeloFertilidad {
    private let defaults = UserDefaults.standard
    private let registrosKey = "registrosFertilidad"
    
    private var registros: [RegistroFertilidad] = [] {
        didSet {
            guardarRegistros()
        }
    }
    
    init() {
        cargarRegistros()
    }
    
    // MARK: - Gestión de Registros
    
    func agregarRegistro(_ registro: RegistroFertilidad) {
        registros.append(registro)
    }
    
    func obtenerTodosLosRegistros() -> [RegistroFertilidad] {
        return registros.sorted(by: { $0.fecha > $1.fecha })
    }
    
    func obtenerRegistros(del mes: Date) -> [RegistroFertilidad] {
        let calendar = Calendar.current
        return registros.filter { registro in
            calendar.isDate(registro.fecha, equalTo: mes, toGranularity: .month)
        }.sorted(by: { $0.fecha > $1.fecha })
    }
    
    // MARK: - Análisis de Datos
    
    func obtenerTemperaturaPromedio() -> Double {
        guard !registros.isEmpty else { return 0 }
        let suma = registros.reduce(0) { $0 + $1.temperatura }
        return suma / Double(registros.count)
    }
    
    func obtenerSintomasMasComunes() -> [Sintoma: Int] {
        var frecuencia: [Sintoma: Int] = [:]
        registros.forEach { registro in
            registro.sintomas.forEach { sintoma in
                frecuencia[sintoma, default: 0] += 1
            }
        }
        return frecuencia
    }
    
    // MARK: - Persistencia de Datos
    
    private func guardarRegistros() {
        do {
            let data = try JSONEncoder().encode(registros)
            defaults.set(data, forKey: registrosKey)
        } catch {
            print("Error al guardar registros: \(error)")
        }
    }
    
    private func cargarRegistros() {
        guard let data = defaults.data(forKey: registrosKey) else { return }
        do {
            registros = try JSONDecoder().decode([RegistroFertilidad].self, from: data)
        } catch {
            print("Error al cargar registros: \(error)")
        }
    }
}
