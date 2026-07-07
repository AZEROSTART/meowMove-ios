// Features/Shop/ShopView.swift — 商店页面：浏览商品、购买、查看库存

import SwiftUI
import Combine

struct ShopView: View {
    @StateObject private var viewModel = ShopViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // 顶部标题 + 余额
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("商店")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        Text("用小鱼干换道具")
                            .font(.system(size: 28, weight: .bold))
                    }
                    Spacer()
                    BalanceBadge(balance: viewModel.balance)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let err = viewModel.loadError {
                    ErrorBanner(message: err)
                        .padding(.horizontal, 24)
                } else {
                    // 分类展示
                    ForEach(ShopCategory.allCases) { category in
                        let items = viewModel.items.filter { $0.categoryKey == category.rawValue }
                        if !items.isEmpty {
                            ShopCategorySection(
                                category: category,
                                items: items,
                                inventoryQty: { key in viewModel.inventoryQty(for: key) },
                                onPurchase: { item in
                                    Task { await viewModel.purchase(item) }
                                }
                            )
                        }
                    }
                }

                Spacer(minLength: 100)
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .alert("购买成功", isPresented: $viewModel.showSuccess) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(viewModel.successMessage)
        }
        .alert("购买失败", isPresented: $viewModel.showError) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
    }
}

// MARK: - 余额徽章
struct BalanceBadge: View {
    let balance: Int
    var body: some View {
        HStack(spacing: 6) {
            Text("🐟")
            Text("\(balance)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.orange)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color(red: 0.99, green: 0.98, blue: 0.93))
                .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        )
    }
}

// MARK: - 分类区块
struct ShopCategorySection: View {
    let category: ShopCategory
    let items: [ShopItem]
    let inventoryQty: (String) -> Int
    let onPurchase: (ShopItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(category.emoji)
                Text(category.displayName)
                    .font(.system(size: 18, weight: .bold))
                Text(category.subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(items, id: \.key) { item in
                        ShopItemCard(
                            item: item,
                            ownedQty: inventoryQty(item.key),
                            onBuy: { onPurchase(item) }
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 4)
            }
        }
    }
}

// MARK: - 商品卡片
struct ShopItemCard: View {
    let item: ShopItem
    let ownedQty: Int
    let onBuy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 图标区
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.purple.opacity(0.08))
                    .frame(width: 80, height: 80)
                Text(iconEmoji)
                    .font(.system(size: 40))
                    .frame(width: 80, height: 80)

                if ownedQty > 0 {
                    Text("×\(ownedQty)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.purple))
                        .offset(x: 4, y: -4)
                }
            }

            Text(item.displayName)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
                .frame(width: 100, alignment: .leading)

            // 效果小字
            effectText

            // 价格 + 购买按钮
            HStack(spacing: 4) {
                Text("🐟")
                Text("\(item.price)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.orange)
            }

            Button(action: onBuy) {
                Text("购买")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.purple))
            }
        }
        .frame(width: 100)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        )
    }

    private var iconEmoji: String {
        switch item.categoryKey {
        case "food": return "🍚"
        case "toy":  return "🧶"
        case "deco": return "🎀"
        default:     return "📦"
        }
    }

    private var effectText: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let sat = item.effects.satiety, sat > 0 {
                Text("饱食度 +\(Int(sat))")
                    .font(.system(size: 11))
                    .foregroundColor(.orange)
            }
            if let int = item.effects.intimacy, int > 0 {
                Text("亲密度 +\(Int(int))")
                    .font(.system(size: 11))
                    .foregroundColor(.pink)
            }
        }
        .frame(height: 28, alignment: .topLeading)
    }
}

// MARK: - 错误横幅
struct ErrorBanner: View {
    let message: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text(message)
                .font(.subheadline)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.orange.opacity(0.1)))
    }
}

// MARK: - 商品分类枚举
enum ShopCategory: String, CaseIterable, Identifiable {
    case food, toy, deco
    var id: String { rawValue }
    var displayName: String {
        switch self { case .food: "猫粮"; case .toy: "玩具"; case .deco: "装饰" }
    }
    var emoji: String {
        switch self { case .food: "🍚"; case .toy: "🧶"; case .deco: "🎀" }
    }
    var subtitle: String {
        switch self {
        case .food: "提升饱食度"
        case .toy:  "提升亲密度"
        case .deco: "纯外观装饰"
        }
    }
}

// MARK: - ViewModel
@MainActor
class ShopViewModel: ObservableObject {
    @Published var items: [ShopItem] = []
    @Published var balance: Int = 0
    @Published var inventory: [InventoryItem] = []
    @Published var isLoading = false
    @Published var loadError: String?
    @Published var showSuccess = false
    @Published var showError = false
    @Published var successMessage = ""
    @Published var errorMessage = ""

    func load() async {
        isLoading = true
        loadError = nil
        do {
            async let itemsResp  = ShopService.getItems()
            async let walletResp = WalletService.getWallet()
            async let invResp    = ShopService.getInventory()
            let (i, w, inv) = try await (itemsResp, walletResp, invResp)
            items     = i.items
            balance   = w.balance
            inventory = inv.inventory
        } catch {
            loadError = (error as? APIClientError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }

    func purchase(_ item: ShopItem) async {
        do {
            _ = try await ShopService.purchase(itemKey: item.key, quantity: 1)
            successMessage = "成功购买「\(item.displayName)」"
            showSuccess = true
            // 刷新余额和库存
            if let w = try? await WalletService.getWallet()     { balance   = w.balance }
            if let v = try? await ShopService.getInventory()    { inventory = v.inventory }
        } catch let e as APIClientError {
            errorMessage = e.errorDescription ?? "购买失败"
            showError = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func inventoryQty(for key: String) -> Int {
        inventory.first(where: { $0.itemKey == key })?.quantity ?? 0
    }
}
