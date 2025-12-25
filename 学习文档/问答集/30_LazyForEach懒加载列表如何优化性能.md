# HarmonyOS LazyForEach懒加载列表如何优化性能？大数据列表开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 列表数据量大时出现卡顿
- 不清楚LazyForEach的使用方法
- 希望了解列表性能优化方案

## 期望获取的帮助

希望了解HarmonyOS LazyForEach懒加载的实现方法，优化大数据列表性能

---

## 解决方案

### 1. 实现IDataSource接口

```typescript
// 数据源基类
class BasicDataSource<T> implements IDataSource {
  private listeners: DataChangeListener[] = []
  protected dataArray: T[] = []
  
  totalCount(): number {
    return this.dataArray.length
  }
  
  getData(index: number): T {
    return this.dataArray[index]
  }
  
  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }
  
  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }
  
  // 通知数据变化
  notifyDataReload(): void {
    this.listeners.forEach(listener => listener.onDataReloaded())
  }
  
  notifyDataAdd(index: number): void {
    this.listeners.forEach(listener => listener.onDataAdd(index))
  }
  
  notifyDataChange(index: number): void {
    this.listeners.forEach(listener => listener.onDataChange(index))
  }
  
  notifyDataDelete(index: number): void {
    this.listeners.forEach(listener => listener.onDataDelete(index))
  }
}
```

### 2. 自定义数据源

```typescript
class FishDataSource extends BasicDataSource<FishItem> {
  
  // 初始化数据
  setData(data: FishItem[]): void {
    this.dataArray = data
    this.notifyDataReload()
  }
  
  // 添加数据
  addData(item: FishItem): void {
    this.dataArray.push(item)
    this.notifyDataAdd(this.dataArray.length - 1)
  }
  
  // 删除数据
  deleteData(index: number): void {
    this.dataArray.splice(index, 1)
    this.notifyDataDelete(index)
  }
  
  // 更新数据
  updateData(index: number, item: FishItem): void {
    this.dataArray[index] = item
    this.notifyDataChange(index)
  }
  
  // 追加多条数据（分页加载）
  appendData(items: FishItem[]): void {
    const startIndex = this.dataArray.length
    this.dataArray.push(...items)
    items.forEach((_, i) => {
      this.notifyDataAdd(startIndex + i)
    })
  }
}

interface FishItem {
  id: string
  name: string
  image: string
}
```

### 3. 使用LazyForEach

```typescript
@Entry
@Component
struct LazyListPage {
  private dataSource: FishDataSource = new FishDataSource()
  @State isLoading: boolean = false
  
  aboutToAppear(): void {
    this.loadInitialData()
  }
  
  loadInitialData(): void {
    const items: FishItem[] = Array.from({ length: 50 }, (_, i) => ({
      id: i.toString(),
      name: `鱼类 ${i + 1}`,
      image: `https://example.com/fish/${i}.jpg`
    }))
    this.dataSource.setData(items)
  }
  
  // 加载更多
  async loadMore(): Promise<void> {
    if (this.isLoading) return
    this.isLoading = true
    
    // 模拟网络请求
    await new Promise<void>(resolve => setTimeout(resolve, 1000))
    
    const currentCount = this.dataSource.totalCount()
    const newItems: FishItem[] = Array.from({ length: 20 }, (_, i) => ({
      id: (currentCount + i).toString(),
      name: `鱼类 ${currentCount + i + 1}`,
      image: `https://example.com/fish/${currentCount + i}.jpg`
    }))
    
    this.dataSource.appendData(newItems)
    this.isLoading = false
  }
  
  build() {
    List({ space: 12 }) {
      LazyForEach(this.dataSource, (item: FishItem) => {
        ListItem() {
          Row({ space: 12 }) {
            Image(item.image)
              .width(60)
              .height(60)
              .borderRadius(8)
            
            Text(item.name)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
          }
          .width('100%')
          .padding(12)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
      }, (item: FishItem) => item.id)  // 必须提供唯一key
    }
    .padding(16)
    .onReachEnd(() => {
      this.loadMore()
    })
    .cachedCount(5)  // 缓存数量
  }
}
```

### 4. 性能优化建议

```typescript
List()
  .cachedCount(5)              // 设置缓存数量
  .scrollBar(BarState.Off)     // 隐藏滚动条
  .edgeEffect(EdgeEffect.None) // 禁用边缘效果

// LazyForEach必须提供唯一且稳定的key
LazyForEach(this.dataSource, (item: FishItem) => {
  ListItem() { /* 内容 */ }
}, (item: FishItem) => item.id)  // ✅ 使用唯一ID
```

### 5. ForEach vs LazyForEach

| 特性 | ForEach | LazyForEach |
|------|---------|-------------|
| 渲染方式 | 一次性全部渲染 | 按需懒加载 |
| 适用场景 | 小数据量（<100） | 大数据量 |
| 内存占用 | 高 | 低 |
| 数据源 | 数组 | IDataSource |

---

**关键点：** 大数据列表必须用LazyForEach，实现IDataSource接口，提供稳定唯一的key
