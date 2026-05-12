import Foundation
import CoreLocation

enum BranchData {
    static let all: [Branch] = [
        Branch(
            id: "adhamiya",
            nameAr: "فرع الأعظمية",
            nameEn: "Adhamiya Branch",
            addressAr: "بغداد • الأعظمية",
            phones: ["07772316909", "07871050005"],
            coordinate: CLLocationCoordinate2D(latitude: 33.3833, longitude: 44.3667),
            openingHoursAr: "يومياً ١١:٠٠ ص – ٢:٠٠ ص"
        ),
        Branch(
            id: "zayouna",
            nameAr: "فرع زيونة",
            nameEn: "Zayouna Branch",
            addressAr: "بغداد • زيونة",
            phones: ["07713507098", "07873050006"],
            coordinate: CLLocationCoordinate2D(latitude: 33.3219, longitude: 44.4631),
            openingHoursAr: "يومياً ١١:٠٠ ص – ٢:٠٠ ص"
        ),
        Branch(
            id: "iraq-mall",
            nameAr: "فرع مول العراق",
            nameEn: "Iraq Mall Branch",
            addressAr: "بغداد • مول العراق",
            phones: ["07700000000"],
            coordinate: CLLocationCoordinate2D(latitude: 33.2654, longitude: 44.3833),
            openingHoursAr: "يومياً ١٠:٠٠ ص – ١٢:٠٠ م"
        )
    ]

    static var primary: Branch { all[0] }

    static func nearest(to coordinate: CLLocationCoordinate2D) -> Branch {
        let target = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return all.min(by: {
            CLLocation(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude).distance(from: target) <
            CLLocation(latitude: $1.coordinate.latitude, longitude: $1.coordinate.longitude).distance(from: target)
        }) ?? primary
    }
}
