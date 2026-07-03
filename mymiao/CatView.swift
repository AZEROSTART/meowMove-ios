//
//  CatView.swift
//  小橘的日常 - 主页面（中间 tab）
//
//  包含：饼干进度、连续打卡、六个数据卡片、睡觉的猫、成就徽章
//

import SwiftUI
import SceneKit
import Combine

struct CatView: View {
    @StateObject private var viewModel = CatViewModel()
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
                
                // 猫咪饼干进度条
                CookieProgressView(
                    current: viewModel.cookiesEarned,
                    total: viewModel.cookiesGoal
                )
                .padding(.horizontal, 24)
                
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
                        
                        StatCard(
                            icon: "🐟",
                            title: "小鱼干",
                            value: "\(viewModel.todayRewards)",
                            unit: " 枚",
                            backgroundColor: Color(red: 0.99, green: 0.98, blue: 0.93)
                        )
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
                .padding(.bottom, 100) // 为底部 tab bar 留空间
            }
        }
        #if DEBUG
        .sheet(isPresented: $showTestPanel) {
            DebugHealthPanel()
        }
        #endif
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

// MARK: - 饼干进度视图
struct CookieProgressView: View {
    let current: Int
    let total: Int
    
    var progress: Double {
        Double(current) / Double(total)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("猫咪饼干")
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
                
                Text("\(current) / \(total) 今日")
                    .font(.system(size: 14))
                    .foregroundColor(.orange)
            }
            
            // 饼干圆圈显示
            HStack(spacing: 12) {
                ForEach(0..<total, id: \.self) { index in
                    ZStack {
                        Circle()
                            .fill(index < current ? Color.orange : Color.gray.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Text("🍪")
                            .font(.system(size: 24))
                            .opacity(index < current ? 1 : 0.3)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.99, green: 0.98, blue: 0.93))
                .shadow(color: .black.opacity(0.05), radius: 10)
        )
    }
}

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
            Cat3DSceneView(state: state)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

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
        .onAppear { startZzz() }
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

// MARK: - SceneKit 3D 猫咪视图
struct Cat3DSceneView: UIViewRepresentable {
    let state: CatAnimationState

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.autoenablesDefaultLighting = false
        scnView.allowsCameraControl = true
        scnView.antialiasingMode = .multisampling4X
        scnView.scene = context.coordinator.buildScene()
        context.coordinator.applyState(state)
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.applyState(state)
    }

    // MARK: Coordinator（持有节点引用，切换动画）
    class Coordinator {
        var catGroup: SCNNode?
        var headNode: SCNNode?
        var earLNode: SCNNode?
        var earRNode: SCNNode?
        var tailRootNode: SCNNode?   // 尾巴根节点（整体摆动）

        private var currentState: CatAnimationState?

        func applyState(_ state: CatAnimationState) {
            guard state != currentState else { return }
            currentState = state

            guard let catGroup, let headNode, let earLNode, let earRNode, let tailRootNode else { return }

            // 停止所有节点上除基础外的动作
            [catGroup, headNode, earLNode, earRNode, tailRootNode].forEach {
                $0.removeAllActions()
            }

            switch state {
            case .sleeping:
                applySleeping(catGroup: catGroup, tail: tailRootNode)

            case .awake:
                applyAwake(catGroup: catGroup, head: headNode, earL: earLNode, earR: earRNode, tail: tailRootNode)

            case .excited:
                applyExcited(catGroup: catGroup, head: headNode, earL: earLNode, earR: earRNode, tail: tailRootNode)

            case .celebrating:
                applyCelebrating(catGroup: catGroup, head: headNode, earL: earLNode, earR: earRNode, tail: tailRootNode)
            }
        }

        // 😴 沉睡：慢呼吸 + 慢旋转
        private func applySleeping(catGroup: SCNNode, tail: SCNNode) {
            let breathIn  = ease(SCNAction.scale(to: 1.04, duration: 2.0))
            let breathOut = ease(SCNAction.scale(to: 0.97, duration: 2.0))
            catGroup.runAction(.repeatForever(.sequence([breathIn, breathOut])), forKey: "breathe")

            let rotate = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 14)
            catGroup.runAction(.repeatForever(rotate), forKey: "rotate")
        }

        // 🐱 清醒：正常呼吸 + 耳朵抖动 + 尾巴慢摆
        private func applyAwake(catGroup: SCNNode, head: SCNNode, earL: SCNNode, earR: SCNNode, tail: SCNNode) {
            // 呼吸略快
            let breathIn  = ease(SCNAction.scale(to: 1.03, duration: 1.4))
            let breathOut = ease(SCNAction.scale(to: 0.98, duration: 1.4))
            catGroup.runAction(.repeatForever(.sequence([breathIn, breathOut])), forKey: "breathe")

            let rotate = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 10)
            catGroup.runAction(.repeatForever(rotate), forKey: "rotate")

            // 耳朵周期性小抖动
            earTwitch(earL, direction: 1)
            earTwitch(earR, direction: -1)

            // 尾巴慢摆（绕 z 轴）
            tailWag(tail, angle: 0.15, duration: 1.2)
        }

        // 🏃 兴奋：快速呼吸 + 头上下点动 + 尾巴快摆 + 耳朵大幅抖动
        private func applyExcited(catGroup: SCNNode, head: SCNNode, earL: SCNNode, earR: SCNNode, tail: SCNNode) {
            let breathIn  = ease(SCNAction.scale(to: 1.06, duration: 0.7))
            let breathOut = ease(SCNAction.scale(to: 0.96, duration: 0.7))
            catGroup.runAction(.repeatForever(.sequence([breathIn, breathOut])), forKey: "breathe")

            let rotate = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 6)
            catGroup.runAction(.repeatForever(rotate), forKey: "rotate")

            // 头上下点
            let bobUp   = ease(SCNAction.moveBy(x: 0, y: 0.04, z: 0, duration: 0.35))
            let bobDown = ease(SCNAction.moveBy(x: 0, y: -0.04, z: 0, duration: 0.35))
            head.runAction(.repeatForever(.sequence([bobUp, bobDown])), forKey: "bob")

            // 耳朵大幅抖动
            earTwitch(earL, direction: 1, angle: 0.25, period: 0.6)
            earTwitch(earR, direction: -1, angle: 0.25, period: 0.6)

            // 尾巴快摆
            tailWag(tail, angle: 0.30, duration: 0.5)
        }

        // 🎉 庆祝：跳跃 + 超快旋转 + 耳朵大幅抖 + 尾巴疯摆
        private func applyCelebrating(catGroup: SCNNode, head: SCNNode, earL: SCNNode, earR: SCNNode, tail: SCNNode) {
            // 跳跃
            let jumpUp   = ease(SCNAction.moveBy(x: 0, y: 0.18, z: 0, duration: 0.3))
            let jumpDown = ease(SCNAction.moveBy(x: 0, y: -0.18, z: 0, duration: 0.3))
            let pause    = SCNAction.wait(duration: 0.4)
            catGroup.runAction(.repeatForever(.sequence([jumpUp, jumpDown, pause])), forKey: "jump")

            // 快速旋转
            let rotate = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 2.5)
            catGroup.runAction(.repeatForever(rotate), forKey: "rotate")

            // 耳朵疯抖
            earTwitch(earL, direction: 1, angle: 0.35, period: 0.4)
            earTwitch(earR, direction: -1, angle: 0.35, period: 0.4)

            // 尾巴疯摆
            tailWag(tail, angle: 0.45, duration: 0.3)
        }

        // 耳朵抖动 helper
        private func earTwitch(_ node: SCNNode, direction: Float, angle: Float = 0.15, period: Double = 1.2) {
            let tilt  = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(angle * direction), duration: period * 0.3)
            let back  = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(-angle * direction), duration: period * 0.3)
            let wait  = SCNAction.wait(duration: period * 0.4)
            node.runAction(.repeatForever(.sequence([tilt, back, wait])), forKey: "twitch")
        }

        // 尾巴摆动 helper
        private func tailWag(_ node: SCNNode, angle: Float, duration: Double) {
            let wagA = ease(SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(angle), duration: duration))
            let wagB = ease(SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(-angle * 2), duration: duration))
            let wagC = ease(SCNAction.rotateBy(x: 0, y: 0, z: CGFloat(angle), duration: duration))
            node.runAction(.repeatForever(.sequence([wagA, wagB, wagC])), forKey: "wag")
        }

        private func ease(_ action: SCNAction) -> SCNAction {
            action.timingMode = .easeInEaseOut
            return action
        }

        // MARK: - 建场景
        func buildScene() -> SCNScene {
            let scene = SCNScene()
            let root = scene.rootNode

            let furMaterial = mat(UIColor(red: 0.95, green: 0.60, blue: 0.25, alpha: 1))
            let noseMaterial = mat(UIColor(red: 0.9, green: 0.45, blue: 0.55, alpha: 1))

            // 身体
            let bodyGeo = SCNSphere(radius: 0.38)
            bodyGeo.firstMaterial = furMaterial
            let body = SCNNode(geometry: bodyGeo)
            body.scale = SCNVector3(1.45, 0.9, 1.0)
            body.position = SCNVector3(0, -0.05, 0)

            // 头
            let headGeo = SCNSphere(radius: 0.28)
            headGeo.firstMaterial = furMaterial
            let head = SCNNode(geometry: headGeo)
            head.position = SCNVector3(0.52, 0.18, 0)
            headNode = head

            // 耳朵左
            let earL = pyramid(width: 0.13, height: 0.16, material: furMaterial)
            earL.position = SCNVector3(0.56, 0.44, 0.10)
            earL.eulerAngles = SCNVector3(0, 0, Float.pi * 0.08)
            earLNode = earL
            let earLInner = pyramid(width: 0.07, height: 0.10, material: noseMaterial)
            earLInner.position = SCNVector3(0, 0, 0.001)

            // 耳朵右
            let earR = pyramid(width: 0.13, height: 0.16, material: furMaterial)
            earR.position = SCNVector3(0.56, 0.44, -0.10)
            earR.eulerAngles = SCNVector3(0, 0, -Float.pi * 0.08)
            earRNode = earR
            let earRInner = pyramid(width: 0.07, height: 0.10, material: noseMaterial)
            earRInner.position = SCNVector3(0, 0, -0.001)

            // 眼睛（扁球 = 闭眼）
            let eyeGeo = SCNSphere(radius: 0.045)
            eyeGeo.firstMaterial = mat(UIColor(white: 0.1, alpha: 1))
            let eyeL = SCNNode(geometry: eyeGeo)
            eyeL.position = SCNVector3(0.78, 0.22, 0.11)
            eyeL.scale = SCNVector3(1, 0.35, 1)
            let eyeR = SCNNode(geometry: eyeGeo.copy() as! SCNSphere)
            eyeR.position = SCNVector3(0.78, 0.22, -0.11)
            eyeR.scale = SCNVector3(1, 0.35, 1)

            // 鼻子
            let noseGeo = SCNSphere(radius: 0.028)
            noseGeo.firstMaterial = noseMaterial
            let nose = SCNNode(geometry: noseGeo)
            nose.position = SCNVector3(0.82, 0.15, 0)

            // 尾巴根节点（用于整体摆动）
            let tailRoot = SCNNode()
            tailRoot.position = SCNVector3(-0.35, -0.25, 0)
            tailRootNode = tailRoot

            let tailDefs: [(SCNVector3, SCNVector3, Float)] = [
                (SCNVector3(0, 0, 0),          SCNVector3(0, 0, Float.pi * 0.35), 0.10),
                (SCNVector3(-0.17, 0.17, 0),   SCNVector3(0, 0, Float.pi * 0.55), 0.09),
                (SCNVector3(-0.23, 0.39, 0),   SCNVector3(0, 0, Float.pi * 0.70), 0.08),
                (SCNVector3(-0.15, 0.57, 0),   SCNVector3(0, 0, Float.pi * 0.85), 0.07),
            ]
            for (pos, rot, r) in tailDefs {
                let geo = SCNCylinder(radius: CGFloat(r), height: 0.20)
                geo.firstMaterial = furMaterial
                let seg = SCNNode(geometry: geo)
                seg.position = pos
                seg.eulerAngles = rot
                tailRoot.addChildNode(seg)
            }
            let tipGeo = SCNSphere(radius: 0.09)
            tipGeo.firstMaterial = mat(UIColor(white: 0.98, alpha: 1))
            let tip = SCNNode(geometry: tipGeo)
            tip.position = SCNVector3(-0.09, 0.69, 0)
            tailRoot.addChildNode(tip)

            // 前爪
            let pawGeo = SCNSphere(radius: 0.10)
            pawGeo.firstMaterial = furMaterial
            let pawL = SCNNode(geometry: pawGeo)
            pawL.position = SCNVector3(0.50, -0.35, 0.18)
            pawL.scale = SCNVector3(1.3, 0.6, 1)
            let pawR = pawL.clone()
            pawR.position = SCNVector3(0.50, -0.35, -0.18)

            // 组装 catGroup
            let group = SCNNode()
            group.eulerAngles = SCNVector3(-0.15, -0.3, 0.12)
            [body, head, earL, earLInner, earR, earRInner,
             eyeL, eyeR, nose, tailRoot, pawL, pawR].forEach { group.addChildNode($0) }
            root.addChildNode(group)
            catGroup = group

            // 灯光
            let mainLight = SCNLight()
            mainLight.type = .directional; mainLight.intensity = 1200
            mainLight.castsShadow = true
            let lightNode = SCNNode(); lightNode.light = mainLight
            lightNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 6, 0)
            root.addChildNode(lightNode)

            let fillLight = SCNLight()
            fillLight.type = .omni; fillLight.intensity = 400
            fillLight.color = UIColor(red: 0.9, green: 0.85, blue: 1.0, alpha: 1)
            let fillNode = SCNNode(); fillNode.light = fillLight
            fillNode.position = SCNVector3(-2, 1, 2)
            root.addChildNode(fillNode)

            let ambient = SCNLight()
            ambient.type = .ambient; ambient.intensity = 200
            let ambientNode = SCNNode(); ambientNode.light = ambient
            root.addChildNode(ambientNode)

            // 相机
            let camera = SCNCamera(); camera.fieldOfView = 45
            let camNode = SCNNode(); camNode.camera = camera
            camNode.position = SCNVector3(0, 0, 2.8)
            root.addChildNode(camNode)

            return scene
        }

        private func mat(_ color: UIColor) -> SCNMaterial {
            let m = SCNMaterial()
            m.diffuse.contents = color
            m.roughness.contents = 0.8
            m.lightingModel = .physicallyBased
            return m
        }

        private func pyramid(width: CGFloat, height: CGFloat, material: SCNMaterial) -> SCNNode {
            let geo = SCNPyramid(width: width, height: height, length: width * 0.6)
            geo.firstMaterial = material
            return SCNNode(geometry: geo)
        }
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

    // 每日饼干目标：每 100 kcal 得 1 块，上限 5 块
    @Published var cookiesEarned = 0
    @Published var cookiesGoal = 5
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
            .sink { [weak self] v in
                guard let self else { return }
                self.calories = v > 0 ? "\(v)" : "--"
                let cookies = min(v / 100, 5)
                self.cookiesEarned = cookies
            }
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

        $cookiesEarned
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateAnimationState() }
            .store(in: &cancellables)

        // 拉取后端数据
        Task { await loadBackendData() }
    }

    func loadBackendData() async {
        if let streak = try? await ProgressService.getStreak() { streakDays = streak.current }
        if let wallet = try? await WalletService.getWallet()   { todayRewards = wallet.balance }
        if let pet    = try? await PetService.getPet()         { petLevel = pet.level; petSatiety = pet.satiety }
        await hk.syncTodayToBackend()
    }

    private func updateAnimationState() {
        if cookiesEarned >= cookiesGoal && cookiesGoal > 0 {
            animationState = .celebrating
        } else if hk.todayHeartRate > 100 || hk.todayExerciseMinutes > 0 {
            animationState = .excited
        } else if hk.todaySteps > 0 {
            animationState = .awake
        } else {
            animationState = .sleeping
        }
    }

    @Published var animationState: CatAnimationState = .sleeping

    private static func format(_ n: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

#Preview {
    CatView()
}
