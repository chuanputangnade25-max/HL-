// 导入页面组件
import { HomePage } from './home/HomePage'
import { EncyclopediaPage } from './encyclopedia/EncyclopediaPage'
import { ReminderPage } from './reminder/ReminderPage'
import { ProfilePage } from './profile/ProfilePage'
import { curves, router } from '@kit.ArkUI'
import { achievementStore, AchievementDefinition, AchievementTypeColors } from '../model/AchievementModel'

// Tab项数据类
class TabItemData {
  title: string
  icon: Resource
  index: number

  constructor(title: string, icon: Resource, index: number) {
    this.title = title
    this.icon = icon
    this.index = index
  }
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State refreshKey: number = 0
  // 传递给 ReminderPage 的参数
  @State reminderAquariumId: number = -1
  @State reminderTab: number = 0

  // 动画状态
  @State tabScales: number[] = [1.15, 1, 1, 1]  // 图标缩放
  @State tabOffsets: number[] = [-6, 0, 0, 0]   // 弹跳偏移

  // 波纹动画状态 - 每个tab独立
  @State rippleScales: number[] = [0, 0, 0, 0]
  @State rippleOpacities: number[] = [0, 0, 0, 0]

  // 成就提示状态
  @State showAchievementToast: boolean = false
  @State achievementToShow: AchievementDefinition | null = null
  @State toastProgress: number = 0

  // Tab配置
  private tabItems: TabItemData[] = [
    new TabItemData('首页', $r('app.media.ic_home'), 0),
    new TabItemData('百科', $r('app.media.ic_book'), 1),
    new TabItemData('提醒', $r('app.media.ic_bell'), 2),
    new TabItemData('我的', $r('app.media.ic_person'), 3)
  ]

  // 成就达成监听器
  private achievementListener: (definition: AchievementDefinition) => void = (definition: AchievementDefinition) => {
    this.showAchievementNotification(definition)
  }

  aboutToAppear(): void {
    // 接收路由参数
    const params = router.getParams() as Record<string, number>
    if (params) {
      if (params.tabIndex !== undefined) {
        this.currentIndex = params.tabIndex
        // 初始化动画状态
        this.updateAnimationState(params.tabIndex, false)
      }
      if (params.reminderTab !== undefined) {
        this.reminderTab = params.reminderTab
      }
      if (params.aquariumId !== undefined) {
        this.reminderAquariumId = params.aquariumId
      }
    }

    // 注册成就达成监听器
    achievementStore.addAchievementListener(this.achievementListener)
  }

  aboutToDisappear(): void {
    // 移除成就达成监听器
    achievementStore.removeAchievementListener(this.achievementListener)
  }

  // 显示成就达成提示
  private showAchievementNotification(definition: AchievementDefinition): void {
    this.achievementToShow = definition
    this.showAchievementToast = true
    this.toastProgress = 0

    // 弹出动画 - 从上方弹入 + 弹性效果
    setTimeout(() => {
      animateTo({
        duration: 500,
        curve: curves.springMotion(0.4, 0.65)
      }, () => {
        this.toastProgress = 1
      })
    }, 50)

    // 3秒后自动收回
    setTimeout(() => {
      this.hideAchievementToast()
    }, 3500)
  }

  // 隐藏成就提示 - 收回动画
  private hideAchievementToast(): void {
    // 收回动画 - 向上滑出 + 缩小
    animateTo({
      duration: 300,
      curve: curves.cubicBezierCurve(0.4, 0, 1, 1)
    }, () => {
      this.toastProgress = 0
    })

    setTimeout(() => {
      this.showAchievementToast = false
      this.achievementToShow = null
    }, 300)
  }

  onPageShow() {
    this.refreshKey++
  }

  // 更新动画状态
  private updateAnimationState(newIndex: number, animate: boolean): void {
    if (animate) {
      // 图标缩放动画
      animateTo({
        duration: 280,
        curve: curves.springMotion(0.4, 0.8)
      }, () => {
        for (let i = 0; i < 4; i++) {
          this.tabScales[i] = i === newIndex ? 1.15 : 1
        }
      })

      // 波纹扩散动画
      this.triggerRipple(newIndex)

      // 弹跳动画 - 先上后下
      animateTo({
        duration: 200,
        curve: Curve.EaseOut
      }, () => {
        this.tabOffsets[newIndex] = -6
      })

      setTimeout(() => {
        animateTo({
          duration: 300,
          curve: curves.springMotion(0.5, 0.7)
        }, () => {
          this.tabOffsets[newIndex] = 0
        })
      }, 150)

      // 重置其他tab的偏移
      for (let i = 0; i < 4; i++) {
        if (i !== newIndex) {
          this.tabOffsets[i] = 0
        }
      }
    } else {
      // 无动画直接设置
      for (let i = 0; i < 4; i++) {
        this.tabScales[i] = i === newIndex ? 1.15 : 1
        this.tabOffsets[i] = i === newIndex ? -6 : 0
      }
    }
  }

  // 触发波纹动画
  private triggerRipple(index: number): void {
    // 重置波纹状态
    this.rippleScales[index] = 0
    this.rippleOpacities[index] = 0.4

    // 波纹扩散动画
    animateTo({
      duration: 400,
      curve: Curve.EaseOut
    }, () => {
      this.rippleScales[index] = 1.8
      this.rippleOpacities[index] = 0
    })
  }

  // 切换Tab
  private switchTab(index: number): void {
    if (this.currentIndex === index) return
    this.currentIndex = index
    this.updateAnimationState(index, true)
  }

  @Builder
  CustomTabBar() {
    Column() {
      // Tab项容器 + 波纹 + 指示器
      Stack({ alignContent: Alignment.Bottom }) {
        // 波纹扩散层
        Row() {
          ForEach([0, 1, 2, 3], (index: number) => {
            Row() {
              Row()
                .width(48)
                .height(48)
                .backgroundColor('#36e27b')
                .borderRadius(24)
                .scale({
                  x: this.rippleScales[index],
                  y: this.rippleScales[index]
                })
                .opacity(this.rippleOpacities[index])
            }
            .width('25%')
            .height(56)
            .justifyContent(FlexAlign.Center)
          })
        }
        .width('100%')

        // Tab项层
        Row() {
          ForEach(this.tabItems, (item: TabItemData) => {
            Column() {
              Image(item.icon)
                .width(24)
                .height(24)
                .fillColor(this.currentIndex === item.index ? $r('app.color.primary') : $r('app.color.text_secondary'))
                .scale({
                  x: this.tabScales[item.index],
                  y: this.tabScales[item.index]
                })
                .animation({ duration: 250, curve: Curve.EaseOut })

              Text(item.title)
                .fontSize(10)
                .fontWeight(this.currentIndex === item.index ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.currentIndex === item.index ? $r('app.color.primary') : $r('app.color.text_secondary'))
                .margin({ top: 4 })
                .animation({ duration: 200 })
            }
            .width('25%')
            .height(56)
            .justifyContent(FlexAlign.Center)
            .translate({ y: this.tabOffsets[item.index] })
            .animation({ duration: 250, curve: curves.springMotion(0.45, 0.75) })
            .onClick(() => {
              this.switchTab(item.index)
            })
          })
        }
        .width('100%')

        // 底部指示器层
        Row() {
          ForEach([0, 1, 2, 3], (index: number) => {
            Row() {
              if (this.currentIndex === index) {
                Row()
                  .width(32)
                  .height(3)
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(2)
              }
            }
            .width('25%')
            .justifyContent(FlexAlign.Center)
          })
        }
        .width('100%')
        .position({ bottom: 0 })
      }
      .width('100%')
      .height(60)
    }
    .width('100%')
    .backgroundColor($r('app.color.tab_bar'))
  }

  build() {
    Stack() {
      Column() {
        // 内容区域
        Stack() {
          if (this.currentIndex === 0) {
            HomePage({ refreshKey: this.refreshKey, currentTabIndex: this.currentIndex })
              .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
          } else if (this.currentIndex === 1) {
            EncyclopediaPage()
              .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
          } else if (this.currentIndex === 2) {
            ReminderPage({ initialTab: this.reminderTab, initialAquariumId: this.reminderAquariumId })
              .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
          } else {
            ProfilePage({ refreshKey: this.refreshKey })
              .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
          }
        }
        .layoutWeight(1)

        // 自定义底部导航栏
        this.CustomTabBar()

        // 底部安全区域占位
        Row()
          .width('100%')
          .height(28)
          .backgroundColor($r('app.color.tab_bar'))
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      // 成就达成提示 - 胶囊样式，最高层级
      if (this.showAchievementToast && this.achievementToShow) {
        this.AchievementCapsuleToast()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  AchievementCapsuleToast() {
    if (this.achievementToShow) {
      Column() {
        Row() {
          // 成就图标
          Text(this.achievementToShow.icon)
            .fontSize(20)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .backgroundColor(AchievementTypeColors.getColor(this.achievementToShow.type) + '20')
            .borderRadius(18)

          // 文字内容
          Column() {
            Row() {
              Text('🎉')
                .fontSize(12)
              Text('成就达成')
                .fontSize(11)
                .fontColor($r('app.color.primary'))
                .fontWeight(FontWeight.Bold)
                .margin({ left: 2 })
            }

            Text(this.achievementToShow.title)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 10 })
        }
        .padding({ left: 12, right: 16, top: 10, bottom: 10 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius(28)
        .borderWidth(1.5)
        .borderColor($r('app.color.primary'))
        .shadow({ radius: 20 * this.toastProgress, color: '#36e27b40', offsetY: 8 * this.toastProgress })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .position({ top: 56 })
      .zIndex(99999)
      .hitTestBehavior(HitTestMode.Transparent)
      .opacity(this.toastProgress)
      .scale({
        x: 0.3 + this.toastProgress * 0.7,
        y: 0.3 + this.toastProgress * 0.7
      })
      .translate({ y: -80 + this.toastProgress * 80 })
      .onClick(() => {
        this.hideAchievementToast()
      })
    }
  }
}
