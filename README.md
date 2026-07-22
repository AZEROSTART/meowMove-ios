# meowMove-ios

## Agent Device UI 验证

本项目使用 [agent-device](https://github.com/callstack/agent-device) 进行 agent 驱动的 iOS 模拟器冒烟测试。它读取 SwiftUI 的无障碍树，因此新增可交互控件时，应同时提供稳定的 `accessibilityIdentifier` 和用户可读的 `accessibilityLabel`。

### 一次性环境准备

```bash
brew install node@22
npm install --global agent-device@latest
agent-device doctor
```

启动一个 iPhone 模拟器、在 Xcode 中构建并运行 `mymiao` 后，使用以下闭环验证界面：

```bash
agent-device apps --platform ios
agent-device open meowmove.mymiao --platform ios
agent-device snapshot -i
agent-device screenshot ./artifacts/agent-device/initial.png
agent-device close
```

或直接执行项目提供的首屏冒烟脚本；它会构建、安装、启动 App，并把控制台与登录页截图写入 `ios_app/artifacts/agent-device/`：

```bash
./scripts/agent-device-smoke.sh
```

### 稳定选择器

| 界面 | Identifier |
| --- | --- |
| 手机号输入框 | `login-phone` |
| 昵称输入框 | `login-display-name` |
| 获取验证码 | `login-request-otp` |
| 验证码输入框 | `login-otp` |
| 登录按钮 | `login-submit` |
| 小猫主页 Tab | `tab-1-cat-home` |
| 任务 Tab | `tab-2-任务` |
| 商店 Tab | `tab-3-商店` |
| 单个任务 | `task-<后端任务 UUID>` |

### 推荐冒烟路径

1. 输入手机号，点击“获取验证码”。
2. 输入任意六码验证码，点击“登录”。
3. 截图并确认进入主 Tab；逐一切换小猫主页、任务、商店。
4. 在 DEBUG 构建中，通过小猫页的长按测试面板注入健康数据，验证小猫状态与统计卡片。

`agent-device` 负责 UI 自动化与证据采集；HealthKit 的真实授权/数据同步以及后端数据一致性仍需分别以模拟样本、DEBUG 注入数据和真机验证覆盖。
