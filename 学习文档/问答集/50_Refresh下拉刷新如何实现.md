# HarmonyOS Refresh下拉刷新如何实现？列表刷新交互指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现列表的下拉刷新功能
- 不清楚Refresh组件的使用方法
- 希望了解刷新交互的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Refresh组件的使用方法，实现下拉刷新功能

---

## 解决方案

### 1. 基础下拉刷新

arkts
@Entry
@Component
struct BasicRefreshDemo {
  @State isRefreshing: boolean = false
  @State items: string[] = ['项目1', '项目2', '项目3']

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      List() {
        ForEach(this.items, (item: string) => {
          ListItem() {
            Text(item)
              .padding(16)
              .width('100%')
          }
        })
      }
    }
    .onRefreshing(() => {
      this.loadData()
    })
  }

  async loadData(): Promise<void> {
    // 模拟网络请求
    await new Promise<void>(resolve => setTimeout(resolve, 1500))
    this.items = ['新数据1', '新数据2', '新数据3', '新数据4']
    this.isRefreshing = false
  }
}
```

### 2. 自定义刷新样式

arkts
@Entry
@Component
struct CustomRefreshDemo {
  @State isRefreshing: boolean = false
  @State items: string[] = []

  aboutToAppear(): void {
    this.items = Array.from({ length: 10 }, (_, i) => `鱼缸 ${i + 1}`)
  }

  @Builder
  RefreshHeader() {
    Row({ space: 8 }) {
      if (this.isRefreshing) {
        LoadingProgress()
          .width(24)
          .height(24)
          .color($r('app.color.primary'))
      }
      Text(this.isRefreshing ? '正在刷新...' : '下拉刷新')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing, builder: this.RefreshHeader() }) {
      List({ space: 12 }) {
        ForEach(this.items, (item: string) => {
          ListItem() {
            Row() {
              Text(item)
                .fontSize(16)
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
          }
        })
      }
      .padding(16)
    }
    .onRefreshing(() => {
      this.refreshData()
    })
  }

  async refreshData(): Promise<void> {
    await new Promise<void>(resolve => setTimeout(resolve, 1500))
    const newItem = `新鱼缸 ${Date.now()}`
    this.items = [newItem, ...this.items]
    this.isRefreshing = false
  }
}
```

### 3. 下拉刷新 + 上拉加载

arkts
@Entry
@Component
struct RefreshLoadMoreDemo {
  @State isRefreshing: boolean = false
  @State isLoadingMore: boolean = false
  @State items: string[] = []
  @State hasMore: boolean = true
  private page: number = 1

  aboutToAppear(): void {
    this.loadInitialData()
  }

  loadInitialData(): void {
    this.items = Array.from({ length: 10 }, (_, i) => `项目 ${i + 1}`)
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      List({ space: 12 }) {
        ForEach(this.items, (item: string) => {
          ListItem() {
            Text(item)
              .padding(16)
              .width('100%')
              .backgroundColor($r('app.color.surface'))
              .borderRadius(12)
          }
        })

        // 加载更多指示器
        if (this.hasMore) {
          ListItem() {
            Row() {
              if (this.isLoadingMore) {
                LoadingProgress().width(20).height(20).color($r('app.color.primary'))
                Text('加载中...').fontSize(14).fontColor($r('app.color.text_secondary')).margin({ left: 8 })
              } else {
                Text('上拉加载更多').fontSize(14).fontColor($r('app.color.text_secondary'))
              }
            }
            .width('100%')
            .height(50)
            .justifyContent(FlexAlign.Center)
          }
        } else {
          ListItem() {
            Text('没有更多了').fontSize(14).fontColor($r('app.color.text_secondary'))
              .width('100%').textAlign(TextAlign.Center).padding(16)
          }
        }
      }
      .padding(16)
      .onReachEnd(() => {
        if (!this.isLoadingMore && this.hasMore) {
          this.loadMore()
        }
      })
    }
    .onRefreshing(() => {
      this.refresh()
    })
  }

  async refresh(): Promise<void> {
    await new Promise<void>(resolve => setTimeout(resolve, 1000))
    this.page = 1
    this.items = Array.from({ length: 10 }, (_, i) => `刷新项目 ${i + 1}`)
    this.hasMore = true
    this.isRefreshing = false
  }

  async loadMore(): Promise<void> {
    this.isLoadingMore = true
    await new Promise<void>(resolve => setTimeout(resolve, 1000))
    this.page++
    const newItems = Array.from({ length: 10 }, (_, i) => `项目 ${(this.page - 1) * 10 + i + 1}`)
    this.items = [...this.items, ...newItems]
    this.isLoadingMore = false
    if (this.page >= 3) {
      this.hasMore = false
    }
  }
}
```

### 4. 刷新状态管理

arkts
enum RefreshState {
  IDLE = 'idle',
  PULLING = 'pulling',
  REFRESHING = 'refreshing',
  DONE = 'done'
}

@Entry
@Component
struct RefreshStateDemo {
  @State refreshState: RefreshState = RefreshState.IDLE
  @State isRefreshing: boolean = false

  @Builder
  RefreshHeader() {
    Row({ space: 8 }) {
      if (this.refreshState === RefreshState.REFRESHING) {
        LoadingProgress().width(24).height(24).color($r('app.color.primary'))
      } else if (this.refreshState === RefreshState.DONE) {
        Image($r('app.media.ic_check')).width(24).height(24).fillColor($r('app.color.primary'))
      }
      Text(this.getRefreshText())
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
  }

  getRefreshText(): string {
    switch (this.refreshState) {
      case RefreshState.PULLING: return '下拉刷新'
      case RefreshState.REFRESHING: return '正在刷新...'
      case RefreshState.DONE: return '刷新完成'
      default: return '下拉刷新'
    }
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing, builder: this.RefreshHeader() }) {
      List() { /* 列表内容 */ }
    }
    .onRefreshing(() => {
      this.refreshState = RefreshState.REFRESHING
      this.doRefresh()
    })
  }

  async doRefresh(): Promise<void> {
    await new Promise<void>(resolve => setTimeout(resolve, 1500))
    this.refreshState = RefreshState.DONE
    setTimeout(() => {
      this.isRefreshing = false
      this.refreshState = RefreshState.IDLE
    }, 500)
  }
}
```

### 5. Refresh属性说明

| 属性 | 类型 | 说明 |
|------|------|------|
| refreshing | boolean | 刷新状态（双向绑定） |
| builder | CustomBuilder | 自定义刷新头部 |
| onRefreshing | () => void | 刷新回调 |
| friction | number | 下拉阻尼系数 |

---

**关键点：** $$双向绑定refreshing状态，builder自定义刷新头部，onReachEnd实现上拉加载
