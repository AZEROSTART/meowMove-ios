//
//  CatView.swift
//  小橘的日常 - 主页面（中间 tab）
//
//  包含：饼干进度、连续打卡、六个数据卡片、睡觉的猫、成就徽章
//

import SwiftUI
import Combine

struct CatView: View {
    @StateObject private var viewModel = CatViewModel()
    @State private var showPetInteraction = false
    @State private var showTransactions = false
    #if DEBUG
    @State private var showTestPanel = false
    #endif

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // 顶部标题
                VStack(alignment: .leading, spacing: 8) {
                    Text("今天")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    
                    HStack {
                        Text("小橘的日常")
                            .font(.system(size: 28, weight: .bold))
                        
                        Spacer()
                        
                        // 连续打卡天数
                        HStack(spacing: 6) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("连续 \(viewModel.streakDays) 天")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.orange)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .stroke(Color.orange, lineWidth: 2)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // 六个数据卡片（左3右3）
                HStack(spacing: 16) {
                    // 左侧卡片
                    VStack(spacing: 16) {
                        StatCard(
                            icon: "👟",
                            title: "步数",
                            value: viewModel.steps,
                            unit: "",
                            backgroundColor: Color(red: 0.93, green: 0.93, blue: 0.98)
                        )
                        
                        StatCard(
                            icon: "🔥",
                            title: "卡路里",
                            value: viewModel.calories,
                            unit: " kcal",
                            backgroundColor: Color(red: 0.99, green: 0.95, blue: 0.93)
                        )
                        
                        StatCard(
                            icon: "⚡",
                            title: "配速",
                            value: viewModel.pace,
                            unit: "",
                            backgroundColor: Color(red: 0.93, green: 0.99, blue: 0.95)
                        )
                    }
                    
                    // 右侧卡片
                    VStack(spacing: 16) {
                        StatCard(
                            icon: "❤️",
                            title: "心率",
                            value: viewModel.heartRate,
                            unit: " bpm",
                            backgroundColor: Color(red: 0.99, green: 0.95, blue: 0.95)
                        )
                        
                        StatCard(
                            icon: "⏱️",
                            title: "时长",
                            value: viewModel.duration,
                            unit: "",
                            backgroundColor: Color(red: 0.93, green: 0.97, blue: 0.99)
                        )
                        
                        Button { showTransactions = true } label: {
                            StatCard(
                                icon: "🐟",
                                title: "小鱼干",
                                value: "\(viewModel.todayRewards)",
                                unit: " 枚",
                                backgroundColor: Color(red: 0.99, green: 0.98, blue: 0.93)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                
                // 中央猫咪（动画随健康数据变化）
                CatAnimationView(state: viewModel.animationState)
                    .frame(height: 220)
                    .padding(.vertical, 20)
                    #if DEBUG
                    .onLongPressGesture { showTestPanel = true }
                    #endif

                // 猫咪互动按钮
                HStack(spacing: 16) {
                    // 饱食度指示
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("🍽️")
                            Text("饱食度")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        ProgressView(value: viewModel.petSatiety, total: 100)
                            .tint(viewModel.petSatiety > 50 ? .green : viewModel.petSatiety > 20 ? .orange : .red)
                            .scaleEffect(x: 1, y: 1.5)
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        Task { await viewModel.loadInventory() }
                        showPetInteraction = true
                    } label: {
                        Label("喂猫 / 玩耍", systemImage: "heart.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Capsule().fill(Color.purple))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 4)

                // 今日成就徽章
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("今日成就")
                            .font(.system(size: 20, weight: .bold))
                        
                        Spacer()
                        
                        Button {
                            // 查看全部成就
                        } label: {
                            HStack(spacing: 4) {
                                Text("全部")
                                    .font(.system(size: 14))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(.purple)
                        }
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            AchievementBadge(
                                emoji: "🏃",
                                title: "晨跑达人",
                                isUnlocked: true
                            )
                            
                            AchievementBadge(
                                emoji: "🔥",
                                title: "燃脂王者",
                                isUnlocked: true
                            )
                            
                            AchievementBadge(
                                emoji: "💎",
                                title: "14天连击",
                                isUnlocked: true
                            )
                            
                            AchievementBadge(
                                emoji: "🌙",
                                title: "夜跑者",
                                isUnlocked: false
                            )
                            
                            AchievementBadge(
                                emoji: "⚡",
                                title: "极速冲刺",
                                isUnlocked: false
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.horizontal, -24)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 100) // 为底部 tab bar 不留空间
            }
        }
        .task { await viewModel.loadBackendData() }
        .sheet(isPresented: $showPetInteraction) {
            PetInteractionSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showTransactions) {
            WalletTransactionSheet()
        }
        #if DEBUG
        .sheet(isPresented: $showTestPanel) {
            DebugHealthPanel()
        }
        #endif
    }
}

// MARK: - 猫咪互动面板
struct PetInteractionSheet: View {
    @ObservedObject var viewModel: CatViewModel
    @Environment(\.dismiss) private var dismiss

    private var foods: [InventoryItem] {
        viewModel.inventory.filter { item in
            let sat = item.effects.satiety ?? 0
            return sat > 0
        }
    }
    private var toys: [InventoryItem] {
        viewModel.inventory.filter { item in
            let sat = item.effects.satiety ?? 0
            let int = item.effects.intimacy ?? 0
            return int > 0 && sat == 0
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.inventory.isEmpty {
                    emptyView
                } else {
                    inventoryList
                }
            }
            .navigationTitle("喂猫 / 玩耍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .overlay {
                if viewModel.isInteracting {
                    ZStack {
                        Color.black.opacity(0.25).ignoresSafeArea()
                        ProgressView("互动中…")
                            .padding(24)
                            .background(RoundedRectangle(cornerRadius: 16).fill(.background))
                    }
                }
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Text("🐟")
                .font(.system(size: 64))
            Text("背包里没有道具")
                .font(.headline)
            Text("先用小鱼干去商店购买猫粮或玩具吧")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var inventoryList: some View {
        List {
            if !foods.isEmpty {
                Section("🍚 猫粮（提升饱食度）") {
                    ForEach(foods, id: \.itemKey) { item in
                        itemRow(item, action: "喂食") {
                            Task {
                                await viewModel.feed(itemKey: item.itemKey)
                                if viewModel.interactionError == nil { dismiss() }
                            }
                        }
                    }
                }
            }
            if !toys.isEmpty {
                Section("🧶 玩具（提升亲密度）") {
                    ForEach(toys, id: \.itemKey) { item in
                        itemRow(item, action: "玩耍") {
                            Task {
                                await viewModel.play(itemKey: item.itemKey)
                                if viewModel.interactionError == nil { dismiss() }
                            }
                        }
                    }
                }
            }
            if let err = viewModel.interactionError {
                Section {
                    Text(err)
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            // 猫咪当前状态
            Section("小橘状态") {
                HStack {
                    Text("饱食度")
                    Spacer()
                    Text(String(format: "%.0f / 100", viewModel.petSatiety))
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("等级")
                    Spacer()
                    Text("Lv.\(viewModel.petLevel)")
                        .foregroundColor(.purple)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func itemRow(_ item: InventoryItem, action: String, onTap: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.displayName)
                    .font(.body)
                HStack(spacing: 12) {
                    if let sat = item.effects.satiety, sat > 0 {
                        Text("饱食度 +\(Int(sat))")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    if let int = item.effects.intimacy, int > 0 {
                        Text("亲密度 +\(Int(int))")
                            .font(.caption)
                            .foregroundColor(.pink)
                    }
                }
            }
            Spacer()
            Text("×\(item.quantity)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button(action) {
                onTap()
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .disabled(viewModel.isInteracting)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - DEBUG 测试面板
#if DEBUG
struct DebugHealthPanel: View {
    @Environment(\.dismiss) private var dismiss
    @State private var steps: Double = 8420
    @State private var calories: Double = 342
    @State private var exerciseMins: Double = 38
    @State private var heartRate: Double = 72
    @State private var distanceKm: Double = 4.2

    var body: some View {
        NavigationStack {
            Form {
                Section("写入今日数据") {
                    row("步数", value: $steps, range: 0...30000, format: "%.0f 步")
                    row("消耗卡路里", value: $calories, range: 0...2000, format: "%.0f kcal")
                    row("运动时长", value: $exerciseMins, range: 0...180, format: "%.0f min")
                    row("心率", value: $heartRate, range: 40...200, format: "%.0f bpm")
                    row("步行距离", value: $distanceKm, range: 0...20, format: "%.1f km")
                }

                Section("快速预设") {
                    presetButton("😴 沉睡状态", steps: 0, cal: 0, mins: 0, hr: 60, km: 0)
                    presetButton("🐱 清醒状态", steps: 3000, cal: 120, mins: 0, hr: 72, km: 1.5)
                    presetButton("🏃 兴奋状态", steps: 8000, cal: 350, mins: 40, hr: 135, km: 4.0)
                    presetButton("🎉 庆祝状态", steps: 12000, cal: 520, mins: 60, hr: 120, km: 6.5)
                }

                Section {
                    Button(role: .destructive) {
                        HealthKitManager.shared.clearTodayData()
                        dismiss()
                    } label: {
                        Label("清除今日所有数据", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("🛠 健康数据调试")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("写入") {
                        HealthKitManager.shared.injectTestData(
                            steps: steps, calories: calories,
                            exerciseMinutes: exerciseMins,
                            heartRate: heartRate, distanceKm: distanceKm
                        )
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }

    private func row(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label).font(.subheadline)
                Spacer()
                Text(String(format: format, value.wrappedValue))
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            Slider(value: value, in: range)
                .tint(.purple)
        }
        .padding(.vertical, 4)
    }

    private func presetButton(_ label: String, steps: Double, cal: Double, mins: Double, hr: Double, km: Double) -> some View {
        Button(label) {
            self.steps = steps; self.calories = cal
            self.exerciseMins = mins; self.heartRate = hr
            self.distanceKm = km
        }
        .foregroundColor(.primary)
    }
}
#endif

// MARK: - 数据卡片
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let backgroundColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(icon)
                .font(.system(size: 28))
            
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(.gray)
            
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                Text(unit)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(backgroundColor)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        )
    }
}

// MARK: - 动画状态
enum CatAnimationState: Equatable {
    case sleeping       // 无数据，沉睡
    case awake          // 有步数，清醒
    case excited        // 心率 > 100 或正在运动
    case celebrating    // 完成饼干目标
}

// MARK: - 猫咪动画容器
struct CatAnimationView: View {
    let state: CatAnimationState

    @State private var zzzOpacity1 = 0.0
    @State private var zzzOpacity2 = 0.0
    @State private var zzzOpacity3 = 0.0
    @State private var zzzOffset1: CGFloat = 0
    @State private var zzzOffset2: CGFloat = 0
    @State private var zzzOffset3: CGFloat = 0
    @State private var zzzRunning = false
    @State private var isBreathing = false
    @State private var particlesAreFloating = false

    private var accentColor: Color {
        switch state {
        case .sleeping: return .indigo
        case .awake: return .orange
        case .excited: return .purple
        case .celebrating: return .pink
        }
    }

    private var stateLabelText: String {
        switch state {
        case .sleeping:     return "😴 沉睡中"
        case .awake:        return "🐱 醒着呢"
        case .excited:      return "🏃 超级兴奋！"
        case .celebrating:  return "🎉 目标达成！"
        }
    }

    private var stateLabelColor: Color {
        switch state {
        case .sleeping:     return .gray
        case .awake:        return .orange
        case .excited:      return .purple
        case .celebrating:  return .pink
        }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // 柔和的舞台光。
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accentColor.opacity(0.16), Color.white.opacity(0.01)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(accentColor.opacity(0.15))
                .frame(width: 150, height: 150)
                .blur(radius: 16)
                .scaleEffect(isBreathing ? 1.12 : 0.92)
                .offset(y: 18)

            SwiftUICatView(state: state)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if state == .excited || state == .celebrating {
                CatCelebrationParticles(color: accentColor, isFloating: particlesAreFloating)
                    .allowsHitTesting(false)
            }

            // 状态标签（左上角）
            Text(stateLabelText)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(stateLabelColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(stateLabelColor.opacity(0.12)))
                .padding(.leading, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(.easeInOut(duration: 0.4), value: state)

            // Zzz（仅睡觉时显示）
            if state == .sleeping {
                VStack(spacing: 4) {
                    Text("Z")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.6))
                        .opacity(zzzOpacity1)
                        .offset(y: zzzOffset1)
                    Text("z")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.5))
                        .opacity(zzzOpacity2)
                        .offset(y: zzzOffset2)
                    Text("z")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.4))
                        .opacity(zzzOpacity3)
                        .offset(y: zzzOffset3)
                }
                .padding(.trailing, 32)
                .padding(.top, 16)
                .transition(.opacity)
            }
        }
        .onAppear {
            startZzz()
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                particlesAreFloating = true
            }
        }
        .onChange(of: state) { _, newState in
            if newState != .sleeping {
                zzzRunning = false
                withAnimation { zzzOpacity1 = 0; zzzOpacity2 = 0; zzzOpacity3 = 0 }
            } else {
                startZzz()
            }
        }
    }

    private func startZzz() {
        guard !zzzRunning else { return }
        zzzRunning = true
        loopZzz()
    }

    private func loopZzz() {
        guard zzzRunning else { return }
        zzzOpacity1 = 0; zzzOffset1 = 0
        zzzOpacity2 = 0; zzzOffset2 = 0
        zzzOpacity3 = 0; zzzOffset3 = 0
        withAnimation(.easeOut(duration: 1.8)) { zzzOpacity1 = 1; zzzOffset1 = -24 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            guard zzzRunning else { return }
            withAnimation(.easeOut(duration: 1.6)) { zzzOpacity2 = 1; zzzOffset2 = -18 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            guard zzzRunning else { return }
            withAnimation(.easeOut(duration: 1.4)) { zzzOpacity3 = 1; zzzOffset3 = -12 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            guard zzzRunning else { return }
            withAnimation(.easeIn(duration: 0.4)) { zzzOpacity1 = 0; zzzOpacity2 = 0; zzzOpacity3 = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { loopZzz() }
        }
    }
}

// MARK: - 纯 SwiftUI 小猫
// 使用基础形状绘制，所有动作均由 SwiftUI 的状态动画驱动，不依赖 USDZ 或 RealityKit。
private struct SwiftUICatView: View {
    let state: CatAnimationState

    @State private var isMoving = false
    @State private var eyesClosed = false

    private let orange = Color(red: 0.95, green: 0.55, blue: 0.22)
    private let apricot = Color(red: 1.00, green: 0.73, blue: 0.39)
    private let cream = Color(red: 1.00, green: 0.91, blue: 0.75)
    private let ink = Color(red: 0.22, green: 0.13, blue: 0.12)

    private var isSleeping: Bool { state == .sleeping }
    private var bounce: CGFloat { state == .celebrating ? (isMoving ? -24 : 4) : state == .excited ? (isMoving ? -12 : 3) : (isMoving ? -3 : 3) }
    private var tailRotation: Double { state == .excited || state == .celebrating ? (isMoving ? -30 : 28) : (isMoving ? -13 : 14) }
    private var eyeHeight: CGFloat { isSleeping || eyesClosed ? 2 : 15 }

    var body: some View {
        ZStack {
            // 柔软的地面阴影，令猫咪有被托住的感觉。
            Ellipse()
                .fill(orange.opacity(0.16))
                .frame(width: 176, height: 28)
                .blur(radius: 2)
                .offset(y: 75)
                .scaleEffect(state == .celebrating && isMoving ? 0.72 : 1)

            // 带有浅色尾尖的蓬松尾巴。
            ZStack(alignment: .trailing) {
                Capsule().fill(LinearGradient(colors: [orange, apricot], startPoint: .leading, endPoint: .trailing))
                Capsule().fill(cream).frame(width: 27, height: 29)
            }
            .frame(width: 96, height: 31)
            .rotationEffect(.degrees(tailRotation), anchor: .leading)
            .offset(x: 76, y: 28)

            ZStack {
                // 圆润身体、肚皮与橘色花纹。
                Ellipse()
                    .fill(LinearGradient(colors: [apricot, orange], startPoint: .top, endPoint: .bottom))
                    .frame(width: 158, height: 118)
                    .shadow(color: orange.opacity(0.22), radius: 10, y: 7)

                Ellipse()
                    .fill(cream)
                    .frame(width: 78, height: 66)
                    .offset(x: -6, y: 21)

                HStack(spacing: 40) {
                    paw.rotationEffect(.degrees(-5))
                    paw.rotationEffect(.degrees(5))
                }
                .offset(y: 55)

                VStack(spacing: 8) {
                    stripe
                    stripe.frame(width: 42)
                    stripe.frame(width: 29)
                }
                .rotationEffect(.degrees(-28))
                .offset(x: 52, y: 0)

                // 头部采用更大的比例和无描边层次，避免生硬的图标感。
                ZStack {
                    CatEar()
                        .fill(apricot)
                        .frame(width: 53, height: 52)
                        .offset(x: -44, y: -47)
                    CatEar()
                        .fill(apricot)
                        .frame(width: 53, height: 52)
                        .scaleEffect(x: -1, y: 1)
                        .offset(x: 44, y: -47)

                    CatEar().fill(Color(red: 0.96, green: 0.55, blue: 0.48)).frame(width: 25, height: 26).offset(x: -44, y: -39)
                    CatEar().fill(Color(red: 0.96, green: 0.55, blue: 0.48)).frame(width: 25, height: 26).scaleEffect(x: -1, y: 1).offset(x: 44, y: -39)

                    Circle()
                        .fill(LinearGradient(colors: [apricot, orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 120, height: 108)

                    HStack(spacing: 28) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(ink).frame(width: 12, height: eyeHeight)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(ink).frame(width: 12, height: eyeHeight)
                    }
                    .offset(y: -5)

                    HStack(spacing: 26) {
                        Circle().fill(Color(red: 0.97, green: 0.45, blue: 0.40).opacity(0.36)).frame(width: 18, height: 10)
                        Circle().fill(Color(red: 0.97, green: 0.45, blue: 0.40).opacity(0.36)).frame(width: 18, height: 10)
                    }.offset(y: 17)

                    Circle().fill(Color(red: 0.92, green: 0.36, blue: 0.43)).frame(width: 11, height: 8).offset(y: 14)
                    Capsule().fill(ink).frame(width: 2, height: 9).offset(y: 22)

                    HStack(spacing: 0) {
                        whiskers.flipIfNeeded(true)
                        whiskers
                    }
                    .offset(y: 19)

                    HStack(spacing: 5) { stripe.frame(width: 18); stripe.frame(width: 18); stripe.frame(width: 18) }
                        .offset(y: -43)
                }
                .offset(x: -17, y: -53)
            }
            .offset(y: bounce)
            .rotationEffect(.degrees(isSleeping ? -9 : 0))
            .scaleEffect(state == .excited && isMoving ? 1.035 : 1)
        }
        .onAppear {
            withAnimation(animation) { isMoving = true }
            startBlinkLoop()
        }
        .onChange(of: state) { _, _ in
            isMoving = false
            withAnimation(animation) { isMoving = true }
        }
    }

    private var paw: some View {
        RoundedRectangle(cornerRadius: 15)
            .fill(apricot)
            .frame(width: 43, height: 30)
            .overlay(Circle().fill(orange.opacity(0.32)).frame(width: 10, height: 7).offset(y: 4))
    }

    private var whiskers: some View {
        VStack(spacing: 6) {
            Capsule().frame(width: 31, height: 1).rotationEffect(.degrees(-9))
            Capsule().frame(width: 31, height: 1)
            Capsule().frame(width: 31, height: 1).rotationEffect(.degrees(9))
        }
        .foregroundColor(ink.opacity(0.65))
        .offset(x: 42)
    }

    private var stripe: some View {
        Capsule().fill(Color(red: 0.80, green: 0.35, blue: 0.13).opacity(0.52)).frame(width: 54, height: 6)
    }

    private var animation: Animation {
        switch state {
        case .sleeping: return .easeInOut(duration: 1.8).repeatForever(autoreverses: true)
        case .awake: return .easeInOut(duration: 1.1).repeatForever(autoreverses: true)
        case .excited: return .spring(response: 0.38, dampingFraction: 0.45).repeatForever(autoreverses: true)
        case .celebrating: return .spring(response: 0.48, dampingFraction: 0.48).repeatForever(autoreverses: true)
        }
    }

    private func startBlinkLoop() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            withAnimation(.easeInOut(duration: 0.12)) { eyesClosed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                withAnimation(.easeInOut(duration: 0.14)) { eyesClosed = false }
                startBlinkLoop()
            }
        }
    }
}

private struct CatEar: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private extension View {
    @ViewBuilder
    func flipIfNeeded(_ isFlipped: Bool) -> some View {
        if isFlipped {
            scaleEffect(x: -1, y: 1)
        } else {
            self
        }
    }
}

// MARK: - 活力粒子
private struct CatCelebrationParticles: View {
    let color: Color
    let isFloating: Bool

    var body: some View {
        GeometryReader { proxy in
            Group {
                particle("heart.fill", x: 0.18, y: 0.60, delay: 0.0, size: 16)
                particle("sparkles", x: 0.78, y: 0.42, delay: 0.2, size: 19)
                particle("heart.fill", x: 0.72, y: 0.78, delay: 0.35, size: 13)
                particle("star.fill", x: 0.30, y: 0.30, delay: 0.15, size: 11)
            }
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }

    private func particle(_ symbol: String, x: CGFloat, y: CGFloat, delay: Double, size: CGFloat) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(color)
            .opacity(isFloating ? 0.95 : 0.25)
            .scaleEffect(isFloating ? 1.08 : 0.75)
            .offset(x: (x - 0.5) * 220, y: (y - 0.5) * 180 + (isFloating ? -9 : 9))
            .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true).delay(delay), value: isFloating)
    }
}

// MARK: - 成就徽章
struct AchievementBadge: View {
    let emoji: String
    let title: String
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(isUnlocked ? Color.orange : Color.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Text(emoji)
                    .font(.system(size: 36))
                    .opacity(isUnlocked ? 1 : 0.3)
            }
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(isUnlocked ? .primary : .gray)
        }
    }
}

// MARK: - ViewModel
class CatViewModel: ObservableObject {
    private let hk = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()

    @Published var streakDays = 0

    @Published var steps = "--"
    @Published var calories = "--"
    @Published var pace = "--'--\""
    @Published var heartRate = "--"
    @Published var duration = "--"
    @Published var todayRewards = 0      // 小鱼干余额（来自后端 wallet）
    @Published var petLevel = 1
    @Published var petSatiety: Double = 0

    init() {
        hk.$todaySteps
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.steps = v > 0 ? Self.format(v) : "--" }
            .store(in: &cancellables)

        hk.$todayCalories
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.calories = v > 0 ? "\(v)" : "--" }
            .store(in: &cancellables)

        hk.$todayHeartRate
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.heartRate = v > 0 ? "\(v)" : "--" }
            .store(in: &cancellables)

        hk.$todayExerciseMinutes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.duration = v > 0 ? "\(v) min" : "--" }
            .store(in: &cancellables)

        hk.$todayPace
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.pace = v }
            .store(in: &cancellables)

        // 监听多个字段变化，重新计算 animationState
        hk.$todaySteps
            .combineLatest(hk.$todayHeartRate, hk.$todayExerciseMinutes)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _, _ in self?.updateAnimationState() }
            .store(in: &cancellables)

        // HealthKit 数据稳定后上报后端（2s debounce，避免多次触发）
        hk.$todaySteps
            .combineLatest(hk.$todayExerciseMinutes)
            .debounce(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink { steps, mins in
                guard steps > 0 || mins > 0 else { return }
                Task { await HealthKitManager.shared.syncTodayToBackend() }
            }
            .store(in: &cancellables)

    }

    func loadBackendData() async {
        if let streak = try? await ProgressService.getStreak() { streakDays = streak.current }
        if let wallet = try? await WalletService.getWallet()   { todayRewards = wallet.balance }
        if let pet    = try? await PetService.getPet()         { petLevel = pet.level; petSatiety = pet.satiety }
        await loadInventory()
    }

    private func updateAnimationState() {
        if hk.todayHeartRate > 100 || hk.todayExerciseMinutes > 0 {
            animationState = .excited
        } else if hk.todaySteps > 0 {
            animationState = .awake
        } else {
            animationState = .sleeping
        }
    }

    @Published var animationState: CatAnimationState = .sleeping

    // 库存与互动
    @Published var inventory: [InventoryItem] = []
    @Published var isInteracting = false
    @Published var interactionError: String?

    func loadInventory() async {
        if let resp = try? await ShopService.getInventory() {
            await MainActor.run { inventory = resp.inventory }
        }
    }

    func feed(itemKey: String) async {
        await interact(itemKey: itemKey, action: .feed)
    }

    func play(itemKey: String) async {
        await interact(itemKey: itemKey, action: .play)
    }

    private enum InteractAction { case feed, play }

    private func interact(itemKey: String, action: InteractAction) async {
        await MainActor.run { isInteracting = true; interactionError = nil }
        defer { Task { @MainActor in isInteracting = false } }
        do {
            let pet: APIPet = try await (action == .feed
                ? PetService.feed(itemKey: itemKey)
                : PetService.play(itemKey: itemKey))
            await MainActor.run {
                petLevel   = pet.level
                petSatiety = pet.satiety
            }
        } catch let e as APIClientError {
            await MainActor.run { interactionError = e.errorDescription }
        } catch {
            await MainActor.run { interactionError = error.localizedDescription }
        }
        // 刷新库存和钱包
        await loadInventory()
        if let wallet = try? await WalletService.getWallet() {
            await MainActor.run { todayRewards = wallet.balance }
        }
    }

    private static func format(_ n: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

// MARK: - 小鱼干流水面板
struct WalletTransactionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var transactions: [Transaction] = []
    @State private var balance: Int = 0
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("加载中…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if transactions.isEmpty {
                    VStack(spacing: 16) {
                        Text("🐟")
                            .font(.system(size: 64))
                        Text("还没有收支记录")
                            .font(.headline)
                        Text("完成运动后会自动获得小鱼干")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        Section {
                            HStack {
                                Text("当前余额")
                                    .font(.headline)
                                Spacer()
                                HStack(spacing: 4) {
                                    Text("🐟")
                                    Text("\(balance)")
                                        .font(.headline)
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        Section("收支明细") {
                            ForEach(transactions, id: \.id) { tx in
                                TransactionRow(tx: tx)
                            }
                        }
                    }
                }
            }
            .navigationTitle("小鱼干流水")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .task { await loadData() }
    }

    private func loadData() async {
        if let w = try? await WalletService.getWallet() { balance = w.balance }
        if let t = try? await WalletService.getTransactions(limit: 50) { transactions = t.transactions }
        isLoading = false
    }
}

private struct TransactionRow: View {
    let tx: Transaction

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(reasonText)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(tx.createdAt.prefix(10))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text((tx.amount > 0 ? "+" : "") + "\(tx.amount)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(tx.amount > 0 ? .green : .red)
        }
        .padding(.vertical, 2)
    }

    private var reasonText: String {
        switch tx.reason {
        case "activity_reward":    return "🏃 运动奖励"
        case "daily_goal_bonus":   return "🎯 每日目标达成"
        default:
            if tx.reason.hasPrefix("purchase_") {
                return "🛍️ 购买道具"
            }
            return tx.reason
        }
    }
}

#Preview {
    CatView()
}
