# HarmonyOS blur模糊效果如何使用？毛玻璃效果开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现毛玻璃背景效果
- 不清楚blur和backgroundBlurStyle的区别
- 希望了解模糊效果的最佳实践

## 期望获取的帮助

希望了解HarmonyOS模糊效果的使用方法，实现毛玻璃视觉效果

---

## 解决方案

### 1. 基础模糊

arkts
@Entry
@Component
struct BasicBlurDemo {
  build() {
    Stack() {
      // 背景图
      Image($r('app.media.background'))
        .width('100%')
        .height('100%')

      // 模糊层
      Column()
        .width(200)
        .height(150)
        .backgroundColor('#ffffff20')
        .borderRadius(16)
        .blur(20)  // 模糊值
    }
  }
}
```

### 2. 背景模糊样式

arkts
@Entry
@Component
struct BackgroundBlurDemo {
  build() {
    Stack() {
      // 背景
      Image($r('app.media.background'))
        .width('100%')
        .height('100%')

      // 毛玻璃卡片
      Column() {
        Text('毛玻璃效果')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
      }
      .width(200)
      .height(150)
      .backgroundColor($r('app.color.surface'))
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)
    }
  }
}
```

### 3. 导航栏毛玻璃

arkts
@Entry
@Component
struct NavBarBlurDemo {
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 内容
      Scroll() {
        Column() {
          ForEach(Array.from({ length: 20 }), (_, index: number) => {
            Text(`项目 ${index + 1}`)
              .padding(16)
              .width('100%')
          })
        }
      }
      .padding({ top: 56 })

      // 毛玻璃导航栏
      Row() {
        Text('标题')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.surface'))
      .backgroundBlurStyle(BlurStyle.Thin)
      .opacity(0.9)
    }
  }
}
```

### 4. 底部TabBar毛玻璃

arkts
@Entry
@Component
struct TabBarBlurDemo {
  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 内容
      Column() {
        Text('页面内容')
      }
      .width('100%')
      .height('100%')

      // 毛玻璃TabBar
      Row() {
        ForEach(['首页', '百科', '提醒', '我的'], (item: string) => {
          Column() {
            Text(item)
              .fontSize(12)
          }
          .layoutWeight(1)
          .height(56)
          .justifyContent(FlexAlign.Center)
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .backgroundBlurStyle(BlurStyle.Regular)
      .opacity(0.95)
    }
  }
}
```

### 5. 弹窗背景模糊

arkts
@Entry
@Component
struct DialogBlurDemo {
  @State showDialog: boolean = false

  build() {
    Stack() {
      // 页面内容
      Column() {
        Button('打开弹窗')
          .onClick(() => { this.showDialog = true })
      }

      // 弹窗
      if (this.showDialog) {
        // 模糊遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#00000060')
          .backdropBlur(10)
          .onClick(() => { this.showDialog = false })

        // 弹窗内容
        Column() {
          Text('弹窗内容')
            .fontSize(16)
          Button('关闭')
            .margin({ top: 16 })
            .onClick(() => { this.showDialog = false })
        }
        .width('80%')
        .padding(24)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
      }
    }
  }
}
```

### 6. BlurStyle类型

| 类型 | 效果 | 适用场景 |
|------|------|----------|
| Thin | 轻微模糊 | 导航栏 |
| Regular | 中等模糊 | TabBar、卡片 |
| Thick | 强模糊 | 弹窗背景 |
| BACKGROUND_THIN | 背景轻模糊 | 半透明背景 |
| BACKGROUND_REGULAR | 背景中模糊 | 毛玻璃卡片 |
| BACKGROUND_THICK | 背景强模糊 | 遮罩层 |

### 7. blur vs backgroundBlurStyle

| 特性 | blur | backgroundBlurStyle |
|------|------|---------------------|
| 作用对象 | 元素本身 | 元素背后内容 |
| 参数 | 数值 | BlurStyle枚举 |
| 性能 | 较低 | 较高（系统优化） |
| 适用场景 | 图片模糊 | 毛玻璃效果 |

### 8. 性能优化建议

| 建议 | 说明 |
|------|------|
| 优先用BlurStyle | 系统优化，性能更好 |
| 控制模糊范围 | 避免大面积模糊 |
| 配合opacity | 降低透明度减少计算 |
| 避免动态模糊 | 不要频繁改变模糊值 |

---

**关键点：** backgroundBlurStyle实现毛玻璃效果，blur模糊元素本身，配合opacity提升效果
