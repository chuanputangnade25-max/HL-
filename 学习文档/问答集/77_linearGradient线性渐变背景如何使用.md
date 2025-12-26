# linearGradient 线性渐变背景如何使用

## 问题描述
如何实现组件的线性渐变背景效果？

## 解决方案
使用 `linearGradient` 属性设置线性渐变，通过 `direction` 或 `angle` 控制渐变方向，`colors` 定义渐变色值。

## 代码示例

### 基础用法

```typescript
@Component
struct GradientBasic {
  build() {
    Column({ space: 16 }) {
      // 从上到下渐变
      Column()
        .width('100%')
        .height(80)
        .borderRadius(12)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#36e27b', 0], ['#112117', 1]]
        })
      
      // 从左到右渐变
      Column()
        .width('100%')
        .height(80)
        .borderRadius(12)
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [['#3b82f6', 0], ['#a855f7', 1]]
        })
      
      // 对角线渐变（使用角度）
      Column()
        .width('100%')
        .height(80)
        .borderRadius(12)
        .linearGradient({
          angle: 135,  // 135度角
          colors: [['#f97316', 0], ['#ec4899', 1]]
        })
    }
    .width('100%')
    .padding(16)
  }
}
```

### 多色渐变

```typescript
@Component
struct MultiColorGradient {
  build() {
    Column({ space: 16 }) {
      // 三色渐变
      Column() {
        Text('彩虹渐变')
          .fontSize(16)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(100)
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          ['#ef4444', 0],      // 红
          ['#f97316', 0.2],    // 橙
          ['#eab308', 0.4],    // 黄
          ['#36e27b', 0.6],    // 绿
          ['#3b82f6', 0.8],    // 蓝
          ['#a855f7', 1]       // 紫
        ]
      })
      
      // 水质状态渐变条
      Column() {
        Row() {
          Text('差')
            .fontSize(10)
            .fontColor(Color.White)
          Blank()
          Text('优')
            .fontSize(10)
            .fontColor(Color.White)
        }
        .width('100%')
        .padding({ left: 8, right: 8 })
      }
      .width('100%')
      .height(24)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          ['#ef4444', 0],      // 差 - 红
          ['#f97316', 0.25],   // 较差 - 橙
          ['#eab308', 0.5],    // 一般 - 黄
          ['#36e27b', 0.75],   // 良好 - 绿
          ['#14b8a6', 1]       // 优秀 - 青
        ]
      })
    }
    .width('100%')
    .padding(16)
  }
}
```

### 卡片渐变背景

```typescript
@Component
struct GradientCard {
  build() {
    Column({ space: 16 }) {
      // 鱼缸状态卡片
      Column({ space: 12 }) {
        Row() {
          Text('🐟 客厅鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          
          Blank()
          
          Text('正常')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor('#ffffff30')
            .borderRadius(10)
        }
        .width('100%')
        
        Row({ space: 20 }) {
          Column({ space: 4 }) {
            Text('26°C')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('水温')
              .fontSize(12)
              .fontColor('#ffffffaa')
          }
          
          Column({ space: 4 }) {
            Text('7.2')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('pH值')
              .fontSize(12)
              .fontColor('#ffffffaa')
          }
          
          Column({ space: 4 }) {
            Text('8')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('鱼只')
              .fontSize(12)
              .fontColor('#ffffffaa')
          }
        }
      }
      .width('100%')
      .padding(20)
      .borderRadius(16)
      .linearGradient({
        angle: 135,
        colors: [['#36e27b', 0], ['#14b8a6', 1]]
      })
      
      // 警告卡片
      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Text('⚠️')
            .fontSize(20)
          Text('水温异常提醒')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        
        Text('当前水温 32°C，超出正常范围')
          .fontSize(14)
          .fontColor('#ffffffcc')
      }
      .width('100%')
      .padding(16)
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [['#ef4444', 0], ['#f97316', 1]]
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 动态渐变

```typescript
@Component
struct DynamicGradient {
  @State angle: number = 0
  @State color1: string = '#36e27b'
  @State color2: string = '#3b82f6'
  
  aboutToAppear() {
    // 渐变角度动画
    setInterval(() => {
      animateTo({ duration: 100 }, () => {
        this.angle = (this.angle + 2) % 360
      })
    }, 50)
  }
  
  build() {
    Column({ space: 20 }) {
      // 旋转渐变
      Column() {
        Text('动态渐变')
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width(200)
      .height(200)
      .borderRadius(100)
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        angle: this.angle,
        colors: [[this.color1, 0], [this.color2, 1]]
      })
      
      // 颜色选择
      Row({ space: 12 }) {
        ForEach(['#36e27b', '#3b82f6', '#a855f7', '#f97316', '#ef4444'], (color: string) => {
          Column()
            .width(32)
            .height(32)
            .borderRadius(16)
            .backgroundColor(color)
            .border({
              width: this.color1 === color ? 3 : 0,
              color: Color.White
            })
            .onClick(() => {
              this.color1 = color
            })
        })
      }
    }
    .width('100%')
    .padding(20)
  }
}
```

### 文字渐变效果

```typescript
@Component
struct GradientText {
  build() {
    Column({ space: 20 }) {
      // 使用 Stack + clip 实现文字渐变
      Stack() {
        // 渐变背景
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [['#36e27b', 0], ['#3b82f6', 0.5], ['#a855f7', 1]]
          })
        
        // 文字遮罩（需要特殊处理）
        Text('养鱼宝')
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Transparent)
      }
      .width(200)
      .height(60)
      
      // 简单方案：使用 Span 分段着色
      Text() {
        Span('养')
          .fontColor('#36e27b')
        Span('鱼')
          .fontColor('#14b8a6')
        Span('宝')
          .fontColor('#3b82f6')
      }
      .fontSize(36)
      .fontWeight(FontWeight.Bold)
    }
  }
}
```

### 按钮渐变

```typescript
@Component
struct GradientButton {
  @State isPressed: boolean = false
  
  build() {
    Column({ space: 16 }) {
      // 渐变按钮
      Column() {
        Text('立即体验')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
      }
      .width(200)
      .height(48)
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: this.isPressed 
          ? [['#2bc066', 0], ['#0f9488', 1]]  // 按下时颜色加深
          : [['#36e27b', 0], ['#14b8a6', 1]]
      })
      .shadow({
        radius: 12,
        color: '#36e27b40',
        offsetY: 4
      })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.isPressed = true
        } else if (event.type === TouchType.Up) {
          this.isPressed = false
        }
      })
      
      // 边框渐变效果（使用两层实现）
      Stack() {
        // 外层渐变
        Column()
          .width('100%')
          .height('100%')
          .borderRadius(24)
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [['#36e27b', 0], ['#3b82f6', 1]]
          })
        
        // 内层背景
        Column() {
          Text('渐变边框')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
        }
        .width('calc(100% - 4px)')
        .height('calc(100% - 4px)')
        .borderRadius(22)
        .backgroundColor($r('app.color.surface'))
        .justifyContent(FlexAlign.Center)
      }
      .width(200)
      .height(48)
    }
    .padding(20)
  }
}
```

## 关键点说明

1. **direction**：预设方向
   - `GradientDirection.Top/Bottom/Left/Right`
   - `GradientDirection.LeftTop/RightBottom` 等对角方向

2. **angle**：自定义角度（0-360度）
   - 0度：从下到上
   - 90度：从左到右
   - 180度：从上到下

3. **colors**：颜色数组
   - 格式：`[[颜色, 位置], ...]`
   - 位置：0-1 之间的小数

4. **repeating**：是否重复渐变

## 适用场景
- 卡片背景装饰
- 按钮高亮效果
- 状态指示条
- 品牌视觉元素
- 数据可视化
