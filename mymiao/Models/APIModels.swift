// Models/APIModels.swift — Codable types matching openapi.yaml

import Foundation

// MARK: - Auth

struct TokenPair: Codable {
    let accessToken: String
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }
}

struct APIUser: Codable {
    let id: String
    let phone: String?
    let displayName: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, phone
        case displayName = "display_name"
        case createdAt = "created_at"
    }
}

struct LoginRequest: Codable {
    let provider: String
    let providerUid: String?
    let otpCode: String?
    let displayName: String?

    enum CodingKeys: String, CodingKey {
        case provider
        case providerUid = "provider_uid"
        case otpCode = "otp_code"
        case displayName = "display_name"
    }
}

struct LoginResponse: Codable {
    let tokens: TokenPair
    let user: APIUser
}

struct RefreshRequest: Codable {
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case refreshToken = "refresh_token"
    }
}

struct RefreshResponse: Codable {
    let tokens: TokenPair
}

// MARK: - Activity

struct ActivityRecordInput: Codable {
    let source: String
    let activityType: String
    let value: Double
    let deviceActivityId: String?
    let occurredAt: String

    enum CodingKeys: String, CodingKey {
        case source
        case activityType = "activity_type"
        case value
        case deviceActivityId = "device_activity_id"
        case occurredAt = "occurred_at"
    }
}

struct UploadActivitiesRequest: Codable {
    let records: [ActivityRecordInput]
}

struct ActivityRecord: Codable {
    let id: String
    let userId: String
    let source: String
    let activityType: String
    let value: Double
    let deviceActivityId: String?
    let occurredAt: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case source
        case activityType = "activity_type"
        case value
        case deviceActivityId = "device_activity_id"
        case occurredAt = "occurred_at"
        case createdAt = "created_at"
    }
}

struct UploadActivitiesResponse: Codable {
    let saved: Int
    let records: [ActivityRecord]
}

struct ActivityListResponse: Codable {
    let records: [ActivityRecord]
}

// MARK: - Wallet

struct WalletResponse: Codable {
    let walletId: String?
    let balance: Int
    let currency: String

    enum CodingKeys: String, CodingKey {
        case walletId = "wallet_id"
        case balance, currency
    }
}

struct Transaction: Codable {
    let id: String
    let walletId: String
    let currencyKey: String
    let amount: Int
    let reason: String
    let referenceId: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case walletId = "wallet_id"
        case currencyKey = "currency_key"
        case amount, reason
        case referenceId = "reference_id"
        case createdAt = "created_at"
    }
}

struct TransactionListResponse: Codable {
    let transactions: [Transaction]
}

// MARK: - Pet

struct APIPet: Codable {
    let id: String
    let userId: String
    let speciesKey: String
    let satiety: Double
    let intimacy: Double
    let level: Int
    let equipped: [String: String]
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case speciesKey = "species_key"
        case satiety, intimacy, level, equipped
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct InteractWithPetRequest: Codable {
    let itemKey: String

    enum CodingKeys: String, CodingKey {
        case itemKey = "item_key"
    }
}

// MARK: - Shop / Economy

struct ItemEffects: Codable {
    let satiety: Double?
    let intimacy: Double?
    let unlockAnim: String?
    let slot: String?
    let equip: String?

    enum CodingKeys: String, CodingKey {
        case satiety, intimacy
        case unlockAnim = "unlock_anim"
        case slot, equip
    }
}

struct ShopItem: Codable {
    let key: String
    let categoryKey: String
    let displayName: String
    let price: Int
    let currencyKey: String
    let effects: ItemEffects
    let active: Bool

    enum CodingKeys: String, CodingKey {
        case key
        case categoryKey = "category_key"
        case displayName = "display_name"
        case price
        case currencyKey = "currency_key"
        case effects, active
    }
}

struct ItemListResponse: Codable {
    let items: [ShopItem]
}

struct PurchaseRequest: Codable {
    let itemKey: String
    let quantity: Int

    enum CodingKeys: String, CodingKey {
        case itemKey = "item_key"
        case quantity
    }
}

struct PurchaseResponse: Codable {
    let message: String
    let itemKey: String
    let quantity: Int

    enum CodingKeys: String, CodingKey {
        case message
        case itemKey = "item_key"
        case quantity
    }
}

struct InventoryItem: Codable {
    let itemKey: String
    let displayName: String
    let quantity: Int
    let effects: ItemEffects

    enum CodingKeys: String, CodingKey {
        case itemKey = "item_key"
        case displayName = "display_name"
        case quantity, effects
    }
}

struct InventoryResponse: Codable {
    let inventory: [InventoryItem]
}

// MARK: - Progress

struct Streak: Codable {
    let userId: String
    let current: Int
    let longest: Int
    let lastActive: String?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case current, longest
        case lastActive = "last_active"
    }
}

struct ActivityMetrics: Codable {
    let totalSteps: Double
    let activeMinutes: Double
    let daysActive: Int

    enum CodingKeys: String, CodingKey {
        case totalSteps = "total_steps"
        case activeMinutes = "active_minutes"
        case daysActive = "days_active"
    }
}

struct ProgressSummary: Codable {
    let period: String
    let metrics: ActivityMetrics
}

// MARK: - Tasks

struct APITask: Codable {
    let id: String
    let key: String
    let title: String
    let subtitle: String
    let icon: String
    let reward: Int
    let isCompleted: Bool
    let completedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, key, title, subtitle, icon, reward
        case isCompleted = "is_completed"
        case completedAt = "completed_at"
    }
}

struct TaskListResponse: Codable {
    let tasks: [APITask]
}

struct TaskCompleteResponse: Codable {
    let task: APITask
    let rewardEarned: Int

    enum CodingKeys: String, CodingKey {
        case task
        case rewardEarned = "reward_earned"
    }
}

// MARK: - Generic Error

struct APIErrorResponse: Codable {
    let error: String
}
