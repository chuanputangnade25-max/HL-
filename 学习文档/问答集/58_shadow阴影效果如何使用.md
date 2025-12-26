# HarmonyOS shadow阴影效果如何使用？视觉层次开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要给卡片添加阴影效果
- 不清楚shadow的参数配置
- 希望了解阴影效果的最佳实践

## 期望获取的帮助

希望了解HarmonyOS shadow属性的使用方法，提升界面视觉层次

---

## 解决方案

### 1. 基础阴影

arkts
@Entry
@Component
struct BasicShadowDemo {
  build() {
    Column({ space: 24 }) {
      // 轻微阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .shadow({ radius: 8, color: '#00000010', offsetY: 2 })

      // 中等阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .shadow({ radius: 16, color: '#00000015', offsetY: 4 })

      // 强阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .shadow({ radius: 24, color: '#00000020', offsetY: 8 })
    }
    .padding(24)
  }
}
```

### 2. 主题色阴影

arkts
@Entry
@Component
struct ColorShadowDemo {
  build() {
    Column({ space: 24 }) {
      // 主色调阴影
      Button('主按钮')
        .width(200)
        .height(48)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(24)
        .shadow({ radius: 16, color: '#36e27b40', offsetY: 6 })

      // 蓝色阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor('#3b82f6')
        .borderRadius(16)
        .shadow({ radius: 16, color: '#3b82f640', offsetY: 6 })

      // 红色阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor('#ef4444')
        .borderRadius(16)
        .shadow({ radius: 16, color: '#ef444440', offsetY: 6 })
    }
    .padding(24)
  }
}
```

### 3. 卡片悬浮效果

arkts
@Entry
@Component
struct HoverCardDemo {
  @State isPressed: boolean = false

  build() {
    Column() {
      Column() {
        Text('可点击卡片')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
      }
      .width(200)
      .height(120)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)
      .shadow({
        radius: this.isPressed ? 8 : 20,
        color: '#00000015',
        offsetY: this.isPressed ? 2 : 8
      })
      .scale({ x: this.isPressed ? 0.98 : 1, y: this.isPressed ? 0.98 : 1 })
      .animation({ duration: 150 })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.isPressed = true
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.isPressed = false
        }
      })
    }
    .padding(24)
  }
}
```

### 4. 悬浮按钮阴影

arkts
@Entry
@Component
struct FloatingButtonDemo {
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      // 内容
      Column()
        .width('100%')
        .height('100%')

      // 悬浮按钮
      Button() {
        Image($r('app.media.ic_add'))
          .width(24)
          .height(24)
          .fillColor(Color.White)
      }
      .width(56)
      .height(56)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(28)
      .shadow({ radius: 12, color: '#36e27b50', offsetY: 4 })
      .margin({ right: 16, bottom: 80 })
    }
  }
}
```

### 5. 内阴影效果（模拟）

arkts
@Entry
@Component
struct InnerShadowDemo {
  build() {
    Column() {
      // 使用渐变模拟内阴影
      Column()
        .width(200)
        .height(100)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .linearGradient({
          angle: 180,
          colors: [
            ['#00000008', 0],
            ['#00000000', 0.1],
            ['#00000000', 0.9],
            ['#00000005', 1]
          ]
        })
    }
    .padding(24)
  }
}
```

### 6. shadow参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| radius | number | 模糊半径 |
| color | string | 阴影颜色 |
| offsetX | number | X轴偏移 |
| offsetY | number | Y轴偏移 |
| fill | boolean | 是否填充 |

### 7. 阴影颜色建议

| 场景 | 颜色 | 说明 |
|------|------|------|
| 深色主题 | #00000010~20 | 低透明度黑色 |
| 主色按钮 | #36e27b40 | 主色40%透明度 |
| 功能色卡片 | 对应色40% | 与背景色呼应 |

### 8. 阴影层级规范

| 层级 | radius | offsetY | 适用场景 |
|------|--------|---------|----------|
| 轻微 | 8 | 2 | 列表项 |
| 中等 | 16 | 4 | 卡片 |
| 强 | 24 | 8 | 弹窗、悬浮 |

---

**关键点：** radius控制模糊程度，offsetY控制垂直偏移，color使用低透明度颜色，主色按钮用主色阴影
