# 💰 花哪儿了

**自动记账 · AI 预算规划**

一款本地优先的 Android/iOS 记账 App，自动识别支付通知，AI 帮你判断每月还能花多少钱。

---

## ✨ 核心功能

- 📱 **自动记账** — Android 端监听微信/支付宝/银行支付通知，自动记录
- 🧠 **AI 预算规划** — DeepSeek 免费模型分析消费，告诉你「还能花多少」
- 🔮 **买前测算** — 输入想买的商品价格，秒算对本月预算的影响
- 📊 **分类统计** — 饼图、进度条、趋势分析
- 📥 **账单导入** — 支持微信/支付宝 CSV 导入，自动去重
- 👨‍👩‍👧 **共享账本** — 家庭/情侣/团队多人记账
- 📤 **数据导出** — CSV 导出，Excel 兼容
- 🛡️ **本地优先** — 所有数据存在手机本地，离线可用，无需云端

---

## 📸 截图

*(待补充)*

---

## 🚀 快速开始

### 环境要求

- Flutter SDK 3.x+
- Android Studio / Xcode
- Android SDK 21+

### 运行

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### 构建 APK

```bash
cd app
flutter build apk --release
# 输出：build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧱 技术栈

| 层 | 技术 |
|----|------|
| 框架 | Flutter 3.x + Dart |
| 状态管理 | Riverpod |
| 本地数据库 | Drift + SQLite |
| 路由 | go_router |
| 图表 | fl_chart |
| Android 通知 | Kotlin NotificationListenerService |
| AI | DeepSeek-chat（免费） |

---

## 📁 项目结构

```
money_spending/
├── app/                    # Flutter 移动端
│   ├── lib/
│   │   ├── core/           # 数据库、引擎、网络、同步
│   │   ├── features/       # 功能模块
│   │   │   ├── home/       # 首页
│   │   │   ├── expense/    # 支出管理
│   │   │   ├── income/     # 收入管理
│   │   │   ├── budget/     # 月度预算
│   │   │   ├── planning/   # 买前测算
│   │   │   ├── statistics/ # 统计报表
│   │   │   ├── ai_advice/  # AI 建议
│   │   │   ├── ledger/     # 共享账本
│   │   │   ├── import/     # 账单导入
│   │   │   ├── export/     # 数据导出
│   │   │   └── auth/       # 用户认证
│   │   └── shared/         # 共享组件
│   └── test/               # 单元测试 (46 tests)
└── backend/                # Django 后端（可选，用于云同步）
    └── apps/               # 9 个 Django app
```

---

## 📄 许可证

MIT License
