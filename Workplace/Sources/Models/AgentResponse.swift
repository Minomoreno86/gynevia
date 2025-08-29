import Foundation

// Tipos de consultas que puede manejar el agente
enum TipoConsulta {
    case general
    case cicloMenstrual
    case fertilidad
    case sintomas
    case recomendaciones
    case educativo
}

// Respuestas predefinidas y validadas por expertos
struct RespuestaAgente {
    let texto: String
    let tipoConsulta: TipoConsulta
    let requiereContexto: Bool
    let tags: [String]
}

// Base de conocimientos del agente
struct BaseConocimientos {
    static let respuestas: [RespuestaAgente] = [
        RespuestaAgente(
            texto: "El ciclo menstrual típico dura entre 21 y 35 días, con un promedio de 28 días. Es normal que varíe algunos días de un mes a otro.",
            tipoConsulta: .cicloMenstrual,
            requiereContexto: false,
            tags: ["ciclo", "duración", "normal", "días"]
        ),
        RespuestaAgente(
            texto: "Los días fértiles suelen ocurrir entre 12 y 16 días antes de tu próximo período. Durante este tiempo, podrías notar cambios en el moco cervical.",
            tipoConsulta: .fertilidad,
            requiereContexto: false,
            tags: ["fertilidad", "ovulación", "moco cervical"]
        ),
        RespuestaAgente(
            texto: "Es importante llevar un registro de tus síntomas durante el ciclo. ¿Has notado algún patrón específico en los últimos meses?",
            tipoConsulta: .sintomas,
            requiereContexto: true,
            tags: ["síntomas", "registro", "patrones"]
        ),
        RespuestaAgente(
            texto: "Para mantener un ciclo saludable, se recomienda: mantener una dieta balanceada, hacer ejercicio regularmente, manejar el estrés y dormir bien.",
            tipoConsulta: .recomendaciones,
            requiereContexto: false,
            tags: ["salud", "bienestar", "consejos", "estilo de vida"]
        )
    ]
    
    // Preguntas frecuentes con respuestas validadas
    static let faq: [String: String] = [
        "¿Qué es el ciclo menstrual?": "El ciclo menstrual es el proceso natural del cuerpo femenino que se prepara para un posible embarazo cada mes. Incluye cambios hormonales y físicos.",
        "¿Cómo sé si soy regular?": "Un ciclo se considera regular si la diferencia entre el ciclo más corto y el más largo es de aproximadamente 7-9 días en un período de un año.",
        "¿Qué afecta mi ciclo?": "Múltiples factores pueden afectar tu ciclo, incluyendo: estrés, cambios significativos de peso, ejercicio excesivo, problemas de tiroides y ciertos medicamentos."
    ]
    
    // Búsqueda de respuesta más relevante
    static func buscarRespuesta(para texto: String) -> String {
        let palabrasClave = texto.lowercased().components(separatedBy: " ")
        
        // Primero buscar en FAQ
        for (pregunta, respuesta) in faq {
            if pregunta.lowercased().contains(where: palabrasClave.contains) {
                return respuesta
            }
        }
        
        // Buscar en respuestas predefinidas
        var mejorRespuesta: RespuestaAgente?
        var mayorCoincidencia = 0
        
        for respuesta in respuestas {
            let coincidencias = respuesta.tags.filter { tag in
                palabrasClave.contains(tag.lowercased())
            }.count
            
            if coincidencias > mayorCoincidencia {
                mayorCoincidencia = coincidencias
                mejorRespuesta = respuesta
            }
        }
        
        return mejorRespuesta?.texto ?? "Entiendo tu pregunta. Te sugiero consultar con un profesional de la salud para obtener información más específica sobre tu caso particular."
    }
}
