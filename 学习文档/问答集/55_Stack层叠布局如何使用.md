# HarmonyOS Stack层叠布局如何使用？叠加效果开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现元素叠加效果
- 不清楚Stack的对齐方式
- 希望了解层叠布局的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Stack组件的使用方法，实现元素叠加效果

---

## 解决方案

### 1. 基础层叠

arkts
@Entry
@Component
struct BasicStackDemo {
  build() {
    Stack() {
      // 底层 - 背景
      Column()
        .width(200)
        .height(200)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

      // 顶层 - 内容
      Text('叠加内容')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
    }
  }
}
```

### 2. 对齐方式

arkts
@Entry
@Component
struct AlignmentStackDemo {
  build() {
    Column({ space: 16 }) {
      // 左上对齐
      Stack({ alignContent: Alignment.TopStart }) {
        Column().width(100).height(100).backgroundColor($r('app.color.surface'))
        Text('左上').fontSize(12)
      }

      // 居中对齐（默认）
      Stack({ alignContent: Alignment.Center }) {
        Column().width(100).height(100).backgroundColor($r('app.color.surface'))
        Text('居中').fontSize(12)
      }

      // 右下对齐
      Stack({ alignContent: Alignment.BottomEnd }) {
        Column().width(100).height(100).backgroundColor($r('app.color.surface'))
        Text('右下').fontSize(12)
      }
    }
  }
}
```

### 3. 图片叠加标签

arkts
@Entry
@Component
struct ImageOverlayDemo {
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 图片
      Image($r('app.media.fish_cover'))
        .width(200)
        .height(150)
        .objectFit(ImageFit.Cover)
        .borderRadius(12)

      // 标签
      Text('热门')
        .fontSize(10)
        .fontColor(Color.White)
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor($r('app.color.primary'))
        .borderRadius(4)
        .margin({ left: 8, top: 8 })
    }
  }
}
```

### 4. 头像角标

arkts
@Entry
@Component
struct AvatarBadgeDemo {
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      // 头像
      Image($r('app.media.avatar'))
        .width(60)
        .height(60)
        .borderRadius(30)

      // 在线状态
      Circle()
        .width(14)
        .height(14)
        .fill($r('app.color.primary'))
        .stroke(Color.White)
        .strokeWidth(2)
    }
  }
}
```

### 5. 加载遮罩

arkts
@Entry
@Component
struct LoadingOverlayDemo {
  @State isLoading: boolean = true

  build() {
    Stack() {
      // 内容
      Column() {
        Text('页面内容')
      }
      .width('100%')
      .height('100%')

      // 加载遮罩
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color($r('app.color.primary'))
          Text('加载中...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 16 })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#00000080')
        .justifyContent(FlexAlign.Center)
      }
    }
  }
}
```

### 6. 悬浮按钮

arkts
@Entry
@Component
struct FloatingButtonDemo {
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      // 列表内容
      List() {
        ForEach([1, 2, 3, 4, 5], (item: number) => {
          ListItem() {
            Text(`项目 ${item}`)
              .padding(16)
              .width('100%')
          }
        })
      }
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
      .shadow({ radius: 8, color: '#36e27b40', offsetY: 4 })
      .margin({ right: 16, bottom: 80 })
    }
  }
}
```

### 7. 环形进度条中心文字

arkts
@Entry
@Component
struct RingProgressDemo {
  @State progress: number = 75

  build() {
    Stack() {
      // 环形进度条
      Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
        .width(120)
        .height(120)
        .color($r('app.color.primary'))
        .backgroundColor('#36e27b20')
        .style({ strokeWidth: 12 })

      // 中心文字
      Column() {
        Text(`${this.progress}`)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('分')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
    }
  }
}
```

### 8. Alignment对齐方式

| 值 | 位置 |
|-----|------|
| TopStart | 左上 |
| Top | 上中 |
| TopEnd | 右上 |
| Start | 左中 |
| Center | 居中 |
| End | 右中 |
| BottomStart | 左下 |
| Bottom | 下中 |
| BottomEnd | 右下 |

### 9. zIndex控制层级

arkts
Stack() {
  Column().zIndex(1)  // 底层
  Column().zIndex(2)  // 中层
  Column().zIndex(3)  // 顶层
}
```

---

**关键点：** alignContent控制对齐方式，后声明的元素在上层，zIndex可调整层级顺序
