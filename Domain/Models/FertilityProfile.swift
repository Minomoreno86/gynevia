import Foundation

public struct UserFertilityProfile: Codable, Sendable {
    public var age: Int
    public var cycleLength: Int?
    public var amh: Double?
    public var endometriosis: String?   // none|I|II|III|IV
    public var pcos: Bool?
    public var bmi: Double?
    public var infertilityYears: Double?
    
    public init(
        age: Int,
        cycleLength: Int? = nil,
        amh: Double? = nil,
        endometriosis: String? = nil,
        pcos: Bool? = nil,
        bmi: Double? = nil,
        infertilityYears: Double? = nil
    ) {
        self.age = age
        self.cycleLength = cycleLength
        self.amh = amh
        self.endometriosis = endometriosis
        self.pcos = pcos
        self.bmi = bmi
        self.infertilityYears = infertilityYears
    }
}
