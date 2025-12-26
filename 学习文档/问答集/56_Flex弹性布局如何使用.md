# HarmonyOS Flex弹性布局如何使用？自适应布局开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现自动换行的标签布局
- 不清楚Flex的使用方法
- 希望了解弹性布局的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Flex组件的使用方法，实现灵活的自适应布局

---

## 解决方案

### 1. 基础Flex布局

arkts
@Entry
@Component
struct BasicFlexDemo {
  build() {
    Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.SpaceBetween }) {
      Text('项目1').padding(8).backgroundColor($r('app.color.surface'))
      Text('项目2').padding(8).backgroundColor($r('app.color.surface'))
      Text('项目3').padding(8).backgroundColor($r('app.color.surface'))
    }
    .width('100%')
    .padding(16)
  }
}
```

### 2. 自动换行标签

arkts
@Entry
@Component
struct TagWrapDemo {
  @State tags: string[] = ['小型鱼', '热带鱼', '群游', '易养', '观赏性强', '适合新手']

  build() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.tags, (tag: string) => {
        Text(tag)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#36e27b20')
          .borderRadius(14)
          .margin({ right: 8, bottom: 8 })
      })
    }
    .width('100%')
    .padding(16)
  }
}
```

### 3. 搜索历史标签

arkts
@Entry
@Component
struct SearchHistoryDemo {
  @State history: string[] = ['孔雀鱼', '斑马鱼', '红绿灯', '神仙鱼', '金鱼', '锦鲤']

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('搜索历史')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Text('清空')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .onClick(() => { this.history = [] })
      }
      .width('100%')

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.history, (item: string, index: number) => {
          Row({ space: 4 }) {
            Text(item)
              .fontSize(13)
              .fontColor($r('app.color.text_primary'))
            Image($r('app.media.ic_close'))
              .width(12)
              .height(12)
              .fillColor($r('app.color.text_secondary'))
              .onClick(() => {
                this.history = this.history.filter((_, i) => i !== index)
              })
          }
          .padding({ left: 12, right: 8, top: 6, bottom: 6 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(14)
          .margin({ right: 8, bottom: 8 })
        })
      }
    }
    .padding(16)
  }
}
```

### 4. 图片网格

arkts
@Entry
@Component
struct ImageGridDemo {
  @State images: string[] = Array.from({ length: 9 }, (_, i) => `image_${i}`)

  build() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
      ForEach(this.images, (item: string, index: number) => {
        Column()
          .width('31%')
          .aspectRatio(1)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .margin({ bottom: '3%' })
      })
    }
    .width('100%')
    .padding(16)
  }
}
```

### 5. 筛选条件

arkts
@Entry
@Component
struct FilterDemo {
  @State selectedTags: string[] = []
  private allTags: string[] = ['淡水鱼', '海水鱼', '热带鱼', '冷水鱼', '小型', '中型', '大型']

  build() {
    Column({ space: 16 }) {
      Text('筛选条件')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.allTags, (tag: string) => {
          Text(tag)
            .fontSize(13)
            .fontColor(this.selectedTags.includes(tag) 
              ? Color.White 
              : $r('app.color.text_primary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor(this.selectedTags.includes(tag) 
              ? $r('app.color.primary') 
              : $r('app.color.surface'))
            .borderRadius(16)
            .margin({ right: 8, bottom: 8 })
            .onClick(() => {
              if (this.selectedTags.includes(tag)) {
                this.selectedTags = this.selectedTags.filter(t => t !== tag)
              } else {
                this.selectedTags = [...this.selectedTags, tag]
              }
            })
        })
      }
    }
    .padding(16)
  }
}
```

### 6. Flex属性说明

| 属性 | 值 | 说明 |
|------|-----|------|
| direction | Row/Column | 主轴方向 |
| wrap | Wrap/NoWrap | 是否换行 |
| justifyContent | Start/Center/End/SpaceBetween/SpaceAround | 主轴对齐 |
| alignItems | Start/Center/End/Stretch | 交叉轴对齐 |
| alignContent | Start/Center/End/SpaceBetween | 多行对齐 |

### 7. Flex vs Row/Column

| 特性 | Flex | Row/Column |
|------|------|------------|
| 换行 | 支持wrap | 不支持 |
| 灵活性 | 更高 | 较低 |
| 性能 | 略低 | 较高 |
| 适用场景 | 动态标签、网格 | 固定布局 |

### 8. 使用建议

| 场景 | 推荐 |
|------|------|
| 标签云 | Flex + wrap |
| 固定行 | Row |
| 固定列 | Column |
| 图片网格 | Flex + wrap |
| 筛选条件 | Flex + wrap |

---

**关键点：** wrap: FlexWrap.Wrap启用自动换行，justifyContent控制主轴对齐，适合动态数量的标签布局
