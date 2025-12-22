# HarmonyOS 欢迎页动画实现指南

## 一、概述

本文档介绍如何在 HarmonyOS ArkTS 应用中实现优雅的欢迎页（Splash Page）动画效果。

## 二、实现方案

### 2.1 页面配置

在 `main_pages.json` 中将欢迎页设为首页：

```json
{
  "src": [
    "pages/SplashPage",
    "pages/Index"
  ]
}
```

### 2.2 动画状态变量

```typescript
@State logoScale: number = 0.6      // Logo 初始缩放
@State logoOpacity: number = 0      // Logo 初始透明度
@State logoOffsetY: number = 80     // Logo 初始 Y 偏移
@State textOpacity: number = 0      // 文字初始透明度
@State textOffsetY: number = 40     // 文字初始 Y 偏移
```

**注意**：避免使用 `scale`、`opacity` 等保留属性名作为状态变量名。

### 2.3 动画触发方式

推荐使用 `onAppear` 回调触发动画：

```typescript
build() {
  Column() {
    // UI 组件
  }
  .onAppear(() => {
    setTimeout(() => {
      this.startAnimation()
    }, 100)
  })
}
```

### 2.4 动画实现

```typescript
private startAnimation() {
  // Logo 动画
  animateTo({
    duration: 1200,
    curve: Curve.EaseOut
  }, () => {
    this.logoScale = 1
    this.logoOpacity = 1
    this.logoOffsetY = 0
  })

  // 文字动画 - 延迟执行
  setTimeout(() => {
    animateTo({
      duration: 800,
      curve: Curve.EaseOut
    }, () => {
      this.textOpacity = 1
      this.textOffsetY = 0
    })
  }, 600)

  // 跳转到主页
  setTimeout(() => {
    router.replaceUrl({ url: 'pages/Index' })
  }, 2800)
}
```

## 三、动画参数说明

| 参数 | 说明 | 推荐值 |
|------|------|--------|
| duration | 动画持续时间(ms) | 800-1500 |
| curve | 动画曲线 | Curve.EaseOut |
| delay | 延迟执行(ms) | 100-600 |

### 3.1 常用动画曲线

- `Curve.EaseOut` - 缓出，开始快结束慢
- `Curve.EaseIn` - 缓入，开始慢结束快
- `Curve.EaseInOut` - 缓入缓出
- `Curve.Spring` - 弹簧效果

### 3.2 常用动画属性

| 属性 | 用法 | 说明 |
|------|------|------|
| scale | `.scale({ x: value, y: value })` | 缩放 |
| opacity | `.opacity(value)` | 透明度 0-1 |
| translate | `.translate({ y: value })` | 位移 |
| rotate | `.rotate({ angle: value })` | 旋转 |

## 四、完整代码示例

```typescript
// 欢迎页 - 启动动画
import { router } from '@kit.ArkUI'

@Entry
@Component
struct SplashPage {
  @State logoScale: number = 0.6
  @State logoOpacity: number = 0
  @State logoOffsetY: number = 80
  @State textOpacity: number = 0
  @State textOffsetY: number = 40

  private startAnimation() {
    animateTo({
      duration: 1200,
      curve: Curve.EaseOut
    }, () => {
      this.logoScale = 1
      this.logoOpacity = 1
      this.logoOffsetY = 0
    })

    setTimeout(() => {
      animateTo({
        duration: 800,
        curve: Curve.EaseOut
      }, () => {
        this.textOpacity = 1
        this.textOffsetY = 0
      })
    }, 600)

    setTimeout(() => {
      router.replaceUrl({ url: 'pages/Index' })
    }, 2800)
  }

  build() {
    Column() {
      Image($r('app.media.foreground'))
        .width(120)
        .height(120)
        .objectFit(ImageFit.Contain)
        .scale({ x: this.logoScale, y: this.logoScale })
        .opacity(this.logoOpacity)
        .translate({ y: this.logoOffsetY })

      Text('养鱼宝')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 24 })
        .opacity(this.textOpacity)
        .translate({ y: this.textOffsetY })

      Text('智能养鱼助手')
        .fontSize(14)
        .fontColor('#9eb7a8')
        .margin({ top: 8 })
        .opacity(this.textOpacity)
        .translate({ y: this.textOffsetY })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onAppear(() => {
      setTimeout(() => {
        this.startAnimation()
      }, 100)
    })
  }
}
```

## 五、注意事项

### 5.1 性能优化

- 动画时长控制在 1.5 秒内
- 避免同时执行过多动画
- 使用 `router.replaceUrl()` 而非 `pushUrl()` 避免返回

### 5.2 变量命名

ArkTS 中以下属性名为保留字，不能用作状态变量名：
- `scale`
- `opacity`
- `rotate`
- `translate`

应使用如 `logoScale`、`logoOpacity` 等命名。

### 5.3 跳转处理

```typescript
// 使用 replaceUrl 替换当前页面，防止返回到欢迎页
router.replaceUrl({ url: 'pages/Index' })
```

## 六、动画时序图

```
0ms      100ms     700ms     1300ms    2800ms
|--------|---------|---------|---------|
         ↓         ↓         ↓         ↓
      开始动画   文字开始   Logo完成   跳转主页
      Logo动画   淡入动画   文字完成
```

## 七、扩展功能

### 7.1 添加跳过按钮

```typescript
Text('跳过')
  .fontSize(14)
  .fontColor('#9eb7a8')
  .position({ x: '85%', y: 50 })
  .onClick(() => {
    router.replaceUrl({ url: 'pages/Index' })
  })
```

### 7.2 添加倒计时

```typescript
@State countdown: number = 3

aboutToAppear() {
  this.timerId = setInterval(() => {
    if (this.countdown <= 0) {
      router.replaceUrl({ url: 'pages/Index' })
    } else {
      this.countdown--
    }
  }, 1000)
}
```
