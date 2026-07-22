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
                                Text("完成任务赚小鱼干")
                                    .font(.system(size: 28, weight: .bold))
                            }
                            Spacer()
                            VStack(spacing: 2) {
                                Text("\(viewModel.completedCount)/\(viewModel.tasks.count)")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.orange)
                                Text("已完成")
                                    .font(.system(size: 12))
                                    .foregroundColor(.orange)
                            }
                            .frame(width: 80, height: 80)
                            .background(Circle().fill(Color(red: 0.99, green: 0.98, blue: 0.93)))
                        }

                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(LinearGradient(
                                        colors: [Color.purple, Color.purple.opacity(0.8)],
                                        startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geometry.size.width * viewModel.progress, height: 8)
                                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.progress)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                    // 内容区
                    if viewModel.isLoading {
                        ProgressView("加载任务…")
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else if let err = viewModel.loadError {
                        VStack(spacing: 12) {
                            Text("加载失败")
                                .font(.headline)
                            Text(err)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            Button("重试") { Task { await viewModel.load() } }
                                .buttonStyle(.borderedProminent)
                                .tint(.purple)
                        }
                        .padding(.horizontal, 24)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(viewModel.tasks) { task in
                                TaskRow(
                                    task: task,
                                    isSubmitting: viewModel.completingID == task.id,
                                    onToggle: {
                                        Task {
                                            let allDoneBefore = viewModel.isAllCompleted
                                            let ok = await viewModel.completeTask(task)
                                            guard ok else { return }
                                            if viewModel.isAllCompleted && !allDoneBefore {
                                                showCelebration = true
                                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                                AudioServicesPlaySystemSound(1057)
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { AudioServicesPlaySystemSound(1057) }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { AudioServicesPlaySystemSound(1057) }
                                            } else {
                                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                                AudioServicesPlaySystemSound(1054)
                                            }
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 100)
                    }
                }
            }
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }

            if showCelebration {
                CelebrationView()
                    .transition(.scale.combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation { showCelebration = false }
                        }
                    }
            }
        }
    }
}

// MARK: - 任务行
struct TaskRow: View {
    let task: DailyTask
    var isSubmitting: Bool = false
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(task.isCompleted ? Color.purple.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 60, height: 60)
                    if isSubmitting {
                        ProgressView()
                            .tint(.purple)
                    } else if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.purple)
                    } else {
                        Text(task.icon)
                            .font(.system(size: 28))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(task.isCompleted ? .secondary : .primary)
                    Text(task.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }

                Spacer()

                HStack(spacing: 4) {
                    Text("+\(task.reward)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.orange)
                    Text("🐟")
                        .font(.system(size: 18))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color(red: 0.99, green: 0.98, blue: 0.93)))
                .opacity(task.isCompleted ? 0.5 : 1)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(task.isCompleted ? Color.white.opacity(0.6) : .white)
                    .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
            )
        }
        .buttonStyle(TaskButtonStyle())
        .disabled(task.isCompleted || isSubmitting)
        .accessibilityIdentifier("task-\(task.id)")
        .accessibilityLabel("任务：\(task.title)")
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
                
                // 小鱼干奖励
                HStack(spacing: 8) {
                    Text("获得")
                        .foregroundColor(.white)
                    Text("🐟 小鱼干")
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

// MARK: - 任务数据模型（从后端 APITask 映射）
struct DailyTask: Identifiable {
    let id: String          // 后端 task template UUID
    let icon: String
    let title: String
    let subtitle: String
    let reward: Int
    var isCompleted: Bool

    init(from api: APITask) {
        id          = api.id
        icon        = api.icon
        title       = api.title
        subtitle    = api.subtitle
        reward      = api.reward
        isCompleted = api.isCompleted
    }
}

// MARK: - ViewModel
@MainActor
class TasksViewModel: ObservableObject {
    @Published var tasks: [DailyTask] = []
    @Published var isLoading = true
    @Published var loadError: String?
    @Published var completingID: String?   // 正在提交的任务 ID
    @Published var lastRewardEarned: Int?  // 最近一次获得的鱼干数，用于庆祝动画

    var completedCount: Int { tasks.filter { $0.isCompleted }.count }
    var progress: Double { tasks.isEmpty ? 0 : Double(completedCount) / Double(tasks.count) }
    var isAllCompleted: Bool { !tasks.isEmpty && completedCount == tasks.count }

    func load() async {
        isLoading  = true
        loadError  = nil
        do {
            let resp = try await TaskService.getTasks()
            tasks = resp.tasks.map { DailyTask(from: $0) }
        } catch let e as APIClientError {
            loadError = e.errorDescription
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }

    func completeTask(_ task: DailyTask) async -> Bool {
        guard !task.isCompleted, completingID == nil else { return false }
        completingID = task.id
        defer { completingID = nil }
        do {
            let resp = try await TaskService.completeTask(id: task.id)
            if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    tasks[idx].isCompleted = true
                }
            }
            lastRewardEarned = resp.rewardEarned
            return true
        } catch {
            return false
        }
    }
}

#Preview {
    TasksView()
}
