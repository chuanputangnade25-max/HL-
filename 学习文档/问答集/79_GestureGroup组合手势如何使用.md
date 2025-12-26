# GestureGroup 组合手势如何使用

## 问题描述
如何实现多个手势的组合，如长按后拖拽、双指缩放等复杂交互？

## 解决方案
使用 `GestureGroup` 将多个手势组合，通过 `GestureMode` 控制手势的触发方式（顺序、并行、互斥）。

## 代码示例

### 顺序手势（长按后拖拽）

```typescript
@Component
struct SequenceGesture {
  @State offsetX: number = 0
  @State offsetY: number = 0
  @State isLongPressed: boolean = false
  @State scale: number = 1
  
  build() {
    Column() {
      // 可拖拽的卡片
      Column() {
        Text('🐟')
          .fontSize(40)
        Text(this.isLongPressed ? '拖拽中...' : '长按后拖拽')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8 })
      }
      .width(120)
      .height(120)
      .borderRadius(16)
      .backgroundColor($r('app.color.surface'))
      .justifyContent(FlexAlign.Center)
      .scale({ x: this.scale, y: this.scale })
      .translate({ x: this.offsetX, y: this.offsetY })
      .border({
        width: this.isLongPressed ? 2 : 0,
        color: $r('app.color.primary')
      })
      .gesture(
        GestureGroup(GestureMode.Sequence,
          // 第一步：长按
          LongPressGesture({ repeat: false, duration: 500 })
            .onAction(() => {
              this.isLongPressed = true
              this.scale = 1.1
            }),
          // 第二步：拖拽
          PanGesture()
            .onActionUpdate((event: GestureEvent) => {
              this.offsetX += event.offsetX
              this.offsetY += event.offsetY
            })
            .onActionEnd(() => {
              this.isLongPressed = false
              this.scale = 1
            })
        )
        .onCancel(() => {
          this.isLongPressed = false
          this.scale = 1
        })
      )
    }
    .width('100%')
    .height(400)
    .justifyContent(FlexAlign.Center)
  }
}
```

### 并行手势（缩放+旋转）

```typescript
@Component
struct ParallelGesture {
  @State scale: number = 1
  @State rotate: number = 0
  @State lastScale: number = 1
  @State lastRotate: number = 0
  
  build() {
    Column() {
      Image($r('app.media.fish_image'))
        .width(200)
        .height(200)
        .objectFit(ImageFit.Cover)
        .borderRadius(16)
        .scale({ x: this.scale, y: this.scale })
        .rotate({ angle: this.rotate })
        .gesture(
          GestureGroup(GestureMode.Parallel,
            // 缩放手势
            PinchGesture({ fingers: 2 })
              .onActionUpdate((event: GestureEvent) => {
                this.scale = this.lastScale * event.scale
              })
              .onActionEnd(() => {
                this.lastScale = this.scale
                // 限制缩放范围
                if (this.scale < 0.5) {
                  this.scale = 0.5
                  this.lastScale = 0.5
                } else if (this.scale > 3) {
                  this.scale = 3
                  this.lastScale = 3
                }
              }),
            // 旋转手势
            RotationGesture()
              .onActionUpdate((event: GestureEvent) => {
                this.rotate = this.lastRotate + event.angle
              })
              .onActionEnd(() => {
                this.lastRotate = this.rotate
              })
          )
        )
      
      // 重置按钮
      Button('重置')
        .margin({ top: 20 })
        .onClick(() => {
          animateTo({ duration: 300 }, () => {
            this.scale = 1
            this.lastScale = 1
            this.rotate = 0
            this.lastRotate = 0
          })
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
```

### 互斥手势（单击/双击/长按）

```typescript
@Component
struct ExclusiveGesture {
  @State message: string = '尝试不同手势'
  @State bgColor: string = '#1C2E24'
  
  build() {
    Column({ space: 20 }) {
      Column() {
        Text(this.message)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
      }
      .width(200)
      .height(200)
      .borderRadius(16)
      .backgroundColor(this.bgColor)
      .justifyContent(FlexAlign.Center)
      .gesture(
        GestureGroup(GestureMode.Exclusive,
          // 双击手势（优先级最高）
          TapGesture({ count: 2 })
            .onAction(() => {
              this.message = '双击！'
              this.bgColor = '#a855f7'
              this.resetAfterDelay()
            }),
          // 长按手势
          LongPressGesture({ duration: 800 })
            .onAction(() => {
              this.message = '长按！'
              this.bgColor = '#f97316'
              this.resetAfterDelay()
            }),
          // 单击手势（优先级最低）
          TapGesture({ count: 1 })
            .onAction(() => {
              this.message = '单击！'
              this.bgColor = '#36e27b'
              this.resetAfterDelay()
            })
        )
      )
      
      Text('单击 / 双击 / 长按')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
  
  resetAfterDelay() {
    setTimeout(() => {
      this.message = '尝试不同手势'
      this.bgColor = '#1C2E24'
    }, 1000)
  }
}
```

### 语音录制手势（长按+上滑取消）

```typescript
@Component
struct VoiceRecordGesture {
  @State isRecording: boolean = false
  @State isCanceling: boolean = false
  @State recordTime: number = 0
  private timer: number = -1
  
  build() {
    Column({ space: 20 }) {
      // 状态显示
      if (this.isRecording) {
        Column({ space: 8 }) {
          Text(this.isCanceling ? '松开取消' : `录音中 ${this.recordTime}s`)
            .fontSize(16)
            .fontColor(this.isCanceling ? '#ef4444' : $r('app.color.text_primary'))
          
          if (this.isCanceling) {
            Image($r('app.media.ic_cancel'))
              .width(40)
              .height(40)
              .fillColor('#ef4444')
          }
        }
        .padding(20)
        .backgroundColor(this.isCanceling ? '#ef444420' : $r('app.color.surface'))
        .borderRadius(16)
      }
      
      Blank()
      
      // 录音按钮
      Column() {
        Image($r('app.media.ic_mic'))
          .width(32)
          .height(32)
          .fillColor(this.isRecording ? Color.White : $r('app.color.primary'))
      }
      .width(64)
      .height(64)
      .borderRadius(32)
      .backgroundColor(this.isRecording ? $r('app.color.primary') : '#36e27b20')
      .justifyContent(FlexAlign.Center)
      .gesture(
        GestureGroup(GestureMode.Sequence,
          // 长按开始录音
          LongPressGesture({ duration: 300 })
            .onAction(() => {
              this.startRecording()
            }),
          // 拖拽判断是否取消
          PanGesture({ direction: PanDirection.Vertical })
            .onActionUpdate((event: GestureEvent) => {
              // 上滑超过80px显示取消
              this.isCanceling = event.offsetY < -80
            })
            .onActionEnd(() => {
              this.stopRecording(!this.isCanceling)
            })
        )
        .onCancel(() => {
          // 手势取消（如直接松开）
          this.stopRecording(true)
        })
      )
      
      Text('长按录音，上滑取消')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .justifyContent(FlexAlign.End)
  }
  
  startRecording() {
    this.isRecording = true
    this.recordTime = 0
    this.isCanceling = false
    
    this.timer = setInterval(() => {
      this.recordTime++
    }, 1000)
  }
  
  stopRecording(send: boolean) {
    clearInterval(this.timer)
    this.isRecording = false
    
    if (send && this.recordTime > 0) {
      promptAction.showToast({ message: `发送 ${this.recordTime}s 语音` })
    } else if (!send) {
      promptAction.showToast({ message: '已取消' })
    }
    
    this.isCanceling = false
    this.recordTime = 0
  }
}
```

### 图片查看器（缩放+拖拽）

```typescript
@Component
struct ImageViewer {
  @State scale: number = 1
  @State offsetX: number = 0
  @State offsetY: number = 0
  @State lastScale: number = 1
  @State lastOffsetX: number = 0
  @State lastOffsetY: number = 0
  
  build() {
    Column() {
      Image($r('app.media.fish_tank'))
        .width('100%')
        .height(300)
        .objectFit(ImageFit.Contain)
        .scale({ x: this.scale, y: this.scale })
        .translate({ x: this.offsetX, y: this.offsetY })
        .gesture(
          GestureGroup(GestureMode.Parallel,
            // 双指缩放
            PinchGesture({ fingers: 2 })
              .onActionUpdate((event: GestureEvent) => {
                this.scale = this.lastScale * event.scale
              })
              .onActionEnd(() => {
                // 限制缩放范围
                if (this.scale < 1) {
                  animateTo({ duration: 200 }, () => {
                    this.scale = 1
                    this.offsetX = 0
                    this.offsetY = 0
                  })
                  this.lastScale = 1
                  this.lastOffsetX = 0
                  this.lastOffsetY = 0
                } else if (this.scale > 4) {
                  this.scale = 4
                  this.lastScale = 4
                } else {
                  this.lastScale = this.scale
                }
              }),
            // 单指拖拽（仅在放大时有效）
            PanGesture()
              .onActionUpdate((event: GestureEvent) => {
                if (this.scale > 1) {
                  this.offsetX = this.lastOffsetX + event.offsetX
                  this.offsetY = this.lastOffsetY + event.offsetY
                }
              })
              .onActionEnd(() => {
                this.lastOffsetX = this.offsetX
                this.lastOffsetY = this.offsetY
              })
          )
        )
        // 双击放大/还原
        .gesture(
          TapGesture({ count: 2 })
            .onAction(() => {
              animateTo({ duration: 300 }, () => {
                if (this.scale > 1) {
                  this.scale = 1
                  this.offsetX = 0
                  this.offsetY = 0
                  this.lastScale = 1
                  this.lastOffsetX = 0
                  this.lastOffsetY = 0
                } else {
                  this.scale = 2
                  this.lastScale = 2
                }
              })
            })
        )
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
    .clip(true)
  }
}
```

## 关键点说明

1. **GestureMode**：手势组合模式
   - `Sequence`：顺序执行，前一个完成才触发下一个
   - `Parallel`：并行执行，同时响应多个手势
   - `Exclusive`：互斥执行，只响应一个手势

2. **手势优先级**：
   - 在 Exclusive 模式下，先定义的手势优先级更高
   - 双击优先于单击

3. **onCancel**：手势取消回调
   - 用于处理手势中断的情况

## 适用场景
- 语音消息录制
- 图片查看器
- 拖拽排序
- 地图交互
- 游戏操作
