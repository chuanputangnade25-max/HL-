# HarmonyOS Divider分隔线如何使用？界面分隔组件指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在列表或区块间添加分隔线
- 不清楚Divider的使用方法
- 希望了解分隔线的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Divider组件的使用方法，实现界面分隔效果

---

## 解决方案

### 1. 基础分隔线

arkts
@Entry
@Component
struct BasicDividerDemo {
  build() {
    Column({ space: 16 }) {
      Text('上方内容')
      
      Divider()
        .color($r('app.color.divider'))
      
      Text('下方内容')
    }
    .padding(16)
  }
}
```

### 2. 自定义样式分隔线

arkts
@Entry
@Component
struct StyledDividerDemo {
  build() {
    Column({ space: 16 }) {
      // 细分隔线
      Divider()
        .strokeWidth(0.5)
        .color($r('app.color.divider'))

      // 粗分隔线
      Divider()
        .strokeWidth(8)
        .color($r('app.color.background'))

      // 虚线
      Divider()
        .strokeWidth(1)
        .color($r('app.color.divider'))
        .lineCap(LineCapStyle.Round)
    }
    .padding(16)
  }
}
```

### 3. 列表分隔线

arkts
@Entry
@Component
struct ListDividerDemo {
  @State items: string[] = ['设置项1', '设置项2', '设置项3', '设置项4']

  build() {
    Column() {
      ForEach(this.items, (item: string, index: number) => {
        Column() {
          Row() {
            Text(item)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
            Blank()
            Image($r('app.media.ic_arrow_right'))
              .width(20)
              .height(20)
              .fillColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(16)

          // 最后一项不显示分隔线
          if (index < this.items.length - 1) {
            Divider()
              .color($r('app.color.divider'))
              .margin({ left: 16 })  // 左侧缩进
          }
        }
      })
    }
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin(16)
  }
}
```

### 4. 带图标的列表分隔

arkts
@Entry
@Component
struct IconListDividerDemo {
  @State items: SettingItem[] = [
    { icon: $r('app.media.ic_notification'), title: '通知设置' },
    { icon: $r('app.media.ic_privacy'), title: '隐私设置' },
    { icon: $r('app.media.ic_about'), title: '关于我们' }
  ]

  build() {
    Column() {
      ForEach(this.items, (item: SettingItem, index: number) => {
        Column() {
          Row() {
            Image(item.icon)
              .width(24)
              .height(24)
              .fillColor($r('app.color.text_primary'))
            Text(item.title)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 12 })
            Blank()
            Image($r('app.media.ic_arrow_right'))
              .width(20)
              .height(20)
              .fillColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(16)

          if (index < this.items.length - 1) {
            Divider()
              .color($r('app.color.divider'))
              .margin({ left: 52 })  // 对齐文字起始位置
          }
        }
      })
    }
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}

interface SettingItem {
  icon: Resource
  title: string
}
```

### 5. 垂直分隔线

arkts
@Entry
@Component
struct VerticalDividerDemo {
  build() {
    Row() {
      Column() {
        Text('3').fontSize(24).fontWeight(FontWeight.Bold)
        Text('鱼缸').fontSize(12).fontColor($r('app.color.text_secondary'))
      }
      .layoutWeight(1)

      Divider()
        .vertical(true)
        .height(40)
        .color($r('app.color.divider'))

      Column() {
        Text('12').fontSize(24).fontWeight(FontWeight.Bold)
        Text('鱼只').fontSize(12).fontColor($r('app.color.text_secondary'))
      }
      .layoutWeight(1)

      Divider()
        .vertical(true)
        .height(40)
        .color($r('app.color.divider'))

      Column() {
        Text('85').fontSize(24).fontWeight(FontWeight.Bold)
        Text('评分').fontSize(12).fontColor($r('app.color.text_secondary'))
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
```

### 6. 区块分隔

arkts
@Entry
@Component
struct SectionDividerDemo {
  build() {
    Column() {
      // 区块1
      Column() {
        Text('基本设置')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 16, top: 16, bottom: 8 })
        
        Column() {
          Text('设置项1').padding(16)
          Divider().color($r('app.color.divider')).margin({ left: 16 })
          Text('设置项2').padding(16)
        }
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16 })
      }

      // 区块分隔（使用空白或粗分隔线）
      Row().height(24)

      // 区块2
      Column() {
        Text('高级设置')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 16, top: 16, bottom: 8 })
        
        Column() {
          Text('设置项3').padding(16)
          Divider().color($r('app.color.divider')).margin({ left: 16 })
          Text('设置项4').padding(16)
        }
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16 })
      }
    }
  }
}
```

### 7. Divider属性说明

| 属性 | 类型 | 说明 |
|------|------|------|
| vertical | boolean | 是否垂直 |
| color | ResourceColor | 颜色 |
| strokeWidth | Length | 粗细 |
| lineCap | LineCapStyle | 端点样式 |

### 8. 使用建议

| 场景 | 建议 |
|------|------|
| 列表项 | 左侧缩进对齐内容 |
| 区块间 | 使用空白或粗分隔 |
| 统计数据 | 垂直分隔线 |
| 最后一项 | 不显示分隔线 |

---

**关键点：** margin实现缩进对齐，vertical(true)垂直分隔，最后一项不显示分隔线
