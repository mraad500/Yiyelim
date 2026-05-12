import Foundation
import SwiftUI

enum MenuCategory: String, CaseIterable, Identifiable, Hashable {
    case beefBurger
    case americanStyle
    case specialBeef
    case smashBurger
    case chickenBurger
    case twuster
    case chickenTender
    case chickenWings
    case macAndFries
    case dietAndSalad
    case frenchFries
    case sauces
    case kidsMeal

    var id: String { rawValue }

    var titleAr: String {
        switch self {
        case .beefBurger:    return "بيف برجر"
        case .americanStyle: return "أمريكي برجر"
        case .specialBeef:   return "سبيشل بيف"
        case .smashBurger:   return "سماش برجر"
        case .chickenBurger: return "برجر دجاج"
        case .twuster:       return "تويستر ساندويش"
        case .chickenTender: return "تندر دجاج"
        case .chickenWings:  return "أجنحة دجاج"
        case .macAndFries:   return "معكرونة وبطاطا"
        case .dietAndSalad:  return "السلطة والدايت"
        case .frenchFries:   return "البطاطا"
        case .sauces:        return "الصوصات"
        case .kidsMeal:      return "وجبة الأطفال"
        }
    }

    var titleEn: String {
        switch self {
        case .beefBurger:    return "Beef Burger"
        case .americanStyle: return "American Style"
        case .specialBeef:   return "Special Beef"
        case .smashBurger:   return "Smash Burger"
        case .chickenBurger: return "Chicken Burger"
        case .twuster:       return "Twuster Sandwich"
        case .chickenTender: return "Chicken Tender"
        case .chickenWings:  return "Chicken Wings"
        case .macAndFries:   return "Mac & Fries"
        case .dietAndSalad:  return "Diet & Salad"
        case .frenchFries:   return "French Fries"
        case .sauces:        return "Sauces"
        case .kidsMeal:      return "Kids Meal"
        }
    }

    var systemIcon: String {
        switch self {
        case .beefBurger, .americanStyle, .specialBeef, .smashBurger:
            return "flame.fill"
        case .chickenBurger, .twuster:
            return "bird.fill"
        case .chickenTender, .chickenWings:
            return "drop.fill"
        case .macAndFries, .frenchFries:
            return "fork.knife"
        case .dietAndSalad:
            return "leaf.fill"
        case .sauces:
            return "drop.degreesign.fill"
        case .kidsMeal:
            return "face.smiling.inverse"
        }
    }

    var hue: Color {
        switch self {
        case .beefBurger:    return Color(red: 1.00, green: 0.45, blue: 0.10)
        case .americanStyle: return Color(red: 0.95, green: 0.35, blue: 0.15)
        case .specialBeef:   return Color(red: 0.85, green: 0.30, blue: 0.20)
        case .smashBurger:   return Color(red: 0.95, green: 0.55, blue: 0.10)
        case .chickenBurger: return Color(red: 1.00, green: 0.65, blue: 0.10)
        case .twuster:       return Color(red: 0.95, green: 0.50, blue: 0.05)
        case .chickenTender: return Color(red: 0.95, green: 0.60, blue: 0.10)
        case .chickenWings:  return Color(red: 0.90, green: 0.45, blue: 0.05)
        case .macAndFries:   return Color(red: 0.95, green: 0.55, blue: 0.15)
        case .dietAndSalad:  return Color(red: 0.30, green: 0.65, blue: 0.30)
        case .frenchFries:   return Color(red: 1.00, green: 0.70, blue: 0.10)
        case .sauces:        return Color(red: 0.55, green: 0.30, blue: 0.20)
        case .kidsMeal:      return Color(red: 1.00, green: 0.75, blue: 0.20)
        }
    }
}

enum ItemBadge: String, Hashable {
    case favorite
    case hot
    case new

    var labelAr: String {
        switch self {
        case .favorite: return "الأكثر طلباً"
        case .hot:      return "حار"
        case .new:      return "جديد"
        }
    }

    var icon: String {
        switch self {
        case .favorite: return "star.fill"
        case .hot:      return "flame.fill"
        case .new:      return "sparkles"
        }
    }

    var tint: Color {
        switch self {
        case .favorite: return .yellow
        case .hot:      return .red
        case .new:      return .green
        }
    }
}

struct MenuItem: Identifiable, Hashable {
    enum SizeOption: String, Hashable, CaseIterable {
        case sandwichOnly
        case meal
        case medium
        case large
        case sixPieces
        case twelvePieces
        case withoutSauce
        case withSauce
        case single

        var labelAr: String {
            switch self {
            case .sandwichOnly: return "ساندويش"
            case .meal:         return "وجبة"
            case .medium:       return "وسط"
            case .large:        return "كبير"
            case .sixPieces:    return "٦ قطع"
            case .twelvePieces: return "١٢ قطعة"
            case .withoutSauce: return "بدون صوص"
            case .withSauce:    return "مع صوص"
            case .single:       return "حبة"
            }
        }

        var icon: String {
            switch self {
            case .sandwichOnly:           return "takeoutbag.and.cup.and.straw"
            case .meal:                   return "tray.full.fill"
            case .medium, .sixPieces:     return "circle.grid.2x1.fill"
            case .large, .twelvePieces:   return "square.grid.2x2.fill"
            case .withoutSauce:           return "drop"
            case .withSauce:              return "drop.fill"
            case .single:                 return "circle.fill"
            }
        }
    }

    struct Variant: Hashable, Identifiable {
        var id: String { size.rawValue }
        let size: SizeOption
        let priceIQD: Int
    }

    let id: String
    let nameAr: String
    let nameEn: String
    let descriptionAr: String
    let category: MenuCategory
    let variants: [Variant]
    let badge: ItemBadge?
    let imageName: String?

    init(id: String, nameAr: String, nameEn: String, descriptionAr: String, category: MenuCategory, variants: [Variant], badge: ItemBadge?, imageName: String? = nil) {
        self.id = id
        self.nameAr = nameAr
        self.nameEn = nameEn
        self.descriptionAr = descriptionAr
        self.category = category
        self.variants = variants
        self.badge = badge
        self.imageName = imageName
    }

    var basePrice: Int {
        variants.map(\.priceIQD).min() ?? 0
    }
}
