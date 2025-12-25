# HarmonyOS Scroll组件滚动监听如何实现？滚动事件处理指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要监听Scroll组件的滚动位置
- 想实现滚动到顶部显示/隐藏导航栏效果
- 不清楚如何获取滚动偏移量

## 期望获取的帮助

希望了解Scroll组件的滚动监听方法，实现滚动相关的交互效果

---

## 解决方案

### 1. 基础滚动监听

```typescript
@Entry
@Component
struct ScrollPage {
  @State scrollOffset: number = 0
  @State showBackTop: boolean = false
  
  private scroller: Scroller = new Scroller()
  
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll(this.scroller) {
        Column({ space: 12 }) {
          ForEach(Array.from({ length: 50 }), (_: undefined, index: number) => {
            Text(`列表项 ${index + 1}`)
              .width('100%')
              .height(60)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(8)
              .textAlign(TextAlign.Center)
          }, (item: undefined, index: number) => index.toString())
        }
        .padding(16)
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .onDidScroll(() => {
        this.scrollOffset = this.scroller.currentOffset().yOffset
        this.showBackTop = this.scrollOffset > 300
      })
      
      // 回到顶部按钮
      if (this.showBackTop) {
        Button() {
          Image($r('app.media.ic_arrow_up'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
        }
        .width(48)
        .height(48)
        .backgroundColor('#36e27b')
        .borderRadius(24)
        .margin({ right: 16, bottom: 80 })
        .onClick(() => {
          this.scroller.scrollTo({
            xOffset: 0,
            yOffset: 0,
            animation: { duration: 300, curve: Curve.EaseOut }
          })
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
```

### 2. 导航栏渐变效果

```typescript
@Entry
@Component
struct NavBarFadePage {
  @State navOpacity: number = 0
  private scroller: Scroller = new Scroller()
  private readonly FADE_DISTANCE: number = 100  // 渐变距离
  
  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 滚动内容
      Scroll(this.scroller) {
        Column() {
          // 头部大图
          Image($r('app.media.header_bg'))
            .width('100%')
            .height(200)
          
          // 列表内容
          Column({ space: 12 }) {
            ForEach(Array.from({ length: 30 }), (_: undefined, index: number) => {
              Text(`内容 ${index + 1}`)
                .height(60)
                .width('100%')
                .backgroundColor($r('app.color.surface'))
                .borderRadius(8)
            }, (item: undefined, index: number) => index.toString())
          }
          .padding(16)
        }
      }
      .onDidScroll(() => {
        const offset = this.scroller.currentOffset().yOffset
        // 计算透明度：0-100px 从0渐变到1
        this.navOpacity = Math.min(1, offset / this.FADE_DISTANCE)
      })
      
      // 导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
        Text('详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(`rgba(28, 46, 36, ${this.navOpacity})`)
    }
  }
}
```

### 3. 下拉刷新效果

```typescript
@Entry
@Component
struct PullRefreshPage {
  @State isRefreshing: boolean = false
  @State items: string[] = ['项目1', '项目2', '项目3']
  
  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      List({ space: 12 }) {
        ForEach(this.items, (item: string, index: number) => {
          ListItem() {
            Text(item)
              .width('100%')
              .height(60)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(8)
              .textAlign(TextAlign.Center)
          }
        }, (item: string, index: number) => `${item}_${index}`)
      }
      .padding(16)
    }
    .onRefreshing(() => {
      // 模拟刷新
      setTimeout(() => {
        this.items.unshift(`新项目 ${Date.now()}`)
        this.isRefreshing = false
      }, 1500)
    })
  }
}
```

### 4. Scroller常用方法

```typescript
// 滚动到指定位置
this.scroller.scrollTo({
  xOffset: 0,
  yOffset: 500,
  animation: { duration: 300 }
})

// 滚动到边缘
this.scroller.scrollEdge(Edge.Top)     // 顶部
this.scroller.scrollEdge(Edge.Bottom)  // 底部

// 获取当前偏移
const offset = this.scroller.currentOffset()
console.info(`X: ${offset.xOffset}, Y: ${offset.yOffset}`)

// 滚动指定距离
this.scroller.scrollBy(0, 100)  // 向下滚动100px
```

---

**关键点：** 使用Scroller控制滚动，onDidScroll监听滚动事件，currentOffset获取偏移量
