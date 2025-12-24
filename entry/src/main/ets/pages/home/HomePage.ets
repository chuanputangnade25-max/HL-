// 首页 - Dashboard + 鱼缸管理
import { router } from '@kit.ArkUI'
import { curves } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'
import { ReminderTask, TempTask, reminderStore } from '../../model/ReminderModel'
import { bleManager, ConnectionState } from '../../services/BleManager'
import { BluetoothIcon } from '../../components/BluetoothIcon'
import { ActivityLog, activityLogStore } from '../../model/ActivityLogModel'
import { stabilityScoreService, StabilityScore } from '../../services/StabilityScoreService'
import { waterQualityStore } from '../../model/WaterQualityModel'
import { SkeletonLoader } from '../../components/SkeletonLoader'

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
  @State overallScoreColor: string = '#36e27b'
  @State aquariumStatusText: string = '暂无鱼缸'
  @State todayTaskCount: number = 0
  @State overdueTaskCount: number = 0
  private listener: () => void = () => {}
  private reminderListener: () => void = () => {}
  private bleStateListener: (state: ConnectionState) => void = () => {}

  aboutToAppear() {
    this.loadData()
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
    // 刷新蓝牙状态
    this.bleConnectionState = bleManager.connectionState
    this.connectedDeviceMac = bleManager.connectedDeviceMac
  }

  aboutToDisappear() {
    // 移除监听器
    aquariumStore.removeListener(this.listener)
    reminderStore.removeListener(this.reminderListener)
    bleManager.removeStateListener(this.bleStateListener)
  }

  onRefresh() {
    this.loadData()
  }

  // 当Tab切换时，自动隐藏通知面板
  onTabChange() {
    if (this.currentTabIndex !== 0 && this.showNotificationPanel) {
      this.showNotificationPanel = false
      this.notificationPanelProgress = 0
    }
  }

  loadData() {
    this.isLoading = true
    this.aquariums = [...aquariumStore.getAquariums()]
    this.upcomingTasks = reminderStore.getUpcomingTasks()
    this.upcomingTempTasks = reminderStore.getUpcomingTempTasks()
    this.recentActivityLogs = activityLogStore.getRecentLogs(3)
    // 计算今日概览数据
    this.calculateOverviewData()
    // 短暂延迟后关闭加载状态，让骨架屏有展示时间
    setTimeout(() => {
      this.isLoading = false
    }, 300)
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
      this.overallScoreColor = '#6b7280'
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

      // 确定等级
      if (this.overallScore >= 90) {
        this.overallScoreLevel = '优秀'
        this.overallScoreColor = '#36e27b'
      } else if (this.overallScore >= 75) {
        this.overallScoreLevel = '良好'
        this.overallScoreColor = '#22c55e'
      } else if (this.overallScore >= 60) {
        this.overallScoreLevel = '一般'
        this.overallScoreColor = '#eab308'
      } else if (this.overallScore >= 40) {
        this.overallScoreLevel = '较差'
        this.overallScoreColor = '#f97316'
      } else {
        this.overallScoreLevel = '危险'
        this.overallScoreColor = '#ef4444'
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
              this.OverviewSection()
              this.ToolboxSection()
              this.AquariumsSection()
              this.RecentActivitySection()
            }
            .width('100%')
            .padding({ bottom: 20 })
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .align(Alignment.Top)
        }
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))
      }

      // 通知面板遮罩和内容
      if (this.showNotificationPanel) {
        this.NotificationPanelOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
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

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Stack() {
          Image($r('app.media.avatar_yyb'))
            .width(40)
            .height(40)
            .borderRadius(20)
          Circle()
            .width(12)
            .height(12)
            .fill($r('app.color.primary'))
            .stroke($r('app.color.background'))
            .strokeWidth(2)
            .position({ x: 28, y: 28 })
        }
        .width(40)
        .height(40)

        Column() {
          Text('早上好,')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text('养鱼达人')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }

      Stack() {
        Column()
          .width(40)
          .height(40)
          .backgroundColor($r('app.color.icon_bg'))
          .borderRadius(20)
        Image($r('app.media.ic_bell'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
        if (this.upcomingTasks.length > 0 || this.upcomingTempTasks.length > 0) {
          Circle()
            .width(8)
            .height(8)
            .fill($r('app.color.error'))
            .position({ x: 26, y: 8 })
        }
      }
      .width(40)
      .height(40)
      .onClick(() => {
        this.toggleNotificationPanel()
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 20, right: 20, top: 48, bottom: 8 })
  }

  @Builder
  OverviewSection() {
    Column() {
      Text('今日概览')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        // 左卡片：综合评分 - 纯色背景 + 细边框
        Column() {
          Row() {
            Text('🐠')
              .fontSize(20)
              .width(36)
              .height(36)
              .textAlign(TextAlign.Center)
              .backgroundColor('#36e27b20')
              .borderRadius(18)
            Text(this.overallScoreLevel)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.overallScoreColor)
              .backgroundColor(this.overallScoreColor + '25')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(12)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Text('综合评分')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })

          if (this.aquariums.length > 0) {
            Text(this.overallScore.toString())
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          } else {
            Text('--')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }

          Text(this.aquariumStatusText)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('48%')
        .padding(20)
        .backgroundColor($r('app.color.surface'))
        .borderRadius('25%')
        .borderWidth(1)
        .borderColor($r('app.color.divider'))
        .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
        .alignItems(HorizontalAlign.Start)
        .onClick(() => {
          // 点击跳转到第一个鱼缸详情
          if (this.aquariums.length > 0) {
            router.pushUrl({
              url: 'pages/aquarium/AquariumReportPage',
              params: { aquariumId: this.aquariums[0].id }
            })
          }
        })

        // 右卡片：今日任务 - 纯色背景 + 细边框
        Column() {
          Row() {
            Text(this.overdueTaskCount > 0 ? '⚠️' : '✓')
              .fontSize(20)
              .width(36)
              .height(36)
              .textAlign(TextAlign.Center)
              .backgroundColor(this.overdueTaskCount > 0 ? '#ef444420' : '#36e27b20')
              .borderRadius(18)
            Text(this.overdueTaskCount > 0 ? '有逾期' : (this.todayTaskCount > 0 ? '待处理' : '已完成'))
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.overdueTaskCount > 0 ? '#ef4444' : (this.todayTaskCount > 0 ? '#eab308' : '#36e27b'))
              .backgroundColor(this.overdueTaskCount > 0 ? '#ef444425' : (this.todayTaskCount > 0 ? '#eab30825' : '#36e27b25'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(12)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Text('今日任务')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })

          Text(this.todayTaskCount.toString())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.overdueTaskCount > 0 ? '#ef4444' : $r('app.color.text_primary'))
            .margin({ top: 4 })

          Text(this.overdueTaskCount > 0 ? `${this.overdueTaskCount}项已逾期` : (this.todayTaskCount > 0 ? '项待完成' : '全部完成'))
            .fontSize(11)
            .fontColor(this.overdueTaskCount > 0 ? '#ef4444' : $r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('48%')
        .padding(20)
        .backgroundColor($r('app.color.surface'))
        .borderRadius('25%')
        .borderWidth(1)
        .borderColor($r('app.color.divider'))
        .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
        .alignItems(HorizontalAlign.Start)
        .onClick(() => {
          // 点击跳转到提醒页
          router.pushUrl({
            url: 'pages/Index',
            params: { tabIndex: 2 }
          })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24 })
  }

  @Builder
  ToolboxSection() {
    Column() {
      Text('养鱼工具箱')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 第一行工具
      Row() {
        this.ToolButtonIcon($r('app.media.ic_water_test'), '水质检测', '#3b82f6', 0)
        this.ToolButtonIcon($r('app.media.ic_temperature'), '温度控制', '#f97316', 1)
        this.ToolButtonIcon($r('app.media.ic_cleaning'), '清洁维护', '#14b8a6', 2)
        this.ToolButtonIcon($r('app.media.ic_medicine'), '疾病防治', '#ef4444', 3)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      // 第二行工具
      Row() {
        this.ToolButtonIcon($r('app.media.ic_feeding'), '喂食管理', '#eab308', 4)
        this.ToolButtonIcon($r('app.media.ic_oxygen'), '增氧设备', '#06b6d4', 5)
        this.ToolButtonIcon($r('app.media.ic_filter'), '过滤系统', '#6366f1', 6)
        this.ToolButtonIcon($r('app.media.gear'), '更多工具', '#6b7280', 7)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 16 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  ToolButtonIcon(icon: Resource, label: string, bgColor: string, index: number) {
    Column() {
      // 工具图标 - 圆形
      Column() {
        Image(icon)
          .width(28)
          .height(28)
          .fillColor(bgColor)
      }
      .width(56)
      .height(56)
      .backgroundColor(bgColor + '20')
      .borderRadius(28)
      .justifyContent(FlexAlign.Center)
      .scale({ x: this.actionScales[index], y: this.actionScales[index] })
      .animation({ curve: curves.springMotion(0.35, 0.7) })

      Text(label)
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
    }
    .width('22%')
    .onClick(() => {
      this.actionScales[index] = 0.85
      setTimeout(() => {
        this.actionScales[index] = 1.1
        setTimeout(() => {
          this.actionScales[index] = 1.0
          // 根据工具类型跳转到对应详情页
          const toolIdMap: Record<string, string> = {
            '水质检测': 'water_test',
            '温度控制': 'temperature',
            '清洁维护': 'cleaning',
            '疾病防治': 'disease',
            '喂食管理': 'feeding',
            '增氧设备': 'aeration',
            '过滤系统': 'filtration',
            '更多工具': ''
          }
          const toolId = toolIdMap[label]
          if (toolId) {
            router.pushUrl({
              url: 'pages/tools/ToolDetailPage',
              params: { toolId: toolId }
            })
          }
        }, 150)
      }, 80)
    })
  }

  @Builder
  ToolButton(icon: string, label: string, bgColor: string, index: number) {
    Column() {
      // 工具图标 - 圆形
      Column() {
        Text(icon)
          .fontSize(26)
      }
      .width(56)
      .height(56)
      .backgroundColor(bgColor + '20')
      .borderRadius(28)
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
      .scale({ x: this.actionScales[index], y: this.actionScales[index] })
      .animation({ curve: curves.springMotion(0.35, 0.7) })

      Text(label)
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
    }
    .width('22%')
    .onClick(() => {
      this.actionScales[index] = 0.85
      setTimeout(() => {
        this.actionScales[index] = 1.1
        setTimeout(() => {
          this.actionScales[index] = 1.0
          // 根据工具类型跳转到对应详情页
          const toolIdMap: Record<string, string> = {
            '水质检测': 'water_test',
            '温度控制': 'temperature',
            '清洁维护': 'cleaning',
            '疾病防治': 'disease',
            '喂食管理': 'feeding',
            '增氧设备': 'aeration',
            '过滤系统': 'filtration',
            '更多工具': ''
          }
          const toolId = toolIdMap[label]
          if (toolId) {
            router.pushUrl({
              url: 'pages/tools/ToolDetailPage',
              params: { toolId: toolId }
            })
          }
        }, 150)
      }, 80)
    })
  }

  @Builder
  AquariumsSection() {
    Column() {
      Row() {
        Text('我的鱼缸')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('查看全部')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/aquarium/AquariumListPage' })
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 16 })

      Scroll() {
        Row() {
          ForEach(this.aquariums, (item: AquariumData) => {
            this.AquariumCard(
              item.name,
              item.volume,
              item.fishCount.toString(),
              item.temperature,
              item.status,
              item.statusColor,
              item.coverImage,
              item.id,
              item.boundDeviceMac,
              item.boundDeviceMac === this.connectedDeviceMac && this.bleConnectionState === 'connected'
            )
          })
          this.AddCard()
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  AquariumCard(name: string, vol: string, fish: string, temp: string, status: string, statusColor: string,
    coverImage: string, aquariumId: number, boundDeviceMac: string, isConnected: boolean) {
    Column() {
      Stack() {
        if (coverImage && coverImage.length > 0) {
          if (coverImage.startsWith('resource://')) {
            // 使用资源图片
            Image($r('app.media.OIP'))
              .width('100%')
              .height(120)
              .objectFit(ImageFit.Cover)
              .borderRadius({ topLeft: 20, topRight: 20 })
          } else {
            // 显示用户选择的封面照片
            Image(coverImage)
              .width('100%')
              .height(120)
              .objectFit(ImageFit.Cover)
              .borderRadius({ topLeft: 20, topRight: 20 })
          }
        } else {
          // 默认背景
          Column()
            .width('100%')
            .height(120)
            .backgroundColor($r('app.color.card_highlight'))
            .borderRadius({ topLeft: 20, topRight: 20 })
        }

        // 顶部状态栏：蓝牙图标 + 状态标签
        Row() {
          // 蓝牙图标
          if (boundDeviceMac && boundDeviceMac.length > 0) {
            BluetoothIcon({
              isConnected: isConnected,
              hasBoundDevice: true,
              iconSize: 16
            })
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 12 })

        // 状态标签 - 右上角对齐
        Text(status)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.background'))
          .backgroundColor(statusColor)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(8)
          .position({ right: 12, top: 12 })
      }

      Column() {
        Text(name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Row() {
          Column() {
            Text('容量').fontSize(10).fontColor($r('app.color.text_secondary'))
            Text(vol).fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 2 })
          }
          Divider().vertical(true).height(28).color($r('app.color.divider')).margin({ left: 12, right: 12 })
          Column() {
            Text('鱼只').fontSize(10).fontColor($r('app.color.text_secondary'))
            Text(fish).fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 2 })
          }
          Divider().vertical(true).height(28).color($r('app.color.divider')).margin({ left: 12, right: 12 })
          Column() {
            Text('温度').fontSize(10).fontColor($r('app.color.text_secondary'))
            Text(temp).fontSize(14).fontColor($r('app.color.text_primary')).margin({ top: 2 })
          }
        }
        .margin({ top: 12 })
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width(260)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .shadow({ radius: 4, color: '#00000010', offsetY: 2 })
    .margin({ right: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: aquariumId } })
    })
  }

  @Builder
  AddCard() {
    Column() {
      Text('+')
        .fontSize(32)
        .fontColor($r('app.color.text_secondary'))
      Text('添加鱼缸')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8 })
    }
    .width(120)
    .height(200)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(20)
    .borderWidth(2)
    .borderColor($r('app.color.divider'))
    .borderStyle(BorderStyle.Dashed)
    .justifyContent(FlexAlign.Center)
    .scale({ x: this.addCardScale, y: this.addCardScale })
    .animation({ curve: curves.springMotion(0.4, 0.7) })
    .onClick(() => {
      this.addCardScale = 0.9
      setTimeout(() => {
        this.addCardScale = 1.05
        setTimeout(() => {
          this.addCardScale = 1.0
          router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' })
        }, 150)
      }, 80)
    })
  }

  @Builder
  RecentActivitySection() {
    Column() {
      Text('最近动态')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      if (this.recentActivityLogs.length > 0) {
        ForEach(this.recentActivityLogs, (log: ActivityLog) => {
          this.ActivityItemFromLog(log)
        })
      } else {
        Column() {
          Text('📋')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('暂无活动记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .padding(24)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 8 })
    .alignItems(HorizontalAlign.Start)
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
  ActivityItemFromLog(log: ActivityLog) {
    Row() {
      Text(log.icon)
        .fontSize(18)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor(log.iconBgColor + '30')
        .borderRadius(20)

      Column() {
        Text(log.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`${this.getAquariumName(log.aquariumId)} · ${log.description}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16 })

      Text(this.formatLogTime(log.timestamp))
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(28)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .margin({ bottom: 12 })
  }

}
