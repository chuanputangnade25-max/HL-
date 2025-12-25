# HarmonyOS Grid网格布局如何实现瀑布流效果？网格布局开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现图片瀑布流展示效果
- 不清楚Grid组件的配置方法
- 希望了解不等高网格的实现方式

## 期望获取的帮助

希望了解HarmonyOS Grid组件的使用方法，实现瀑布流和网格布局

---

## 解决方案

### 1. 基础网格布局

```typescript
@Entry
@Component
struct GridPage {
  @State items: number[] = Array.from({ length: 20 }, (_, i) => i + 1)
  
  build() {
    Grid() {
      ForEach(this.items, (item: number) => {
        GridItem() {
          Column() {
            Text(`${item}`)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
          }
          .width('100%')
          .height(100)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .justifyContent(FlexAlign.Center)
        }
      }, (item: number) => item.toString())
    }
    .columnsTemplate('1fr 1fr')  // 两列等宽
    .columnsGap(12)
    .rowsGap(12)
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 2. 瀑布流布局（WaterFlow）

```typescript
@Observed
class WaterFlowItem {
  id: string
  height: number
  color: string
  
  constructor(id: string, height: number, color: string) {
    this.id = id
    this.height = height
    this.color = color
  }
}

@Entry
@Component
struct WaterFlowPage {
  @State items: WaterFlowItem[] = []
  
  aboutToAppear(): void {
    const colors = ['#36e27b', '#3b82f6', '#f97316', '#a855f7', '#ef4444']
    this.items = Array.from({ length: 30 }, (_, i) => {
      return new WaterFlowItem(
        i.toString(),
        100 + Math.random() * 150,  // 随机高度
        colors[i % colors.length]
      )
    })
  }
  
  build() {
    WaterFlow() {
      ForEach(this.items, (item: WaterFlowItem) => {
        FlowItem() {
          Column() {
            Text(item.id)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
          .width('100%')
          .height(item.height)
          .backgroundColor(item.color)
          .borderRadius(12)
          .justifyContent(FlexAlign.Center)
        }
      }, (item: WaterFlowItem) => item.id)
    }
    .columnsTemplate('1fr 1fr')
    .columnsGap(12)
    .rowsGap(12)
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 3. 图片瀑布流

```typescript
interface ImageItem {
  id: string
  url: string
  aspectRatio: number
}

@Entry
@Component
struct ImageWaterFlowPage {
  @State images: ImageItem[] = []
  
  aboutToAppear(): void {
    // 模拟图片数据
    this.images = [
      { id: '1', url: 'https://example.com/1.jpg', aspectRatio: 1.5 },
      { id: '2', url: 'https://example.com/2.jpg', aspectRatio: 0.8 },
      // ...
    ]
  }
  
  build() {
    WaterFlow() {
      ForEach(this.images, (item: ImageItem) => {
        FlowItem() {
          Image(item.url)
            .width('100%')
            .aspectRatio(item.aspectRatio)
            .objectFit(ImageFit.Cover)
            .borderRadius(12)
        }
      }, (item: ImageItem) => item.id)
    }
    .columnsTemplate('1fr 1fr')
    .columnsGap(8)
    .rowsGap(8)
    .padding(16)
  }
}
```

### 4. Grid常用配置

```typescript
Grid()
  .columnsTemplate('1fr 1fr 1fr')     // 三列等宽
  .rowsTemplate('1fr 1fr')            // 两行等高
  .columnsGap(12)                     // 列间距
  .rowsGap(12)                        // 行间距
  .scrollBar(BarState.Off)            // 隐藏滚动条
  .cachedCount(4)                     // 缓存数量
```

### 5. 跨行跨列

```typescript
GridItem() {
  // 内容
}
.columnStart(0)    // 起始列
.columnEnd(1)      // 结束列（跨2列）
.rowStart(0)       // 起始行
.rowEnd(0)         // 结束行
```

---

**关键点：** 等高网格用Grid，不等高瀑布流用WaterFlow，columnsTemplate定义列数和宽度比例
