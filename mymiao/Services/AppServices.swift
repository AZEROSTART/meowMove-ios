// Services/AppServices.swift — Domain service methods over APIClient

import Foundation

// MARK: - Activity

enum ActivityService {
    static func upload(_ records: [ActivityRecordInput]) async throws -> UploadActivitiesResponse {
        try await APIClient.shared.post("/activities", body: UploadActivitiesRequest(records: records))
    }

    static func getRecords(date: String? = nil) async throws -> ActivityListResponse {
        let path = date.map { "/activities?date=\($0)" } ?? "/activities"
        return try await APIClient.shared.get(path)
    }
}

// MARK: - Wallet

enum WalletService {
    static func getWallet() async throws -> WalletResponse {
        try await APIClient.shared.get("/wallet")
    }

    static func getTransactions(limit: Int = 20, offset: Int = 0) async throws -> TransactionListResponse {
        try await APIClient.shared.get("/wallet/transactions?limit=\(limit)&offset=\(offset)")
    }
}

// MARK: - Pet

enum PetService {
    static func getPet() async throws -> APIPet {
        try await APIClient.shared.get("/pet")
    }

    static func feed(itemKey: String) async throws -> APIPet {
        try await APIClient.shared.post("/pet/feed", body: InteractWithPetRequest(itemKey: itemKey))
    }

    static func play(itemKey: String) async throws -> APIPet {
        try await APIClient.shared.post("/pet/play", body: InteractWithPetRequest(itemKey: itemKey))
    }
}

// MARK: - Shop

enum ShopService {
    static func getItems() async throws -> ItemListResponse {
        try await APIClient.shared.get("/shop/items")
    }

    static func purchase(itemKey: String, quantity: Int) async throws -> PurchaseResponse {
        try await APIClient.shared.post("/shop/purchase", body: PurchaseRequest(itemKey: itemKey, quantity: quantity))
    }

    static func getInventory() async throws -> InventoryResponse {
        try await APIClient.shared.get("/inventory")
    }
}

// MARK: - Tasks

enum TaskService {
    static func getTasks() async throws -> TaskListResponse {
        try await APIClient.shared.get("/tasks")
    }

    static func completeTask(id: String) async throws -> TaskCompleteResponse {
        struct Empty: Encodable {}
        return try await APIClient.shared.post("/tasks/\(id)/complete", body: Empty())
    }
}

// MARK: - Progress

enum ProgressService {
    static func getStreak() async throws -> Streak {
        try await APIClient.shared.get("/progress/streak")
    }

    static func getSummary(date: String? = nil) async throws -> ProgressSummary {
        var path = "/progress/summary?period=week"
        if let date { path += "&date=\(date)" }
        return try await APIClient.shared.get(path)
    }
}
