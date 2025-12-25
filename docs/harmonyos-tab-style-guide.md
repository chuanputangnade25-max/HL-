# HarmonyOS Tab 样式设计指南

> 基于养鱼宝项目的 Tab 组件设计规范

## 一、Tab 样式概览

本项目中使用了三种不同风格的 Tab 组件，适用于不同的使用场景：

| 类型 | 使用场景 | 特点 |
|------|----------|------|
| 底部导航 Tab | 主页面切换 | 胶囊滑块 + 图标文字 |
| 页内切换 Tab | 提醒页三标签 | 胶囊滑块 + 纯文字 |
| 功能切换 Tab | 鱼缸详情页 | 背景高亮 + 纯文字 |

---

## 二、底部导航 Tab（主导航）

### 2.1 设计特点

- **胶囊形容器**：整体为圆角胶囊形状
- **滑动指示器**：选中项有滑动的背景色块
- **图标+文字**：选中时显示图标和文字，未选中只显示图标
- **弹簧动画**：切换时有弹性动画效果
- **毛玻璃背景**：使用 `backgroundBlurStyle` 实现

### 2.2 视觉参数

```
容器高度: 68px (含内边距)
内容高度: 52px
圆角: 34px (容器) / 26px (指示器)
内边距: 8px
外边距: 左右各 24px
背景: surface 色 + 0.9 透明度 + 毛玻璃效果
阴影: radius=20, color=#0000000F, offsetY=8
```

### 2.3 代码实现

```typescript
// 状态定义
@State currentIndex: number = 0
@State tabIndicatorIndex: number = 0

// Tab 数据
private tabItems: TabItemData[] = [
  new TabItemData(0, '首页', $r('app.media.ic_home')),
  new TabItemData(1, '百科', $r('app.media.ic_book')),
  new TabItemData(2, '提醒', $r('app.media.ic_bell')),
  new TabItemData(3, '我的', $r('app.media.ic_user'))
]

// 切换方法
private switchTab(index: number): void {
  if (this.currentIndex === index) return
  // 指示器动画
  animateTo({
    duration: 300,
    curve: curves.springMotion(0.35, 0.8)
  }, () => {
    this.tabIndicatorIndex = index
  })
  this.currentIndex = index
}

@Builder
CustomTabBar() {
  Row() {
    Stack() {
      // 滑动指示器
      Row()
        .width('25%')  // 4个Tab，每个占25%
        .height(52)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(26)
        .position({ x: `${this.tabIndicatorIndex * 25}%`, y: 0 })
        .animation({
          duration: 300,
          curve: curves.springMotion(0.35, 0.8)
        })

      // Tab 项
      Row() {
        ForEach(this.tabItems, (item: TabItemData) => {
          Row() {
            Image(item.icon)
              .width(24)
              .height(24)
              .fillColor(this.currentIndex === item.index ? 
                $r('app.color.background') : $r('app.color.text_secondary'))
              .animation({ duration: 200 })

            if (this.currentIndex === item.index) {
              Text(item.title)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.background'))
                .margin({ left: 6 })
            }
          }
          .layoutWeight(1)
          .height(52)
          .justifyContent(FlexAlign.Center)
          .onClick(() => this.switchTab(item.index))
        })
      }
      .width('100%')
      .height(52)
    }
    .width('100%')
    .height(52)
  }
  .height(68)
  .padding(8)
  .backgroundBlurStyle(BlurStyle.Regular)
  .backgroundColor($r('app.color.surface'))
  .opacity(0.9)
  .borderRadius(34)
  .shadow({ radius: 20, color: '#0000000F', offsetY: 8 })
  .margin({ left: 24, right: 24 })
}
```

---

## 三、页内切换 Tab（提醒页）

### 3.1 设计特点

- **胶囊形容器**：整体为圆角胶囊形状
- **滑动指示器**：选中项有滑动的主色背景
- **纯文字**：只显示文字，无图标
- **弹簧动画**：切换时有弹性动画效果
- **半透明背景**：使用 `opacity(0.12)` 实现

### 3.2 视觉参数

```
容器宽度: 90%
容器高度: 44px
指示器高度: 36px
圆角: 22px (容器) / 18px (指示器)
内边距: 4px
背景: text_primary 色 + 0.12 透明度
指示器: primary 色
```

### 3.3 代码实现

```typescript
// 状态定义
@State currentTab: number = 0
@State tabIndicatorOffset: number = 0  // 指示器偏移百分比 (0, 33.33, 66.66)

// Tab 数据类
class TabLabelData {
  label: string
  index: number

  constructor(label: string, index: number) {
    this.label = label
    this.index = index
  }
}

@Builder
TabSection() {
  Stack() {
    // 滑动背景指示器
    Row() {
      Row()
        .width('33.33%')
        .height(36)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(18)
    }
    .width('100%')
    .height('100%')
    .padding(4)
    .justifyContent(FlexAlign.Start)
    .offset({ x: `${this.tabIndicatorOffset}%` })
    .animation({
      duration: 300,
      curve: curves.springMotion(0.35, 0.8)
    })

    // Tab文字层
    Row() {
      ForEach([
        new TabLabelData('今日', 0),
        new TabLabelData('计划', 1),
        new TabLabelData('设置', 2)
      ], (item: TabLabelData) => {
        Text(item.label)
          .fontSize(14)
          .fontWeight(this.currentTab === item.index ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.currentTab === item.index ? Color.White : $r('app.color.text_secondary'))
          .layoutWeight(1)
          .height('100%')
          .textAlign(TextAlign.Center)
          .onClick(() => {
            animateTo({
              duration: 300,
              curve: curves.springMotion(0.35, 0.8)
            }, () => {
              this.tabIndicatorOffset = item.index * 33.33
            })
            this.currentTab = item.index
          })
      })
    }
    .width('100%')
    .height('100%')
  }
  .width('90%')
  .height(44)
  .backgroundColor($r('app.color.text_primary'))
  .opacity(0.12)
  .borderRadius(22)
  .margin({ bottom: 12 })
}
```

---

## 四、功能切换 Tab（鱼缸详情页）

### 4.1 设计特点

- **简洁设计**：无滑动指示器，使用背景高亮
- **纯文字**：只显示文字，无图标
- **即时切换**：点击立即切换，无动画
- **卡片式容器**：使用 surface 背景色

### 4.2 视觉参数

```
容器高度: 44px
选项高度: 36px
圆角: 12px (容器) / 8px (选项)
内边距: 4px
外边距: 左右各 16px，上 16px
背景: surface 色
选中背景: #36e27b20 (primary 20% 透明度)
```

### 4.3 代码实现

```typescript
// 状态定义
@State selectedFeatureTab: number = 0
private featureTabOptions: string[] = ['鱼缸', '鱼类', '日志']

@Builder
FeatureTabSection() {
  Row() {
    ForEach(this.featureTabOptions, (item: string, index: number) => {
      Text(item)
        .fontSize(14)
        .fontWeight(this.selectedFeatureTab === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.selectedFeatureTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
        .backgroundColor(this.selectedFeatureTab === index ? '#36e27b20' : Color.Transparent)
        .layoutWeight(1)
        .height(36)
        .textAlign(TextAlign.Center)
        .borderRadius(8)
        .onClick(() => {
          this.selectedFeatureTab = index
        })
    })
  }
  .width('100%')
  .height(44)
  .backgroundColor($r('app.color.surface'))
  .borderRadius(12)
  .padding(4)
  .margin({ left: 16, right: 16, top: 16 })
}
```

---

## 五、动画配置详解

### 5.1 弹簧动画参数

```typescript
// 标准弹簧动画配置
curves.springMotion(0.35, 0.8)
// 参数说明:
// - 0.35: response (响应速度，越小越快)
// - 0.8: damping (阻尼系数，越大弹性越小)
```

### 5.2 动画时长建议

| 动画类型 | 时长 | 曲线 |
|---------|------|------|
| 指示器滑动 | 300ms | springMotion(0.35, 0.8) |
| 图标颜色变化 | 200ms | 默认 |
| 内容切换 | 200ms | OPACITY |

### 5.3 animateTo 使用示例

```typescript
// 指示器位置动画
animateTo({
  duration: 300,
  curve: curves.springMotion(0.35, 0.8)
}, () => {
  this.tabIndicatorOffset = newIndex * 33.33
})
```

---

## 六、颜色规范

### 6.1 Tab 相关颜色

| 元素 | 颜色 | 说明 |
|------|------|------|
| 指示器背景 | `$r('app.color.primary')` | 主色调 #36e27b |
| 选中文字 | `Color.White` 或 `$r('app.color.background')` | 深色背景 #112117 |
| 未选中文字 | `$r('app.color.text_secondary')` | 次要文字色 |
| 容器背景 | `$r('app.color.surface')` | 卡片背景 #1C2E24 |
| 功能Tab选中背景 | `#36e27b20` | primary 20% 透明度 |

### 6.2 禁止使用的颜色

- `#ffffffXX` 格式的半透明白色（深色主题下会显示为黄色）

---

## 七、最佳实践

### 7.1 选择合适的 Tab 类型

| 场景 | 推荐类型 |
|------|----------|
| 主页面导航（3-5个） | 底部导航 Tab |
| 页内内容切换（2-4个） | 页内切换 Tab |
| 功能模块切换（2-3个） | 功能切换 Tab |

### 7.2 代码组织建议

1. **状态分离**：将 `currentIndex` 和 `indicatorOffset` 分开管理
2. **动画封装**：将切换逻辑封装到 `switchTab()` 方法中
3. **数据驱动**：使用数据类（如 `TabItemData`）管理 Tab 配置

### 7.3 性能优化

1. 使用 `animation` 属性而非 `animateTo` 处理简单动画
2. 避免在 `ForEach` 中创建复杂闭包
3. 使用 `layoutWeight` 实现等分布局

---

## 八、完整示例参考

| Tab 类型 | 源文件路径 |
|---------|-----------|
| 底部导航 Tab | `entry/src/main/ets/pages/Index.ets` |
| 页内切换 Tab | `entry/src/main/ets/pages/reminder/ReminderPage.ets` |
| 功能切换 Tab | `entry/src/main/ets/pages/aquarium/AquariumReportPage.ets` |
