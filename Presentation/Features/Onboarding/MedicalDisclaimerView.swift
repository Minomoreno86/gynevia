import SwiftUI

struct MedicalDisclaimerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .center, spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("medical.disclaimer.title")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Important notice
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.important")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                        
                        Text("medical.disclaimer.description")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    
                    // What this app provides
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.provides.title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "medical.disclaimer.provides.education")
                            BulletPoint(text: "medical.disclaimer.provides.tracking")
                            BulletPoint(text: "medical.disclaimer.provides.mindfulness")
                            BulletPoint(text: "medical.disclaimer.provides.support")
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                    
                    // What this app does NOT provide
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.not.provides.title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "medical.disclaimer.not.provides.diagnosis")
                            BulletPoint(text: "medical.disclaimer.not.provides.treatment")
                            BulletPoint(text: "medical.disclaimer.not.provides.medical.advice")
                            BulletPoint(text: "medical.disclaimer.not.provides.emergency")
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                    
                    // When to seek medical help
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.seek.help.title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("medical.disclaimer.seek.help.description")
                            .font(.body)
                            .foregroundColor(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            BulletPoint(text: "medical.disclaimer.seek.help.severe.pain")
                            BulletPoint(text: "medical.disclaimer.seek.help.abnormal.bleeding")
                            BulletPoint(text: "medical.disclaimer.seek.help.mood.changes")
                            BulletPoint(text: "medical.disclaimer.seek.help.other.concerns")
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Emergency contacts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.emergency.title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            EmergencyContact(
                                title: "medical.disclaimer.emergency.ambulance",
                                number: "911",
                                icon: "phone.fill"
                            )
                            
                            EmergencyContact(
                                title: "medical.disclaimer.emergency.mental.health",
                                number: "988",
                                icon: "heart.fill"
                            )
                        }
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Privacy and data
                    VStack(alignment: .leading, spacing: 16) {
                        Text("medical.disclaimer.privacy.title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("medical.disclaimer.privacy.description")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("medical.disclaimer.navigation.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("medical.disclaimer.close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct BulletPoint: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "circle.fill")
                .font(.caption)
                .foregroundColor(.pink)
                .padding(.top, 4)
            
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

struct EmergencyContact: View {
    let title: String
    let number: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.red)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(number)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            Button(action: {
                if let url = URL(string: "tel:\(number)") {
                    UIApplication.shared.open(url)
                }
            }) {
                Image(systemName: "phone.circle.fill")
                    .font(.title)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    MedicalDisclaimerView()
        .environmentObject(AppState())
}
