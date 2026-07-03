//
//  HomeView.swift
//  家 tab - 本周进度环形图、4项数据统计、每日贴士
//

import SwiftUI
import Combine

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject private var authManager: AuthManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                // 顶部问候
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("欢迎回来")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)

                        Text("你好，\(authManager.currentUser?.displayName ?? "喵主人") 👋")
                            .font(.system(size: 32, weight: .bold))
                    }
                    Spacer()
                    Button {
                        authManager.logout()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                            .padding(10)
                            .background(Circle().fill(Color.white.opacity(0.8)))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // 本周运动进度卡片
                WeeklyProgressCard(
                    percentage: viewModel.weeklyProgress,
                    remaining: viewModel.remainingKm
                )
                .padding(.horizontal, 24)
                
                // 4项数据统计（2x2 网格）
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ],
                    spacing: 16
                ) {
                    HomeStatCard(
                        icon: "👟",
                        value: viewModel.weeklySteps,
                        label: "本周步数",
                        backgroundColor: Color(red: 0.93, green: 0.93, blue: 0.98)
                    )
                    
                    HomeStatCard(
                        icon: "🔥",
                        value: viewModel.caloriesBurned,
                        label: "消耗卡路里",
                        backgroundColor: Color(red: 0.99, green: 0.95, blue: 0.93)
                    )
                    
                    HomeStatCard(
                        icon: "🏃",
                        value: viewModel.exerciseTime,
                        label: "运动时长",
                        backgroundColor: Color(red: 0.93, green: 0.99, blue: 0.95)
                    )
                    
                    HomeStatCard(
                        icon: "🍪",
                        value: viewModel.cookiesEarned,
                        label: "赚取饼干",
                        backgroundColor: Color(red: 0.99, green: 0.98, blue: 0.93)
                    )
                }
                .padding(.horizontal, 24)
                
                // 每日贴士
                DailyTipCard(tip: viewModel.dailyTip)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100) // 为底部 tab bar 留空间
            }
        }
    }
}

// MARK: - 本周进度卡片
struct WeeklyProgressCard: View {
    let percentage: Int
    let remaining: String
    
    var body: some View {
        ZStack(alignment: .leading) {
            // 背景渐变
            LinearGradient(
                colors: [
                    Color.purple,
                    Color.purple.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            HStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("本周运动进度")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("\(percentage)%")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("距周目标还差 \(remaining) km")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                // 环形进度图
                CircularProgressView(
                    progress: Double(percentage) / 100.0,
                    lineWidth: 12,
                    backgroundColor: .white.opacity(0.3),
                    foregroundColor: Color(red: 0.7, green: 0.95, blue: 0.4)
                )
                .frame(width: 100, height: 100)
            }
            .padding(28)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .purple.opacity(0.3), radius: 15, y: 8)
    }
}

// MARK: - 环形进度视图
struct CircularProgressView: View {
    let progress: Double
    let lineWidth: CGFloat
    let backgroundColor: Color
    let foregroundColor: Color
    
    var body: some View {
        ZStack {
            // 背景圆环
            Circle()
                .stroke(backgroundColor, lineWidth: lineWidth)
            
            // 进度圆环
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    foregroundColor,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 1), value: progress)
            
            // 中间百分比文字
            Text("\(Int(progress * 100))%")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - 首页数据卡片
struct HomeStatCard: View {
    let icon: String
    let value: String
    let label: String
    let backgroundColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(icon)
                .font(.system(size: 32))
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
            
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(backgroundColor)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        )
    }
}

// MARK: - 每日贴士卡片
struct DailyTipCard: View {
    let tip: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("💡")
                .font(.system(size: 32))
            
            VStack(alignment: .leading, spacing: 8) {
                Text("每日贴士")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.purple)
                
                Text(tip)
                    .font(.system(size: 14))
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.95, green: 0.94, blue: 0.98))
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        )
    }
}

// MARK: - ViewModel
class HomeViewModel: ObservableObject {
    private let hk = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()

    // 周目标 10 km
    private let weeklyGoalKm: Double = 10.0

    @Published var weeklyProgress = 0
    @Published var remainingKm = "10.0"
    @Published var weeklySteps = "--"
    @Published var caloriesBurned = "--"
    @Published var exerciseTime = "--"
    @Published var cookiesEarned = "-- 🍪"
    @Published var streakDays = 0
    let dailyTip = "饭后30分钟散步可以帮助消化，也是让小橘消耗精力的好时机！"

    init() {
        hk.$weeklyDistanceKm
            .combineLatest(hk.$weeklySteps, hk.$weeklyCalories, hk.$weeklyExerciseMinutes)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] distKm, steps, cal, mins in
                guard let self else { return }
                let pct = min(Int((distKm / self.weeklyGoalKm) * 100), 100)
                let rem = max(self.weeklyGoalKm - distKm, 0)
                self.weeklyProgress = pct
                self.remainingKm = String(format: "%.1f", rem)
                self.weeklySteps = steps > 0 ? Self.format(steps) : "--"
                self.caloriesBurned = cal > 0 ? Self.format(cal) : "--"
                let hours = Double(mins) / 60.0
                self.exerciseTime = mins > 0 ? String(format: "%.1fh", hours) : "--"
                let cookies = cal / 500
                self.cookiesEarned = cal > 0 ? "\(cookies) 🍪" : "-- 🍪"
            }
            .store(in: &cancellables)

        hk.requestAuthorization()

        // 拉取后端汇总数据（如可用则覆盖 HealthKit 数据）
        Task { await loadBackendData() }
    }

    func loadBackendData() async {
        if let streak = try? await ProgressService.getStreak() {
            streakDays = streak.current
        }
        if let summary = try? await ProgressService.getSummary() {
            let m = summary.metrics
            if Int(m.totalSteps) > 0  { weeklySteps  = Self.format(Int(m.totalSteps)) }
            if Int(m.activeMinutes) > 0 {
                exerciseTime = String(format: "%.1fh", m.activeMinutes / 60.0)
            }
        }
    }

    private static func format(_ n: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

#Preview {
    HomeView()
}
