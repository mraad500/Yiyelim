import Foundation

struct CartItem: Identifiable, Hashable {
    let id: UUID
    let item: MenuItem
    var variant: MenuItem.Variant
    var quantity: Int
    var note: String

    init(item: MenuItem, variant: MenuItem.Variant, quantity: Int = 1, note: String = "") {
        self.id = UUID()
        self.item = item
        self.variant = variant
        self.quantity = quantity
        self.note = note
    }

    var lineTotal: Int {
        variant.priceIQD * quantity
    }
}
