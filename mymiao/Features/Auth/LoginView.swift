// Features/Auth/LoginView.swift — Phone number + OTP login screen

import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject private var authManager: AuthManager

    @State private var phone       = ""
    @State private var otpCode     = ""
    @State private var displayName = ""
    @State private var isLoading   = false
    @State private var errorMsg: String?
    @State private var showOTP     = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.91, green: 0.89, blue: 0.94),
                    Color(red: 0.96, green: 0.95, blue: 0.97)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Hero
                    VStack(spacing: 12) {
                        Text("🐱")
                            .font(.system(size: 80))
                        Text("喵动")
                            .font(.system(size: 40, weight: .bold))
                        Text("运动让小橘更快乐")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 80)
                    .padding(.bottom, 56)

                    // Card
                    VStack(spacing: 24) {
                        if !showOTP {
                            phoneSection
                        } else {
                            otpSection
                        }

                        if let msg = errorMsg {
                            Text(msg)
                                .font(.system(size: 14))
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(28)
                    .background(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(.white.opacity(0.85))
                            .shadow(color: .black.opacity(0.08), radius: 24, y: 8)
                    )
                    .padding(.horizontal, 24)
                }
            }
        }
    }

    // MARK: - Phone step

    private var phoneSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("登录 / 注册")
                .font(.system(size: 22, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)

            LoginField(label: "昵称（可选）", placeholder: "例如：喵喵铲屎官", text: $displayName, identifier: "login-display-name")

            LoginField(label: "手机号", placeholder: "+86 开头", text: $phone, keyboardType: .phonePad, identifier: "login-phone")

            LoginButton(title: "获取验证码", loading: false, disabled: phone.count < 8, identifier: "login-request-otp") {
                errorMsg  = nil
                showOTP   = true
            }

            Text("MVP 阶段：任意验证码均可通过")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    // MARK: - OTP step

    private var otpSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("输入验证码")
                .font(.system(size: 22, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("已向 \(phone) 发送验证码")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)

            LoginField(label: "验证码", placeholder: "任意 6 位", text: $otpCode, keyboardType: .numberPad, identifier: "login-otp")

            LoginButton(title: isLoading ? "登录中…" : "登录", loading: isLoading, disabled: isLoading || otpCode.isEmpty, identifier: "login-submit") {
                Task { await doLogin() }
            }

            Button {
                showOTP  = false
                otpCode  = ""
                errorMsg = nil
            } label: {
                Text("← 修改手机号")
                    .font(.system(size: 14))
                    .foregroundStyle(.purple)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .accessibilityIdentifier("login-edit-phone")
        }
    }

    // MARK: - Action

    private func doLogin() async {
        guard !phone.isEmpty, !otpCode.isEmpty else { return }
        isLoading = true
        errorMsg  = nil
        let normalizedPhone = phone.hasPrefix("+") ? phone : "+86\(phone)"
        do {
            _ = try await authManager.login(
                phone: normalizedPhone,
                otpCode: otpCode,
                displayName: displayName.isEmpty ? nil : displayName
            )
        } catch {
            errorMsg = (error as? APIClientError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Reusable sub-views

private struct LoginField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    let identifier: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .accessibilityIdentifier(identifier)
                .accessibilityLabel(label)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.96, green: 0.96, blue: 0.98))
                )
        }
    }
}

private struct LoginButton: View {
    let title: String
    let loading: Bool
    let disabled: Bool
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if loading { ProgressView().tint(.white) }
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(disabled ? Color.gray.opacity(0.35) : Color.purple)
            )
        }
        .disabled(disabled)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(title)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthManager.shared)
}
