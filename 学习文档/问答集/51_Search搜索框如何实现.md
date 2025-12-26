# HarmonyOS Search搜索框如何实现？搜索功能开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现搜索功能
- 不清楚Search组件的使用方法
- 希望了解搜索交互的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Search组件的使用方法，实现搜索功能

---

## 解决方案

### 1. 基础搜索框

arkts
@Entry
@Component
struct BasicSearchDemo {
  @State searchText: string = ''

  build() {
    Column() {
      Search({ value: this.searchText, placeholder: '搜索鱼种' })
        .width('100%')
        .height(44)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(22)
        .onChange((value: string) => {
          this.searchText = value
        })
        .onSubmit((value: string) => {
          console.info(`搜索: ${value}`)
        })
    }
    .padding(16)
  }
}
```

### 2. 自定义样式搜索框

arkts
@Entry
@Component
struct StyledSearchDemo {
  @State searchText: string = ''

  build() {
    Column() {
      Search({ value: this.searchText, placeholder: '搜索鱼种、工具...' })
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(24)
        .placeholderColor($r('app.color.text_secondary'))
        .placeholderFont({ size: 14 })
        .textFont({ size: 14 })
        .searchIcon({
          src: $r('app.media.ic_search'),
          size: 20,
          color: $r('app.color.text_secondary')
        })
        .cancelButton({
          style: CancelButtonStyle.INPUT,
          icon: { src: $r('app.media.ic_close'), size: 18 }
        })
        .onChange((value: string) => {
          this.searchText = value
        })
    }
    .padding(16)
  }
}
```

### 3. 搜索 + 结果列表

arkts
@Entry
@Component
struct SearchWithResultDemo {
  @State searchText: string = ''
  @State results: FishItem[] = []
  @State isSearching: boolean = false

  private allFishes: FishItem[] = [
    { id: 1, name: '孔雀鱼', category: '小型鱼' },
    { id: 2, name: '斑马鱼', category: '小型鱼' },
    { id: 3, name: '红绿灯', category: '灯科鱼' },
    { id: 4, name: '神仙鱼', category: '中型鱼' },
    { id: 5, name: '金鱼', category: '冷水鱼' }
  ]

  build() {
    Column() {
      // 搜索框
      Search({ value: this.searchText, placeholder: '搜索鱼种' })
        .width('100%')
        .height(44)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(22)
        .onChange((value: string) => {
          this.searchText = value
          this.doSearch(value)
        })

      // 搜索结果
      if (this.searchText.length > 0) {
        if (this.results.length > 0) {
          List({ space: 8 }) {
            ForEach(this.results, (item: FishItem) => {
              ListItem() {
                Row() {
                  Text(item.name).fontSize(16).fontColor($r('app.color.text_primary'))
                  Blank()
                  Text(item.category).fontSize(12).fontColor($r('app.color.text_secondary'))
                }
                .width('100%')
                .padding(16)
                .backgroundColor($r('app.color.surface'))
                .borderRadius(12)
              }
            })
          }
          .margin({ top: 16 })
        } else {
          Column() {
            Text('未找到相关结果')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(32)
        }
      }
    }
    .padding(16)
  }

  doSearch(keyword: string): void {
    if (keyword.length === 0) {
      this.results = []
      return
    }
    this.results = this.allFishes.filter(fish => 
      fish.name.includes(keyword) || fish.category.includes(keyword)
    )
  }
}

interface FishItem {
  id: number
  name: string
  category: string
}
```

### 4. 搜索历史

arkts
@Entry
@Component
struct SearchHistoryDemo {
  @State searchText: string = ''
  @State history: string[] = ['孔雀鱼', '斑马鱼', '水草']
  @State showHistory: boolean = true

  build() {
    Column() {
      Search({ value: this.searchText, placeholder: '搜索' })
        .width('100%')
        .height(44)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(22)
        .onFocus(() => { this.showHistory = true })
        .onChange((value: string) => {
          this.searchText = value
          this.showHistory = value.length === 0
        })
        .onSubmit((value: string) => {
          this.addToHistory(value)
          this.showHistory = false
        })

      // 搜索历史
      if (this.showHistory && this.history.length > 0) {
        Column() {
          Row() {
            Text('搜索历史').fontSize(14).fontColor($r('app.color.text_secondary'))
            Blank()
            Text('清空').fontSize(12).fontColor($r('app.color.text_secondary'))
              .onClick(() => { this.history = [] })
          }
          .width('100%')
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.history, (item: string) => {
              Text(item)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor($r('app.color.surface'))
                .borderRadius(14)
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.searchText = item
                  this.showHistory = false
                })
            })
          }
        }
        .padding(16)
      }
    }
    .padding(16)
  }

  addToHistory(keyword: string): void {
    if (keyword && !this.history.includes(keyword)) {
      this.history = [keyword, ...this.history.slice(0, 9)]
    }
  }
}
```

### 5. Search属性说明

| 属性 | 类型 | 说明 |
|------|------|------|
| value | string | 搜索文本 |
| placeholder | string | 占位文本 |
| searchIcon | IconOptions | 搜索图标 |
| cancelButton | CancelButtonOptions | 取消按钮 |
| onChange | (value: string) => void | 文本变化回调 |
| onSubmit | (value: string) => void | 提交回调 |

---

**关键点：** onChange实时搜索，onSubmit提交搜索，配合List展示结果，Flex实现历史标签
