import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Agente de Fertilidad")
                    .font(.largeTitle)
                    .padding()
                
                // Aquí irá el contenido principal de la aplicación
                Text("Bienvenido a tu asistente de fertilidad")
                    .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}
