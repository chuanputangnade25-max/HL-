# ArkUI布局容器Column和Row的使用区别是什么？如何实现常见的页面布局？

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 刚开始学习ArkUI开发，对Column和Row两个布局容器的使用场景不太清楚
- 想了解这两个容器的区别以及如何组合使用实现常见页面布局

## 期望获取的帮助

希望能详细说明Column和Row的区别，并提供实际的代码示例

---

## 解决方案

### 1. Column 和 Row 的核心区别

| 容器 | 排列方向 | 主轴 | 交叉轴 | 典型场景 |
|------|----------|------|--------|----------|
| `Column` | 垂直排列 | Y轴 | X轴 | 页面主体结构、卡片内容 |
| `Row` | 水平排列 | X轴 | Y轴 | 工具栏、按钮组、标签行 |

### 2. Column 垂直布局示例

```typescript
// Column - 垂直布局，子元素从上到下排列
Column() {
  Text('标题')
    .fontSize(20)
    .fontWeight(FontWeight.Bold)
  Text('内容描述')
    .fontSize(14)
    .fontColor('#666666')
  Button('确认')
    .width('100%')
}
.width('100%')
.padding(16)
.alignItems(HorizontalAlign.Start)  // 子元素左对齐
```

### 3. Row 水平布局示例

```typescript
// Row - 水平布局，子元素从左到右排列
Row() {
  Text('左侧文字')
  Blank()  // 弹性空白，撑开两端
  Text('右侧文字')
}
.width('100%')
.justifyContent(FlexAlign.SpaceBetween)
```

### 4. 组合使用实现卡片布局

```typescript
@Component
struct CardItem {
  build() {
    Column() {
      // 顶部：头像 + 用户名 + 时间（水平排列）
      Row() {
        Image($r('app.media.avatar'))
          .width(40)
          .height(40)
          .borderRadius(20)
        Column() {
          Text('用户名').fontSize(16).fontWeight(FontWeight.Bold)
          Text('2小时前').fontSize(12).fontColor('#999')
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        Blank()
        Image($r('app.media.ic_more')).width(24).height(24)
      }
      .width('100%')
      
      // 中间：内容文字（垂直排列）
      Text('这是一段内容描述文字...')
        .fontSize(14)
        .margin({ top: 12 })
      
      // 底部：操作按钮（水平排列）
      Row() {
        Text('👍 点赞')
        Text('💬 评论')
        Text('🔗 分享')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ top: 12 })
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}
```

### 5. 常用对齐属性

**Column 的对齐属性：**
- `alignItems(HorizontalAlign.Start)` - 子元素左对齐
- `alignItems(HorizontalAlign.Center)` - 子元素居中
- `alignItems(HorizontalAlign.End)` - 子元素右对齐

**Row 的对齐属性：**
- `justifyContent(FlexAlign.Start)` - 子元素靠左
- `justifyContent(FlexAlign.Center)` - 子元素居中
- `justifyContent(FlexAlign.SpaceBetween)` - 两端对齐
- `justifyContent(FlexAlign.SpaceAround)` - 均匀分布

### 6. 使用建议

1. **页面整体结构用 Column** - 大多数页面是从上到下的垂直布局
2. **工具栏/导航栏用 Row** - 水平排列的按钮、图标
3. **Blank() 实现弹性空白** - 在 Row 中撑开两端元素
4. **嵌套使用** - Column 和 Row 可以相互嵌套实现复杂布局

---

**参考文档：** HarmonyOS ArkUI 布局容器官方文档
