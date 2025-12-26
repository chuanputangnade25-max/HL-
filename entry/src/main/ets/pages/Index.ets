// 导入页面组件
import { HomePage } from './home/HomePage'
import { EncyclopediaPage } from './encyclopedia/EncyclopediaPage'
import { ReminderPage } from './reminder/ReminderPage'
import { ProfilePage } from './profile/ProfilePage'
import { curves, router, promptAction } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { achievementStore, AchievementDefinition, AchievementTypeColors } from '../model/AchievementModel'
import { BubbleBackground } from '../components/BubbleBackground'
import { OnboardingModal } from '../components/OnboardingModal'
import { OnboardingStore } from '../utils/OnboardingStore'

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
  @State tabIndicatorIndex: number = 0          // 指示器当前位置索引

  // 波纹动画状态 - 每个tab独立
  @State rippleScales: number[] = [0, 0, 0, 0]
  @State rippleOpacities: number[] = [0, 0, 0, 0]

  // 成就提示状态
  @State showAchievementToast: boolean = false
  @State achievementToShow: AchievementDefinition | null = null
  @State toastProgress: number = 0

  // 新手引导
  @State showOnboarding: boolean = false

  // Tab配置 - 左右各两个，中间是AI按钮
  private tabItems: TabItemData[] = [
    new TabItemData('首页', $r('app.media.ic_home'), 0),
    new TabItemData('百科', $r('app.media.ic_book'), 1),
    new TabItemData('提醒', $r('app.media.ic_bell'), 2),
    new TabItemData('我的', $r('app.media.ic_person'), 3)
  ]

  // AI气泡按钮动画状态
  @State aiBubbleScale: number = 1.0
  @State aiBubbleBreathScale: number = 1.0
  @State aiBubbleGlowOpacity: number = 0.4
  private aiBubbleTimerId: number = -1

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
        this.tabIndicatorIndex = params.tabIndex  // 同步滑块位置
        // 初始化动画状态
        this.updateAnimationState(params.tabIndex, false)
      }
      if (params.reminderTab !== undefined) {
        this.reminderTab = params.reminderTab
      }
      if (params.aquariumId !== undefined) {
        this.reminderAquariumId = params.aquariumId
      }
      if (params.showOnboarding !== undefined && params.showOnboarding === 1) {
        // 强制打开（设置页入口）
        this.showOnboarding = true
      }
    }

    // 首次启动自动弹出（若未看过且当前没有强制打开）
    if (!this.showOnboarding) {
      this.checkAndShowOnboarding()
    }

    // 注册成就达成监听器
    achievementStore.addAchievementListener(this.achievementListener)

    // 启动AI气泡呼吸动画
    this.startAIBubbleAnimation()
  }

  aboutToDisappear(): void {
    // 移除成就达成监听器
    achievementStore.removeAchievementListener(this.achievementListener)
    // 停止AI气泡动画
    this.stopAIBubbleAnimation()
  }

  // AI气泡呼吸动画
  private startAIBubbleAnimation(): void {
    this.aiBubbleTimerId = setInterval(() => {
      // 呼吸缩放
      animateTo({ duration: 1500, curve: Curve.EaseInOut }, () => {
        this.aiBubbleBreathScale = 1.08
        this.aiBubbleGlowOpacity = 0.6
      })
      setTimeout(() => {
        animateTo({ duration: 1500, curve: Curve.EaseInOut }, () => {
          this.aiBubbleBreathScale = 0.95
          this.aiBubbleGlowOpacity = 0.3
        })
      }, 1500)
    }, 3000)
  }

  private stopAIBubbleAnimation(): void {
    if (this.aiBubbleTimerId !== -1) {
      clearInterval(this.aiBubbleTimerId)
      this.aiBubbleTimerId = -1
    }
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

  private async checkAndShowOnboarding(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const seen = await OnboardingStore.getSeen(context)
      if (!seen) {
        this.showOnboarding = true
      }
    } catch (err) {
      console.error('[Index] checkAndShowOnboarding failed:', err)
    }
  }

  private async markOnboardingSeen(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await OnboardingStore.markSeen(context)
    } catch (err) {
      console.error('[Index] markOnboardingSeen failed:', err)
    }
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
    // 更新指示器位置（带动画）
    animateTo({
      duration: 300,
      curve: curves.springMotion(0.35, 0.8)
    }, () => {
      this.tabIndicatorIndex = index
    })
    this.currentIndex = index
    this.updateAnimationState(index, true)
  }

  @Builder
  CustomTabBar() {
    Row() {
      // 玻璃拟态胶囊形Tab栏容器 - 参照"我的"页面风格
      Stack() {
        // 滑动指示器背景
        Row()
          .width('20%')
          .height(52)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(26)
          .position({
            x: this.tabIndicatorIndex < 2 ? `${this.tabIndicatorIndex * 20}%` : `${(this.tabIndicatorIndex + 1) * 20}%`,
            y: 0
          })
          .animation({
            duration: 300,
            curve: curves.springMotion(0.35, 0.8)
          })

        // Tab项层 - 5等分布局
        Row() {
          // 左侧两个Tab
          ForEach([this.tabItems[0], this.tabItems[1]], (item: TabItemData) => {
            Row() {
              Image(item.icon)
                .width(22)
                .height(22)
                .fillColor(this.currentIndex === item.index ? $r('app.color.background') : $r('app.color.text_secondary'))
                .interpolation(ImageInterpolation.High)
                .animation({ duration: 200 })

              if (this.currentIndex === item.index) {
                Text(item.title)
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.background'))
                  .margin({ left: 4 })
              }
            }
            .width('20%')
            .height(52)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.switchTab(item.index)
            })
          })

          // 中间AI气泡按钮占位
          Column()
            .width('20%')
            .height(52)

          // 右侧两个Tab
          ForEach([this.tabItems[2], this.tabItems[3]], (item: TabItemData) => {
            Row() {
              Image(item.icon)
                .width(22)
                .height(22)
                .fillColor(this.currentIndex === item.index ? $r('app.color.background') : $r('app.color.text_secondary'))
                .interpolation(ImageInterpolation.High)
                .animation({ duration: 200 })

              if (this.currentIndex === item.index) {
                Text(item.title)
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.background'))
                  .margin({ left: 4 })
              }
            }
            .width('20%')
            .height(52)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.switchTab(item.index)
            })
          })
        }
        .width('100%')
        .height(52)

        // AI气泡按钮 - 悬浮在中间，突出显示
        this.AIBubbleButton()
      }
      .width('100%')
      .height(52)
    }
    .height(68)
    .padding({ left: 8, right: 8, top: 8, bottom: 8 })
    // 玻璃拟态效果 - 与"我的"页面一致
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor('#00000000')  // ARGB: 完全透明
    .borderRadius(34)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .margin({ left: 24, right: 24 })
  }

  // AI气泡按钮 - 使用 bubble.png 图片
  @Builder
  AIBubbleButton() {
    Stack() {
      // 外发光效果
      Circle()
        .width(72)
        .height(72)
        .fill(Color.Transparent)
        .radialGradient({
          center: ['50%', '50%'],
          radius: 36,
          colors: [
            ['#36e27b50', 0],
            ['#36e27b20', 0.5],
            ['#36e27b00', 1]
          ]
        })
        .opacity(this.aiBubbleGlowOpacity)

      // 气泡图片
      Image($r('app.media.bubble'))
        .width(56)
        .height(56)
        .objectFit(ImageFit.Contain)
    }
    .width(72)
    .height(72)
    .position({ x: '50%', y: -10 })
    .translate({ x: -36 })
    .scale({
      x: this.aiBubbleScale * this.aiBubbleBreathScale,
      y: this.aiBubbleScale * this.aiBubbleBreathScale
    })
    .animation({
      duration: 150,
      curve: curves.springMotion(0.4, 0.8)
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.aiBubbleScale = 0.85
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.aiBubbleScale = 1.0
      }
    })
    .onClick(() => {
      this.onAIBubbleTap()
    })
  }

  // AI按钮点击处理
  private onAIBubbleTap(): void {
    promptAction.showToast({ message: 'AI 智能助手即将上线' })
  }

  build() {
    Stack() {
      // 背景色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 气泡背景层 - 最底层
      BubbleBackground({ bubbleCount: 18, isActive: true })

      // 内容层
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
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height('100%')

      // 悬浮底部导航栏 - 独立层级
      Column() {
        Blank()
        this.CustomTabBar()
        // 底部安全区域占位
        Row()
          .width('100%')
          .height(24)
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.Transparent)

      // 成就达成提示 - 胶囊样式，最高层级
      if (this.showAchievementToast && this.achievementToShow) {
        this.AchievementCapsuleToast()
      }

      // 新手引导弹窗 - 最高层级
      if (this.showOnboarding) {
        OnboardingModal({
          visible: this.showOnboarding
        })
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
            .fontSize(24)
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor(AchievementTypeColors.getColor(this.achievementToShow.type) + '20')
            .borderRadius(22)

          // 文字内容 
          Column() {
            Row() {
              Text('🎉')
                .fontSize(14)
              Text('成就达成')
                .fontSize(13)
                .fontColor($r('app.color.primary'))
                .fontWeight(FontWeight.Bold)
                .margin({ left: 4 })
            }

            Text(this.achievementToShow.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
          .layoutWeight(1)
        }
        .width('90%')
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius(20)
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
