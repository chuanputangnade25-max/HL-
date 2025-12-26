# HarmonyOS zIndex层级控制如何使用？元素堆叠顺序指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要控制元素的堆叠顺序
- 不清楚zIndex的使用方法
- 希望了解层级控制的最佳实践

## 期望获取的帮助

希望了解HarmonyOS zIndex属性的使用方法，正确控制元素层级

---

## 解决方案

### 1. 基础层级控制

arkts
@Entry
@Component
struct BasicZIndexDemo {
  build() {
    Stack() {
      // 底层
      Column()
        .width(150)
        .height(150)
        .backgroundColor('#ef4444')
        .zIndex(1)

      // 中层
      Column()
        .width(120)
        .height(120)
        .backgroundColor('#3b82f6')
        .zIndex(2)
        .position({ x: 30, y: 30 })

      // 顶层
      Column()
        .width(90)
        .height(90)
        .backgroundColor('#36e27b')
        .zIndex(3)
        .position({ x: 60, y: 60 })
    }
    .width('100%')
    .height(200)
  }
}
```

### 2. 弹窗层级

arkts
@Entry
@Component
struct DialogZIndexDemo {
  @State showDialog: boolean = false

  build() {
    Stack() {
      // 页面内容 - 底层
      Column() {
        Button('打开弹窗')
          .onClick(() => { this.showDialog = true })
      }
      .width('100%')
      .height('100%')
      .zIndex(1)

      // 弹窗遮罩 - 中层
      if (this.showDialog) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#00000060')
          .zIndex(100)
          .onClick(() => { this.showDialog = false })
      }

      // 弹窗内容 - 顶层
      if (this.showDialog) {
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
        .zIndex(101)
      }
    }
  }
}
```

### 3. Toast提示层级

arkts
@Entry
@Component
struct ToastZIndexDemo {
  @State showToast: boolean = false
  @State toastMessage: string = ''

  build() {
    Stack() {
      // 页面内容
      Column() {
        Button('显示提示')
          .onClick(() => {
            this.toastMessage = '操作成功'
            this.showToast = true
            setTimeout(() => { this.showToast = false }, 2000)
          })
      }
      .width('100%')
      .height('100%')
      .zIndex(1)

      // Toast - 最高层级
      if (this.showToast) {
        Text(this.toastMessage)
          .fontSize(14)
          .fontColor(Color.White)
          .padding({ left: 24, right: 24, top: 12, bottom: 12 })
          .backgroundColor('#000000CC')
          .borderRadius(20)
          .position({ x: '50%', y: '80%' })
          .translate({ x: '-50%' })
          .zIndex(9999)
      }
    }
  }
}
```

### 4. 悬浮元素层级

arkts
@Entry
@Component
struct FloatingZIndexDemo {
  build() {
    Stack() {
      // 列表内容
      List() {
        ForEach(Array.from({ length: 20 }), (_, index: number) => {
          ListItem() {
            Text(`项目 ${index + 1}`)
              .padding(16)
              .width('100%')
          }
        })
      }
      .zIndex(1)

      // 悬浮导航栏
      Row() {
        Text('标题')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16 })
      .backgroundColor($r('app.color.surface'))
      .position({ x: 0, y: 0 })
      .zIndex(10)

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
      .position({ x: '100%', y: '100%' })
      .translate({ x: -72, y: -140 })
      .zIndex(20)
    }
  }
}
```

### 5. 层级规范建议

| 层级范围 | 用途 |
|----------|------|
| 1-10 | 普通内容 |
| 10-50 | 悬浮导航、TabBar |
| 50-100 | 悬浮按钮 |
| 100-500 | 弹窗遮罩 |
| 500-1000 | 弹窗内容 |
| 1000+ | Toast、全局提示 |
| 9999 | 最高优先级提示 |

### 6. 动态层级

arkts
@Entry
@Component
struct DynamicZIndexDemo {
  @State selectedIndex: number = -1

  build() {
    Row({ space: -20 }) {  // 负间距实现重叠
      ForEach([0, 1, 2, 3], (index: number) => {
        Column()
          .width(60)
          .height(80)
          .backgroundColor(index === this.selectedIndex ? $r('app.color.primary') : $r('app.color.surface'))
          .borderRadius(8)
          .borderWidth(2)
          .borderColor($r('app.color.divider'))
          .zIndex(index === this.selectedIndex ? 10 : index)
          .scale({ x: index === this.selectedIndex ? 1.1 : 1, y: index === this.selectedIndex ? 1.1 : 1 })
          .animation({ duration: 200 })
          .onClick(() => {
            this.selectedIndex = index
          })
      })
    }
    .padding(24)
  }
}
```

### 7. zIndex注意事项

| 注意点 | 说明 |
|--------|------|
| 同级比较 | zIndex只在同级元素间比较 |
| 默认值 | 默认zIndex为0 |
| 负值 | 支持负值，会在默认层级下方 |
| 父子关系 | 子元素无法超过父元素的层级上下文 |

### 8. 常见问题

arkts
// ❌ 错误：子元素zIndex无法超过父元素上下文
Column() {
  Column().zIndex(9999)  // 无效，受父元素限制
}
.zIndex(1)

// ✅ 正确：使用同级元素
Stack() {
  Column().zIndex(1)
  Column().zIndex(9999)  // 有效
}
```

---

**关键点：** zIndex只在同级元素间比较，建议按功能分配层级范围，弹窗和Toast使用高层级
