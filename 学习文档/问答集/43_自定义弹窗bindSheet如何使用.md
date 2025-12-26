# HarmonyOS bindSheet半模态弹窗如何使用？底部弹出面板指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现底部弹出的半屏面板
- 不清楚bindSheet的使用方法
- 希望了解半模态弹窗的最佳实践

## 期望获取的帮助

希望了解HarmonyOS bindSheet的使用方法，实现优雅的底部弹出面板

---

## 解决方案

### 1. 基础用法

arkts
@Entry
@Component
struct SheetDemo {
  @State isSheetShow: boolean = false

  @Builder
  SheetContent() {
    Column() {
      Text('底部面板内容')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      Text('这是一个半模态弹窗')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Button('关闭')
        .margin({ top: 24 })
        .onClick(() => {
          this.isSheetShow = false
        })
    }
    .width('100%')
    .padding(24)
  }

  build() {
    Column() {
      Button('打开面板')
        .onClick(() => {
          this.isSheetShow = true
        })
    }
    .width('100%')
    .height('100%')
    .bindSheet($$this.isSheetShow, this.SheetContent(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      showClose: true,
      title: { title: '设置' }
    })
  }
}
```

### 2. 不同高度模式

arkts
@Entry
@Component
struct SheetHeightDemo {
  @State isSheetShow: boolean = false
  @State sheetHeight: SheetSize | Length = SheetSize.MEDIUM

  @Builder
  SheetContent() {
    Column() {
      Text('面板内容')
    }
    .width('100%')
    .padding(24)
  }

  build() {
    Column({ space: 16 }) {
      Button('小面板')
        .onClick(() => {
          this.sheetHeight = SheetSize.SMALL  // 约1/3屏幕
          this.isSheetShow = true
        })

      Button('中面板')
        .onClick(() => {
          this.sheetHeight = SheetSize.MEDIUM  // 约1/2屏幕
          this.isSheetShow = true
        })

      Button('大面板')
        .onClick(() => {
          this.sheetHeight = SheetSize.LARGE  // 约2/3屏幕
          this.isSheetShow = true
        })

      Button('自定义高度')
        .onClick(() => {
          this.sheetHeight = 400  // 固定400px
          this.isSheetShow = true
        })
    }
    .bindSheet($$this.isSheetShow, this.SheetContent(), {
      height: this.sheetHeight,
      dragBar: true
    })
  }
}
```

### 3. 带列表的面板

arkts
@Entry
@Component
struct ListSheetDemo {
  @State isSheetShow: boolean = false
  @State selectedItem: string = ''

  private items: string[] = ['孔雀鱼', '斑马鱼', '红绿灯', '虎皮鱼', '神仙鱼']

  @Builder
  SheetContent() {
    Column() {
      Text('选择鱼种')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      List() {
        ForEach(this.items, (item: string) => {
          ListItem() {
            Row() {
              Text(item)
                .fontSize(16)
              Blank()
              if (this.selectedItem === item) {
                Image($r('app.media.ic_check'))
                  .width(20)
                  .height(20)
                  .fillColor($r('app.color.primary'))
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .onClick(() => {
              this.selectedItem = item
              this.isSheetShow = false
            })
          }
          .margin({ bottom: 8 })
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(24)
  }

  build() {
    Column() {
      Text(`已选择: ${this.selectedItem || '未选择'}`)
      
      Button('选择鱼种')
        .onClick(() => {
          this.isSheetShow = true
        })
    }
    .bindSheet($$this.isSheetShow, this.SheetContent(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      title: { title: '鱼种列表' }
    })
  }
}
```

### 4. 表单面板

arkts
@Entry
@Component
struct FormSheetDemo {
  @State isSheetShow: boolean = false
  @State fishName: string = ''
  @State fishCount: number = 1

  @Builder
  SheetContent() {
    Column({ space: 16 }) {
      // 名称输入
      Column() {
        Text('鱼种名称')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 })
        TextInput({ text: this.fishName, placeholder: '请输入名称' })
          .onChange((value: string) => {
            this.fishName = value
          })
      }
      .alignItems(HorizontalAlign.Start)

      // 数量选择
      Column() {
        Text('数量')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 })
        Row() {
          Button('-')
            .onClick(() => {
              if (this.fishCount > 1) this.fishCount--
            })
          Text(`${this.fishCount}`)
            .margin({ left: 16, right: 16 })
          Button('+')
            .onClick(() => {
              this.fishCount++
            })
        }
      }
      .alignItems(HorizontalAlign.Start)

      // 确认按钮
      Button('确认添加')
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.primary'))
        .margin({ top: 16 })
        .onClick(() => {
          console.info(`添加: ${this.fishName} x ${this.fishCount}`)
          this.isSheetShow = false
        })
    }
    .width('100%')
    .padding(24)
  }

  build() {
    Column() {
      Button('添加鱼只')
        .onClick(() => {
          this.fishName = ''
          this.fishCount = 1
          this.isSheetShow = true
        })
    }
    .bindSheet($$this.isSheetShow, this.SheetContent(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      showClose: true,
      title: { title: '添加鱼只' }
    })
  }
}
```

### 5. 配置选项说明

| 选项 | 类型 | 说明 |
|------|------|------|
| height | SheetSize \| Length | 面板高度 |
| dragBar | boolean | 是否显示拖拽条 |
| showClose | boolean | 是否显示关闭按钮 |
| title | { title: string } | 标题配置 |
| backgroundColor | ResourceColor | 背景色 |
| blurStyle | BlurStyle | 模糊效果 |

### 6. 样式自定义

arkts
.bindSheet($$this.isSheetShow, this.SheetContent(), {
  height: SheetSize.MEDIUM,
  dragBar: true,
  showClose: true,
  title: { title: '设置' },
  backgroundColor: $r('app.color.surface'),
  blurStyle: BlurStyle.Regular,
  maskColor: '#00000080'
})
```

### 7. 生命周期回调

arkts
.bindSheet($$this.isSheetShow, this.SheetContent(), {
  height: SheetSize.MEDIUM,
  onAppear: () => {
    console.info('面板出现')
  },
  onDisappear: () => {
    console.info('面板消失')
  },
  shouldDismiss: (sheetDismiss: SheetDismiss) => {
    // 返回true允许关闭，false阻止关闭
    return true
  }
})
```

---

**关键点：** 使用$$双向绑定控制显示，SheetSize控制高度，dragBar启用拖拽，适合底部操作面板场景
