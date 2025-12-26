// 语音交互演示页面 - 测试点按、长按和语音识别功能

import { router, promptAction, curves } from '@kit.ArkUI'
import { common, abilityAccessCtrl, Permissions } from '@kit.AbilityKit'
import { connection } from '@kit.NetworkKit'
import { SpeechService, SpeechCallback } from '../../services/SpeechService'
import { fishTips } from '../../data/FishTipsData'

@Entry
@Component
struct VoiceInteractionDemoPage {
  // 气泡按钮状态
  @State bubbleScale: number = 1.0
  @State breathScale: number = 1.0

  // 提示气泡状态
  @State showTipBubble: boolean = false
  @State tipBubbleProgress: number = 0
  @State currentTip: string = ''
  private tipIndex: number = 0
  private tipAutoHideTimerId: number = -1

  // 搜索栏状态
  @State showSearchBar: boolean = false
  @State searchBarProgress: number = 0
  @State searchText: string = ''
  @State isListening: boolean = false
  @State voiceWaveScale: number = 1.0
  private voiceAnimTimerId: number = -1
  @State searchInputFocused: boolean = false

  // 录音状态提示
  @State voiceStatus: string = ''
  @State audioWriteCount: number = 0

  // 交互状态
  private touchDownTime: number = 0
  private longPressTimerId: number = -1
  private lastTapTime: number = 0
  private breathTimerId: number = -1

  // 配置参数
  private readonly DEBOUNCE_DELAY: number = 100
  private readonly LONG_PRESS_DURATION: number = 1000
  private readonly TIP_DISPLAY_DURATION: number = 3000

  // 长按触发标记
  private longPressTriggered: boolean = false

  // 日志记录
  @State logs: string[] = []

  aboutToAppear(): void {
    this.startBreathAnimation()
    this.addLog('页面加载完成')
  }

  aboutToDisappear(): void {
    this.stopBreathAnimation()
    this.clearAllTimers()
  }


  // 添加日志
  private addLog(message: string): void {
    const time = new Date().toLocaleTimeString()
    this.logs.unshift(`[${time}] ${message}`)
    if (this.logs.length > 20) {
      this.logs.pop()
    }
  }

  // 清除所有计时器
  private clearAllTimers(): void {
    if (this.tipAutoHideTimerId !== -1) clearTimeout(this.tipAutoHideTimerId)
    if (this.longPressTimerId !== -1) clearTimeout(this.longPressTimerId)
    if (this.voiceAnimTimerId !== -1) clearInterval(this.voiceAnimTimerId)
    if (this.breathTimerId !== -1) clearInterval(this.breathTimerId)
  }

  // 呼吸动画
  private startBreathAnimation(): void {
    this.breathTimerId = setInterval(() => {
      animateTo({ duration: 1500, curve: Curve.EaseInOut }, () => {
        this.breathScale = 1.05
      })
      setTimeout(() => {
        animateTo({ duration: 1500, curve: Curve.EaseInOut }, () => {
          this.breathScale = 0.95
        })
      }, 1500)
    }, 3000)
  }

  private stopBreathAnimation(): void {
    if (this.breathTimerId !== -1) {
      clearInterval(this.breathTimerId)
      this.breathTimerId = -1
    }
  }

  // 处理触摸事件
  private handleBubbleTouch(event: TouchEvent): void {
    if (event.type === TouchType.Down) {
      this.touchDownTime = Date.now()
      this.bubbleScale = 0.85
      this.longPressTriggered = false
      this.addLog('按下气泡')

      // 清除之前的长按计时器
      if (this.longPressTimerId !== -1) {
        clearTimeout(this.longPressTimerId)
      }

      // 启动长按计时器
      this.longPressTimerId = setTimeout(() => {
        this.longPressTimerId = -1
        this.longPressTriggered = true
        this.addLog(`长按触发 (${this.LONG_PRESS_DURATION}ms)`)
        this.onLongPress()
      }, this.LONG_PRESS_DURATION)

    } else if (event.type === TouchType.Up) {
      this.bubbleScale = 1.0
      const pressDuration = Date.now() - this.touchDownTime
      this.addLog(`松开气泡 (按住 ${pressDuration}ms)`)

      // 清除长按计时器
      if (this.longPressTimerId !== -1) {
        clearTimeout(this.longPressTimerId)
        this.longPressTimerId = -1
      }

      // 如果长按已触发且搜索栏显示中，松开时收回搜索栏
      if (this.longPressTriggered && this.showSearchBar) {
        this.addLog('松开收回搜索栏')
        this.hideSearchBar()
      } else if (!this.longPressTriggered && pressDuration < this.LONG_PRESS_DURATION) {
        // 短按触发点击
        this.handleTap()
      }

    } else if (event.type === TouchType.Cancel) {
      this.bubbleScale = 1.0
      this.addLog('触摸取消')
      if (this.longPressTimerId !== -1) {
        clearTimeout(this.longPressTimerId)
        this.longPressTimerId = -1
      }
      // 取消时也收回搜索栏
      if (this.longPressTriggered && this.showSearchBar) {
        this.hideSearchBar()
      }
    }
  }

  // 处理点击
  private handleTap(): void {
    const now = Date.now()

    // 气泡显示时切换内容
    if (this.showTipBubble) {
      this.addLog('切换气泡内容')
      this.switchTipContent()
      return
    }

    // 防抖检查
    if (now - this.lastTapTime < this.DEBOUNCE_DELAY) {
      this.addLog(`防抖拦截 (间隔 ${now - this.lastTapTime}ms < ${this.DEBOUNCE_DELAY}ms)`)
      return
    }

    this.lastTapTime = now
    this.addLog('点击触发')
    this.showTip()
  }

  // 显示提示气泡
  private showTip(): void {
    this.tipIndex = Math.floor(Math.random() * fishTips.length)
    this.currentTip = fishTips[this.tipIndex]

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

    this.tipAutoHideTimerId = setTimeout(() => {
      this.tipAutoHideTimerId = -1
      this.hideTipBubble()
    }, this.TIP_DISPLAY_DURATION)
  }

  // 切换气泡内容
  private switchTipContent(): void {
    if (this.tipAutoHideTimerId !== -1) {
      clearTimeout(this.tipAutoHideTimerId)
    }

    this.tipIndex = Math.floor(Math.random() * fishTips.length)
    this.currentTip = fishTips[this.tipIndex]

    this.tipAutoHideTimerId = setTimeout(() => {
      this.tipAutoHideTimerId = -1
      this.hideTipBubble()
    }, this.TIP_DISPLAY_DURATION)
  }

  // 隐藏提示气泡
  private hideTipBubble(): void {
    animateTo({ duration: 250, curve: Curve.EaseOut }, () => {
      this.tipBubbleProgress = 0
    })
    setTimeout(() => {
      this.showTipBubble = false
    }, 250)
  }

  // 长按处理 - 打开搜索栏并启动语音识别
  private onLongPress(): void {
    if (this.showTipBubble) {
      this.hideTipBubble()
    }

    this.showSearchBar = true
    this.searchBarProgress = 0
    this.searchText = ''
    this.searchInputFocused = true

    setTimeout(() => {
      animateTo({
        duration: 350,
        curve: curves.springMotion(0.6, 0.8)
      }, () => {
        this.searchBarProgress = 1
      })
    }, 50)

    // 同时启动语音识别
    setTimeout(() => {
      this.startVoiceListening()
    }, 100)
  }

  // 开始语音监听
  private async startVoiceListening(): Promise<void> {
    this.voiceStatus = '检查网络...'
    this.audioWriteCount = 0

    // 检查网络连接
    const hasNetwork = await this.checkNetworkConnection()
    if (!hasNetwork) {
      this.voiceStatus = '❌ 无网络'
      this.addLog('❌ 无网络连接，在线语音识别需要网络')
      promptAction.showToast({ message: '请检查网络连接' })
      return
    }
    this.addLog('✓ 网络连接正常')

    this.voiceStatus = '检查权限...'
    const hasPermission = await this.checkMicrophonePermission()
    if (!hasPermission) {
      this.voiceStatus = '❌ 无权限'
      this.addLog('❌ 麦克风权限未授权')
      promptAction.showToast({ message: '需要麦克风权限才能使用语音输入' })
      return
    }
    this.addLog('✓ 麦克风权限已授权')

    this.voiceStatus = '初始化引擎...'
    this.isListening = true
    this.addLog('🎤 开始语音识别，请大声说话...')
    this.startVoiceWaveAnimation()

    const speechService = SpeechService.getInstance()
    const callback: SpeechCallback = {
      onResult: (text: string, isFinal: boolean) => {
        this.searchText = text
        this.voiceStatus = isFinal ? '✓ 识别完成' : '识别中...'
        this.addLog(`📝 识别结果: ${text || '(空)'}${isFinal ? ' (最终)' : ''}`)
      },
      onError: (error: string) => {
        this.voiceStatus = `❌ ${error}`
        this.addLog(`❌ 语音识别错误: ${error}`)
        promptAction.showToast({ message: '语音识别失败，请重试' })
        this.stopVoiceListening()
      },
      onStart: () => {
        this.voiceStatus = '🎙️ 正在录音，请说话...'
        this.addLog('🎙️ 语音识别引擎已启动，正在监听...')
      },
      onEnd: () => {
        if (!this.searchText) {
          this.voiceStatus = '未检测到语音'
        }
        this.addLog('⏹️ 语音识别已结束')
        this.isListening = false
        this.stopVoiceWaveAnimation()
      }
    }

    const success = await speechService.startRecognition(callback)
    if (!success) {
      this.voiceStatus = '❌ 启动失败'
      this.isListening = false
      this.stopVoiceWaveAnimation()
      this.addLog('❌ 语音识别启动失败')
    }
  }

  // 检查网络连接
  private async checkNetworkConnection(): Promise<boolean> {
    try {
      const hasNet = connection.hasDefaultNetSync()
      this.addLog(`网络状态: ${hasNet ? '已连接' : '未连接'}`)
      return hasNet
    } catch (err) {
      // 权限不足时，假设网络可用，让语音识别自己处理网络错误
      this.addLog(`网络检查跳过（需要GET_NETWORK_INFO权限）`)
      return true
    }
  }

  // 检查麦克风权限
  private async checkMicrophonePermission(): Promise<boolean> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()
      const permissions: Permissions[] = ['ohos.permission.MICROPHONE']

      this.addLog('检查麦克风权限...')

      const grantStatus = await atManager.checkAccessToken(
        context.applicationInfo.accessTokenId,
        'ohos.permission.MICROPHONE'
      )

      this.addLog(`权限状态: ${grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED ? '已授权' : '未授权'}`)

      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true
      }

      this.addLog('请求麦克风权限...')
      const result = await atManager.requestPermissionsFromUser(context, permissions)
      const granted = result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
      this.addLog(`权限请求结果: ${granted ? '已授权' : '被拒绝'}`)
      return granted
    } catch (err) {
      this.addLog(`权限检查失败: ${err}`)
      return false
    }
  }

  // 停止语音监听
  private async stopVoiceListening(): Promise<void> {
    if (!this.isListening) return

    this.voiceStatus = '处理中...'
    const speechService = SpeechService.getInstance()
    await speechService.stopRecognition()

    this.isListening = false
    this.stopVoiceWaveAnimation()
    this.addLog('停止语音识别')
  }

  // 取消语音监听
  private async cancelVoiceListening(): Promise<void> {
    if (!this.isListening) return

    const speechService = SpeechService.getInstance()
    await speechService.cancelRecognition()

    this.isListening = false
    this.stopVoiceWaveAnimation()
    this.addLog('取消语音识别')
  }

  // 语音波动动画
  private startVoiceWaveAnimation(): void {
    this.voiceAnimTimerId = setInterval(() => {
      animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
        this.voiceWaveScale = 1.2
      })
      setTimeout(() => {
        animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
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
    // 改为停止识别（获取结果），而不是取消
    this.stopVoiceListening()
    this.searchInputFocused = false
    animateTo({ duration: 250, curve: Curve.EaseOut }, () => {
      this.searchBarProgress = 0
    })
    setTimeout(() => {
      this.showSearchBar = false
      // 不清空 searchText，保留识别结果
      // this.searchText = ''
    }, 250)
    this.addLog('关闭搜索栏')
  }

  // 执行搜索
  private doSearch(): void {
    if (this.searchText.trim()) {
      this.addLog(`执行搜索: ${this.searchText}`)
      promptAction.showToast({ message: `搜索: ${this.searchText}` })
      this.hideSearchBar()
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部导航
        this.HeaderSection()

        // 说明卡片
        this.InstructionCard()

        // 日志区域
        this.LogSection()
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      // 气泡按钮
      this.BubbleButton()

      // 提示气泡
      if (this.showTipBubble) {
        this.TipBubble()
      }

      // 搜索栏
      if (this.showSearchBar) {
        this.SearchBar()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Column() {
      Row() {
        Row() {
          Image($r('app.media.arrow_left'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => router.back())

        Text('语音交互演示')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()
        Row().width(40).height(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 56, bottom: 12 })

      // 固定搜索栏
      this.FixedSearchBar()
    }
    .width('100%')
  }

  @Builder
  FixedSearchBar() {
    Row() {
      // 搜索图标
      Image($r('app.media.ic_search'))
        .width(20)
        .height(20)
        .fillColor($r('app.color.text_secondary'))

      // 搜索输入框
      TextInput({ placeholder: '搜索养鱼知识...' })
        .layoutWeight(1)
        .height(40)
        .backgroundColor(Color.Transparent)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_secondary'))
        .margin({ left: 12, right: 12 })
        .onChange((value: string) => {
          this.addLog(`搜索输入: ${value}`)
        })
        .onSubmit(() => {
          this.addLog('搜索提交')
        })

      // 语音按钮
      Column() {
        Image($r('app.media.signal'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.text_secondary'))
      }
      .width(36)
      .height(36)
      .backgroundColor('#36e27b20')
      .borderRadius(18)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.addLog('点击语音按钮')
        this.startVoiceListening()
      })
    }
    .width('100%')
    .height(48)
    .padding({ left: 16, right: 8 })
    .margin({ left: 16, right: 16, bottom: 8 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
  }

  @Builder
  InstructionCard() {
    Column() {
      Text('交互说明')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 12 })

      Row() {
        Column() {
          Image($r('app.media.play'))
            .width(20)
            .height(20)
            .fillColor('#3b82f6')
        }
        .width(36)
        .height(36)
        .backgroundColor('#3b82f620')
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('点击')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('显示养鱼小百科，3秒后自动消失')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        Column() {
          Image($r('app.media.refresh'))
            .width(20)
            .height(20)
            .fillColor('#f97316')
        }
        .width(36)
        .height(36)
        .backgroundColor('#f9731620')
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('再次点击')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('气泡显示时点击切换内容')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        Column() {
          Image($r('app.media.signal'))
            .width(20)
            .height(20)
            .fillColor('#a855f7')
        }
        .width(36)
        .height(36)
        .backgroundColor('#a855f720')
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('长按 1 秒')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('弹出搜索栏，松开后收回')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)
      }
      .width('100%')

      Row() {
        Text(`防抖: ${this.DEBOUNCE_DELAY}ms`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#36e27b20')
          .borderRadius(8)

        Text(`长按: ${this.LONG_PRESS_DURATION}ms`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#3b82f620')
          .borderRadius(8)
          .margin({ left: 8 })

        Text(`显示: ${this.TIP_DISPLAY_DURATION}ms`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#f9731620')
          .borderRadius(8)
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }

  @Builder
  LogSection() {
    Column() {
      Row() {
        Text('交互日志')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text('清空')
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            this.logs = []
            this.addLog('日志已清空')
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      Scroll() {
        Column() {
          ForEach(this.logs, (log: string, index: number) => {
            Text(log)
              .fontSize(11)
              .fontColor(index === 0 ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .width('100%')
              .margin({ bottom: 4 })
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .layoutWeight(1)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16, bottom: 120 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }

  @Builder
  BubbleButton() {
    Column() {
      Image($r('app.media.message'))
        .width(32)
        .height(32)
        .fillColor(Color.White)
    }
    .width(60)
    .height(60)
    .backgroundColor($r('app.color.primary'))
    .borderRadius(30)
    .justifyContent(FlexAlign.Center)
    .scale({ x: this.bubbleScale * this.breathScale, y: this.bubbleScale * this.breathScale })
    .shadow({
      radius: 16,
      color: '#36e27b40',
      offsetX: 0,
      offsetY: 4
    })
    .position({ x: '50%', y: '85%' })
    .translate({ x: '-50%', y: '-50%' })
    .hitTestBehavior(HitTestMode.Block)
    .onTouch((event: TouchEvent) => this.handleBubbleTouch(event))
  }

  @Builder
  TipBubble() {
    Column() {
      Text(this.currentTip)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .maxLines(4)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width(260)
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .shadow({
      radius: 20,
      color: '#00000030',
      offsetX: 0,
      offsetY: 8
    })
    .position({ x: '50%', y: '70%' })
    .translate({ x: '-50%', y: '-50%' })
    .scale({ x: this.tipBubbleProgress, y: this.tipBubbleProgress })
    .opacity(this.tipBubbleProgress)
    .hitTestBehavior(HitTestMode.Block)
  }

  @Builder
  SearchBar() {
    Column() {
      // 状态提示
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
          Image($r('app.media.signal'))
            .width(24)
            .height(24)
            .fillColor(this.isListening ? $r('app.color.primary') : $r('app.color.text_secondary'))
            .scale({ x: this.voiceWaveScale, y: this.voiceWaveScale })
        }
        .width(44)
        .height(44)
        .backgroundColor(this.isListening ? '#36e27b20' : '#36e27b10')
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.isListening) {
            this.stopVoiceListening()
          } else {
            this.startVoiceListening()
          }
        })

        // 输入框
        TextInput({ text: this.searchText, placeholder: '说点什么...' })
          .layoutWeight(1)
          .height(44)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_secondary'))
          .margin({ left: 12, right: 12 })
          .defaultFocus(this.searchInputFocused)
          .onChange((value: string) => {
            this.searchText = value
          })
          .onSubmit(() => this.doSearch())

        // 搜索按钮
        Column() {
          Image($r('app.media.ic_search'))
            .width(20)
            .height(20)
            .fillColor(Color.White)
        }
        .width(44)
        .height(44)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.doSearch())
      }
      .width('100%')
      .padding({ left: 8, right: 8 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(28)

      // 录音提示
      if (this.isListening) {
        Text('请对着麦克风说话，说完后松开按钮')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 12 })
      }

      // 关闭按钮
      Text('关闭')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 16 })
        .onClick(() => this.hideSearchBar())
    }
    .width('100%')
    .padding({ left: 20, right: 20, bottom: 40 })
    .position({ x: 0, y: '100%' })
    .translate({ x: 0, y: `${-100 * this.searchBarProgress}%` })
    .opacity(this.searchBarProgress)
    .hitTestBehavior(HitTestMode.Block)
  }
}
