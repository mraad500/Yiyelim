import Foundation
import CoreLocation

struct Branch: Identifiable, Hashable {
    let id: String
    let nameAr: String
    let nameEn: String
    let addressAr: String
    let phones: [String]
    let coordinate: CLLocationCoordinate2D
    let openingHoursAr: String

    static func == (lhs: Branch, rhs: Branch) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
