# HarmonyOS 启动页SplashPage动画如何实现？品牌展示动画指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现应用启动时的品牌展示页
- 不清楚如何组合多种动画效果
- 希望了解启动页的最佳实践

## 期望获取的帮助

希望了解HarmonyOS启动页动画的实现方法，提升品牌形象

---

## 解决方案

### 1. 启动页基础结构

```typescript
import { router } from '@kit.ArkUI'

@Entry
@Component
struct SplashPage {
  // 动画状态
  @State logoScale: number = 0.5
  @State logoOpacity: number = 0
  @State logoOffsetY: number = 60
  @State textOpacity: number = 0
  @State textOffsetY: number = 30
  @State skipButtonOpacity: number = 0
  @State bgOpacity: number = 0

  private navigationTimer: number = -1

  aboutToAppear(): void {
    // 延迟启动动画，确保页面渲染完成
    setTimeout(() => this.startAnimation(), 100)
  }

  aboutToDisappear(): void {
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
    }
  }

  private startAnimation(): void {
    // 背景淡入
    animateTo({ duration: 800, curve: Curve.EaseOut }, () => {
      this.bgOpacity = 1
    })

    // 跳过按钮淡入
    animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
      this.skipButtonOpacity = 1
    })

    // Logo 动画：缩放 + 淡入 + 上移
    animateTo({
      duration: 1200,
      curve: Curve.EaseOut
    }, () => {
      this.logoScale = 1
      this.logoOpacity = 1
      this.logoOffsetY = 0
    })

    // 文字动画：延迟600ms后开始
    setTimeout(() => {
      animateTo({
        duration: 800,
        curve: Curve.EaseOut
      }, () => {
        this.textOpacity = 1
        this.textOffsetY = 0
      })
    }, 600)

    // 4秒后自动跳转
    this.navigationTimer = setTimeout(() => {
      this.navigateToMain()
    }, 4000)
  }

  private navigateToMain(): void {
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
      this.navigationTimer = -1
    }
    router.replaceUrl({ url: 'pages/Index' })
  }

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 中心光晕
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({
          center: ['50%', '42%'],
          radius: '50%',
          colors: [
            ['#36e27b15', 0.0],
            ['#36e27b08', 0.4],
            ['#00000000', 1.0]
          ]
        })
        .opacity(this.bgOpacity)

      // Logo 和文字
      Column() {
        Stack() {
          // Logo 背景
          Column()
            .width(120)
            .height(120)
            .backgroundColor($r('app.color.surface'))
            .borderRadius('25%')
            .shadow({ radius: 24, color: '#36e27b30', offsetY: 8 })

          // Logo 图片
          Image($r('app.media.foreground'))
            .width(120)
            .height(120)
            .objectFit(ImageFit.Contain)
            .borderRadius('25%')
            .clip(true)
        }
        .scale({ x: this.logoScale, y: this.logoScale })
        .opacity(this.logoOpacity)
        .translate({ y: this.logoOffsetY })

        // 应用名称
        Text('养鱼宝')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 24 })
          .opacity(this.textOpacity)
          .translate({ y: this.textOffsetY })

        // 副标题
        Text('智能养鱼助手')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8 })
          .opacity(this.textOpacity)
          .translate({ y: this.textOffsetY })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      // 跳过按钮
      Row() {
        Text('跳过')
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#36e27b30')
          .borderRadius(16)
      }
      .position({ x: '100%', y: 0 })
      .translate({ x: -80 })
      .margin({ top: 56 })
      .opacity(this.skipButtonOpacity)
      .onClick(() => this.navigateToMain())
    }
    .width('100%')
    .height('100%')
  }
}
```

### 2. 动画时序设计

```
时间轴:
0ms     - 背景淡入开始
0ms     - 跳过按钮淡入
0ms     - Logo动画开始 (缩放+淡入+上移)
600ms   - 文字动画开始 (淡入+上移)
1200ms  - Logo动画结束
1400ms  - 文字动画结束
4000ms  - 自动跳转主页
```

### 3. 动画参数说明

| 动画 | 时长 | 曲线 | 效果 |
|------|------|------|------|
| 背景淡入 | 800ms | EaseOut | opacity 0→1 |
| Logo缩放 | 1200ms | EaseOut | scale 0.5→1 |
| Logo淡入 | 1200ms | EaseOut | opacity 0→1 |
| Logo上移 | 1200ms | EaseOut | translateY 60→0 |
| 文字淡入 | 800ms | EaseOut | opacity 0→1 |
| 文字上移 | 800ms | EaseOut | translateY 30→0 |

### 4. 跳转方式选择

```typescript
// replaceUrl - 替换当前页面，无法返回
router.replaceUrl({ url: 'pages/Index' })

// pushUrl - 压入页面栈，可以返回
router.pushUrl({ url: 'pages/Index' })

// 启动页应使用 replaceUrl，防止用户返回
```

### 5. 注意事项

| 事项 | 说明 |
|------|------|
| 定时器清理 | aboutToDisappear中清理所有定时器 |
| 延迟启动 | 使用setTimeout确保页面渲染完成 |
| 跳过功能 | 提供跳过按钮提升用户体验 |
| 动画时长 | 总时长控制在3-5秒内 |
| 页面替换 | 使用replaceUrl防止返回 |

---

**关键点：** 组合使用scale、opacity、translate实现丰富动画，注意定时器清理和页面跳转方式
