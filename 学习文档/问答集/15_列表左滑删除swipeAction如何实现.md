# HarmonyOS 列表左滑删除swipeAction如何实现？侧滑菜单开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现列表项左滑显示删除按钮的功能
- 不清楚swipeAction的正确使用方式
- 希望了解如何自定义侧滑菜单内容

## 期望获取的帮助

希望了解HarmonyOS ListItem的swipeAction属性使用方法，实现左滑删除功能

---

## 解决方案

### 1. 基础左滑删除

```typescript
@Entry
@Component
struct SwipeDeletePage {
  @State items: string[] = ['项目一', '项目二', '项目三', '项目四', '项目五']
  
  // 删除按钮Builder
  @Builder
  DeleteButton(index: number) {
    Row() {
      Button() {
        Image($r('app.media.ic_delete'))
          .width(20)
          .height(20)
          .fillColor(Color.White)
      }
      .width(60)
      .height('100%')
      .backgroundColor('#ef4444')
      .onClick(() => {
        this.items.splice(index, 1)
      })
    }
    .height('100%')
  }
  
  build() {
    List({ space: 8 }) {
      ForEach(this.items, (item: string, index: number) => {
        ListItem() {
          Row() {
            Text(item)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
          }
          .width('100%')
          .height(56)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
        .swipeAction({
          end: {
            builder: () => { this.DeleteButton(index) },
            actionAreaDistance: 60
          }
        })
      }, (item: string, index: number) => `${item}_${index}`)
    }
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 2. 多按钮侧滑菜单

```typescript
@Builder
SwipeMenu(item: ItemData, index: number) {
  Row() {
    // 编辑按钮
    Button() {
      Image($r('app.media.ic_edit'))
        .width(20)
        .height(20)
        .fillColor(Color.White)
    }
    .width(60)
    .height('100%')
    .backgroundColor('#3b82f6')
    .onClick(() => {
      console.info('编辑:', item.title)
    })
    
    // 删除按钮
    Button() {
      Image($r('app.media.ic_delete'))
        .width(20)
        .height(20)
        .fillColor(Color.White)
    }
    .width(60)
    .height('100%')
    .backgroundColor('#ef4444')
    .onClick(() => {
      this.deleteItem(index)
    })
  }
  .height('100%')
}

// 使用
ListItem() { /* 内容 */ }
  .swipeAction({
    end: {
      builder: () => { this.SwipeMenu(item, index) },
      actionAreaDistance: 120  // 两个按钮宽度
    }
  })
```

### 3. 带确认的删除

```typescript
import promptAction from '@ohos.promptAction'

@Builder
DeleteWithConfirm(index: number) {
  Button('删除')
    .width(80)
    .height('100%')
    .backgroundColor('#ef4444')
    .fontColor(Color.White)
    .onClick(() => {
      promptAction.showDialog({
        title: '确认删除',
        message: '确定要删除这条记录吗？',
        buttons: [
          { text: '取消', color: '#666666' },
          { text: '删除', color: '#ef4444' }
        ]
      }).then((result) => {
        if (result.index === 1) {
          this.items.splice(index, 1)
        }
      })
    })
}
```

### 4. swipeAction参数说明

```typescript
.swipeAction({
  start: {                    // 右滑显示的内容
    builder: () => {},
    actionAreaDistance: 60,   // 触发区域宽度
    onAction: () => {},       // 滑动到位回调
    onEnterActionArea: () => {},  // 进入触发区域
    onExitActionArea: () => {}    // 离开触发区域
  },
  end: {                      // 左滑显示的内容
    builder: () => {},
    actionAreaDistance: 60
  },
  edgeEffect: SwipeEdgeEffect.Spring  // 边缘效果
})
```

---

**关键点：** swipeAction的builder需要返回固定高度的组件，actionAreaDistance决定触发宽度
