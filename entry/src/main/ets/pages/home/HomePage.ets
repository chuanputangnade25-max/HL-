// 首页 - Dashboard + 鱼缸管理
import { router } from '@kit.ArkUI'
import { curves } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'
import { ReminderTask, TempTask, reminderStore } from '../../model/ReminderModel'
import { bleManager, ConnectionState } from '../../services/BleManager'
import { BluetoothIcon } from '../../components/BluetoothIcon'
import { ActivityLog, activityLogStore } from '../../model/ActivityLogModel'
import { stabilityScoreService, StabilityScore } from '../../services/StabilityScoreService'
import { waterQualityStore, WaterQualityRecord } from '../../model/WaterQualityModel'
import { SkeletonLoader } from '../../components/SkeletonLoader'
import { BubbleBackground } from '../../components/BubbleBackground'
import { loadUnitPreference, UnitSystem } from '../../utils/UnitPreferenceUtils'

// 智能建议数据结构
interface SmartSuggestion {
  type: 'warning' | 'tip' | 'action' | 'celebrate'
  icon: string
  iconColor: string
  title: string
  description: string
  actionText: string
  secondaryText?: string
  onAction: () => void
  onSecondary?: () => void
}

@Component
export struct HomePage {
  @State aquariums: AquariumData[] = []
  @State isLoading: boolean = true  // 加载状态
  @Prop @Watch('onRefresh') refreshKey: number = 0
  @Prop @Watch('onTabChange') currentTabIndex: number = 0
  @State actionScales: number[] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
  @State addCardScale: number = 1.0
  // 铃铛通知弹窗状态
  @State showNotificationPanel: boolean = false
  @State notificationPanelProgress: number = 0
  @State upcomingTasks: ReminderTask[] = []
  @State upcomingTempTasks: TempTask[] = []  // 即将待办的临时任务
  // 蓝牙连接状态
  @State bleConnectionState: ConnectionState = 'disconnected'
  @State connectedDeviceMac: string | null = null
  // 最近活动日志
  @State recentActivityLogs: ActivityLog[] = []
  // 今日概览数据
  @State overallScore: number = 0
  @State overallScoreLevel: string = '良好'
  @State overallScoreColor: ResourceColor = $r('app.color.primary')
  @State aquariumStatusText: string = '暂无鱼缸'
  @State todayTaskCount: number = 0
  @State overdueTaskCount: number = 0
  // 智能建议
  @State currentSuggestion: SmartSuggestion | null = null
  @State suggestionDismissed: boolean = false
  // 单位系统
  @State @Watch('onUnitChange') currentUnitSystem: UnitSystem = 'metric'
  @State unitRefreshKey: number = 0  // 用于强制刷新单位显示
  private listener: () => void = () => {}
  private reminderListener: () => void = () => {}
  private bleStateListener: (state: ConnectionState) => void = () => {}

  // 单位变化时触发刷新
  onUnitChange() {
    console.info('[HomePage] onUnitChange triggered, new unit:', this.currentUnitSystem)
    this.unitRefreshKey++
  }

  aboutToAppear() {
    this.loadData()
    this.loadUnitPreference()
    // 添加监听器，当数据变化时自动刷新
    this.listener = () => {
      this.loadData()
    }
    this.reminderListener = () => {
      this.loadData()
    }
    // 蓝牙状态监听
    this.bleStateListener = (state: ConnectionState) => {
      this.bleConnectionState = state
      this.connectedDeviceMac = bleManager.connectedDeviceMac
    }
    aquariumStore.addListener(this.listener)
    reminderStore.addListener(this.reminderListener)
    bleManager.addStateListener(this.bleStateListener)
    // 初始化蓝牙状态
    this.bleConnectionState = bleManager.connectionState
    this.connectedDeviceMac = bleManager.connectedDeviceMac
  }

  // 页面重新显示时刷新数据
  onPageShow() {
    this.loadData()
    this.loadUnitPreference()
    // 刷新蓝牙状态
    this.bleConnectionState = bleManager.connectionState
    this.connectedDeviceMac = bleManager.connectedDeviceMac
  }

  // 加载单位偏好设置
  async loadUnitPreference(): Promise<void> {
    console.info('[HomePage] loadUnitPreference called')
    try {
      const context = getContext(this) as common.UIAbilityContext
      const newUnit = await loadUnitPreference(context)
      console.info('[HomePage] Loaded unit system:', newUnit, 'current:', this.currentUnitSystem)
      if (newUnit !== this.currentUnitSystem) {
        this.currentUnitSystem = newUnit
        // 强制触发 aquariums 列表重新渲染
        this.aquariums = [...this.aquariums]
        console.info('[HomePage] Unit changed, triggered aquariums refresh')
      }
      console.info('[HomePage] Updated currentUnitSystem to:', this.currentUnitSystem)
    } catch (err) {
      console.error('[HomePage] Failed to load unit preference:', err)
    }
  }

  // 转换容量显示（升 -> 加仑）
  convertVolume(volumeStr: string): string {
    console.info('[HomePage] convertVolume called, unit:', this.currentUnitSystem, 'input:', volumeStr)
    if (this.currentUnitSystem === 'metric') {
      return volumeStr
    }
    // 提取数字部分
    const match = volumeStr.match(/(\d+(?:\.\d+)?)/)
    if (match) {
      const liters = parseFloat(match[1])
      const gallons = (liters * 0.264172).toFixed(1)
      const result = `${gallons}gal`
      console.info('[HomePage] convertVolume result:', result)
      return result
    }
    return volumeStr
  }

  // 转换温度显示（摄氏度 -> 华氏度）
  convertTemperature(tempStr: string): string {
    console.info('[HomePage] convertTemperature called, unit:', this.currentUnitSystem, 'input:', tempStr)
    if (this.currentUnitSystem === 'metric') {
      return tempStr
    }
    // 提取数字部分
    const match = tempStr.match(/(\d+(?:\.\d+)?)/)
    if (match) {
      const celsius = parseFloat(match[1])
      const fahrenheit = (celsius * 9 / 5 + 32).toFixed(1)
      const result = `${fahrenheit}°F`
      console.info('[HomePage] convertTemperature result:', result)
      return result
    }
    return tempStr
  }

  aboutToDisappear() {
    // 移除监听器
    aquariumStore.removeListener(this.listener)
    reminderStore.removeListener(this.reminderListener)
    bleManager.removeStateListener(this.bleStateListener)
  }

  onRefresh() {
    console.info('[HomePage] onRefresh called, refreshKey:', this.refreshKey)
    this.loadData()
    this.loadUnitPreference()
  }

  // 当Tab切换时，自动隐藏通知面板
  onTabChange() {
    if (this.currentTabIndex !== 0 && this.showNotificationPanel) {
      this.showNotificationPanel = false
      this.notificationPanelProgress = 0
    }
  }

  loadData() {
    // 只在首次加载时显示骨架屏，后续刷新直接更新数据
    const isFirstLoad = this.aquariums.length === 0 && this.isLoading
    this.aquariums = [...aquariumStore.getAquariums()]
    this.upcomingTasks = reminderStore.getUpcomingTasks()
    this.upcomingTempTasks = reminderStore.getUpcomingTempTasks()
    this.recentActivityLogs = activityLogStore.getRecentLogs(3)
    // 计算今日概览数据
    this.calculateOverviewData()
    // 生成智能建议
    this.generateSmartSuggestion()
    // 首次加载完成后关闭骨架屏
    if (isFirstLoad) {
      this.isLoading = false
    }
  }

  // 计算今日概览数据
  calculateOverviewData() {
    // 计算任务数据
    const overdueTasks = reminderStore.getOverdueTasks()
    const todayTasks = reminderStore.getTodayTasks()
    const overdueTempTasks = reminderStore.getOverdueTempTasks()
    const todayTempTasks = reminderStore.getTodayLaterTempTasks()

    this.overdueTaskCount = overdueTasks.length + overdueTempTasks.length
    this.todayTaskCount = todayTasks.length + todayTempTasks.filter((t: TempTask) => !t.isCompleted).length +
      this.upcomingTasks.length + this.upcomingTempTasks.length + this.overdueTaskCount

    // 计算综合评分
    if (this.aquariums.length === 0) {
      this.overallScore = 0
      this.overallScoreLevel = '暂无'
      this.overallScoreColor = $r('app.color.text_tertiary')
      this.aquariumStatusText = '暂无鱼缸'
      return
    }

    let totalScore = 0
    let validCount = 0
    let hasWarning = false
    let hasDanger = false

    for (let i = 0; i < this.aquariums.length; i++) {
      const aquarium = this.aquariums[i]
      // 获取水质记录
      const records = waterQualityStore.getRecordsByAquarium(aquarium.id)
      // 获取当前温度和pH
      let currentTemp = 26
      let currentPh = 7.0
      if (records.length > 0) {
        const latest = records[records.length - 1]
        currentTemp = latest.temperature
        currentPh = latest.ph
      } else {
        // 从鱼缸数据获取
        const tempMatch = aquarium.temperature.match(/([\d.]+)/)
        if (tempMatch) {
          currentTemp = parseFloat(tempMatch[1])
        }
        // 获取pH值
        if (aquarium.ph) {
          currentPh = parseFloat(aquarium.ph) || 7.0
        }
      }

      const score = stabilityScoreService.calculateScore(aquarium, currentTemp, currentPh, records)
      totalScore += score.totalScore
      validCount++

      // 实时同步状态到鱼缸数据
      if (aquarium.status !== score.levelText || aquarium.statusColor !== score.levelColor) {
        aquarium.status = score.levelText
        aquarium.statusColor = score.levelColor
        aquariumStore.updateAquarium(aquarium.id, aquarium)
      }

      if (score.level === 'danger') {
        hasDanger = true
      } else if (score.level === 'poor' || score.level === 'fair') {
        hasWarning = true
      }
    }

    if (validCount > 0) {
      this.overallScore = Math.round(totalScore / validCount)

      // 确定等级 - 支持深色适配
      if (this.overallScore >= 90) {
        this.overallScoreLevel = '优秀'
        this.overallScoreColor = $r('app.color.primary')
      } else if (this.overallScore >= 75) {
        this.overallScoreLevel = '良好'
        this.overallScoreColor = $r('app.color.success')
      } else if (this.overallScore >= 60) {
        this.overallScoreLevel = '一般'
        this.overallScoreColor = $r('app.color.warning')
      } else if (this.overallScore >= 40) {
        this.overallScoreLevel = '较差'
        this.overallScoreColor = '#F97316' // 橙色
      } else {
        this.overallScoreLevel = '危险'
        this.overallScoreColor = $r('app.color.error')
      }

      // 生成状态文本
      if (hasDanger) {
        this.aquariumStatusText = '有鱼缸需要关注'
      } else if (hasWarning) {
        this.aquariumStatusText = `${validCount}缸状态一般`
      } else {
        this.aquariumStatusText = `${validCount}缸全部${this.overallScoreLevel}`
      }
    }
  }

  // 生成智能建议
  generateSmartSuggestion(): void {
    if (this.suggestionDismissed) return

    // 优先级1: 逾期任务
    if (this.overdueTaskCount > 0) {
      const overdueTasks = reminderStore.getOverdueTasks()
      if (overdueTasks.length > 0) {
        const task = overdueTasks[0]
        this.currentSuggestion = {
          type: 'warning',
          icon: '⚠️',
          iconColor: '#ef4444',
          title: `${task.title}已逾期`,
          description: `建议尽快完成，避免影响鱼只健康`,
          actionText: '去完成',
          secondaryText: '查看详情',
          onAction: (): void => {
            router.pushUrl({ url: 'pages/Index', params: { tabIndex: 2 } })
          },
          onSecondary: (): void => {
            router.pushUrl({ url: 'pages/Index', params: { tabIndex: 2 } })
          }
        }
        return
      }
    }

    // 优先级2: 水质异常
    for (let i = 0; i < this.aquariums.length; i++) {
      const aquarium = this.aquariums[i]
      const records = waterQualityStore.getRecordsByAquarium(aquarium.id)
      if (records.length > 0) {
        const latest = records[records.length - 1]
        // 检查温度异常
        if (latest.temperature < 22 || latest.temperature > 30) {
          this.currentSuggestion = {
            type: 'warning',
            icon: '🌡️',
            iconColor: '#f97316',
            title: `${aquarium.name}水温异常`,
            description: `当前${latest.temperature}°C，建议调整到24-28°C`,
            actionText: '去调整',
            secondaryText: '了解更多',
            onAction: (): void => {
              router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: aquarium.id } })
            },
            onSecondary: (): void => {
              router.pushUrl({ url: 'pages/tools/ToolDetailPage', params: { toolId: 'temperature' } })
            }
          }
          return
        }
        // 检查pH异常
        if (latest.ph < 6.0 || latest.ph > 8.5) {
          this.currentSuggestion = {
            type: 'warning',
            icon: '💧',
            iconColor: '#3b82f6',
            title: `${aquarium.name}pH值偏${latest.ph < 6.0 ? '低' : '高'}`,
            description: `当前pH ${latest.ph}，建议48小时内换水20%`,
            actionText: '去记录换水',
            secondaryText: '查看原因',
            onAction: (): void => {
              router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: aquarium.id } })
            },
            onSecondary: (): void => {
              router.pushUrl({ url: 'pages/tools/ToolDetailPage', params: { toolId: 'water_test' } })
            }
          }
          return
        }
      }
    }

    // 优先级3: 评分较低的鱼缸
    if (this.overallScore > 0 && this.overallScore < 60) {
      this.currentSuggestion = {
        type: 'tip',
        icon: '💡',
        iconColor: '#eab308',
        title: '鱼缸状态需要关注',
        description: `综合评分${this.overallScore}分，建议检查水质和维护情况`,
        actionText: '查看详情',
        onAction: (): void => {
          if (this.aquariums.length > 0) {
            router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: this.aquariums[0].id } })
          }
        }
      }
      return
    }

    // 优先级4: 即将到来的任务提醒
    if (this.upcomingTasks.length > 0) {
      const task = this.upcomingTasks[0]
      this.currentSuggestion = {
        type: 'action',
        icon: '⏰',
        iconColor: '#14b8a6',
        title: `${task.title}即将开始`,
        description: task.description,
        actionText: '去完成',
        onAction: (): void => {
          router.pushUrl({ url: 'pages/Index', params: { tabIndex: 2 } })
        }
      }
      return
    }

    // 优先级5: 新用户引导 - 没有鱼缸
    if (this.aquariums.length === 0) {
      this.currentSuggestion = {
        type: 'tip',
        icon: '🐠',
        iconColor: '#36e27b',
        title: '开始你的养鱼之旅',
        description: '添加第一个鱼缸，开启智能养鱼体验',
        actionText: '添加鱼缸',
        onAction: (): void => {
          router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' })
        }
      }
      return
    }

    // 优先级6: 一切正常 - 鼓励
    if (this.overallScore >= 80 && this.todayTaskCount === 0) {
      this.currentSuggestion = {
        type: 'celebrate',
        icon: '🎉',
        iconColor: '#36e27b',
        title: '今日状态良好',
        description: '所有鱼缸运行正常，继续保持！',
        actionText: '查看报告',
        onAction: (): void => {
          if (this.aquariums.length > 0) {
            router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: this.aquariums[0].id } })
          }
        }
      }
      return
    }

    // 默认: 今日任务提示
    if (this.todayTaskCount > 0) {
      this.currentSuggestion = {
        type: 'action',
        icon: '📋',
        iconColor: '#3b82f6',
        title: `今日还有${this.todayTaskCount}项任务`,
        description: '按时完成任务，保持鱼缸健康',
        actionText: '查看任务',
        onAction: (): void => {
          router.pushUrl({ url: 'pages/Index', params: { tabIndex: 2 } })
        }
      }
    }
  }

  // 获取即将待办临时任务的描述
  getUpcomingTempTaskDescription(task: TempTask): string {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const taskTimeParts = task.time.split(':')
    const taskHour = parseInt(taskTimeParts[0])
    const taskMinute = parseInt(taskTimeParts[1])
    const remainMinutes = (taskHour - currentHour) * 60 + (taskMinute - currentMinute)
    if (remainMinutes <= 0) {
      return `即将开始 · ${task.aquariumName}`
    } else {
      return `${remainMinutes}分钟后 · ${task.aquariumName}`
    }
  }

  // 切换通知面板显示
  toggleNotificationPanel() {
    if (this.showNotificationPanel) {
      // 关闭动画
      this.getUIContext()?.animateTo({
        duration: 300,
        curve: curves.cubicBezierCurve(0.2, 0, 0, 1)
      }, () => {
        this.notificationPanelProgress = 0
      })
      setTimeout(() => {
        this.showNotificationPanel = false
      }, 300)
    } else {
      // 打开动画
      this.showNotificationPanel = true
      this.getUIContext()?.animateTo({
        duration: 350,
        curve: curves.springMotion(0.5, 0.8)
      }, () => {
        this.notificationPanelProgress = 1
      })
    }
  }

  build() {
    Stack() {
      if (this.isLoading) {
        // 骨架屏
        SkeletonLoader({ type: 'home' })
      } else {
        Column() {
          // 顶部Header
          this.HeaderSection()

          // 可滚动内容区
          Scroll() {
            Column() {
              // 今日面板 - 一体化 1
              Column() {
                this.OverviewSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.98, y: 0.98 }))
                .animation({ duration: 500, curve: Curve.EaseOut }))
              
              // 工具箱 - 极简 2
              Column() {
                this.ToolboxSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 500, curve: Curve.EaseOut, delay: 100 }))
              
              // 我的鱼缸 - 画框 3
              Column() {
                this.AquariumsSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 30 }))
                .animation({ duration: 500, curve: Curve.EaseOut, delay: 200 }))
              
              // 最近动态 - 极简 4
              Column() {
                this.RecentActivitySection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 40 }))
                .animation({ duration: 500, curve: Curve.EaseOut, delay: 300 }))
            }
            .width('100%')
            .padding({ bottom: 120 })
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
        }
        .width('100%')
        .height('100%')
      }

      // 通知面板
      if (this.showNotificationPanel) {
        this.NotificationPanelOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Stack() {
          Image($r('app.media.avatar_yyb'))
            .width(48)
            .height(48)
            .borderRadius(24)
            .borderWidth(2)
            .borderColor($r('app.color.surface'))
            .shadow({ radius: 10, color: '#00000008', offsetY: 4 })
          Circle()
            .width(12)
            .height(12)
            .fill($r('app.color.success')) // 在线绿色
            .stroke($r('app.color.surface'))
            .strokeWidth(2)
            .position({ x: 36, y: 36 })
        }
        .width(48)
        .height(48)

        Column() {
          Text('早上好,')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
          Text('养鱼达人')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })
      }

      // 极简铃铛
      Stack() {
        Column()
          .width(48)
          .height(48)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(24)
          .shadow({ radius: 12, color: '#00000005', offsetY: 4 })
        Image($r('app.media.ic_bell'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.text_primary'))
        if (this.upcomingTasks.length > 0 || this.upcomingTempTasks.length > 0) {
          Circle()
            .width(8)
            .height(8)
            .fill($r('app.color.error'))
            .position({ x: 32, y: 12 })
        }
      }
      .width(48)
      .height(48)
      .onClick(() => {
        this.toggleNotificationPanel()
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 24, right: 24, top: 56, bottom: 8 })
  }

  @Builder
  OverviewSection() {
    Column() {
      // 合并卡片面板
      Stack({ alignContent: Alignment.TopEnd }) {
        // 背景卡片
        Column()
          .width('100%')
          .height(160)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(32)
          .shadow({ radius: 24, color: '#00000005', offsetY: 12 })

        Row() {
          // 左侧：状态环与分数值
          Stack() {
            // 背景环
            Circle()
              .width(90)
              .height(90)
              .fill(Color.Transparent)
              .stroke($r('app.color.overview_divider'))
              .strokeWidth(8)
            
            // 进度环
            Circle()
              .width(90)
              .height(90)
              .fill(Color.Transparent)
              .stroke(this.overallScoreColor)
              .strokeWidth(8)
              // 简易进度展示
              .strokeDashArray([this.overallScore * 2.8, 300])
              .rotate({ angle: -90 })

            Column() {
              Text(this.overallScore.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text('分')
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: -2 })
            }
          }
          .width(90)
          .height(90)
          .margin({ left: 24 })

          // 右侧内容
          Column() {
            Text(this.aquariumStatusText)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            
            Text(this.currentSuggestion?.title ?? '状态极佳')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 6 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Row() {
              Text(this.todayTaskCount > 0 ? `${this.todayTaskCount}个待办任务` : '任务已结清')
                .fontSize(12)
                .fontColor(this.todayTaskCount > 0 ? $r('app.color.warning') : $r('app.color.success'))
                .fontWeight(FontWeight.Medium)
              
              Image($r('app.media.arrow_right'))
                .width(12)
                .height(12)
                .fillColor($r('app.color.text_tertiary'))
                .margin({ left: 4 })
            }
            .margin({ top: 12 })
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor($r('app.color.overview_tag_bg'))
            .borderRadius(16)
            .onClick(() => {
              router.pushUrl({ url: 'pages/Index', params: { tabIndex: 2 } })
            })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 24, right: 24 })
        }
        .width('100%')
        .height(160)
        .alignItems(VerticalAlign.Center)

        // 右上角小标签
        Text(this.overallScoreLevel)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor(this.overallScoreColor)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius({ bottomLeft: 20, topRight: 32 })
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 24 })
  }

  @Builder
  ToolboxSection() {
    Column() {
      Row() {
        Text('快捷工具')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 工具列表
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        this.MinimalToolItem($r('app.media.ic_water_test'), '水质', '#3B82F6', 0)
        this.MinimalToolItem($r('app.media.ic_temperature'), '温度', '#F43F5E', 1)
        this.MinimalToolItem($r('app.media.ic_cleaning'), '清洁', '#10B981', 2)
        this.MinimalToolItem($r('app.media.ic_medicine'), '防治', '#8B5CF6', 3)
        this.MinimalToolItem($r('app.media.ic_feeding'), '喂食', '#F59E0B', 4)
        this.MinimalToolItem($r('app.media.ic_oxygen'), '增氧', '#06B6D4', 5)
        this.MinimalToolItem($r('app.media.ic_filter'), '过滤', '#6366F1', 6)
        this.MinimalToolItem($r('app.media.gear'), '更多', '#64748B', 7)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 40 })
  }

  @Builder
  MinimalToolItem(icon: Resource, label: string, color: string, index: number) {
    Column() {
      Column() {
        Image(icon)
          .width(24)
          .height(22)
          .fillColor(color)
          .opacity(0.9)
      }
      .width(64)
      .height(64)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(22)
      .justifyContent(FlexAlign.Center)
      .borderWidth(1)
      .borderColor($r('app.color.overview_divider'))
      .shadow({ radius: 8, color: '#00000003', offsetY: 4 })
      .scale({ x: this.actionScales[index], y: this.actionScales[index] })
      .animation({ curve: curves.springMotion(0.4, 0.8) })

      Text(label)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 10 })
    }
    .width('23%')
    .margin({ bottom: 20 })
    .onClick(() => {
      this.handleToolClick(label, index)
    })
  }

  private handleToolClick(label: string, index: number) {
    this.actionScales[index] = 0.9
    setTimeout(() => {
      this.actionScales[index] = 1.0
      const toolIdMap: Record<string, string> = {
        '水质': 'water_test',
        '温度': 'temperature',
        '清洁': 'cleaning',
        '防治': 'disease',
        '喂食': 'feeding',
        '增氧': 'aeration',
        '过滤': 'filtration',
        '更多': ''
      }
      const toolId = toolIdMap[label]
      if (toolId !== undefined) {
        router.pushUrl({ url: 'pages/tools/ToolDetailPage', params: { toolId: toolId } })
      }
    }, 100)
  }

  @Builder
  AquariumsSection() {
    Column() {
      Row() {
        Text('我的鱼缸')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        
        Blank()
        
        Text('查看全部')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Bold)
          .onClick(() => {
            router.pushUrl({ url: 'pages/aquarium/AquariumListPage' })
          })
      }
      .width('100%')
      .margin({ bottom: 20 })

      Scroll() {
        Row({ space: 20 }) {
          ForEach(this.aquariums, (item: AquariumData) => {
            this.GlassAquariumCard(item)
          }, (item: AquariumData) => `${item.id}_${this.unitRefreshKey}`)
          this.MinimalAddCard()
        }
        .padding({ bottom: 10, right: 24 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .padding({ left: 24, top: 40 })
  }

  @Builder
  GlassAquariumCard(item: AquariumData) {
    Column() {
      // 顶部图片区域 - 如果没有照片则显示磨砂玻璃样式
      Stack({ alignContent: Alignment.TopEnd }) {
        if (item.coverImage && item.coverImage.length > 0) {
          Image(item.coverImage.startsWith('resource://') ? $r('app.media.OIP') : item.coverImage)
            .width('100%')
            .height(160)
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: 28, topRight: 28 })
        } else {
          // 磨砂玻璃占位样式
          Column()
            .width('100%')
            .height(160)
            .backgroundColor($r('app.color.glass_placeholder_bg'))
            .backgroundBlurStyle(BlurStyle.Regular) // 磨砂玻璃效果
            .borderRadius({ topLeft: 28, topRight: 28 })
            .borderWidth(1)
            .borderColor($r('app.color.glass_placeholder_border'))
        }

        // 状态胶囊
        Text(item.status.toUpperCase())
          .fontSize(10)
          .fontWeight(FontWeight.Bolder)
          .fontColor(Color.White)
          .backgroundColor(item.statusColor)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(10)
          .margin({ top: 14, right: 14 })
          .shadow({ radius: 8, color: item.statusColor + '40' })
      }
      .width('100%')

      // 底部信息栏 - 改为背景白色
      Column() {
        Text(item.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ bottom: 16 })

        // 三段式数据 - 直接内联显示以确保状态变化能触发更新
        Row() {
          // VOL
          Column() {
            Text('VOL')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ bottom: 4 })
            Text(this.currentUnitSystem === 'imperial' ? this.convertToGallons(item.volume) : item.volume)
              .fontSize(16)
              .fontWeight(FontWeight.Bolder)
              .fontColor($r('app.color.text_primary'))
          }
          .alignItems(HorizontalAlign.Start)

          Divider()
            .vertical(true)
            .height(20)
            .color($r('app.color.overview_divider'))
            .margin({ left: 15, right: 15 })

          // FISH
          Column() {
            Text('FISH')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ bottom: 4 })
            Text(item.fishCount.toString())
              .fontSize(16)
              .fontWeight(FontWeight.Bolder)
              .fontColor($r('app.color.text_primary'))
          }
          .alignItems(HorizontalAlign.Start)

          Divider()
            .vertical(true)
            .height(20)
            .color($r('app.color.overview_divider'))
            .margin({ left: 15, right: 15 })

          // TEMP
          Column() {
            Text('TEMP')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ bottom: 4 })
            Text(this.currentUnitSystem === 'imperial' ? this.convertToFahrenheit(item.temperature) : item.temperature)
              .fontSize(16)
              .fontWeight(FontWeight.Bolder)
              .fontColor($r('app.color.text_primary'))
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }
      .width('100%')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
      .backgroundColor($r('app.color.surface')) // 适配深浅色
      .borderRadius({ bottomLeft: 28, bottomRight: 28 })
    }
    .width(280)
    .borderRadius(28)
    .shadow({ radius: 20, color: '#00000008', offsetY: 10 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: item.id } })
    })
  }

  // 转换为加仑
  convertToGallons(volumeStr: string): string {
    const match = volumeStr.match(/(\d+(?:\.\d+)?)/)
    if (match) {
      const liters = parseFloat(match[1])
      const gallons = (liters * 0.264172).toFixed(1)
      return `${gallons}gal`
    }
    return volumeStr
  }

  // 转换为华氏度
  convertToFahrenheit(tempStr: string): string {
    const match = tempStr.match(/(\d+(?:\.\d+)?)/)
    if (match) {
      const celsius = parseFloat(match[1])
      const fahrenheit = (celsius * 9 / 5 + 32).toFixed(1)
      return `${fahrenheit}°F`
    }
    return tempStr
  }

  // 获取显示用的容量（根据单位系统转换）
  getDisplayVolume(volumeStr: string): string {
    console.info('[HomePage] getDisplayVolume, unit:', this.currentUnitSystem)
    if (this.currentUnitSystem === 'imperial') {
      const match = volumeStr.match(/(\d+(?:\.\d+)?)/)
      if (match) {
        const liters = parseFloat(match[1])
        const gallons = (liters * 0.264172).toFixed(1)
        return `${gallons}gal`
      }
    }
    return volumeStr
  }

  // 获取显示用的温度（根据单位系统转换）
  getDisplayTemperature(tempStr: string): string {
    console.info('[HomePage] getDisplayTemperature, unit:', this.currentUnitSystem)
    if (this.currentUnitSystem === 'imperial') {
      const match = tempStr.match(/(\d+(?:\.\d+)?)/)
      if (match) {
        const celsius = parseFloat(match[1])
        const fahrenheit = (celsius * 9 / 5 + 32).toFixed(1)
        return `${fahrenheit}°F`
      }
    }
    return tempStr
  }
  @Builder
  GlassInfoItem(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(10)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_tertiary'))
        .margin({ bottom: 4 })
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bolder)
        .fontColor($r('app.color.text_primary'))
    }
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  MiniInfoTag(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text(label)
        .fontSize(10)
        .fontColor('#FFFFFFB3')
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  MinimalAddCard() {
    Column() {
      Column() {
        Text('+')
          .fontSize(48)
          .fontColor('#94A3B8')
          .fontWeight(FontWeight.Lighter)
        Text('添加鱼缸')
          .fontSize(14)
          .fontColor('#94A3B8')
          .margin({ top: 8 })
      }
      .width(160)
      .height(280)
      .backgroundColor($r('app.color.home_bg_start'))
      .borderRadius(32)
      .borderWidth(2)
      .borderColor($r('app.color.overview_divider'))
      .borderStyle(BorderStyle.Dashed)
      .justifyContent(FlexAlign.Center)
      .scale({ x: this.addCardScale, y: this.addCardScale })
      .animation({ curve: Curve.EaseOut })
    }
    .onClick(() => {
      this.addCardScale = 0.95
      setTimeout(() => {
        this.addCardScale = 1.0
        router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' })
      }, 100)
    })
  }

  @Builder
  RecentActivitySection() {
    Column() {
      Text('动态')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 20 })

      if (this.recentActivityLogs.length > 0) {
        ForEach(this.recentActivityLogs, (log: ActivityLog) => {
          this.MinimalActivityItem(log)
        })
      } else {
                  Column() {
                    Text('📋')
                      .fontSize(36)
                      .margin({ bottom: 10 })
                    Text('暂无活动记录')
                      .fontSize(14)
                      .fontColor($r('app.color.text_secondary'))
                  }
                  .width('100%')
                  .padding(32)
                  .backgroundBlurStyle(BlurStyle.Regular)
                  .backgroundColor(Color.Transparent)
                  .borderRadius(28)
                  .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 40 })
  }

  @Builder
  MinimalActivityItem(log: ActivityLog) {
    Row() {
      Column() {
        Text(log.icon).fontSize(20)
      }
      .width(48)
      .height(48)
      .backgroundColor($r('app.color.overview_divider'))
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(log.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`${this.getAquariumName(log.aquariumId)} · ${log.description}`)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16 })

      Text(this.formatLogTime(log.timestamp))
        .fontSize(12)
        .fontColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .borderWidth({ bottom: 1 })
    .borderColor($r('app.color.overview_divider'))
  }

  // 格式化日志时间显示
  private formatLogTime(timestamp: number): string {
    const now = new Date()
    const date = new Date(timestamp)
    const diffMs = now.getTime() - timestamp
    const diffDays = Math.floor(diffMs / (24 * 60 * 60 * 1000))

    if (diffDays === 0) {
      // 今天，显示具体时间
      const hours = date.getHours().toString().padStart(2, '0')
      const minutes = date.getMinutes().toString().padStart(2, '0')
      return `${hours}:${minutes}`
    } else if (diffDays === 1) {
      return '昨天'
    } else if (diffDays < 7) {
      return `${diffDays}天前`
    } else {
      return `${date.getMonth() + 1}月${date.getDate()}日`
    }
  }

  // 获取鱼缸名称
  private getAquariumName(aquariumId: number): string {
    const aquarium = aquariumStore.getAquariumById(aquariumId)
    return aquarium ? aquarium.name : '未知鱼缸'
  }

  @Builder
  NotificationPanelOverlay() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000060')
        .opacity(this.notificationPanelProgress)
        .onClick(() => {
          this.toggleNotificationPanel()
        })

      // 通知面板 - 从铃铛位置展开的一镜到底动效
      Column() {
        // 标题
        Row() {
          Text('⏰')
            .fontSize(18)
          Text('即将待办')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 8 })
          Blank()
          Text('✕')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
            .onClick(() => {
              this.toggleNotificationPanel()
            })
        }
        .width('100%')
        .margin({ bottom: 16 })
        .opacity(this.notificationPanelProgress)

        if (this.upcomingTasks.length > 0 || this.upcomingTempTasks.length > 0) {
          // 即将待办的临时任务
          ForEach(this.upcomingTempTasks, (task: TempTask, index: number) => {
            Row() {
              Column() {
                Text(task.icon).fontSize(20)
              }
              .width(44)
              .height(44)
              .backgroundColor(task.iconColor + '20')
              .borderRadius(22)
              .justifyContent(FlexAlign.Center)

              Column() {
                Row() {
                  Text(task.title)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                  Text('临时')
                    .fontSize(10)
                    .fontColor($r('app.color.primary'))
                    .backgroundColor('#36e27b20')
                    .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                    .borderRadius(4)
                    .margin({ left: 6 })
                }
                Text(this.getUpcomingTempTaskDescription(task))
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .margin({ bottom: 8 })
            .opacity(this.notificationPanelProgress)
          })

          // 常规任务列表
          ForEach(this.upcomingTasks, (task: ReminderTask, index: number) => {
            Row() {
              Column() {
                Text(task.icon).fontSize(20)
              }
              .width(44)
              .height(44)
              .backgroundColor(task.iconColor + '20')
              .borderRadius(22)
              .justifyContent(FlexAlign.Center)

              Column() {
                Text(task.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(task.description)
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .margin({ bottom: index < this.upcomingTasks.length - 1 ? 8 : 0 })
            .opacity(this.notificationPanelProgress)
          })
        } else {
          // 无任务提示
          Column() {
            Text('✅').fontSize(36).margin({ bottom: 8 })
            Text('暂无即将待办任务')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(24)
          .justifyContent(FlexAlign.Center)
          .opacity(this.notificationPanelProgress)
        }
      }
      .width(40 + (this.notificationPanelProgress * 280))
      .height(40 + (this.notificationPanelProgress * 280))
      .padding(this.notificationPanelProgress > 0.3 ? 16 : 8)
      .backgroundColor($r('app.color.background'))
      .borderRadius(20 - (this.notificationPanelProgress * 8))
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
      .position({ right: 20, top: 48 })
      .clip(true)
      .shadow({
        radius: 20 * this.notificationPanelProgress,
        color: '#00000030',
        offsetY: 4 * this.notificationPanelProgress
      })
    }
    .width('100%')
    .height('100%')
  }
}
