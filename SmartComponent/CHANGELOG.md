# 更新日志

本文件记录 SmartComponent 的所有版本更新。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [1.0.2] - 2025-01-07

### 变更

- 📝 更新 LICENSE 版权年份为 2025

## [1.0.1] - 2025-01-05

### 修复

- 🐛 修复 LICENSE 文件与 oh-package.json5 许可证名称不一致问题
- 🐛 统一版权持有者信息

### 变更

- 📝 更新 LICENSE 版权信息

## [1.0.0] - 2024-12-31

### 新增

- 🎉 首次发布
- ✨ **FloatingTabBar** - 悬浮Tab栏组件
  - 玻璃拟态效果 Tab 栏
  - 滑动指示器动画
  - AI 气泡按钮（带呼吸动画）
  - 提示气泡（支持自定义内容提供者）
  - 搜索栏（支持语音输入回调）
  - 可定制主题配置（FloatingTabTheme）
- 📦 导出类型
  - `TabItemConfig` - Tab项配置类
  - `SearchCallback` - 搜索回调接口
  - `BubbleContentProvider` - 气泡内容提供者接口
  - `FloatingTabTheme` - 主题配置类

### 技术特性

- 支持 HarmonyOS NEXT
- 兼容 API Version 12+
- 使用 ArkTS 5.0 开发
- 完整的 TypeScript 类型支持

---

## 版本规划

### [1.1.0] - 计划中

- [ ] 添加更多内置主题预设
- [ ] 支持 Tab 徽章（Badge）
- [ ] 添加更多动画效果选项

### [1.2.0] - 计划中

- [ ] 新增 SmartCard 卡片组件
- [ ] 新增 SmartList 列表组件
