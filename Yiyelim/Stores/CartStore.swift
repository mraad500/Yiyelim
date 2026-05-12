import Foundation
import Observation

@Observable
final class CartStore {
    var lines: [CartItem] = []

    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
    var subtotal: Int { lines.reduce(0) { $0 + $1.lineTotal } }
    var isEmpty: Bool { lines.isEmpty }

    func add(_ item: MenuItem, variant: MenuItem.Variant, quantity: Int = 1, note: String = "") {
        if let idx = lines.firstIndex(where: { $0.item.id == item.id && $0.variant.size == variant.size && $0.note == note }) {
            lines[idx].quantity += quantity
        } else {
            lines.append(CartItem(item: item, variant: variant, quantity: quantity, note: note))
        }
    }

    func increment(_ line: CartItem) {
        guard let idx = lines.firstIndex(of: line) else { return }
        lines[idx].quantity += 1
    }

    func decrement(_ line: CartItem) {
        guard let idx = lines.firstIndex(of: line) else { return }
        if lines[idx].quantity > 1 {
            lines[idx].quantity -= 1
        } else {
            lines.remove(at: idx)
        }
    }

    func remove(_ line: CartItem) {
        lines.removeAll { $0.id == line.id }
    }

    func clear() {
        lines.removeAll()
    }
}
