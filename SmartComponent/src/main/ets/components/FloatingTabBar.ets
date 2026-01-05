/**
 * 悬浮Tab栏组件
 * 包含玻璃拟态Tab栏、AI气泡按钮、对话气泡、搜索栏
 */
import { curves } from '@kit.ArkUI'

// Tab项配置
export class TabItemConfig {
  title: string = ''
  icon: Resource | null = null
  index: number = 0

  constructor(title: string, icon: Resource, index: number) {
    this.title = title
    this.icon = icon
    this.index = index
  }
}

// 搜索回调接口
export interface SearchCallback {
  onSearch: (keyword: string) => void
  onVoiceStart?: () => void
  onVoiceEnd?: () => void
}

// 气泡内容提供者接口
export interface BubbleContentProvider {
  getContent: () => string
  getTitle?: () => string
  getTitleIcon?: () => string
}

// 主题配置
export class FloatingTabTheme {
  primaryColor: ResourceColor = '#36e27b'
  backgroundColor: ResourceColor = '#ffffff'
  textPrimary: ResourceColor = '#1a1a1a'
  textSecondary: ResourceColor = '#666666'
  surfaceColor: ResourceColor = '#f5f5f5'
  dividerColor: ResourceColor = '#e0e0e0'
}

@Component
export struct FloatingTabBar {
  // Tab配置
  @Prop tabItems: TabItemConfig[] = []
  // 当前选中索引
  @Link currentIndex: number
  // 主题配置
  @Prop theme: FloatingTabTheme = new FloatingTabTheme()
  // AI气泡图标
  @Prop bubbleIcon: Resource | null = null
  // 搜索回调
  @Prop searchCallback: SearchCallback | null = null
  // 气泡内容提供者
  @Prop bubbleContentProvider: BubbleContentProvider | null = null
  // Tab切换回调
  onTabChange: (index: number) => void = () => {}

  // 动画状态
  @State private tabIndicatorIndex: number = 0
  @State private aiBubbleScale: number = 1.0
  @State private aiBubbleBreathScale: number = 1.0

  // 气泡状态
  @State private showTipBubble: boolean = false
  @State private tipBubbleProgress: number = 0
  @State private currentTip: string = ''
  @State private tipTitle: string = '提示'
  @State private tipIcon: string = '💡'
  @State private tipCountdown: number = 3  // 倒计时秒数

  // 搜索栏状态
  @State private showSearchBar: boolean = false
  @State private searchText: string = ''
  @State private isListening: boolean = false
  @State private voiceWaveScale: number = 1.0
  @State private voiceStatus: string = ''

  // 内部计时器
  private breathTimerId: number = -1
  private isBreathingIn: boolean = true
  private tipAutoHideTimerId: number = -1
  private tipCountdownTimerId: number = -1  // 倒计时计时器
  private voiceAnimTimerId: number = -1
  private bubbleLongPressTimerId: number = -1
  private bubbleTouchDownTime: number = 0
  private longPressTriggered: boolean = false
  private lastTapTime: number = 0
  private tipSwitchThrottleTime: number = 0  // 节流时间戳

  // 常量
  private readonly DEBOUNCE_DELAY: number = 100
  private readonly LONG_PRESS_DURATION: number = 1000
  private readonly TIP_DISPLAY_DURATION: number = 3000
  private readonly TIP_SWITCH_THROTTLE: number = 500  // 换一条节流间隔

  aboutToAppear(): void {
    this.tabIndicatorIndex = this.currentIndex
    this.startAIBubbleAnimation()
  }

  aboutToDisappear(): void {
    this.stopAIBubbleAnimation()
    this.clearAllTimers()
  }

  private clearAllTimers(): void {
    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
      this.tipAutoHideTimerId = -1
    }
    if (this.tipCountdownTimerId !== -1) {
      clearInterval(this.tipCountdownTimerId)
      this.tipCountdownTimerId = -1
    }
    if (this.voiceAnimTimerId !== -1) {
      clearInterval(this.voiceAnimTimerId)
      this.voiceAnimTimerId = -1
    }
    if (this.bubbleLongPressTimerId !== -1) {
      clearTimeout(this.bubbleLongPressTimerId)
      this.bubbleLongPressTimerId = -1
    }
  }

  // AI气泡呼吸动画
  private startAIBubbleAnimation(): void {
    const breathDuration = 1600
    this.doBreath()
    this.breathTimerId = setInterval(() => {
      this.isBreathingIn = !this.isBreathingIn
      this.doBreath()
    }, breathDuration)
  }

  private doBreath(): void {
    animateTo({
      duration: 1600,
      curve: Curve.Linear
    }, () => {
      this.aiBubbleBreathScale = this.isBreathingIn ? 1.08 : 0.96
    })
  }

  private stopAIBubbleAnimation(): void {
    if (this.breathTimerId !== -1) {
      clearInterval(this.breathTimerId)
      this.breathTimerId = -1
    }
  }

  // 切换Tab
  private switchTab(index: number): void {
    if (this.currentIndex === index) return
    animateTo({
      duration: 300,
      curve: curves.springMotion(0.35, 0.8)
    }, () => {
      this.tabIndicatorIndex = index
    })
    this.currentIndex = index
    this.onTabChange(index)
  }

  // 处理气泡触摸事件
  private handleBubbleTouch(event: TouchEvent): void {
    if (event.type === TouchType.Down) {
      this.bubbleTouchDownTime = Date.now()
      this.aiBubbleScale = 0.85
      this.longPressTriggered = false

      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
      }

      this.bubbleLongPressTimerId = setTimeout(() => {
        this.bubbleLongPressTimerId = -1
        this.longPressTriggered = true
        this.onBubbleLongPress()
      }, this.LONG_PRESS_DURATION)

    } else if (event.type === TouchType.Up) {
      this.aiBubbleScale = 1.0
      const pressDuration = Date.now() - this.bubbleTouchDownTime

      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
        this.bubbleLongPressTimerId = -1
      }

      if (this.longPressTriggered && this.showSearchBar) {
        if (!this.searchText || this.searchText.trim() === '') {
          this.hideSearchBar()
        }
      } else if (!this.longPressTriggered && pressDuration < this.LONG_PRESS_DURATION) {
        this.handleBubbleTap()
      }

    } else if (event.type === TouchType.Cancel) {
      this.aiBubbleScale = 1.0
      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
        this.bubbleLongPressTimerId = -1
      }
      if (this.longPressTriggered && this.showSearchBar) {
        if (!this.searchText || this.searchText.trim() === '') {
          this.hideSearchBar()
        }
      }
    }
  }

  // 处理气泡点击
  private handleBubbleTap(): void {
    const now = Date.now()

    if (this.showSearchBar) {
      this.hideSearchBar()
      return
    }

    if (this.showTipBubble) {
      this.switchTipContent()
      return
    }

    if (now - this.lastTapTime < this.DEBOUNCE_DELAY) {
      return
    }

    this.lastTapTime = now
    this.onBubbleTap()
  }

  // 气泡点击 - 显示提示
  private onBubbleTap(): void {
    if (this.showSearchBar) {
      this.hideSearchBar()
    }

    // 从内容提供者获取内容
    if (this.bubbleContentProvider) {
      this.currentTip = this.bubbleContentProvider.getContent()
      if (this.bubbleContentProvider.getTitle) {
        this.tipTitle = this.bubbleContentProvider.getTitle()
      }
      if (this.bubbleContentProvider.getTitleIcon) {
        this.tipIcon = this.bubbleContentProvider.getTitleIcon()
      }
    } else {
      this.currentTip = '点击气泡查看更多内容'
    }

    this.showTipBubble = true
    this.tipBubbleProgress = 0

    setTimeout(() => {
      animateTo({
        duration: 400,
        curve: curves.springMotion(0.5, 0.7)
      }, () => {
        this.tipBubbleProgress = 1
      })
    }, 50)

    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
    }
    this.stopTipCountdown()

    // 启动倒计时
    this.startTipCountdown()
  }

  // 启动倒计时
  private startTipCountdown(): void {
    this.tipCountdown = 3
    this.tipCountdownTimerId = setInterval(() => {
      this.tipCountdown--
      if (this.tipCountdown <= 0) {
        this.stopTipCountdown()
        this.hideTipBubble()
      }
    }, 1000)
  }

  // 停止倒计时
  private stopTipCountdown(): void {
    if (this.tipCountdownTimerId !== -1) {
      clearInterval(this.tipCountdownTimerId)
      this.tipCountdownTimerId = -1
    }
  }

  // 切换气泡内容 - 带节流
  private switchTipContent(): void {
    // 节流检查
    const now = Date.now()
    if (now - this.tipSwitchThrottleTime < this.TIP_SWITCH_THROTTLE) {
      return
    }
    this.tipSwitchThrottleTime = now

    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
    }
    this.stopTipCountdown()

    if (this.bubbleContentProvider) {
      this.currentTip = this.bubbleContentProvider.getContent()
    }

    // 重启倒计时
    this.startTipCountdown()
  }

  // 隐藏气泡
  private hideTipBubble(): void {
    this.stopTipCountdown()

    animateTo({
      duration: 250,
      curve: Curve.EaseOut
    }, () => {
      this.tipBubbleProgress = 0
    })

    setTimeout(() => {
      this.showTipBubble = false
    }, 250)
  }

  // 长按 - 显示搜索栏
  private onBubbleLongPress(): void {
    if (this.showTipBubble) {
      this.hideTipBubble()
    }

    this.showSearchBar = true
    this.searchText = ''
    this.voiceStatus = ''

    if (this.searchCallback && this.searchCallback.onVoiceStart) {
      setTimeout(() => {
        this.startVoiceAnimation()
        if (this.searchCallback && this.searchCallback.onVoiceStart) {
          this.searchCallback.onVoiceStart()
        }
      }, 300)
    }
  }

  // 隐藏搜索栏
  private hideSearchBar(): void {
    this.stopVoiceAnimation()
    if (this.searchCallback && this.searchCallback.onVoiceEnd) {
      this.searchCallback.onVoiceEnd()
    }
    this.showSearchBar = false
    this.voiceStatus = ''
    this.isListening = false
  }

  // 执行搜索
  private doSearch(): void {
    const keyword = this.searchText.trim()
    if (keyword && this.searchCallback) {
      this.searchCallback.onSearch(keyword)
    }
  }

  // 语音波动动画
  private startVoiceAnimation(): void {
    this.isListening = true
    this.voiceAnimTimerId = setInterval(() => {
      animateTo({
        duration: 300,
        curve: Curve.EaseInOut
      }, () => {
        this.voiceWaveScale = 1.2
      })
      setTimeout(() => {
        animateTo({
          duration: 300,
          curve: Curve.EaseInOut
        }, () => {
          this.voiceWaveScale = 0.9
        })
      }, 300)
    }, 600)
  }

  private stopVoiceAnimation(): void {
    if (this.voiceAnimTimerId !== -1) {
      clearInterval(this.voiceAnimTimerId)
      this.voiceAnimTimerId = -1
    }
    this.voiceWaveScale = 1.0
    this.isListening = false
  }


  build() {
    Stack() {
      // 悬浮底部导航栏
      Column() {
        Blank()
          .hitTestBehavior(HitTestMode.Transparent)
        this.TabBarContent()
        Row()
          .width('100%')
          .height(24)
          .hitTestBehavior(HitTestMode.Transparent)
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.None)

      // 对话气泡
      if (this.showTipBubble) {
        this.TipBubbleContent()
      }
    }
    .width('100%')
    .height('100%')
    .bindSheet($$this.showSearchBar, this.SearchSheetContent(), {
      height: SheetSize.FIT_CONTENT,
      dragBar: true,
      showClose: false,
      backgroundColor: this.theme.surfaceColor,
      onDisappear: () => {
        this.stopVoiceAnimation()
        this.voiceStatus = ''
      }
    })
  }

  @Builder
  TabBarContent() {
    Row() {
      Stack() {
        // 滑动指示器背景
        Row()
          .width('20%')
          .height(52)
          .backgroundColor(this.theme.primaryColor)
          .borderRadius(26)
          .position({
            x: this.tabIndicatorIndex < 2 ? `${this.tabIndicatorIndex * 20}%` : `${(this.tabIndicatorIndex + 1) * 20}%`,
            y: 0
          })
          .animation({
            duration: 300,
            curve: curves.springMotion(0.35, 0.8)
          })

        // Tab项层
        Row() {
          // 左侧Tab
          if (this.tabItems.length > 0) {
            ForEach(this.tabItems.slice(0, 2), (item: TabItemConfig) => {
              Row() {
                if (item.icon) {
                  Image(item.icon)
                    .width(22)
                    .height(22)
                    .fillColor(this.currentIndex === item.index ? this.theme.backgroundColor : this.theme.textSecondary)
                    .interpolation(ImageInterpolation.High)
                    .animation({ duration: 200 })
                }

                if (this.currentIndex === item.index) {
                  Text(item.title)
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme.backgroundColor)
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

          // 中间AI气泡按钮占位
          Column()
            .width('20%')
            .height(52)
            .hitTestBehavior(HitTestMode.None)

          // 右侧Tab
          if (this.tabItems.length > 2) {
            ForEach(this.tabItems.slice(2), (item: TabItemConfig) => {
              Row() {
                if (item.icon) {
                  Image(item.icon)
                    .width(22)
                    .height(22)
                    .fillColor(this.currentIndex === item.index ? this.theme.backgroundColor : this.theme.textSecondary)
                    .interpolation(ImageInterpolation.High)
                    .animation({ duration: 200 })
                }

                if (this.currentIndex === item.index) {
                  Text(item.title)
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme.backgroundColor)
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
        }
        .width('100%')
        .height(52)

        // AI气泡按钮
        this.AIBubbleButton()
      }
      .width('100%')
      .height(52)
    }
    .height(68)
    .padding({ left: 8, right: 8, top: 8, bottom: 8 })
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor('#00000000')
    .borderRadius(34)
    .borderWidth(1)
    .borderColor(this.theme.dividerColor)
    .margin({ left: 24, right: 24 })
  }

  @Builder
  AIBubbleButton() {
    Stack() {
      Column()
        .width(82)
        .height(82)
        .backgroundColor(Color.Transparent)

      if (this.bubbleIcon) {
        Image(this.bubbleIcon)
          .width(82)
          .height(82)
          .objectFit(ImageFit.Contain)
          .scale({
            x: this.aiBubbleScale * this.aiBubbleBreathScale,
            y: this.aiBubbleScale * this.aiBubbleBreathScale
          })
          .animation({
            duration: 150,
            curve: curves.springMotion(0.4, 0.8)
          })
      } else {
        // 默认气泡样式
        Column()
          .width(60)
          .height(60)
          .backgroundColor(this.theme.primaryColor)
          .borderRadius(30)
          .scale({
            x: this.aiBubbleScale * this.aiBubbleBreathScale,
            y: this.aiBubbleScale * this.aiBubbleBreathScale
          })
          .animation({
            duration: 150,
            curve: curves.springMotion(0.4, 0.8)
          })
      }
    }
    .width(82)
    .height(82)
    .position({ x: '50%', y: -22 })
    .translate({ x: -41 })
    .clip(false)
    .hitTestBehavior(HitTestMode.Block)
    .onTouch((event: TouchEvent) => {
      this.handleBubbleTouch(event)
    })
  }

  @Builder
  TipBubbleContent() {
    Column() {
      Column()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.hideTipBubble()
        })

      Column() {
        Column() {
          Row() {
            Text(this.tipIcon)
              .fontSize(16)
            Text(this.tipTitle)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme.primaryColor)
              .margin({ left: 6 })
          }
          .margin({ bottom: 10 })

          Text(this.currentTip)
            .fontSize(14)
            .fontColor(this.theme.textPrimary)
            .lineHeight(22)

          // 倒计时提示
          Text(`${this.tipCountdown}s 后自动关闭`)
            .fontSize(12)
            .fontColor(this.theme.textSecondary)
            .margin({ top: 12 })
        }
        .width('85%')
        .padding(16)
        .backgroundColor(this.theme.surfaceColor)
        .borderRadius(16)
        .borderWidth(1)
        .borderColor(this.theme.dividerColor)

        Stack()
          .width(16)
          .height(16)
          .backgroundColor(this.theme.surfaceColor)
          .borderWidth({ right: 1, bottom: 1 })
          .borderColor(this.theme.dividerColor)
          .rotate({ angle: 45 })
          .margin({ top: -9 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .opacity(this.tipBubbleProgress)
      .scale({
        x: 0.8 + this.tipBubbleProgress * 0.2,
        y: 0.8 + this.tipBubbleProgress * 0.2
      })
      .translate({ y: 20 - this.tipBubbleProgress * 20 })

      Column()
        .width('100%')
        .height(92)
        .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
    .zIndex(99998)
    .hitTestBehavior(HitTestMode.Block)
  }

  @Builder
  SearchSheetContent() {
    Column() {
      if (this.voiceStatus) {
        Row() {
          Text(this.voiceStatus)
            .fontSize(13)
            .fontColor(this.voiceStatus.startsWith('❌') ? '#ef4444' :
              this.voiceStatus.startsWith('✓') ? this.theme.primaryColor : this.theme.textSecondary)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })
      }

      Row() {
        // 语音按钮
        Column() {
          Text(this.isListening ? '🎙️' : '🎤')
            .fontSize(20)
        }
        .width(44)
        .height(44)
        .backgroundColor(this.isListening ? '#36e27b30' : '#36e27b20')
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)
        .scale({ x: this.voiceWaveScale, y: this.voiceWaveScale })
        .animation({ duration: 300, curve: Curve.EaseInOut })
        .onClick(() => {
          if (this.isListening) {
            this.stopVoiceAnimation()
            if (this.searchCallback && this.searchCallback.onVoiceEnd) {
              this.searchCallback.onVoiceEnd()
            }
          } else {
            this.startVoiceAnimation()
            if (this.searchCallback && this.searchCallback.onVoiceStart) {
              this.searchCallback.onVoiceStart()
            }
          }
        })

        // 输入框
        TextInput({ placeholder: '说点什么或输入关键词...', text: this.searchText })
          .layoutWeight(1)
          .height(44)
          .backgroundColor(this.theme.surfaceColor)
          .borderRadius(22)
          .padding({ left: 16, right: 16 })
          .fontSize(14)
          .fontColor(this.theme.textPrimary)
          .placeholderColor(this.theme.textSecondary)
          .margin({ left: 12 })
          .onChange((value: string) => {
            this.searchText = value
          })
          .onSubmit(() => {
            this.doSearch()
          })

        // 搜索按钮
        Column() {
          Text('🔍')
            .fontSize(18)
        }
        .width(44)
        .height(44)
        .backgroundColor(this.theme.primaryColor)
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.doSearch()
        })
      }
      .width('100%')

      // 波形动画
      if (this.isListening) {
        Row() {
          ForEach([1, 2, 3, 4, 5], (item: number) => {
            Column()
              .width(4)
              .height(12 + Math.random() * 20)
              .backgroundColor(this.theme.primaryColor)
              .borderRadius(2)
              .margin({ left: 4, right: 4 })
              .animation({
                duration: 300 + item * 50,
                iterations: -1,
                curve: Curve.EaseInOut
              })
          })
        }
        .width('100%')
        .height(40)
        .justifyContent(FlexAlign.Center)
        .margin({ top: 16 })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 20, bottom: 34 })
  }
}
