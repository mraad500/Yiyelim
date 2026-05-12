import Foundation
import Observation

@Observable
@MainActor
final class OrderStore {
    private(set) var orders: [Order] = []
    private var simulationTask: Task<Void, Never>?

    var activeOrders: [Order] {
        orders.filter { $0.status != .delivered }
            .sorted { $0.placedAt > $1.placedAt }
    }

    var pastOrders: [Order] {
        orders.filter { $0.status == .delivered }
            .sorted { $0.placedAt > $1.placedAt }
    }

    @discardableResult
    func place(items: [CartItem], type: OrderType, branch: Branch, address: String, customerName: String, customerPhone: String) -> Order {
        let subtotal = items.reduce(0) { $0 + $1.lineTotal }
        let deliveryFee = type == .delivery ? 2000 : 0
        let order = Order(
            id: String(format: "Y-%04d", Int.random(in: 1000...9999)),
            placedAt: Date(),
            items: items,
            subtotal: subtotal,
            deliveryFee: deliveryFee,
            total: subtotal + deliveryFee,
            type: type,
            branch: branch,
            address: address,
            customerName: customerName,
            customerPhone: customerPhone,
            status: .received,
            statusUpdatedAt: Date(),
            estimatedMinutes: type == .delivery ? 35 : 18
        )
        orders.insert(order, at: 0)
        startSimulation(orderId: order.id)
        return order
    }

    func order(with id: String) -> Order? {
        orders.first(where: { $0.id == id })
    }

    private func startSimulation(orderId: String) {
        simulationTask?.cancel()
        simulationTask = Task { [weak self] in
            let stages: [(OrderStatus, UInt64)] = [
                (.preparing, 8_000_000_000),
                (.grilling, 10_000_000_000),
                (.packing, 8_000_000_000),
                (.onTheWay, 10_000_000_000),
                (.delivered, 18_000_000_000)
            ]
            for (status, delay) in stages {
                try? await Task.sleep(nanoseconds: delay)
                if Task.isCancelled { return }
                await MainActor.run { [weak self] in
                    self?.advance(orderId: orderId, to: status)
                }
            }
        }
    }

    private func advance(orderId: String, to status: OrderStatus) {
        guard let idx = orders.firstIndex(where: { $0.id == orderId }) else { return }
        let current = orders[idx]
        guard status > current.status else { return }
        if current.type == .pickup, status == .delivered {
            return
        }
        orders[idx].status = status
        orders[idx].statusUpdatedAt = Date()
    }
}
