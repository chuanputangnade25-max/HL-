# HarmonyOS 底部TabBar导航如何自定义样式？胶囊式导航栏指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 系统默认TabBar样式不满足设计需求
- 想实现胶囊滑动指示器效果
- 希望了解自定义TabBar的实现方法

## 期望获取的帮助

希望了解HarmonyOS自定义底部导航栏的实现方法，打造独特的交互体验

---

## 解决方案

### 1. Tab数据类定义

arkts
class TabItemData {
  title: string
  icon: Resource
  index: number

  constructor(title: string, icon: Resource, index: number) {
    this.title = title
    this.icon = icon
    this.index = index
  }
}
```

### 2. 主页面结构

arkts
import { curves } from '@kit.ArkUI'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State tabIndicatorIndex: number = 0

  private tabItems: TabItemData[] = [
    new TabItemData('首页', $r('app.media.ic_home'), 0),
    new TabItemData('百科', $r('app.media.ic_book'), 1),
    new TabItemData('提醒', $r('app.media.ic_bell'), 2),
    new TabItemData('我的', $r('app.media.ic_person'), 3)
  ]

  // 切换Tab
  private switchTab(index: number): void {
    if (this.currentIndex === index) return
    
    // 指示器滑动动画
    animateTo({
      duration: 300,
      curve: curves.springMotion(0.35, 0.8)
    }, () => {
      this.tabIndicatorIndex = index
    })
    
    this.currentIndex = index
  }

  build() {
    Stack() {
      // 内容区域
      Column() {
        if (this.currentIndex === 0) {
          Text('首页内容')
        } else if (this.currentIndex === 1) {
          Text('百科内容')
        } else if (this.currentIndex === 2) {
          Text('提醒内容')
        } else {
          Text('我的内容')
        }
      }
      .width('100%')
      .height('100%')

      // 悬浮底部导航栏
      Column() {
        Blank()
        this.CustomTabBar()
        Row().width('100%').height(24)  // 底部安全区
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.Transparent)
    }
  }

  @Builder
  CustomTabBar() {
    Row() {
      Stack() {
        // 滑动指示器背景
        Row()
          .width('25%')
          .height(52)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(26)
          .position({ x: `${this.tabIndicatorIndex * 25}%`, y: 0 })

        // Tab项
        Row() {
          ForEach(this.tabItems, (item: TabItemData) => {
            Row() {
              Image(item.icon)
                .width(24)
                .height(24)
                .fillColor(this.currentIndex === item.index 
                  ? $r('app.color.background') 
                  : $r('app.color.text_secondary'))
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
}
```

### 3. 带弹跳动画的增强版

arkts
@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State tabIndicatorIndex: number = 0
  @State tabScales: number[] = [1.15, 1, 1, 1]
  @State tabOffsets: number[] = [-6, 0, 0, 0]

  // 波纹动画状态
  @State rippleScales: number[] = [0, 0, 0, 0]
  @State rippleOpacities: number[] = [0, 0, 0, 0]

  private switchTab(index: number): void {
    if (this.currentIndex === index) return

    // 指示器滑动
    animateTo({
      duration: 300,
      curve: curves.springMotion(0.35, 0.8)
    }, () => {
      this.tabIndicatorIndex = index
    })

    // 图标缩放
    animateTo({
      duration: 280,
      curve: curves.springMotion(0.4, 0.8)
    }, () => {
      for (let i = 0; i < 4; i++) {
        this.tabScales[i] = i === index ? 1.15 : 1
      }
    })

    // 弹跳动画
    animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
      this.tabOffsets[index] = -6
    })
    setTimeout(() => {
      animateTo({
        duration: 300,
        curve: curves.springMotion(0.5, 0.7)
      }, () => {
        this.tabOffsets[index] = 0
      })
    }, 150)

    // 波纹动画
    this.triggerRipple(index)

    // 重置其他tab
    for (let i = 0; i < 4; i++) {
      if (i !== index) this.tabOffsets[i] = 0
    }

    this.currentIndex = index
  }

  private triggerRipple(index: number): void {
    this.rippleScales[index] = 0
    this.rippleOpacities[index] = 0.4

    animateTo({ duration: 400, curve: Curve.EaseOut }, () => {
      this.rippleScales[index] = 1.8
      this.rippleOpacities[index] = 0
    })
  }

  // ... build方法同上
}
```

### 4. 样式参数说明

| 参数 | 值 | 说明 |
|------|-----|------|
| 导航栏高度 | 68px | 包含内边距 |
| 指示器高度 | 52px | 胶囊高度 |
| 圆角 | 34px | 外层圆角 |
| 指示器圆角 | 26px | 胶囊圆角 |
| 边距 | 24px | 左右边距 |
| 模糊效果 | BlurStyle.Regular | 毛玻璃效果 |

### 5. 动画曲线选择

arkts
// 弹簧动画 - 适合滑动指示器
curves.springMotion(0.35, 0.8)

// 缓出曲线 - 适合淡入效果
Curve.EaseOut

// 弹簧动画 - 适合弹跳效果
curves.springMotion(0.5, 0.7)
```

---

**关键点：** Stack层叠布局实现指示器滑动，springMotion曲线实现弹性效果，hitTestBehavior穿透触摸
