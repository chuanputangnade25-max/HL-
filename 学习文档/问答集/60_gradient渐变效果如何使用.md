# HarmonyOS gradient渐变效果如何使用？渐变背景开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现渐变背景效果
- 不清楚线性渐变和径向渐变的区别
- 希望了解渐变效果的最佳实践

## 期望获取的帮助

希望了解HarmonyOS渐变效果的使用方法，提升界面视觉效果

---

## 解决方案

### 1. 线性渐变

arkts
@Entry
@Component
struct LinearGradientDemo {
  build() {
    Column({ space: 16 }) {
      // 垂直渐变
      Column()
        .width(200)
        .height(100)
        .linearGradient({
          angle: 180,  // 从上到下
          colors: [
            ['#36e27b', 0],
            ['#14b8a6', 1]
          ]
        })
        .borderRadius(12)

      // 水平渐变
      Column()
        .width(200)
        .height(100)
        .linearGradient({
          angle: 90,  // 从左到右
          colors: [
            ['#3b82f6', 0],
            ['#a855f7', 1]
          ]
        })
        .borderRadius(12)

      // 对角渐变
      Column()
        .width(200)
        .height(100)
        .linearGradient({
          angle: 135,  // 左上到右下
          colors: [
            ['#f97316', 0],
            ['#ef4444', 1]
          ]
        })
        .borderRadius(12)
    }
    .padding(16)
  }
}
```

### 2. 多色渐变

arkts
@Entry
@Component
struct MultiColorGradientDemo {
  build() {
    Column() {
      Column()
        .width('100%')
        .height(150)
        .linearGradient({
          angle: 90,
          colors: [
            ['#36e27b', 0],
            ['#14b8a6', 0.33],
            ['#3b82f6', 0.66],
            ['#a855f7', 1]
          ]
        })
        .borderRadius(16)
    }
    .padding(16)
  }
}
```

### 3. 径向渐变

arkts
@Entry
@Component
struct RadialGradientDemo {
  build() {
    Column({ space: 16 }) {
      // 中心发散
      Column()
        .width(200)
        .height(200)
        .radialGradient({
          center: ['50%', '50%'],
          radius: '50%',
          colors: [
            ['#36e27b', 0],
            ['#112117', 1]
          ]
        })
        .borderRadius(100)

      // 偏移中心
      Column()
        .width(200)
        .height(200)
        .radialGradient({
          center: ['30%', '30%'],
          radius: '70%',
          colors: [
            ['#ffffff30', 0],
            ['#00000000', 1]
          ]
        })
        .borderRadius(100)
    }
    .padding(16)
  }
}
```

### 4. 渐变按钮

arkts
@Entry
@Component
struct GradientButtonDemo {
  build() {
    Column({ space: 16 }) {
      // 主色渐变按钮
      Button() {
        Text('渐变按钮')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width(200)
      .height(48)
      .linearGradient({
        angle: 90,
        colors: [
          ['#36e27b', 0],
          ['#22c55e', 1]
        ]
      })
      .borderRadius(24)
      .shadow({ radius: 12, color: '#36e27b40', offsetY: 4 })
    }
    .padding(16)
  }
}
```

### 5. 渐变卡片背景

arkts
@Entry
@Component
struct GradientCardDemo {
  build() {
    Column() {
      Stack() {
        // 渐变背景
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 135,
            colors: [
              ['#36e27b20', 0],
              ['#14b8a610', 1]
            ]
          })

        // 内容
        Column() {
          Text('综合评分')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text('85')
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
            .margin({ top: 8 })
          Text('良好')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .padding(20)
      }
      .width('100%')
      .height(150)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .padding(16)
  }
}
```

### 6. 光晕效果

arkts
@Entry
@Component
struct GlowEffectDemo {
  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 光晕
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({
          center: ['50%', '40%'],
          radius: '50%',
          colors: [
            ['#36e27b15', 0],
            ['#36e27b08', 0.4],
            ['#00000000', 1]
          ]
        })
    }
  }
}
```

### 7. 渐变参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| angle | number | 线性渐变角度（0-360） |
| center | [string, string] | 径向渐变中心 |
| radius | string | 径向渐变半径 |
| colors | [string, number][] | 颜色和位置数组 |

### 8. 角度方向参考

| 角度 | 方向 |
|------|------|
| 0 | 从下到上 |
| 90 | 从左到右 |
| 180 | 从上到下 |
| 270 | 从右到左 |
| 135 | 左上到右下 |
| 45 | 左下到右上 |

---

**关键点：** linearGradient线性渐变，radialGradient径向渐变，colors数组定义颜色和位置
