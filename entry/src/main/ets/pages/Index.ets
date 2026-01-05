// 导入页面组件
import { HomePage } from './home/HomePage'
import { EncyclopediaPage } from './encyclopedia/EncyclopediaPage'
import { ReminderPage } from './reminder/ReminderPage'
import { ProfilePage } from './profile/ProfilePage'
import { curves, router, promptAction } from '@kit.ArkUI'
import { common, abilityAccessCtrl, Permissions } from '@kit.AbilityKit'
import { achievementStore, AchievementDefinition, AchievementTypeColors } from '../model/AchievementModel'
import { BubbleBackground } from '../components/BubbleBackground'
import { OnboardingModal } from '../components/OnboardingModal'
import { OnboardingStore } from '../utils/OnboardingStore'
import { fishTips } from '../data/FishTipsData'
import { getRandomTipIndex } from '../utils/FishTipsUtils'
import { SpeechService, SpeechCallback } from '../services/SpeechService'
import { FishSpecies, fishStore } from '../model/FishModel'
import { FishDisease, searchDiseases } from '../data/DiseaseData'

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

  // 养鱼小百科对话气泡状态
  @State showTipBubble: boolean = false
  @State tipBubbleProgress: number = 0
  @State currentTip: string = ''
  @State tipCountdown: number = 3  // 倒计时秒数
  private tipIndex: number = 0
  private tipAutoHideTimerId: number = -1  // 气泡自动隐藏计时器
  private tipCountdownTimerId: number = -1  // 倒计时更新计时器
  private tipSwitchThrottleTime: number = 0  // 节流时间戳

  // 搜索栏状态
  @State showSearchBar: boolean = false
  @State searchText: string = ''
  @State isListening: boolean = false
  @State voiceWaveScale: number = 1.0
  @State voiceStatus: string = ''
  @State searchResults: FishSpecies[] = []  // 鱼种搜索结果
  @State diseaseResults: FishDisease[] = []  // 疾病搜索结果
  @State selectedDisease: FishDisease | null = null  // 选中的疾病（展开显示详情）
  private voiceAnimTimerId: number = -1

  // 气泡按钮交互状态
  private bubbleTouchDownTime: number = 0      // 按下时间戳
  private bubbleLongPressTimerId: number = -1  // 长按计时器
  private lastTapTime: number = 0              // 上次点击时间（防抖用）
  private longPressTriggered: boolean = false  // 长按触发标记
  private readonly DEBOUNCE_DELAY: number = 100       // 防抖间隔 100ms
  private readonly LONG_PRESS_DURATION: number = 1000 // 长按触发时间 1秒
  private readonly TIP_DISPLAY_DURATION: number = 3000 // 气泡显示时间 3秒
  private readonly TIP_SWITCH_THROTTLE: number = 500   // 换一条节流间隔 500ms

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

  // AI气泡呼吸动画 - 无缝循环
  private breathTimerId: number = -1
  private isBreathingIn: boolean = true

  private startAIBubbleAnimation(): void {
    // 使用定时器驱动，确保无缝衔接
    const breathDuration = 1600  // 单次呼吸时长
    
    // 立即开始第一次动画
    this.doBreath()
    
    // 定时切换呼吸方向
    this.breathTimerId = setInterval(() => {
      this.isBreathingIn = !this.isBreathingIn
      this.doBreath()
    }, breathDuration)
  }

  private doBreath(): void {
    animateTo({
      duration: 1600,
      curve: Curve.Linear  // 线性过渡，配合定时器实现无缝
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

          // 中间AI气泡按钮占位（气泡通过 position 定位）
          Column()
            .width('20%')
            .height(52)
            .hitTestBehavior(HitTestMode.None)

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

        // AI气泡按钮 - 悬浮在中间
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

  // AI气泡按钮 - 只有气泡图片，呼吸动效
  @Builder
  AIBubbleButton() {
    // 用 Stack 容器包裹，确保点击区域正确
    Stack() {
      // 透明点击区域 - 确保不穿透
      Column()
        .width(82)
        .height(82)
        .backgroundColor(Color.Transparent)

      // 气泡图片 - 纯净呼吸效果
      Image($r('app.media.bubble'))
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

  // 处理气泡触摸事件
  private handleBubbleTouch(event: TouchEvent): void {
    if (event.type === TouchType.Down) {
      // 按下 - 记录时间，缩小气泡，启动长按计时器
      this.bubbleTouchDownTime = Date.now()
      this.aiBubbleScale = 0.85
      this.longPressTriggered = false

      // 清除之前的长按计时器
      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
      }

      // 启动长按计时器 (1秒)
      this.bubbleLongPressTimerId = setTimeout(() => {
        this.bubbleLongPressTimerId = -1
        this.longPressTriggered = true
        this.onAIBubbleLongPress()
      }, this.LONG_PRESS_DURATION)

    } else if (event.type === TouchType.Up) {
      // 松开 - 恢复气泡大小
      this.aiBubbleScale = 1.0
      const pressDuration = Date.now() - this.bubbleTouchDownTime

      // 清除长按计时器
      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
        this.bubbleLongPressTimerId = -1
      }

      // 如果长按已触发且搜索栏显示中
      if (this.longPressTriggered && this.showSearchBar) {
        // 只有当没有识别到文字时才收回搜索栏
        if (!this.searchText || this.searchText.trim() === '') {
          this.hideSearchBar()
        }
        // 有文字则保持搜索栏显示
      } else if (!this.longPressTriggered && pressDuration < this.LONG_PRESS_DURATION) {
        // 短按触发点击
        this.handleBubbleTap()
      }

    } else if (event.type === TouchType.Cancel) {
      // 取消 - 恢复气泡大小，清除计时器
      this.aiBubbleScale = 1.0
      if (this.bubbleLongPressTimerId !== -1) {
        clearTimeout(this.bubbleLongPressTimerId)
        this.bubbleLongPressTimerId = -1
      }
      // 取消时，只有没有识别到文字才收回搜索栏
      if (this.longPressTriggered && this.showSearchBar) {
        if (!this.searchText || this.searchText.trim() === '') {
          this.hideSearchBar()
        }
      }
    }
  }

  // 处理气泡点击（带防抖）
  private handleBubbleTap(): void {
    const now = Date.now()

    // 如果搜索栏显示中，点击隐藏
    if (this.showSearchBar) {
      this.hideSearchBar()
      return
    }

    // 如果小百科气泡正在显示，直接切换内容（不受防抖限制）
    if (this.showTipBubble) {
      this.switchTipContent()
      return
    }

    // 防抖检查：1.5秒内的重复点击忽略
    if (now - this.lastTapTime < this.DEBOUNCE_DELAY) {
      return
    }

    this.lastTapTime = now
    this.onAIBubbleTap()
  }

  // 切换气泡内容（气泡显示时点击）- 带节流
  private switchTipContent(): void {
    // 节流检查：500ms 内的重复点击忽略
    const now = Date.now()
    if (now - this.tipSwitchThrottleTime < this.TIP_SWITCH_THROTTLE) {
      return
    }
    this.tipSwitchThrottleTime = now

    // 清除自动隐藏计时器和倒计时计时器
    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
    }
    if (this.tipCountdownTimerId !== -1) {
      clearInterval(this.tipCountdownTimerId)
    }

    // 切换到新内容（确保不重复）
    this.tipIndex = getRandomTipIndex(this.tipIndex)
    this.currentTip = fishTips[this.tipIndex]

    // 重置倒计时
    this.tipCountdown = 3
    this.startTipCountdown()
  }

  // 启动倒计时
  private startTipCountdown(): void {
    this.tipCountdown = 3
    this.tipCountdownTimerId = setInterval(() => {
      this.tipCountdown--
      if (this.tipCountdown <= 0) {
        if (this.tipCountdownTimerId !== -1) {
          clearInterval(this.tipCountdownTimerId)
          this.tipCountdownTimerId = -1
        }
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

  // AI按钮长按处理 - 弹出搜索框
  private async onAIBubbleLongPress(): Promise<void> {
    // 隐藏小百科气泡（如果显示中）
    if (this.showTipBubble) {
      this.hideTipBubble()
    }

    // 显示搜索栏（bindSheet 会自动处理动画）
    this.showSearchBar = true
    this.searchText = ''
    this.voiceStatus = ''

    // 自动开启语音识别
    setTimeout(() => {
      this.startVoiceListening()
    }, 300)
  }

  // 开始语音监听
  private async startVoiceListening(): Promise<void> {
    this.voiceStatus = '检查权限...'

    // 检查麦克风权限
    const hasPermission = await this.checkMicrophonePermission()
    if (!hasPermission) {
      this.voiceStatus = '❌ 无权限'
      promptAction.showToast({ message: '需要麦克风权限才能使用语音输入' })
      return
    }

    this.voiceStatus = '🎙️ 正在录音，请说话...'
    this.isListening = true
    this.startVoiceWaveAnimation()

    // 使用语音识别服务
    const speechService = SpeechService.getInstance()
    const callback: SpeechCallback = {
      onResult: (text: string, isFinal: boolean) => {
        // 去掉末尾的标点符号（句号、问号、感叹号等）
        let cleanText = text.replace(/[。？！，、；：""''（）【】《》\.\?\!,;:\"\'\(\)\[\]<>]+$/g, '')
        this.searchText = cleanText
        this.voiceStatus = isFinal ? '✓ 识别完成' : '识别中...'
        // 识别完成后自动搜索
        if (isFinal && cleanText.trim()) {
          this.doSearch()
        }
      },
      onError: (error: string) => {
        console.error('[Index] 语音识别错误:', error)
        this.voiceStatus = `❌ ${error}`
        promptAction.showToast({ message: '语音识别失败，请重试' })
        this.stopVoiceListening()
      },
      onStart: () => {
        console.info('[Index] 语音识别已开始')
        this.voiceStatus = '🎙️ 正在录音，请说话...'
      },
      onEnd: () => {
        console.info('[Index] 语音识别已结束')
        this.isListening = false
        this.stopVoiceWaveAnimation()

        // 如果没有识别到文字，自动收回搜索栏
        if (!this.searchText || this.searchText.trim() === '') {
          this.voiceStatus = '未检测到语音'
          // 延迟一下让用户看到提示
          setTimeout(() => {
            this.hideSearchBar()
          }, 800)
        } else {
          this.voiceStatus = '✓ 识别完成'
        }
      }
    }

    const success = await speechService.startRecognition(callback)
    if (!success) {
      this.voiceStatus = '❌ 启动失败'
      this.isListening = false
      this.stopVoiceWaveAnimation()
    }
  }

  // 检查麦克风权限
  private async checkMicrophonePermission(): Promise<boolean> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()
      const permissions: Permissions[] = ['ohos.permission.MICROPHONE']

      // 检查权限状态
      const grantStatus = await atManager.checkAccessToken(
        context.applicationInfo.accessTokenId,
        'ohos.permission.MICROPHONE'
      )

      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true
      }

      // 请求权限
      const result = await atManager.requestPermissionsFromUser(context, permissions)
      return result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
    } catch (err) {
      console.error('[Index] 检查麦克风权限失败:', err)
      return false
    }
  }

  // 停止语音监听
  private async stopVoiceListening(): Promise<void> {
    if (!this.isListening) return

    const speechService = SpeechService.getInstance()
    await speechService.stopRecognition()

    this.isListening = false
    this.stopVoiceWaveAnimation()
  }

  // 取消语音监听
  private async cancelVoiceListening(): Promise<void> {
    if (!this.isListening) return

    const speechService = SpeechService.getInstance()
    await speechService.cancelRecognition()

    this.isListening = false
    this.stopVoiceWaveAnimation()
  }

  // 语音波动动画
  private startVoiceWaveAnimation(): void {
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

  private stopVoiceWaveAnimation(): void {
    if (this.voiceAnimTimerId !== -1) {
      clearInterval(this.voiceAnimTimerId)
      this.voiceAnimTimerId = -1
    }
    this.voiceWaveScale = 1.0
  }

  // 隐藏搜索栏
  private hideSearchBar(): void {
    this.stopVoiceListening()
    this.showSearchBar = false
    this.voiceStatus = ''
    this.searchResults = []  // 清空鱼种搜索结果
    this.diseaseResults = []  // 清空疾病搜索结果
    this.selectedDisease = null  // 清空选中的疾病
  }

  // 执行搜索 - 同时搜索鱼种和疾病
  private doSearch(): void {
    const keyword = this.searchText.trim()
    if (keyword) {
      // 搜索鱼种
      this.searchResults = fishStore.searchFishes(keyword)
      // 搜索疾病
      this.diseaseResults = searchDiseases(keyword)
      // 清空之前选中的疾病
      this.selectedDisease = null
    } else {
      this.searchResults = []
      this.diseaseResults = []
      this.selectedDisease = null
    }
  }

  // AI按钮点击处理 - 显示养鱼小百科
  private onAIBubbleTap(): void {
    // 隐藏搜索栏（如果显示中）
    if (this.showSearchBar) {
      this.hideSearchBar()
    }

    // 随机选择一条知识
    this.tipIndex = Math.floor(Math.random() * fishTips.length)
    this.currentTip = fishTips[this.tipIndex]

    // 显示对话气泡
    this.showTipBubble = true
    this.tipBubbleProgress = 0

    // 弹出动画
    setTimeout(() => {
      animateTo({
        duration: 400,
        curve: curves.springMotion(0.5, 0.7)
      }, () => {
        this.tipBubbleProgress = 1
      })
    }, 50)

    // 清除之前的计时器
    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
    }
    this.stopTipCountdown()

    // 启动倒计时
    this.startTipCountdown()
  }

  // 隐藏对话气泡
  private hideTipBubble(): void {
    // 停止倒计时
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
          .hitTestBehavior(HitTestMode.Transparent)
        this.CustomTabBar()
        // 底部安全区域占位
        Row()
          .width('100%')
          .height(24)
          .hitTestBehavior(HitTestMode.Transparent)
      }
      .width('100%')
      .height('100%')
      .hitTestBehavior(HitTestMode.None)

      // 养鱼小百科对话气泡
      if (this.showTipBubble) {
        this.TipBubble()
      }

      // 成就达成提示 - 胶囊样式，最高层级
      if (this.showAchievementToast && this.achievementToShow) {
        this.AchievementCapsuleToast()
      }

      // 新手引导弹窗 - 最高层级
      if (this.showOnboarding) {
        OnboardingModal({
          visible: this.showOnboarding,
          onClose: () => {
            this.markOnboardingSeen()
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .bindSheet($$this.showSearchBar, this.SearchSheetContent(), {
      height: SheetSize.FIT_CONTENT,
      dragBar: true,
      showClose: false,
      backgroundColor: $r('app.color.surface'),
      onDisappear: () => {
        // 面板关闭时停止语音识别
        this.stopVoiceListening()
        this.voiceStatus = ''
      }
    })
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

  // 养鱼小百科对话气泡
  @Builder
  TipBubble() {
    // 遮罩层 - 只遮挡 Tab 栏上方区域，保留底部 Tab 栏可点击
    Column() {
      // 上方遮罩区域（点击关闭气泡）
      Column()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.hideTipBubble()
        })

      // 气泡内容区域
      Column() {
        // 对话气泡内容 - 可点击切换知识
        Column() {
          // 标题
          Row() {
            Text('🐟')
              .fontSize(16)
            Text('养鱼小百科')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
              .margin({ left: 6 })
          }
          .margin({ bottom: 10 })

          // 知识内容
          Text(this.currentTip)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .lineHeight(22)

          // 倒计时提示
          Text(`${this.tipCountdown}s 后自动关闭`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })
        }
        .width('85%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .borderWidth(1)
        .borderColor($r('app.color.divider'))

        // 气泡尖角（指向下方气泡按钮）
        Stack()
          .width(16)
          .height(16)
          .backgroundColor($r('app.color.surface'))
          .borderWidth({ right: 1, bottom: 1 })
          .borderColor($r('app.color.divider'))
          .rotate({ angle: 45 })
          .margin({ top: -9 })
          .hitTestBehavior(HitTestMode.None)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .opacity(this.tipBubbleProgress)
      .scale({
        x: 0.8 + this.tipBubbleProgress * 0.2,
        y: 0.8 + this.tipBubbleProgress * 0.2
      })
      .translate({ y: 20 - this.tipBubbleProgress * 20 })
      .hitTestBehavior(HitTestMode.Transparent)

      // 底部留空给 Tab 栏和气泡按钮（约 140px = 68px Tab栏 + 24px 安全区 + 48px 气泡按钮上半部分）
      Column()
        .width('100%')
        .height(140)
        .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
    .zIndex(99998)
    .hitTestBehavior(HitTestMode.Block)
  }

  // 搜索栏内容 - 用于 bindSheet
  @Builder
  SearchSheetContent() {
    Column() {
      // 语音状态提示
      if (this.voiceStatus) {
        Row() {
          Text(this.voiceStatus)
            .fontSize(13)
            .fontColor(this.voiceStatus.startsWith('❌') ? '#ef4444' :
              this.voiceStatus.startsWith('✓') ? $r('app.color.primary') : $r('app.color.text_secondary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })
      }

      // 搜索输入框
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
            this.stopVoiceListening()
          } else {
            this.startVoiceListening()
          }
        })

        // 输入框
        TextInput({ placeholder: '说点什么或输入关键词...', text: this.searchText })
          .layoutWeight(1)
          .height(44)
          .backgroundColor($r('app.color.card_highlight'))
          .borderRadius(22)
          .padding({ left: 16, right: 16 })
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_secondary'))
          .margin({ left: 12 })
          .onChange((value: string) => {
            this.searchText = value
            // 实时搜索
            this.doSearch()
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
        .backgroundColor($r('app.color.primary'))
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.doSearch()
        })
      }
      .width('100%')

      // 波形动画（录音中显示）
      if (this.isListening) {
        Row() {
          ForEach([1, 2, 3, 4, 5], (item: number) => {
            Column()
              .width(4)
              .height(8 + (item % 3) * 6)
              .backgroundColor($r('app.color.primary'))
              .borderRadius(2)
              .margin({ left: 3, right: 3 })
              .animation({ duration: 200 + item * 50, curve: Curve.EaseInOut })
          })
        }
        .margin({ top: 16 })
        .justifyContent(FlexAlign.Center)

        Text('请对着麦克风说话')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8 })
      }

      // 疾病搜索结果（优先显示）
      if (this.diseaseResults.length > 0 && !this.isListening) {
        Column() {
          // 如果有选中的疾病，显示详情
          if (this.selectedDisease) {
            this.DiseaseDetailCard()
          } else {
            // 显示疾病列表
            Text(`🏥 找到 ${this.diseaseResults.length} 个相关疾病`)
              .fontSize(12)
              .fontColor('#ef4444')
              .margin({ top: 16, bottom: 8 })

            ForEach(this.diseaseResults, (disease: FishDisease) => {
              Row() {
                // 疾病图标
                Text(disease.icon)
                  .fontSize(24)
                  .width(40)
                  .height(40)
                  .textAlign(TextAlign.Center)
                  .backgroundColor('#ef444420')
                  .borderRadius(20)

                // 疾病信息
                Column() {
                  Text(disease.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                  Text(disease.description)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ top: 2 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 12 })
                .layoutWeight(1)

                // 严重程度标签
                Text(disease.severity === 'severe' ? '严重' : disease.severity === 'moderate' ? '中等' : '轻微')
                  .fontSize(10)
                  .fontColor(disease.severity === 'severe' ? '#ef4444' : disease.severity === 'moderate' ? '#f97316' : '#22c55e')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(disease.severity === 'severe' ? '#ef444420' : disease.severity === 'moderate' ? '#f9731620' : '#22c55e20')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor($r('app.color.card_highlight'))
              .borderRadius(12)
              .margin({ bottom: 8 })
              .onClick(() => {
                // 展开显示疾病详情
                this.selectedDisease = disease
              })
            })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }

      // 鱼种搜索结果列表
      if (this.searchResults.length > 0 && !this.isListening && !this.selectedDisease) {
        Column() {
          Text(`🐟 找到 ${this.searchResults.length} 个鱼种`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: this.diseaseResults.length > 0 ? 8 : 16, bottom: 8 })

          // 结果列表（最多显示5条）
          ForEach(this.searchResults.slice(0, 5), (fish: FishSpecies) => {
            Row() {
              // 鱼种图标
              Text(fish.icon)
                .fontSize(24)
                .width(40)
                .height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor(fish.iconBgColor + '20')
                .borderRadius(20)

              // 鱼种信息
              Column() {
                Text(fish.name)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Text(fish.category + ' · ' + fish.temperament)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
              .layoutWeight(1)

              // 箭头
              Text('›')
                .fontSize(18)
                .fontColor($r('app.color.text_secondary'))
            }
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.card_highlight'))
            .borderRadius(12)
            .margin({ bottom: 8 })
            .onClick(() => {
              // 跳转到鱼种详情页
              this.hideSearchBar()
              router.pushUrl({
                url: 'pages/fish/FishDetailPage',
                params: { fishId: fish.id }
              })
            })
          })

          // 查看更多
          if (this.searchResults.length > 5) {
            Text(`查看全部 ${this.searchResults.length} 个结果 →`)
              .fontSize(13)
              .fontColor($r('app.color.primary'))
              .margin({ top: 8 })
              .onClick(() => {
                // 跳转到鱼种列表页面
                this.hideSearchBar()
                router.pushUrl({
                  url: 'pages/fish/FishListPage',
                  params: { searchKeyword: this.searchText }
                })
              })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }

      // 无结果提示
      if (this.searchText.trim() && this.searchResults.length === 0 && this.diseaseResults.length === 0 && !this.isListening) {
        Column() {
          Text('🔍')
            .fontSize(32)
            .margin({ top: 16 })
          Text('未找到相关内容')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 8 })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 24 })
    .constraintSize({ maxHeight: 500 })
  }

  // 疾病详情卡片
  @Builder
  DiseaseDetailCard() {
    if (this.selectedDisease) {
      Column() {
        // 返回按钮
        Row() {
          Text('← 返回列表')
            .fontSize(13)
            .fontColor($r('app.color.primary'))
        }
        .margin({ bottom: 12 })
        .onClick(() => {
          this.selectedDisease = null
        })

        // 疾病标题
        Row() {
          Text(this.selectedDisease.icon)
            .fontSize(28)
            .width(48)
            .height(48)
            .textAlign(TextAlign.Center)
            .backgroundColor('#ef444420')
            .borderRadius(24)

          Column() {
            Text(this.selectedDisease.name)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(this.selectedDisease.englishName)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
        }
        .width('100%')

        // 描述
        Text(this.selectedDisease.description)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 12 })
          .lineHeight(20)

        // 症状
        Column() {
          Text('🔍 常见症状')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 6 })
          Text(this.selectedDisease.symptoms.join('、'))
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .lineHeight(18)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 12 })
        .padding(12)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(8)

        // 治疗方法
        Column() {
          Text('💊 治疗方法')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 6 })
          ForEach(this.selectedDisease.treatments, (treatment: string, index: number) => {
            Text(`${index + 1}. ${treatment}`)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(20)
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 8 })
        .padding(12)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(8)

        // 预防措施
        Column() {
          Text('🛡️ 预防措施')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 6 })
          Text(this.selectedDisease.preventions.join('、'))
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .lineHeight(18)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 8 })
        .padding(12)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(8)

        // 恢复时间
        Row() {
          Text('⏱️ 恢复时间: ')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          Text(this.selectedDisease.recoveryTime)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
        }
        .margin({ top: 12 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ top: 16 })
    }
  }
}
