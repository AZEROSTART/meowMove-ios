//
//  MainTabView.swift
//  小橘 - 主 Tab 视图（家 |  | 任务｜商店）
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @Namespace private var animation

    var body: some View {
        ZStack(alignment: .bottom) {
            TabContent(selectedTab: selectedTab)
            CustomTabBar(selectedTab: $selectedTab, namespace: animation)
        }
        .ignoresSafeArea(.keyboard)
        .accessibilityIdentifier("main-tab-view")
    }
}

// MARK: - Tab 内容
struct TabContent: View {
    let selectedTab: Int

    var body: some View {
        ZStack {
            if selectedTab == 0 {
                CatView()
            } else if selectedTab == 1 {
                HomeView()
            } else if selectedTab == 2 {
                TasksView()
            } else {
                ShopView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.91, green: 0.89, blue: 0.94),
                    Color(red: 0.96, green: 0.95, blue: 0.97),
                    Color(red: 0.98, green: 0.98, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

// MARK: - 自定义 Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let namespace: Namespace.ID

    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: "house.fill",
                title: "家",
                index: 0,
                selectedTab: $selectedTab,
                namespace: namespace
            )

            CenterTabButton(selectedTab: $selectedTab)

            TabBarButton(
                icon: "checkmark.square.fill",
                title: "任务",
                index: 2,
                selectedTab: $selectedTab,
                namespace: namespace
            )

            TabBarButton(
                icon: "cart.fill",
                title: "商店",
                index: 3,
                selectedTab: $selectedTab,
                namespace: namespace
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 20, y: -5)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - Tab Bar 按钮
struct TabBarButton: View {
    let icon: String
    let title: String
    let index: Int
    @Binding var selectedTab: Int
    let namespace: Namespace.ID
    
    var isSelected: Bool {
        selectedTab == index
    }
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? Color.purple : Color.gray)
                
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? Color.purple : Color.gray)
                
                if isSelected {
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 4, height: 4)
                        .matchedGeometryEffect(id: "indicator", in: namespace)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("tab-\(index)-\(title)")
        .accessibilityLabel("切换到\(title)")
    }
}

// MARK: - 中央凸起按钮
struct CenterTabButton: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = 1
            }
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.65, green: 0.55, blue: 0.97),
                                Color(red: 0.54, green: 0.36, blue: 0.93)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .shadow(color: Color.purple.opacity(0.3), radius: 12, y: 4)
                    .offset(y: -20)
                
                Text("🐱")
                    .font(.system(size: 28))
                    .offset(y: -20)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("tab-1-cat-home")
        .accessibilityLabel("切换到小猫主页")
    }
}

#Preview {
    MainTabView()
}
