import Foundation

enum OrderType: String, Hashable, CaseIterable, Identifiable {
    case delivery
    case pickup

    var id: String { rawValue }

    var titleAr: String {
        switch self {
        case .delivery: return "توصيل"
        case .pickup:   return "استلام من المطعم"
        }
    }

    var icon: String {
        switch self {
        case .delivery: return "scooter"
        case .pickup:   return "bag.fill"
        }
    }
}

enum OrderStatus: Int, Comparable, CaseIterable {
    case received    = 0
    case preparing   = 1
    case grilling    = 2
    case packing     = 3
    case onTheWay    = 4
    case delivered   = 5

    static func < (lhs: OrderStatus, rhs: OrderStatus) -> Bool { lhs.rawValue < rhs.rawValue }

    var titleAr: String {
        switch self {
        case .received:  return "تم استلام طلبك"
        case .preparing: return "يتم تجهيز المكونات"
        case .grilling:  return "البرجر على اللهب"
        case .packing:   return "نغلف الطلب"
        case .onTheWay:  return "السائق في الطريق إليك"
        case .delivered: return "تم التسليم"
        }
    }

    var icon: String {
        switch self {
        case .received:  return "checkmark.seal.fill"
        case .preparing: return "frying.pan.fill"
        case .grilling:  return "flame.fill"
        case .packing:   return "takeoutbag.and.cup.and.straw.fill"
        case .onTheWay:  return "scooter"
        case .delivered: return "checkmark.circle.fill"
        }
    }

    var pickupTitleAr: String {
        switch self {
        case .onTheWay: return "جاهز للاستلام"
        default:        return titleAr
        }
    }

    var pickupIcon: String {
        switch self {
        case .onTheWay: return "bag.fill.badge.plus"
        default:        return icon
        }
    }
}

struct Order: Identifiable, Hashable {
    let id: String
    let placedAt: Date
    let items: [CartItem]
    let subtotal: Int
    let deliveryFee: Int
    let total: Int
    let type: OrderType
    let branch: Branch
    let address: String
    let customerName: String
    let customerPhone: String
    var status: OrderStatus
    var statusUpdatedAt: Date
    let estimatedMinutes: Int

    static func == (lhs: Order, rhs: Order) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
