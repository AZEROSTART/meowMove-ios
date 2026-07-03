//
//  TasksView.swift
//  任务 tab - 可勾选的任务列表，完成获得饼干奖励
//

import SwiftUI
import Combine
import AudioToolbox

struct TasksView: View {
    @StateObject private var viewModel = TasksViewModel()
    @State private var showCelebration = false
    
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // 顶部标题和进度
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("今日任务")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                                
                                Text("完成任务赚饼干")
                                    .font(.system(size: 28, weight: .bold))
                            }
                            
                            Spacer()
                            
                            // 完成进度圆形标签
                            VStack(spacing: 2) {
                                Text("\(viewModel.completedCount)/\(viewModel.tasks.count)")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.orange)
                                
                                Text("已完成")
                                    .font(.system(size: 12))
                                    .foregroundColor(.orange)
                            }
                            .frame(width: 80, height: 80)
                            .background(
                                Circle()
                                    .fill(Color(red: 0.99, green: 0.98, blue: 0.93))
                            )
                        }
                        
                        // 进度条
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(height: 8)
                                
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.purple, Color.purple.opacity(0.8)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(
                                        width: geometry.size.width * viewModel.progress,
                                        height: 8
                                    )
                                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.progress)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // 任务列表
                    VStack(spacing: 16) {
                        ForEach(viewModel.tasks) { task in
                            TaskRow(
                                task: task,
                                onToggle: {
                                    viewModel.toggleTask(task)

                                    if viewModel.isAllCompleted {
                                        showCelebration = true
                                        // 全部完成：成功震动 + 三声叮咚
                                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                                        AudioServicesPlaySystemSound(1057)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            AudioServicesPlaySystemSound(1057)
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                            AudioServicesPlaySystemSound(1057)
                                        }
                                    } else {
                                        // 单个任务完成：轻触震动 + 点击音
                                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                        AudioServicesPlaySystemSound(1054)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100) // 为底部 tab bar 留空间
                }
            }
            
            // 庆祝动画覆盖层
            if showCelebration {
                CelebrationView()
                    .transition(.scale.combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation {
                                showCelebration = false
                            }
                        }
                    }
            }
        }
    }
}

// MARK: - 任务行
struct TaskRow: View {
    let task: DailyTask
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 16) {
                // 左侧图标/勾选框
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(task.isCompleted ? Color.purple.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.purple)
                    } else {
                        Text(task.icon)
                            .font(.system(size: 28))
                    }
                }
                
                // 任务信息
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(task.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // 奖励标签
                HStack(spacing: 4) {
                    Text("+\(task.reward)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.orange)
                    Text("🍪")
                        .font(.system(size: 18))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color(red: 0.99, green: 0.98, blue: 0.93))
                )
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
            )
        }
        .buttonStyle(TaskButtonStyle())
    }
}

// MARK: - 任务按钮样式
struct TaskButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - 庆祝动画视图
struct CelebrationView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // 半透明背景
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // 庆祝 emoji
                Text("🎉")
                    .font(.system(size: 80))
                    .scaleEffect(isAnimating ? 1.2 : 0.5)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                
                VStack(spacing: 8) {
                    Text("太棒了！")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("今日任务全部完成")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                // 饼干奖励
                HStack(spacing: 8) {
                    Text("获得")
                        .foregroundColor(.white)
                    Text("🍪 × 5")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                )
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 30)
                    .fill(
                        LinearGradient(
                            colors: [Color.purple, Color.purple.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .purple.opacity(0.5), radius: 20)
            )
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - 任务数据模型
struct DailyTask: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let reward: Int
    var isCompleted: Bool
}

// MARK: - ViewModel
class TasksViewModel: ObservableObject {
    @Published var tasks: [DailyTask] = [
        DailyTask(icon: "🏃", title: "晨跑 30 分钟", subtitle: "在早上9点前完成", reward: 2, isCompleted: true),
        DailyTask(icon: "🐱", title: "遛猫 20 分钟", subtitle: "带小橘去公园散步", reward: 3, isCompleted: false),
        DailyTask(icon: "💧", title: "喝水 8 杯", subtitle: "每2小时喝一杯水", reward: 1, isCompleted: false),
        DailyTask(icon: "🧘", title: "拉伸 15 分钟", subtitle: "运动后做拉伸放松", reward: 2, isCompleted: false),
        DailyTask(icon: "🌙", title: "晚间散步", subtitle: "晚饭后步行1公里", reward: 2, isCompleted: false)
    ]
    
    var completedCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var progress: Double {
        Double(completedCount) / Double(tasks.count)
    }
    
    var isAllCompleted: Bool {
        completedCount == tasks.count
    }
    
    func toggleTask(_ task: DailyTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                tasks[index].isCompleted.toggle()
            }
        }
    }
}

#Preview {
    TasksView()
}
