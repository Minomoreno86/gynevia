# Gynevia - Asistente de Fertilidad con Apoyo Emocional

*Gynevia - Tu compañera en el viaje de la fertilidad y el bienestar emocional*

## 🎯 **Descripción del Proyecto**

Gynevia es una aplicación iOS nativa diseñada para proporcionar apoyo educativo y emocional a mujeres en su viaje de fertilidad. La aplicación combina seguimiento del estado de ánimo, sesiones de mindfulness, un asistente educativo con IA, y análisis de correlaciones para ofrecer una experiencia integral de bienestar.

## ✨ **Características Principales**

### 🤖 **Chatbot Educativo**
- Asistente con IA para responder preguntas sobre fertilidad
- Guardrails clínicos para mantener respuestas educativas (no diagnósticas)
- Sugerencias de preguntas frecuentes
- Historial de conversaciones

### 💝 **Monitor de Estado de Ánimo**
- Escala Likert del 1-5 para evaluar el estado de ánimo
- Etiquetas emocionales (calma, ansiedad, tristeza, esperanza, neutral, estrés)
- Notas personales y factores adicionales
- Seguimiento de respiración, sueño y ciclo menstrual
- Gráficos de tendencias semanales

### 🧘‍♀️ **Mindfulness Guiado**
- Sesiones de respiración (4-7-8, abdominal, cuadrada)
- Escaneo corporal (rápido y completo)
- Técnicas de anclaje (5-4-3-2-1, presente)
- Visualizaciones (lugar seguro, jardín interior)
- Temporizador integrado y instrucciones

### 📊 **Insights y Análisis**
- Resumen general con estadísticas
- Correlaciones entre variables (sueño, respiración, estado de ánimo)
- Patrones semanales de estado de ánimo
- Recomendaciones personalizadas basadas en datos

### ⚙️ **Configuración y Privacidad**
- Perfil personalizable con información de fertilidad
- Soporte para idiomas (Español/English)
- Configuración de notificaciones
- Exportación y gestión de datos
- Avisos médicos y políticas de privacidad
- Contactos de emergencia y recursos de ayuda

## 🏗️ **Arquitectura Técnica**

### **Stack Tecnológico**
- **Plataforma**: iOS 17+ (compatible con iOS 18)
- **Framework**: SwiftUI + Combine
- **Persistencia**: SwiftData (@Model)
- **Gráficos**: Charts (Apple)
- **Audio**: AVFoundation (preparado para implementación)
- **Notificaciones**: UserNotifications
- **Procesamiento en segundo plano**: BackgroundTasks

### **Estructura del Proyecto**
```
Agente de fertilidad/
├── Agente_de_fertilidadApp.swift      # Punto de entrada principal
├── ContentView.swift                  # Vista raíz con navegación
├── Domain/Models/                     # Modelos de datos SwiftData
│   ├── ChatModels.swift              # Entidades de chat
│   ├── MoodModels.swift              # Entidades de estado de ánimo
│   └── MindfulnessModels.swift       # Entidades de mindfulness
├── Presentation/Features/             # Vistas de funcionalidades
│   ├── Home/                         # Dashboard principal
│   ├── Chat/                         # Chatbot educativo
│   ├── Mood/                         # Seguimiento de ánimo
│   ├── Mindfulness/                  # Sesiones de mindfulness
│   ├── Insights/                     # Análisis y correlaciones
│   ├── Settings/                     # Configuración y perfil
│   └── Onboarding/                   # Configuración inicial
└── Resources/                         # Recursos de la aplicación
    └── Localization/                 # String Catalogs (ES/EN)
```

### **Modelos de Datos**
- **ChatMessageEntity**: Mensajes del chat con roles, contenido y metadatos
- **MoodEntryEntity**: Entradas de estado de ánimo con puntuación, etiquetas y factores
- **MindfulnessSessionEntity**: Sesiones de mindfulness con tipos, duración y dificultad

## 🚀 **Instalación y Configuración**

### **Requisitos Previos**
- Xcode 16+
- iOS 17+ (target mínimo)
- Swift 5.9+

### **Pasos de Instalación**
1. Clona el repositorio
2. Abre `Agente de fertilidad.xcodeproj` en Xcode
3. Selecciona tu dispositivo o simulador
4. Compila y ejecuta la aplicación

### **Configuración Inicial**
- La aplicación se ejecutará automáticamente
- Completa el onboarding para configurar idioma y aceptar términos
- Configura tu perfil personal en Configuración > Perfil

## 🔒 **Privacidad y Seguridad**

### **Principios de Privacidad**
- **Datos locales**: Toda la información se almacena en el dispositivo
- **Sin tracking**: No se recopilan datos de uso o analíticas
- **Control total**: Exporta o elimina tus datos cuando quieras
- **Transparencia**: Políticas claras de privacidad y términos de uso

### **Seguridad de Datos**
- Encriptación local para datos sensibles
- Acceso seguro a través de autenticación biométrica (cuando esté disponible)
- Cumplimiento con regulaciones de privacidad médica

## 🌍 **Internacionalización (i18n)**

### **Idiomas Soportados**
- **Español (ES)**: Idioma principal
- **English (EN)**: Soporte completo

### **Implementación**
- String Catalogs (.xcstrings) para ambos idiomas
- Cambio de idioma en tiempo real
- Persistencia de preferencia de idioma

## 📱 **Funcionalidades por Pantalla**

### **Onboarding**
- Bienvenida y características principales
- Selección de idioma
- Aceptación de términos y aviso médico
- Configuración inicial

### **Home (Dashboard)**
- Resumen del estado de ánimo del día
- Última sesión de mindfulness
- Tendencias semanales rápidas
- Acciones rápidas para funcionalidades principales

### **Chat**
- Interfaz de mensajería intuitiva
- Sugerencias de preguntas frecuentes
- Respuestas educativas del asistente
- Historial de conversaciones

### **Estado de Ánimo**
- Registro diario con escala 1-5
- Selección de etiquetas emocionales
- Factores adicionales (respiración, sueño, ciclo)
- Gráficos de tendencias y entradas recientes

### **Mindfulness**
- Catálogo organizado por tipos de sesión
- Temporizador integrado con controles
- Instrucciones detalladas para cada técnica
- Seguimiento de sesiones completadas

### **Insights**
- Estadísticas generales y rachas
- Correlaciones entre variables
- Patrones semanales de estado de ánimo
- Recomendaciones personalizadas

### **Configuración**
- Perfil personal y preferencias
- Gestión de idioma
- Configuración de notificaciones
- Exportación y gestión de datos
- Información legal y de emergencia

## 🧪 **Estrategia de Testing**

### **Tipos de Tests**
- **Unit Tests**: Lógica de negocio, cálculos de correlación
- **UI Tests**: Flujos críticos (registro de ánimo, chat, mindfulness)
- **Integration Tests**: Persistencia de datos y navegación

### **Cobertura Mínima**
- Cálculos de correlación (Pearson/Spearman)
- Guardrails del orquestador de IA
- Flujos de registro de datos
- Navegación entre vistas

## 🛣️ **Roadmap Futuro**

### **Fase 1 (Actual)**
- ✅ Funcionalidades básicas implementadas
- ✅ UI/UX completa
- ✅ Persistencia de datos
- ✅ Internacionalización

### **Fase 2 (Próxima)**
- 🔄 Implementación completa de AVFoundation para audio
- 🔄 Servicios de notificaciones avanzados
- 🔄 Exportación de datos en múltiples formatos
- 🔄 Sincronización opcional con iCloud

### **Fase 3 (Futura)**
- 🔮 Integración con HealthKit
- 🔮 Widgets para iOS
- 🔮 Soporte para Apple Watch
- 🔮 Análisis de datos más avanzados

## 🤝 **Contribución**

### **Directrices de Contribución**
- Sigue las convenciones de Swift y SwiftUI
- Mantén la arquitectura modular
- Añade tests para nuevas funcionalidades
- Documenta cambios importantes

### **Proceso de Contribución**
1. Fork del repositorio
2. Crea una rama para tu feature
3. Implementa cambios con tests
4. Envía un Pull Request

## 📄 **Licencia**

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## ⚠️ **Aviso Médico Importante**

**Gynevia es una aplicación educativa y de bienestar que NO sustituye la consulta médica profesional.**

### **Lo que SÍ proporciona:**
- Información educativa sobre fertilidad
- Herramientas de seguimiento de síntomas
- Técnicas de mindfulness y respiración
- Apoyo emocional y recursos de bienestar

### **Lo que NO proporciona:**
- Diagnósticos médicos
- Tratamientos o prescripciones
- Consejos médicos específicos
- Atención de emergencia

### **Cuándo buscar ayuda médica:**
- Síntomas severos o inusuales
- Cambios drásticos en el estado de ánimo
- Cualquier preocupación médica
- **En caso de emergencia, llama al 911**

---

**Desarrollado con ❤️ para apoyar el bienestar emocional y la educación en fertilidad**
