# HarmonyOS Tabs组件如何自定义TabBar样式？选项卡切换指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 系统默认TabBar样式不满足需求
- 想实现胶囊式或下划线式Tab
- 希望了解Tabs组件的自定义方法

## 期望获取的帮助

希望了解HarmonyOS Tabs组件的自定义方法，实现个性化选项卡切换

---

## 解决方案

### 1. 基础Tabs用法

arkts
@Entry
@Component
struct BasicTabsDemo {
  @State currentIndex: number = 0

  build() {
    Tabs({ barPosition: BarPosition.Start, index: this.currentIndex }) {
      TabContent() {
        Text('首页内容')
      }
      .tabBar('首页')

      TabContent() {
        Text('分类内容')
      }
      .tabBar('分类')

      TabContent() {
        Text('我的内容')
      }
      .tabBar('我的')
    }
    .onChange((index: number) => {
      this.currentIndex = index
    })
  }
}
```

### 2. 自定义TabBar - 胶囊式

arkts
@Entry
@Component
struct CapsuleTabsDemo {
  @State currentIndex: number = 0
  private tabs: string[] = ['全部', '待办', '已完成']

  @Builder
  TabBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.currentIndex === index 
          ? $r('app.color.background') 
          : $r('app.color.text_secondary'))
    }
    .width(80)
    .height(36)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentIndex === index 
      ? $r('app.color.primary') 
      : Color.Transparent)
    .borderRadius(18)
    .animation({ duration: 200 })
  }

  build() {
    Column() {
      // 自定义TabBar
      Row() {
        ForEach(this.tabs, (tab: string, index: number) => {
          this.TabBuilder(tab, index)
            .onClick(() => {
              this.currentIndex = index
            })
        })
      }
      .width('100%')
      .height(44)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(22)
      .margin(16)

      // 内容区域
      Swiper() {
        ForEach(this.tabs, (tab: string, index: number) => {
          Column() {
            Text(`${tab}内容`)
          }
          .width('100%')
          .height('100%')
        })
      }
      .index(this.currentIndex)
      .loop(false)
      .indicator(false)
      .onChange((index: number) => {
        this.currentIndex = index
      })
    }
  }
}
```

### 3. 自定义TabBar - 下划线式

arkts
@Entry
@Component
struct UnderlineTabsDemo {
  @State currentIndex: number = 0
  @State indicatorOffset: number = 0
  private tabs: string[] = ['推荐', '热门', '最新', '关注']
  private tabWidth: number = 60

  build() {
    Column() {
      // TabBar
      Stack({ alignContent: Alignment.BottomStart }) {
        Row() {
          ForEach(this.tabs, (tab: string, index: number) => {
            Column() {
              Text(tab)
                .fontSize(15)
                .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.currentIndex === index 
                  ? $r('app.color.text_primary') 
                  : $r('app.color.text_secondary'))
            }
            .width(this.tabWidth)
            .height(44)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
                this.currentIndex = index
                this.indicatorOffset = index * this.tabWidth
              })
            })
          })
        }

        // 下划线指示器
        Row()
          .width(24)
          .height(3)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(1.5)
          .margin({ left: (this.tabWidth - 24) / 2 })
          .translate({ x: this.indicatorOffset })
      }
      .width('100%')
      .padding({ left: 16 })

      // 分隔线
      Divider().color($r('app.color.divider'))

      // 内容
      Swiper() {
        ForEach(this.tabs, (tab: string) => {
          Column() {
            Text(`${tab}内容`)
          }
        })
      }
      .index(this.currentIndex)
      .loop(false)
      .indicator(false)
      .onChange((index: number) => {
        animateTo({ duration: 200 }, () => {
          this.currentIndex = index
          this.indicatorOffset = index * this.tabWidth
        })
      })
    }
  }
}
```

### 4. 带图标的TabBar

arkts
@Entry
@Component
struct IconTabsDemo {
  @State currentIndex: number = 0

  private tabs: TabItem[] = [
    { title: '首页', icon: $r('app.media.ic_home') },
    { title: '百科', icon: $r('app.media.ic_book') },
    { title: '提醒', icon: $r('app.media.ic_bell') },
    { title: '我的', icon: $r('app.media.ic_person') }
  ]

  @Builder
  TabBuilder(item: TabItem, index: number) {
    Column({ space: 4 }) {
      Image(item.icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === index 
          ? $r('app.color.primary') 
          : $r('app.color.text_secondary'))

      Text(item.title)
        .fontSize(10)
        .fontColor(this.currentIndex === index 
          ? $r('app.color.primary') 
          : $r('app.color.text_secondary'))
    }
    .width('25%')
    .height(56)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      // 内容区域
      Stack() {
        if (this.currentIndex === 0) {
          Text('首页')
        } else if (this.currentIndex === 1) {
          Text('百科')
        } else if (this.currentIndex === 2) {
          Text('提醒')
        } else {
          Text('我的')
        }
      }
      .layoutWeight(1)

      // 底部TabBar
      Row() {
        ForEach(this.tabs, (item: TabItem, index: number) => {
          this.TabBuilder(item, index)
            .onClick(() => {
              this.currentIndex = index
            })
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
    }
  }
}

interface TabItem {
  title: string
  icon: Resource
}
```

### 5. 可滚动的TabBar

arkts
@Entry
@Component
struct ScrollableTabsDemo {
  @State currentIndex: number = 0
  private tabs: string[] = ['全部', '淡水鱼', '海水鱼', '热带鱼', '冷水鱼', '观赏虾', '水草']

  build() {
    Column() {
      // 可滚动TabBar
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.tabs, (tab: string, index: number) => {
            Text(tab)
              .fontSize(14)
              .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
              .fontColor(this.currentIndex === index 
                ? $r('app.color.background') 
                : $r('app.color.text_secondary'))
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.currentIndex === index 
                ? $r('app.color.primary') 
                : '#36e27b20')
              .borderRadius(16)
              .onClick(() => {
                this.currentIndex = index
              })
          })
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .height(52)

      // 内容
      Text(`${this.tabs[this.currentIndex]}内容`)
        .layoutWeight(1)
    }
  }
}
```

### 6. TabBar样式对比

| 样式 | 适用场景 | 特点 |
|------|----------|------|
| 胶囊式 | 筛选、状态切换 | 选中态明显 |
| 下划线式 | 内容分类 | 简洁清晰 |
| 图标式 | 底部导航 | 功能直观 |
| 可滚动 | 多分类 | 节省空间 |

---

**关键点：** 使用@Builder自定义TabBar样式，Swiper配合实现内容切换，animateTo实现平滑动画
