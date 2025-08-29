import Foundation
import SwiftData

public enum SessionType: String, Codable, CaseIterable { 
    case breathing, bodyScan, grounding, visualization 
}

@Model
public final class MindfulnessSessionEntity {
    @Attribute(.unique) public var id: UUID
    public var type: String                // SessionType
    public var titleKey: String            // i18n key
    public var durationMin: Int            // 2..30
    public var difficulty: String          // beginner|intermediate|advanced
    public var audioAsset: String?         // bundle path
    
    public init(
        id: UUID = .init(), 
        type: SessionType, 
        titleKey: String, 
        durationMin: Int, 
        difficulty: String = "beginner", 
        audioAsset: String? = nil
    ) {
        self.id = id
        self.type = type.rawValue
        self.titleKey = titleKey
        self.durationMin = durationMin
        self.difficulty = difficulty
        self.audioAsset = audioAsset
    }
}
