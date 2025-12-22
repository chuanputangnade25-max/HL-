// 导入页面组件
import { HomePage } from './home/HomePage'
import { EncyclopediaPage } from './encyclopedia/EncyclopediaPage'
import { ReminderPage } from './reminder/ReminderPage'
import { ProfilePage } from './profile/ProfilePage'
import { curves, router } from '@kit.ArkUI'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State refreshKey: number = 0
  // Tab向上弹跳的偏移量
  @State tabOffsets: number[] = [0, 0, 0, 0]
  // 传递给 ReminderPage 的参数
  @State reminderAquariumId: number = -1
  @State reminderTab: number = 0

  aboutToAppear(): void {
    // 接收路由参数
    const params = router.getParams() as Record<string, number>
    if (params) {
      if (params.tabIndex !== undefined) {
        this.currentIndex = params.tabIndex
      }
      if (params.reminderTab !== undefined) {
        this.reminderTab = params.reminderTab
      }
      if (params.aquariumId !== undefined) {
        this.reminderAquariumId = params.aquariumId
      }
    }
  }

  onPageShow() {
    // 页面显示时触发刷新
    this.refreshKey++
  }

  @Builder
  TabBarItem(title: string, icon: Resource, index: number) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
      Text(title)
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .translate({ y: this.tabOffsets[index] })
    .animation({ curve: curves.springMotion(0.35, 0.7) })
    .onClick(() => {
      // 立即更新颜色
      this.currentIndex = index
      // 向上弹跳动画
      this.tabOffsets[index] = -8
      setTimeout(() => {
        this.tabOffsets[index] = 0
      }, 100)
    })
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        TabContent() {
          HomePage({ refreshKey: this.refreshKey, currentTabIndex: this.currentIndex })
        }
        .tabBar(this.TabBarItem('首页', $r('app.media.ic_home'), 0))

        TabContent() {
          EncyclopediaPage()
        }
        .tabBar(this.TabBarItem('百科', $r('app.media.ic_book'), 1))

        TabContent() {
          ReminderPage({ initialTab: this.reminderTab, initialAquariumId: this.reminderAquariumId })
        }
        .tabBar(this.TabBarItem('提醒', $r('app.media.ic_bell'), 2))

        TabContent() {
          ProfilePage({ refreshKey: this.refreshKey })
        }
        .tabBar(this.TabBarItem('我的', $r('app.media.ic_person'), 3))
      }
      .barBackgroundColor($r('app.color.tab_bar'))
      .barHeight(60)
      .scrollable(false)
      .layoutWeight(1)

      // 底部安全区域占位
      Row()
        .width('100%')
        .height(28)
        .backgroundColor($r('app.color.tab_bar'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
