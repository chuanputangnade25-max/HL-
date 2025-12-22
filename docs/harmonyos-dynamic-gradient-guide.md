# HarmonyOS 动态渐变色背景实现指南

## 概述

本文档介绍如何在 HarmonyOS 中使用属性动画（animateTo）和颜色渐变（linearGradient）实现动态渐变色背景效果。

## 核心技术

### 1. 线性渐变 (linearGradient)

`linearGradient` 用于设置组件的线性颜色渐变效果。

#### 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| angle | number \| string | 否 | 渐变起始角度，0度为从下往上，顺时针为正向。默认值：180 |
| direction | GradientDirection | 否 | 渐变方向，设置 angle 后不生效。默认值：GradientDirection.Bottom |
| colors | Array<[ResourceColor, number]> | 是 | 渐变色数组，number 为位置(0-1.0) |
| repeating | boolean | 否 | 是否重复着色。默认值：false |

#### 基础用法

```typescript
Row()
  .width('100%')
  .height(200)
  .linearGradient({
    angle: 180,
    colors: [
      ['#36e27b', 0.0],  // 起始颜色
      ['#112117', 1.0]   // 结束颜色
    ]
  })
```

### 2. 显式动画 (animateTo)

`animateTo` 用于创建显式动画，通过改变状态变量触发动画效果。

#### AnimateParam 参数

| 参数 | 类型 | 说明 |
|------|------|------|
| duration | number | 动画持续时间(ms)，默认 1000 |
| tempo | number | 播放速度，默认 1.0 |
| curve | Curve \| string \| ICurve | 动画曲线，默认 Curve.EaseInOut |
| delay | number | 延迟时间(ms)，默认 0 |
| iterations | number | 播放次数，-1 为无限循环，默认 1 |
| playMode | PlayMode | 播放模式，默认 PlayMode.Normal |
| onFinish | () => void | 动画完成回调 |

#### 推荐用法

```typescript
// 推荐使用 UIContext 方式
this.getUIContext()?.animateTo({
  duration: 2000,
  curve: Curve.EaseInOut,
  iterations: -1,
  playMode: PlayMode.Alternate
}, () => {
  // 状态变化
  this.colorIndex = (this.colorIndex + 1) % this.gradientColors.length
})
```

## 实现方案

### 方案一：渐变色数组切换

通过定时器切换不同的渐变色数组，配合动画实现平滑过渡。

```typescript
@Entry
@Component
struct DynamicGradientBackground {
  // 定义多组渐变色
  private gradientSets: Array<Array<[string, number]>> = [
    [['#36e27b', 0.0], ['#112117', 0.5], ['#1C2E24', 1.0]],
    [['#3b82f6', 0.0], ['#112117', 0.5], ['#1a3d2a', 1.0]],
    [['#a855f7', 0.0], ['#112117', 0.5], ['#1C2E24', 1.0]],
    [['#14b8a6', 0.0], ['#112117', 0.5], ['#1a3d2a', 1.0]]
  ]
  
  @State currentIndex: number = 0
  @State currentColors: Array<[string, number]> = this.gradientSets[0]
  private timerId: number = -1

  aboutToAppear() {
    this.startGradientAnimation()
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
    }
  }

  startGradientAnimation() {
    this.timerId = setInterval(() => {
      this.getUIContext()?.animateTo({
        duration: 3000,
        curve: Curve.EaseInOut
      }, () => {
        this.currentIndex = (this.currentIndex + 1) % this.gradientSets.length
        this.currentColors = this.gradientSets[this.currentIndex]
      })
    }, 4000)
  }

  build() {
    Stack() {
      // 渐变背景层
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: this.currentColors
        })
      
      // 内容层
      Column() {
        Text('动态渐变背景')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
```

### 方案二：角度动画渐变

通过动态改变渐变角度实现旋转效果。

```typescript
@Entry
@Component
struct RotatingGradient {
  @State gradientAngle: number = 0
  private timerId: number = -1

  aboutToAppear() {
    this.startRotation()
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
    }
  }

  startRotation() {
    this.timerId = setInterval(() => {
      this.getUIContext()?.animateTo({
        duration: 2000,
        curve: Curve.Linear
      }, () => {
        this.gradientAngle = (this.gradientAngle + 45) % 360
      })
    }, 2000)
  }

  build() {
    Column()
      .width('100%')
      .height('100%')
      .linearGradient({
        angle: this.gradientAngle,
        colors: [
          ['#36e27b', 0.0],
          ['#112117', 0.5],
          ['#1C2E24', 1.0]
        ]
      })
  }
}
```

### 方案三：径向渐变动画

使用 `radialGradient` 实现从中心向外扩散的动态效果。

```typescript
@Entry
@Component
struct PulsingRadialGradient {
  @State radius: number = 100
  private expanding: boolean = true
  private timerId: number = -1

  aboutToAppear() {
    this.startPulsing()
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
    }
  }

  startPulsing() {
    this.timerId = setInterval(() => {
      this.getUIContext()?.animateTo({
        duration: 1500,
        curve: Curve.EaseInOut
      }, () => {
        this.radius = this.expanding ? 300 : 100
        this.expanding = !this.expanding
      })
    }, 1500)
  }

  build() {
    Column()
      .width('100%')
      .height('100%')
      .radialGradient({
        center: ['50%', '50%'],
        radius: this.radius,
        colors: [
          ['#36e27b', 0.0],
          ['#1C2E24', 0.5],
          ['#112117', 1.0]
        ]
      })
  }
}
```

## 养鱼宝应用示例

结合养鱼宝的设计规范，实现符合主题的动态背景。

```typescript
@Entry
@Component
struct AquariumDynamicBackground {
  // 使用养鱼宝主题色
  private aquariumGradients: Array<Array<[string, number]>> = [
    // 主色调渐变
    [['#36e27b20', 0.0], ['#112117', 0.3], ['#1C2E24', 1.0]],
    // 蓝色水质渐变
    [['#3b82f620', 0.0], ['#112117', 0.3], ['#1C2E24', 1.0]],
    // 青色换水渐变
    [['#14b8a620', 0.0], ['#112117', 0.3], ['#1C2E24', 1.0]]
  ]
  
  @State currentGradient: Array<[string, number]> = this.aquariumGradients[0]
  @State gradientIndex: number = 0
  private timerId: number = -1

  aboutToAppear() {
    this.startAmbientAnimation()
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
    }
  }

  startAmbientAnimation() {
    this.timerId = setInterval(() => {
      this.getUIContext()?.animateTo({
        duration: 5000,
        curve: Curve.EaseInOut
      }, () => {
        this.gradientIndex = (this.gradientIndex + 1) % this.aquariumGradients.length
        this.currentGradient = this.aquariumGradients[this.gradientIndex]
      })
    }, 6000)
  }

  build() {
    Stack() {
      // 动态渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: this.currentGradient
        })
      
      // 页面内容
      Column() {
        // 卡片示例
        Column() {
          Text('水族箱状态')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .width('90%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
```

## 性能优化建议

### 1. 合理设置动画时长

```typescript
// 推荐：较长的动画时长，减少重绘频率
animateTo({
  duration: 3000,  // 3秒以上
  curve: Curve.EaseInOut
}, () => { ... })
```

### 2. 及时清理定时器

```typescript
aboutToDisappear() {
  if (this.timerId !== -1) {
    clearInterval(this.timerId)
    this.timerId = -1
  }
}
```

### 3. 使用 UIContext

```typescript
// 推荐：明确 UI 上下文
this.getUIContext()?.animateTo({ ... }, () => { ... })

// 不推荐：全局调用
animateTo({ ... }, () => { ... })
```

### 4. 避免在 aboutToAppear/aboutToDisappear 中直接调用动画

```typescript
// 推荐：使用 onAppear 回调
Column()
  .onAppear(() => {
    this.startAnimation()
  })
```

## 动画曲线参考

| 曲线 | 效果 | 适用场景 |
|------|------|----------|
| Curve.Linear | 线性变化 | 持续旋转 |
| Curve.EaseIn | 先慢后快 | 启动动画 |
| Curve.EaseOut | 先快后慢 | 结束动画 |
| Curve.EaseInOut | 两端慢中间快 | 循环动画（推荐） |
| Curve.Smooth | 平滑曲线 | 背景渐变 |

## 注意事项

1. **颜色渐变不支持宽高动画**：执行宽高动画时颜色渐变会直接跳转到终点
2. **避免使用白色透明度**：在深色主题下会显示为黄色（参考设计规范）
3. **使用功能色透明版本**：图标背景使用对应功能色的 20% 透明度
4. **iterations 设置为 -1**：表示无限循环播放
5. **PlayMode.Alternate**：实现往返动画效果

## 相关 API

- `linearGradient()` - 线性渐变
- `radialGradient()` - 径向渐变
- `sweepGradient()` - 角度渐变
- `animateTo()` - 显式动画
- `Curve` - 动画曲线枚举
- `PlayMode` - 播放模式枚举
