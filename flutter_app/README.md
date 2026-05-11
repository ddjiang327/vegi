# Balcony Garden — Flutter 前端

## 项目结构

```
lib/
├── main.dart                    # App 入口
├── theme/
│   └── app_theme.dart           # 颜色、字体、主题配置
├── models/
│   ├── plant.dart               # 植物数据模型
│   └── task.dart                # 任务数据模型
├── data/
│   └── mock_data.dart           # 模拟数据（开发阶段用）
├── screens/
│   ├── main_shell.dart          # 底部导航容器
│   ├── home_screen.dart         # 首页 ✅
│   ├── calendar_screen.dart     # 种植日历 ✅
│   ├── ai_screen.dart           # AI 顾问 ✅
│   └── garden_screen.dart       # 我的菜园 ✅
└── widgets/
    ├── plant_card.dart          # 植物卡片组件
    ├── task_tile.dart           # 任务列表项组件
    └── harvest_banner.dart      # 采收提示浮动条
```

## 运行方式

```bash
# 安装依赖
flutter pub get

# 运行（iOS 模拟器）
flutter run -d ios

# 运行（Android 模拟器）
flutter run -d android
```

## 依赖说明

| 包 | 用途 |
|---|---|
| `cached_network_image` | 网络图片缓存加载 |
| `shared_preferences` | 免费版本地数据存储 |
| `intl` | 日期格式化 |

## 后续开发计划

- [ ] 接入真实 AI API（Claude / GPT-4o）
- [ ] 接入和风天气 API
- [ ] 植物详情页 + 成长日记
- [ ] 本地数据持久化（免费版）
- [ ] 订阅付费流程（IAP）
- [ ] 推送通知（极光推送）
