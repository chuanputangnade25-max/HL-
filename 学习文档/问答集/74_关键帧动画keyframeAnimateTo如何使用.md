# 关键帧动画 keyframeAnimateTo 如何使用

## 问题描述
如何实现复杂的多阶段动画效果，如抖动、弹跳、摇摆等？

## 解决方案
使用 `keyframeAnimateTo` 关键帧动画，定义多个关键帧实现复杂的动画序列。

## 代码示例

### 抖动效果

```typescript
@Component
struct ShakeEffect {
  @State offsetX: number = 0
  
  // 抖动动画
  shake() {
    this.getUIContext().keyframeAnimateTo({
      iterations: 1,
      delay: 0
    }, [
      {
        duration: 50,
        event: () => { this.offsetX = -10 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = 10 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = -8 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = 8 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = -5 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = 5 }
      },
      {
        duration: 50,
        event: () => { this.offsetX = 0 }
      }
    ])
  }
  
  build() {
    Column({ space: 20 }) {
      // 抖动的输入框
      TextInput({ placeholder: '请输入密码' })
        .width('80%')
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .translate({ x: this.offsetX })
      
      Button('验证')
        .onClick(() => {
          // 验证失败时抖动
          this.shake()
        })
    }
    .width('100%')
    .padding(20)
  }
}
```

### 弹跳效果

```typescript
@Component
struct BounceEffect {
  @State scaleValue: number = 1
  @State translateY: number = 0
  
  // 弹跳动画
  bounce() {
    this.getUIContext().keyframeAnimateTo({ iterations: 1 }, [
      {
        duration: 100,
        event: () => {
          this.scaleValue = 0.9
          this.translateY = 0
        }
      },
      {
        duration: 150,
        curve: Curve.EaseOut,
        event: () => {
          this.scaleValue = 1.1
          this.translateY = -20
        }
      },
      {
        duration: 100,
        event: () => {
          this.scaleValue = 0.95
          this.translateY = 0
        }
      },
      {
        duration: 100,
        curve: Curve.EaseOut,
        event: () => {
          this.scaleValue = 1.05
          this.translateY = -8
        }
      },
      {
        duration: 100,
        event: () => {
          this.scaleValue = 1
          this.translateY = 0
        }
      }
    ])
  }
  
  build() {
    Column() {
      // 弹跳的按钮
      Column() {
        Image($r('app.media.ic_fish'))
          .width(60)
          .height(60)
      }
      .width(80)
      .height(80)
      .borderRadius(40)
      .backgroundColor($r('app.color.primary'))
      .justifyContent(FlexAlign.Center)
      .scale({ x: this.scaleValue, y: this.scaleValue })
      .translate({ y: this.translateY })
      .onClick(() => this.bounce())
      
      Text('点击弹跳')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
    }
  }
}
```

### 心跳效果

```typescript
@Component
struct HeartbeatEffect {
  @State scale: number = 1
  private isAnimating: boolean = false
  
  startHeartbeat() {
    if (this.isAnimating) return
    this.isAnimating = true
    
    const animate = () => {
      this.getUIContext().keyframeAnimateTo({
        iterations: 1,
        onFinish: () => {
          if (this.isAnimating) {
            animate()
          }
        }
      }, [
        {
          duration: 100,
          event: () => { this.scale = 1.2 }
        },
        {
          duration: 100,
          event: () => { this.scale = 1 }
        },
        {
          duration: 100,
          event: () => { this.scale = 1.15 }
        },
        {
          duration: 200,
          event: () => { this.scale = 1 }
        },
        {
          duration: 500,
          event: () => { this.scale = 1 }
        }
      ])
    }
    
    animate()
  }
  
  stopHeartbeat() {
    this.isAnimating = false
  }
  
  build() {
    Column({ space: 20 }) {
      // 心跳图标
      Text('❤️')
        .fontSize(60)
        .scale({ x: this.scale, y: this.scale })
      
      Row({ space: 12 }) {
        Button('开始')
          .onClick(() => this.startHeartbeat())
          .backgroundColor($r('app.color.primary'))
        
        Button('停止')
          .onClick(() => this.stopHeartbeat())
          .backgroundColor('#ef4444')
      }
    }
  }
}
```

### 摇摆效果（铃铛）

```typescript
@Component
struct SwingEffect {
  @State rotate: number = 0
  
  swing() {
    this.getUIContext().keyframeAnimateTo({
      iterations: 3  // 摇摆3次
    }, [
      {
        duration: 100,
        event: () => { this.rotate = 15 }
      },
      {
        duration: 100,
        event: () => { this.rotate = -15 }
      },
      {
        duration: 100,
        event: () => { this.rotate = 10 }
      },
      {
        duration: 100,
        event: () => { this.rotate = -10 }
      },
      {
        duration: 100,
        event: () => { this.rotate = 5 }
      },
      {
        duration: 100,
        event: () => { this.rotate = 0 }
      }
    ])
  }
  
  build() {
    Column() {
      // 摇摆的铃铛
      Image($r('app.media.ic_notification'))
        .width(40)
        .height(40)
        .fillColor('#f97316')
        .rotate({ angle: this.rotate, centerX: '50%', centerY: 0 })
        .onClick(() => this.swing())
    }
  }
}
```

### 打字机效果

```typescript
@Component
struct TypewriterEffect {
  @State displayText: string = ''
  private fullText: string = '欢迎使用养鱼宝，您的智能养鱼助手！'
  
  startTyping() {
    this.displayText = ''
    const chars = this.fullText.split('')
    
    const keyframes = chars.map((char, index) => ({
      duration: 80,
      event: () => {
        this.displayText = this.fullText.substring(0, index + 1)
      }
    }))
    
    this.getUIContext().keyframeAnimateTo({ iterations: 1 }, keyframes)
  }
  
  build() {
    Column({ space: 20 }) {
      Text(this.displayText + '|')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('80%')
        .minHeight(48)
      
      Button('开始打字')
        .onClick(() => this.startTyping())
    }
    .padding(20)
  }
}
```

### 加载动画（三点跳动）

```typescript
@Component
struct LoadingDots {
  @State dot1Y: number = 0
  @State dot2Y: number = 0
  @State dot3Y: number = 0
  
  aboutToAppear() {
    this.startAnimation()
  }
  
  startAnimation() {
    // 第一个点
    this.animateDot(1)
    // 第二个点延迟
    setTimeout(() => this.animateDot(2), 150)
    // 第三个点延迟
    setTimeout(() => this.animateDot(3), 300)
  }
  
  animateDot(dotIndex: number) {
    const animate = () => {
      this.getUIContext().keyframeAnimateTo({
        iterations: 1,
        onFinish: () => animate()
      }, [
        {
          duration: 200,
          curve: Curve.EaseOut,
          event: () => {
            if (dotIndex === 1) this.dot1Y = -12
            else if (dotIndex === 2) this.dot2Y = -12
            else this.dot3Y = -12
          }
        },
        {
          duration: 200,
          curve: Curve.EaseIn,
          event: () => {
            if (dotIndex === 1) this.dot1Y = 0
            else if (dotIndex === 2) this.dot2Y = 0
            else this.dot3Y = 0
          }
        },
        {
          duration: 400,
          event: () => {}  // 等待其他点
        }
      ])
    }
    animate()
  }
  
  build() {
    Row({ space: 8 }) {
      Circle()
        .width(10)
        .height(10)
        .fill($r('app.color.primary'))
        .translate({ y: this.dot1Y })
      
      Circle()
        .width(10)
        .height(10)
        .fill($r('app.color.primary'))
        .translate({ y: this.dot2Y })
      
      Circle()
        .width(10)
        .height(10)
        .fill($r('app.color.primary'))
        .translate({ y: this.dot3Y })
    }
    .height(30)
    .alignItems(VerticalAlign.Center)
  }
}
```

## 关键点说明

1. **keyframeAnimateTo**：关键帧动画 API
   - `iterations`：动画重复次数，-1 为无限
   - `delay`：动画延迟
   - `onFinish`：动画完成回调

2. **关键帧数组**：每个关键帧包含
   - `duration`：该帧持续时间
   - `curve`：动画曲线（可选）
   - `event`：状态变化函数

3. **getUIContext()**：获取 UI 上下文调用动画

## 适用场景
- 输入验证失败抖动
- 按钮点击反馈
- 通知提醒动画
- 加载状态指示
- 成就解锁动画
