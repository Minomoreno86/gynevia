import Foundation

import Foundation

struct RegistroFertilidad: Codable {
    let fecha: Date
    var temperatura: Double
    var notas: String
    var sintomas: [Sintoma]
    var estadoMoco: EstadoMoco
    var posicionCervix: PosicionCervix
    
    init(
        fecha: Date = Date(),
        temperatura: Double,
        notas: String = "",
        sintomas: [Sintoma] = [],
        estadoMoco: EstadoMoco = .seco,
        posicionCervix: PosicionCervix = .bajo
    ) {
        self.fecha = fecha
        self.temperatura = temperatura
        self.notas = notas
        self.sintomas = sintomas
        self.estadoMoco = estadoMoco
        self.posicionCervix = posicionCervix
    }
}

// Síntomas comunes durante el ciclo
enum Sintoma: String, Codable, CaseIterable {
    case dolorCabeza = "Dolor de cabeza"
    case dolorPechos = "Sensibilidad en los pechos"
    case calambre = "Calambres"
    case nausea = "Náusea"
    case cansancio = "Cansancio"
    case cambiosAnimo = "Cambios de ánimo"
    case spotting = "Spotting"
}

// Estados del moco cervical
enum EstadoMoco: String, Codable, CaseIterable {
    case seco = "Seco"
    case pegajoso = "Pegajoso"
    case cremoso = "Cremoso"
    case liquido = "Líquido/Elástico"
}

// Posición del cérvix
enum PosicionCervix: String, Codable, CaseIterable {
    case bajo = "Bajo"
    case medio = "Medio"
    case alto = "Alto"
}
