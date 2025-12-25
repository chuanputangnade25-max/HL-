// 提醒- 今日/计划/设置 三标签页
import { router, curves } from '@kit.ArkUI'
import {
  ReminderTask,
  UserReminder,
  ReminderType,
  ScheduledTask,
  TempTask,
  reminderStore
} from '../../model/ReminderModel'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'
import { systemReminderService } from '../../service/SystemReminderService'
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { notificationManager } from '@kit.NotificationKit'
import { ReminderSkeleton } from '../../components/SkeletonLoader'
import { FrequencyRule } from '../../model/ReminderTypes'

// ==================== 胶囊样式常量 - 匹配 FishCardItem ====================
const TASK_ITEM_BORDER_RADIUS: number = 28 // 胶囊圆角
const TASK_ITEM_PADDING_H: number = 12 // 水平内边距
const TASK_ITEM_PADDING_V: number = 10 // 垂直内边距
const TASK_ITEM_MARGIN_BOTTOM: number = 8 // 底部间距
const ICON_CONTAINER_SIZE: number = 48 // 图标容器尺寸
const ICON_CONTAINER_RADIUS: number = 24 // 图标容器圆角（圆形）
const ICON_BG_OPACITY: string = '20' // 图标背景透明度后缀

// ==================== 动画配置常量 ====================
// 回弹动画
const PRESS_SCALE: number = 0.97 // 按下时缩放
const SPRING_RESPONSE: number = 0.4 // 弹簧响应
const SPRING_DAMPING: number = 0.8 // 弹簧阻尼

// 状态切换动画
const CHECKBOX_BOUNCE_SCALE: number = 1.2 // Checkbox弹跳缩放
const COMPLETED_OPACITY: number = 0.6 // 完成状态透明度
const FADE_DURATION: number = 200 // 淡入淡出时长(ms)

// Tab标签数据
class TabLabelData {
  label: string
  index: number

  constructor(label: string, index: number) {
    this.label = label
    this.index = index
  }
}

// 计划项数据类
class PlanItem {
  icon: string = ''
  name: string = ''
  time: string = ''

  constructor(icon: string, name: string, time: string) {
    this.icon = icon
    this.name = name
    this.time = time
  }
}

// 快速添加任务配
class QuickTaskConfig {
  typeId: string = ''
  time: string = ''
  aquariumId: number = -1

  constructor(typeId: string, time: string, aquariumId: number) {
    this.typeId = typeId
    this.time = time
    this.aquariumId = aquariumId
  }
}

// 分组任务数据- 按任务类型分
class GroupedTask {
  title: string = ''
  icon: string = ''
  iconColor: string = ''
  items: TaskSubItem[] = []

  constructor(title: string, icon: string, iconColor: string) {
    this.title = title
    this.icon = icon
    this.iconColor = iconColor
  }
}

// 任务子项 - 时间+鱼缸
class TaskSubItem {
  time: string = ''
  aquariumName: string = ''
  completed: boolean = false

  constructor(time: string, aquariumName: string, completed: boolean) {
    this.time = time
    this.aquariumName = aquariumName
    this.completed = completed
  }
}

@Entry
@Component
export struct ReminderPage {
  @State initialTab: number = 0
  @State initialAquariumId: number = -1
  @State currentTab: number = 0
  @State overdueTasks: ReminderTask[] = []
  @State upcomingTasks: ReminderTask[] = [] // 即将待办小时内）
  @State todayTasks: ReminderTask[] = []
  @State completedTasks: ReminderTask[] = [] // 今日已完成任务
  @State enabledReminders: UserReminder[] = []
  @State allReminders: UserReminder[] = []
  @State reminderTypes: ReminderType[] = []
  @State aquariums: AquariumData[] = []
  @State selectedAquariumId: number = -1
  @State isTodayTasksExpanded: boolean = false
  @State expandButtonScale: number = 1.0
  @State todaySectionOpacity: number = 0 // 今日待办内容透明度
  @State quickAddButtonScale: number = 1.0
  @State currentYear: number = 2024
  @State currentMonth: number = 12
  @State selectedDay: number = 20
  @State showAddReminderSheet: boolean = false
  @State editingReminderId: number = -1
  @State editingTimeIndex: number = -1
  @State frequencyOptions: string[] = ['每天', ', ', ', ', '4', '0']
  @State aquariumSelectOptions: SelectOption[] = []
  @State selectedAquariumIndex: number = 0
  // 设置页临时状- 只有点击确认后才保存
  @State pendingReminders: UserReminder[] = []
  @State hasUnsavedChanges: boolean = false
  @State showQuickAddSheet: boolean = false
  @State tempTasks: TempTask[] = [] // 今日待办的临时任务
  @State upcomingTempTasks: TempTask[] = [] // 即将待办的临时任务（1小时内）
  @State tabIndicatorOffset: number = 0 // 指示器偏移百分比 (0, 33.33, 66.66)
  @State overdueTempTasks: TempTask[] = [] // 逾期的临时任务
  @State quickAddSelectedType: string = ''
  @State quickAddSelectedTime: string = ''
  // 加载状态
  @State isLoading: boolean = true
  @State quickAddSelectedAquarium: number = -1
  // 入场动画控制
  @State showContent: boolean = false
  // 权限状(Requirements: 6.2)
  @State reminderPermissionGranted: boolean = true
  @State showPermissionWarning: boolean = false
  // 任务项点击回弹动画状态
  @State pressedTaskId: number = -1 // 当前按下的任务ID（用于回弹动画，-1表示无）
  // 任务完成状态动画
  @State checkboxScales: Map<number, number> = new Map() // Checkbox缩放映射（用于弹跳动画）
  @State taskOpacities: Map<number, number> = new Map() // 任务透明度映射（用于完成状态动画）
  @State addedTypeIds: string[] = []
  @State currentTime: Date = new Date()
  // 多选模式状态
  @State isMultiSelectMode: boolean = false
  @State selectedTaskTypes: string[] = []
  @State multiTaskConfigs: Map<string, QuickTaskConfig> = new Map()
  // 设置页分类Tab状态
  @State settingsCategoryTab: number = 0 // 0=日常护理, 1=周期维护, 2=健康监测
  @State settingsCategoryOffset: number = 0 // 分类指示器偏移
  private settingsCategories: string[] = ['日常护理', '周期维护', '健康监测']
  // 定时刷新器ID
  private refreshTimerId: number = -1

  aboutToAppear(): void {
    // 检查权限状
    this.checkPermissionStatus()
    // 优先使用路由参数（独立页面场景）
    const params = router.getParams() as Record<string, number>
    console.info(`[ReminderPage] aboutToAppear: params=${JSON.stringify(params)}, initialTab=${this.initialTab}, initialAquariumId=${this.initialAquariumId}`)
    if (params) {
      // 设置初始标签
      if (params.tab !== undefined) {
        this.currentTab = params.tab
        console.info(`[ReminderPage] aboutToAppear: set currentTab=${params.tab} from router`)
      }
      // 设置选中的鱼
      if (params.aquariumId !== undefined && params.aquariumId > 0) {
        this.selectedAquariumId = params.aquariumId
        console.info(`[ReminderPage] aboutToAppear: set selectedAquariumId=${params.aquariumId} from router`)
      }
    }
    // 如果路由参数没有设置，使
    // @Prop 传入的参数（Tab 嵌入场景
    if (this.currentTab === 0 && this.initialTab > 0) {
      this.currentTab = this.initialTab
      console.info(`[ReminderPage] aboutToAppear: set currentTab=${this.initialTab} from prop`)
    }
    // 同步设置 Tab 指示器位
    this.tabIndicatorOffset = this.currentTab * 33.33

    if (this.selectedAquariumId === -1 && this.initialAquariumId > 0) {
      this.selectedAquariumId = this.initialAquariumId
      console.info(`[ReminderPage] aboutToAppear: set selectedAquariumId=${this.initialAquariumId} from prop`)
    }

    this.loadData()
    const now = new Date()
    this.currentYear = now.getFullYear()
    this.currentMonth = now.getMonth() + 1
    this.selectedDay = now.getDate()
    // 默认选择第一个水族箱（如果没有从参数传入
    if (this.aquariums.length > 0 && this.selectedAquariumId === -1) {
      this.selectedAquariumId = this.aquariums[0].id
      console.info(`[ReminderPage] aboutToAppear: default selectedAquariumId=${this.selectedAquariumId}`)
    }
    console.info(`[ReminderPage] aboutToAppear: final selectedAquariumId=${this.selectedAquariumId}, aquariums.length=${this.aquariums.length}`)
    // 监听数据变化时只刷新任务列表，不显示骨架屏（避免闪烁
    reminderStore.addListener((): void => this.refreshTaskLists())
    aquariumStore.addListener((): void => {
      this.aquariums = aquariumStore.getAquariums()
      // 如果当前选中的水族箱被删除，选择第一
      if (this.selectedAquariumId !== -1) {
        const exists = this.aquariums.some((a: AquariumData) => a.id === this.selectedAquariumId)
        if (!exists && this.aquariums.length > 0) {
          this.selectedAquariumId = this.aquariums[0].id
        }
      }
    })
    // 启动定时刷新（每分钟刷新一次，确保任务状态及时更新）
    this.startAutoRefresh()
    // 延迟触发入场动画
    setTimeout(() => {
      this.showContent = true
    }, 50)
  }

  // 获取任务透明度（用于完成状态动画）
  getTaskOpacity(taskId: number, isCompleted: boolean): number {
    const customOpacity = this.taskOpacities.get(taskId)
    if (customOpacity !== undefined) {
      return customOpacity
    }
    return isCompleted ? COMPLETED_OPACITY : 1.0
  }

  // ==================== 任务完成状态动画辅助方====================

  // 获取Checkbox缩放值（用于弹跳动画
  getCheckboxScale(taskId: number): number {
    const scale = this.checkboxScales.get(taskId)
    return scale !== undefined ? scale : 1.0
  }

  // 执行Checkbox弹跳动画
  animateCheckboxBounce(taskId: number): void {
    // 先放大到 1.2
    this.checkboxScales.set(taskId, CHECKBOX_BOUNCE_SCALE)
    this.checkboxScales = new Map(this.checkboxScales)

    // 150ms 后恢复到 1.0
    setTimeout(() => {
      this.checkboxScales.set(taskId, 1.0)
      this.checkboxScales = new Map(this.checkboxScales)
    }, 150)
  }

  // 执行任务完成透明度动
  animateTaskOpacity(taskId: number, toCompleted: boolean): void {
    // 设置目标透明
    const targetOpacity = toCompleted ? COMPLETED_OPACITY : 1.0
    this.taskOpacities.set(taskId, targetOpacity)
    this.taskOpacities = new Map(this.taskOpacities)
  }

  // 处理常规任务完成状态切换（带动画）
  handleTaskCompletion(task: ReminderTask, isChecked: boolean): void {
    // 1. 触发 Checkbox 弹跳动画
    this.animateCheckboxBounce(task.id)

    // 2. 触发透明度动
    this.animateTaskOpacity(task.id, isChecked)

    // 3. 更新任务状
    if (isChecked) {
      reminderStore.completeTask(task)
    } else {
      reminderStore.uncompleteTask(task)
    }

    // 4. 只刷新任务列表，不显示加载状态（避免闪烁
    this.refreshTaskLists()
  }

  // 处理临时任务完成状态切换（带动画）
  handleTempTaskCompletion(task: TempTask, isChecked: boolean): void {
    // 1. 触发 Checkbox 弹跳动画
    this.animateCheckboxBounce(task.id)

    // 2. 触发透明度动
    this.animateTaskOpacity(task.id, isChecked)

    // 3. 更新任务状
    if (isChecked) {
      reminderStore.completeTempTask(task.id)
    } else {
      reminderStore.uncompleteTempTask(task.id)
    }

    // 4. 只刷新任务列表，不显示加载状态（避免闪烁
    this.refreshTaskLists()
  }

  // 计算任务剩余时间文本
  getTaskTimeRemaining(taskTime: string): string {
    const now = this.currentTime
    const timeParts = taskTime.split(':')
    const taskHour = parseInt(timeParts[0])
    const taskMinute = parseInt(timeParts[1])

    const taskDate = new Date(now.getFullYear(), now.getMonth(), now.getDate(), taskHour, taskMinute)
    const diffMs = taskDate.getTime() - now.getTime()

    if (diffMs <= 0) {
      return "已超"
    }

    const diffMinutes = Math.floor(diffMs / (1000 * 60))
    const diffSeconds = Math.floor((diffMs % (1000 * 60)) / 1000)

    if (diffMinutes >= 60) {
      const hours = Math.floor(diffMinutes / 60)
      const mins = diffMinutes % 60
      return `${hours}小时${mins}分钟后`
    } else if (diffMinutes > 0) {
      return `${diffMinutes}分${diffSeconds}秒后`
    } else {
      return `${diffSeconds}秒后`
    }
  }

  aboutToDisappear(): void {
    this.stopAutoRefresh()
  }

  loadData(): void {
    // 只在首次加载时显示骨架屏
    const isFirstLoad = this.allReminders.length === 0 && this.isLoading
    this.overdueTasks = reminderStore.getOverdueTasks()
    this.upcomingTasks = reminderStore.getUpcomingTasks()
    this.todayTasks = reminderStore.getTodayTasks()
    this.completedTasks = reminderStore.getTodayCompletedTasks()
    // 分类临时任务
    this.upcomingTempTasks = reminderStore.getUpcomingTempTasks()
    this.tempTasks = reminderStore.getTodayLaterTempTasks()
    this.overdueTempTasks = reminderStore.getOverdueTempTasks()
    this.enabledReminders = reminderStore.getEnabledReminders()
    this.allReminders = reminderStore.getAllUserReminders()
    this.reminderTypes = reminderStore.getAllReminderTypes()
    this.aquariums = aquariumStore.getAquariums()
    // 更新Select选项
    this.updateAquariumSelectOptions()
    // 只在没有未保存更改时才初始化临时状态，避免丢失用户刚添加的提醒
    console.info(`[ReminderPage] loadData: hasUnsavedChanges=${this.hasUnsavedChanges}, will init=${!this.hasUnsavedChanges}`)
    if (!this.hasUnsavedChanges) {
      this.initPendingReminders()
    } else {
      console.info(`[ReminderPage] loadData: skipping initPendingReminders to preserve pending changes, pendingReminders.length=${this.pendingReminders.length}`)
    }
    // 首次加载完成后关闭骨架屏
    if (isFirstLoad) {
      this.isLoading = false
    }
  }

  // 初始化临时提醒状态（深拷贝）
  initPendingReminders(): void {
    console.info(`[ReminderPage] initPendingReminders: allReminders.length=${this.allReminders.length}`)
    this.pendingReminders = this.allReminders.map((r: UserReminder): UserReminder => {
      const copy = new UserReminder(
        r.id, r.typeId, r.icon, r.name, r.enabled,
        [...r.aquariumIds], r.frequency, [...r.times], r.iconColor
      )
      copy.weekDays = [...r.weekDays]
      copy.advanceMinutes = r.advanceMinutes
      copy.repeatCount = r.repeatCount
      copy.repeatInterval = r.repeatInterval
      copy.notes = r.notes
      // 深拷frequencyRule，保留原始的 startDate
      copy.frequencyRule = r.frequencyRule.clone()
      return copy
    })
    this.hasUnsavedChanges = false
    console.info(`[ReminderPage] initPendingReminders: pendingReminders.length=${this.pendingReminders.length}`)
  }

  updateAquariumSelectOptions(): void {
    this.aquariumSelectOptions = this.aquariums.map((a: AquariumData): SelectOption => {
      const option: SelectOption = { value: a.name }
      return option
    })
    // 更新选中索引
    const idx = this.aquariums.findIndex((a: AquariumData): boolean => a.id === this.selectedAquariumId)
    this.selectedAquariumIndex = idx >= 0 ? idx : 0
  }

  /**
   * 检查权限状(Requirements: 6.2)
   */
  async checkPermissionStatus(): Promise<void> {
    try {
      const hasPermission = await systemReminderService.checkPermission()
      this.reminderPermissionGranted = hasPermission
      // 如果权限被拒绝且有启用的提醒，显示警
      this.showPermissionWarning = !hasPermission && this.enabledReminders.length > 0
    } catch (err) {
      console.error('[ReminderPage] Failed to check permission:', err)
    }
  }

  /**
   * 跳转到设置页   */
  goToSettings(): void {
    router.pushUrl({ url: 'pages/profile/SettingsPage' })
  }

  build() {
    Column() {
      // 开放式顶部导航
      this.HeaderSection()

      if (this.isLoading) {
        // 骨架
        ReminderSkeleton()
      } else if (this.showContent) {
        Scroll() {
          Column() {
            if (this.currentTab === 0) {
              this.TodayContent()
            } else if (this.currentTab === 1) {
              this.PlanContent()
            } else {
              this.SettingsContent()
            }
          }
          .width('100%')
          .padding({ bottom: 120 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .transition(TransitionEffect.OPACITY
          .combine(TransitionEffect.translate({ y: 20 }))
          .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8) }))
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Column() {
      Row() {
        Text('提醒中心')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        // 快速添加快捷入
        Image($r('app.media.edit'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
          .onClick(() => {
            this.quickAddSelectedType = ''
            this.quickAddSelectedTime = ''
            this.quickAddSelectedAquarium = this.aquariums.length > 0 ? this.aquariums[0].id : -1
            this.showQuickAddSheet = true
          })
      }
      .width('100%')
      .padding({
        left: 24,
        right: 24,
        top: 56,
        bottom: 12
      })

      this.TabSection()
    }
    .width('100%')
  }

  @Builder
  TabSection() {
    Stack() {
      // 滑动背景指示
      Row() {
        Row()
          .width('33.33%')
          .height(36)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(18)
      }
      .width('100%')
      .height('100%')
      .padding(4)
      .justifyContent(FlexAlign.Start)
      .offset({ x: `${this.tabIndicatorOffset}%` })
      .animation({
        duration: 300,
        curve: curves.springMotion(0.35, 0.8)
      })

      // Tab文字
      Row() {
        ForEach([
          new TabLabelData('今日', 0),
          new TabLabelData('计划', 1),
          new TabLabelData('设置', 2)
        ], (item: TabLabelData) => {
          Text(item.label)
            .fontSize(14)
            .fontWeight(this.currentTab === item.index ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.currentTab === item.index ? Color.White : $r('app.color.text_secondary'))
            .layoutWeight(1)
            .height('100%')
            .textAlign(TextAlign.Center)
            .onClick(() => {
              if (this.currentTab === 2 && item.index !== 2 && this.hasUnsavedChanges) {
                this.initPendingReminders()
              }
              animateTo({
                duration: 300,
                curve: curves.springMotion(0.35, 0.8)
              }, () => {
                this.tabIndicatorOffset = item.index * 33.33
              })
              this.currentTab = item.index
            })
        })
      }
      .width('100%')
      .height('100%')
    }
    .width('90%')
    .height(44)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(22)
    .margin({ bottom: 12 })
  }

  @Builder
  TabItem(label: string, index: number) {
    Text(label)
      .fontSize(14)
      .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(this.currentTab === index ? $r('app.color.background') : $r('app.color.text_secondary'))
      .layoutWeight(1)
      .height('100%')
      .textAlign(TextAlign.Center)
      .borderRadius(20)
      .onClick(() => {
        // 如果从设置页切换到其他页面，且有未保存的更改，重置临时状
        if (this.currentTab === 2 && index !== 2 && this.hasUnsavedChanges) {
          this.initPendingReminders()
          console.info('[ReminderPage] Discarded unsaved changes when leaving settings tab')
        }
        this.currentTab = index
      })
  }

  // ==================== 今日内容 ====================
  @Builder
  TodayContent() {
    Column() {
      // 0. 权限警告提示 (Requirements: 6.2)
      if (!this.reminderPermissionGranted) {
        this.PermissionWarningBanner()
      }
      // 1. 逾期提示（包含逾期的临时任务）
      if (this.overdueTasks.length > 0 || this.overdueTempTasks.length > 0) {
        this.OverdueSection()
      }
      // 2. 即将待办小时内，包含即将待办的临时任务）
      if (this.upcomingTasks.length > 0 || this.upcomingTempTasks.length > 0) {
        this.UpcomingSection()
      }
      // 3. 今日待办（包含临时任务，可折叠）
      this.TodaySection()
      // 4. 已完成任
      if (this.completedTasks.length > 0) {
        this.CompletedSection()
      }
      // 快速添
      this.QuickAddSection()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 权限警告横幅 (Requirements: 6.2)
   */
  @Builder
  PermissionWarningBanner() {
    Row() {
      Column() {
        Text('🔔').fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor($r('app.color.warning'))
      .opacity(0.18)
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text('通知权限未开')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('无法接收提醒通知，点击前往设置')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Text('去设置')
        .fontSize(12)
        .fontColor($r('app.color.warning'))
        .padding({
          left: 12,
          right: 12,
          top: 6,
          bottom: 6
        })
        .backgroundColor($r('app.color.warning'))
        .opacity(0.12)
        .borderRadius(12)
    }
    .width('100%')
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .borderWidth(1)
    .borderColor($r('app.color.warning'))
    .opacity(0.3)
    .onClick(() => {
      this.goToSettings()
    })
  }

  // TempTaskItem 用于在今日待办中显示临时任务（胶囊样+ 回弹动画
  @Builder
  TempTaskItem(task: TempTask) {
    Row() {
      // 左侧圆形图标容器
      Column() {
        Text(task.icon).fontSize(20)
      }
      .width(ICON_CONTAINER_SIZE)
      .height(ICON_CONTAINER_SIZE)
      .backgroundColor(task.iconColor)
      .opacity(0.12)
      .borderRadius(ICON_CONTAINER_RADIUS)
      .justifyContent(FlexAlign.Center)

      // 中间信息
      Column() {
        Row() {
          Text(task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(task.isCompleted ? $r('app.color.text_secondary') : $r('app.color.text_primary'))
            .decoration({ type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None })
          // 临时标签
          Text('临时')
            .fontSize(10)
            .fontColor($r('app.color.primary'))
            .backgroundColor($r('app.color.primary_green'))
            .opacity(0.12)
            .padding({
              left: 6,
              right: 6,
              top: 2,
              bottom: 2
            })
            .borderRadius(4)
            .margin({ left: 8 })
        }

        Text(`${task.time} · ${task.aquariumName}`)
          .fontSize(13)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧 Checkbox（带弹跳动画
      Checkbox()
        .select(task.isCompleted)
        .width(22)
        .height(22)
        .selectedColor($r('app.color.primary'))
        .scale({
          x: this.getCheckboxScale(task.id),
          y: this.getCheckboxScale(task.id)
        })
        .animation({ duration: 150, curve: Curve.EaseOut })
        .onChange((isChecked: boolean) => {
          this.handleTempTaskCompletion(task, isChecked)
        })
    }
    .width('100%')
    .padding(12)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .margin({ bottom: 12 })
    .opacity(this.getTaskOpacity(task.id, task.isCompleted))
    .animation({ duration: FADE_DURATION, curve: Curve.EaseInOut })
    .scale({
      x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
      y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
    })
    .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedTaskId = task.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedTaskId = -1
      }
    })
  }

  // 即将待办的临时任务项
  @Builder
  UpcomingTempTaskItem(task: TempTask) {
    Row() {
      // 左侧圆形图标容器
      Column() {
        Text(task.icon).fontSize(20)
      }
      .width(ICON_CONTAINER_SIZE)
      .height(ICON_CONTAINER_SIZE)
      .backgroundColor(task.iconColor)
      .opacity(0.12)
      .borderRadius(ICON_CONTAINER_RADIUS)
      .justifyContent(FlexAlign.Center)

      // 中间信息
      Column() {
        Row() {
          Text(task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(task.isCompleted ? $r('app.color.text_secondary') : $r('app.color.text_primary'))
            .decoration({ type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None })
          // 临时标签
          Text('临时')
            .fontSize(10)
            .fontColor($r('app.color.primary'))
            .backgroundColor($r('app.color.primary_green'))
            .opacity(0.12)
            .padding({
              left: 6,
              right: 6,
              top: 2,
              bottom: 2
            })
            .borderRadius(4)
            .margin({ left: 8 })
        }

        Text(this.getUpcomingTempTaskDescription(task))
          .fontSize(13)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧 Checkbox（带弹跳动画
      Checkbox()
        .select(task.isCompleted)
        .width(22)
        .height(22)
        .selectedColor($r('app.color.primary'))
        .scale({
          x: this.getCheckboxScale(task.id),
          y: this.getCheckboxScale(task.id)
        })
        .animation({ duration: 150, curve: Curve.EaseOut })
        .onChange((isChecked: boolean) => {
          this.handleTempTaskCompletion(task, isChecked)
        })
    }
    .width('100%')
    .padding(12)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .margin({ bottom: 12 })
    .opacity(this.getTaskOpacity(task.id, task.isCompleted))
    .animation({ duration: FADE_DURATION, curve: Curve.EaseInOut })
    .scale({
      x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
      y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
    })
    .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedTaskId = task.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedTaskId = -1
      }
    })
  }

  // 逾期的临时任务项
  @Builder
  OverdueTempTaskItem(task: TempTask) {
    Row() {
      // 左侧圆形图标容器
      Column() {
        Text(task.icon).fontSize(20)
      }
      .width(ICON_CONTAINER_SIZE)
      .height(ICON_CONTAINER_SIZE)
      .backgroundColor(task.iconColor)
      .opacity(0.12)
      .borderRadius(ICON_CONTAINER_RADIUS)
      .justifyContent(FlexAlign.Center)

      // 中间信息
      Column() {
        Row() {
          Text(task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(task.isCompleted ? $r('app.color.text_secondary') : $r('app.color.text_primary'))
            .decoration({ type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None })
          // 临时标签
          Text('临时')
            .fontSize(10)
            .fontColor($r('app.color.primary'))
            .backgroundColor($r('app.color.primary_green'))
            .opacity(0.12)
            .padding({
              left: 6,
              right: 6,
              top: 2,
              bottom: 2
            })
            .borderRadius(4)
            .margin({ left: 8 })
        }

        Text(this.getOverdueTempTaskDescription(task))
          .fontSize(13)
          .fontColor($r('app.color.error'))
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧 Checkbox（带弹跳动画
      Checkbox()
        .select(task.isCompleted)
        .width(22)
        .height(22)
        .selectedColor($r('app.color.primary'))
        .scale({
          x: this.getCheckboxScale(task.id),
          y: this.getCheckboxScale(task.id)
        })
        .animation({ duration: 150, curve: Curve.EaseOut })
        .onChange((isChecked: boolean) => {
          this.handleTempTaskCompletion(task, isChecked)
        })
    }
    .width('100%')
    .padding(12)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.error'))
    .opacity(0.18)
    .margin({ bottom: 12 })
    .opacity(this.getTaskOpacity(task.id, task.isCompleted))
    .animation({ duration: FADE_DURATION, curve: Curve.EaseInOut })
    .scale({
      x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
      y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
    })
    .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedTaskId = task.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedTaskId = -1
      }
    })
  }

  // 获取即将待办临时任务的描述（实时更新
  getUpcomingTempTaskDescription(task: TempTask): string {
    const timeRemaining = this.getTaskTimeRemaining(task.time)
    if (timeRemaining === '已超') {
      return `已超· ${task.aquariumName}`
    }
    return `${timeRemaining} · ${task.aquariumName}`
  }

  // 获取逾期临时任务的描述（实时更新
  getOverdueTempTaskDescription(task: TempTask): string {
    const now = this.currentTime
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentSecond = now.getSeconds()
    const taskTimeParts = task.time.split(':')
    const taskHour = parseInt(taskTimeParts[0])
    const taskMinute = parseInt(taskTimeParts[1])
    const overdueSeconds = (currentHour - taskHour) * 3600 + (currentMinute - taskMinute) * 60 + currentSecond
    if (overdueSeconds >= 3600) {
      const hours = Math.floor(overdueSeconds / 3600)
      const mins = Math.floor((overdueSeconds % 3600) / 60)
      return `逾期${hours}小时${mins}分钟 · ${task.aquariumName}`
    } else if (overdueSeconds >= 60) {
      const mins = Math.floor(overdueSeconds / 60)
      const secs = overdueSeconds % 60
      return `逾期${mins}{secs}· ${task.aquariumName}`
    } else {
      return `逾期${overdueSeconds}· ${task.aquariumName}`
    }
  }

  @Builder
  OverdueSection() {
    Column() {
      Row() {
        Text('⚠️').fontSize(16)
        Text('逾期')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.error'))
          .margin({ left: 8 })
        Text(`(${this.overdueTasks.length + this.overdueTempTasks.length})`)
          .fontSize(14)
          .fontColor($r('app.color.error'))
          .margin({ left: 4 })
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 逾期的临时任
      ForEach(this.overdueTempTasks, (task: TempTask) => {
        this.OverdueTempTaskItem(task)
      })

      ForEach(this.overdueTasks, (task: ReminderTask) => {
        this.TaskItem(task, true)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
  }

  @Builder
  UpcomingSection() {
    Column() {
      Row() {
        Text('').fontSize(16)
        Text('即将待办')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .margin({ left: 8 })
        Text(`(${this.upcomingTasks.length + this.upcomingTempTasks.length})`)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .margin({ left: 4 })
        Blank()
        Text('1小时')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 即将待办的临时任
      ForEach(this.upcomingTempTasks, (task: TempTask) => {
        this.UpcomingTempTaskItem(task)
      })

      ForEach(this.upcomingTasks, (task: ReminderTask) => {
        this.TaskItem(task, false)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
  }

  // 获取今日待办总数（包含临时任务）
  getTodayTotalCount(): number {
    return this.todayTasks.length + this.tempTasks.filter((t: TempTask) => !t.isCompleted).length
  }

  @Builder
  TodaySection() {
    Column() {
      Row() {
        Text('📋').fontSize(16)
        Text('今日待办')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 8 })
        if (this.getTodayTotalCount() > 0) {
          Text(`(${this.getTodayTotalCount()})`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 4 })
        }
        Blank()
        // 折叠/展开按钮
        if (this.getTodayTotalCount() > 0) {
          Row() {
            Text(this.isTodayTasksExpanded ? '收起' : '展开')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
            Text(this.isTodayTasksExpanded ? '▲' : '▼')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
          }
          .padding({
            left: 12,
            right: 12,
            top: 6,
            bottom: 6
          })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .scale({ x: this.expandButtonScale, y: this.expandButtonScale })
          .animation({ curve: curves.springMotion(0.35, 0.7) })
          .onClick(() => {
            this.expandButtonScale = 0.85
            setTimeout(() => {
              if (this.isTodayTasksExpanded) {
                // 收起：先淡出，再隐藏
                animateTo({
                  duration: 150,
                  curve: Curve.EaseOut
                }, () => {
                  this.todaySectionOpacity = 0
                })
                setTimeout(() => {
                  this.isTodayTasksExpanded = false
                }, 150)
              } else {
                // 展开：先显示，再淡入
                this.isTodayTasksExpanded = true
                this.todaySectionOpacity = 0
                setTimeout(() => {
                  animateTo({
                    duration: 200,
                    curve: Curve.EaseIn
                  }, () => {
                    this.todaySectionOpacity = 1
                  })
                }, 16) // 等待一帧让组件渲染
              }
              this.expandButtonScale = 1.1
              setTimeout(() => {
                this.expandButtonScale = 1.0
              }, 150)
            }, 80)
          })
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.getTodayTotalCount() > 0) {
        if (this.isTodayTasksExpanded) {
          // 展开状态：显示任务列表（带淡入淡出动画
          Column() {
            // 临时任务（带标签
            ForEach(this.tempTasks, (task: TempTask) => {
              this.TempTaskItem(task)
            })
            // 常规任务
            ForEach(this.todayTasks, (task: ReminderTask) => {
              this.TaskItem(task, false)
            })
          }
          .opacity(this.todaySectionOpacity)
        } else {
          // 折叠状态显示摘
          Row() {
            Text('📌').fontSize(14)
            Text(`还有 ${this.getTodayTotalCount()} 项待办任务`)
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ left: 8 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
      } else if (this.overdueTasks.length === 0 && this.upcomingTasks.length === 0) {
        Column() {
          Stack() {
            Circle().width(80).height(80).fill($r('app.color.primary')).opacity(0.1)
            Text('🌊').fontSize(40)
          }
          .margin({ bottom: 16 })

          Text('今日任务已清')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('水族箱状态良好，继续保持')
            .fontSize(13)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 6 })
        }
        .width('100%')
        .padding(40)
        .backgroundBlurStyle(BlurStyle.Thin)
        .backgroundColor(Color.Transparent)
        .borderRadius(32)
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24 })
  }

  @Builder
  TaskItem(task: ReminderTask, isOverdue: boolean) {
    Row() {
      // 左侧圆形图标容器
      Column() {
        Text(task.icon).fontSize(20)
      }
      .width(ICON_CONTAINER_SIZE)
      .height(ICON_CONTAINER_SIZE)
      .backgroundColor(task.iconColor)
      .opacity(0.12)
      .borderRadius(ICON_CONTAINER_RADIUS)
      .justifyContent(FlexAlign.Center)

      // 中间信息区域
      Column() {
        Text(task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(task.isCompleted ? $r('app.color.text_secondary') : $r('app.color.text_primary'))
          .decoration({ type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None })
        Text(task.description)
          .fontSize(13)
          .fontColor(isOverdue ? $r('app.color.error') : $r('app.color.text_tertiary'))
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧 Checkbox（带弹跳动画
      Checkbox()
        .select(task.isCompleted)
        .width(22)
        .height(22)
        .selectedColor($r('app.color.primary'))
        .scale({
          x: this.getCheckboxScale(task.id),
          y: this.getCheckboxScale(task.id)
        })
        .animation({ duration: 150, curve: Curve.EaseOut })
        .onChange((isChecked: boolean) => {
          this.handleTaskCompletion(task, isChecked)
        })
    }
    .width('100%')
    .padding(12)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .borderWidth(isOverdue ? 1 : 0)
    .borderColor(isOverdue ? $r('app.color.error') : Color.Transparent)
    .opacity(isOverdue ? 0.3 : 1.0)
    .margin({ bottom: 12 })
    .opacity(this.getTaskOpacity(task.id, task.isCompleted))
    .animation({ duration: FADE_DURATION, curve: Curve.EaseInOut })
    .scale({
      x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
      y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
    })
    .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedTaskId = task.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedTaskId = -1
      }
    })
  }

  // ==================== 已完成任务区====================
  @Builder
  CompletedSection() {
    Column() {
      // 标题
      Row() {
        Text('')
          .fontSize(16)
          .margin({ right: 8 })
        Text('已完成')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`${this.completedTasks.length}`)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 已完成任务列
      Column() {
        ForEach(this.completedTasks, (task: ReminderTask) => {
          this.CompletedTaskItem(task)
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  // 已完成任务项（不可操作）
  @Builder
  CompletedTaskItem(task: ReminderTask) {
    Row() {
      // 左侧圆形图标容器
      Column() {
        Text(task.icon).fontSize(20)
      }
      .width(ICON_CONTAINER_SIZE)
      .height(ICON_CONTAINER_SIZE)
      .backgroundColor(task.iconColor)
      .opacity(0.12)
      .borderRadius(ICON_CONTAINER_RADIUS)
      .justifyContent(FlexAlign.Center)

      // 中间信息
      Column() {
        Text(task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_tertiary'))
          .decoration({ type: TextDecorationType.LineThrough })

        Text(task.description)
          .fontSize(13)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧已完成图标（不可点击
      Column() {
        Text('')
          .fontSize(16)
          .fontColor($r('app.color.primary'))
      }
      .width(22)
      .height(22)
      .backgroundColor($r('app.color.primary_green'))
      .opacity(0.12)
      .borderRadius(11)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .margin({ bottom: 12 })
    .opacity(COMPLETED_OPACITY)
  }

  @Builder
  QuickAddSection() {
    Column() {
      Column() {
        Column() {
          Text('').fontSize(28)
        }
        .width(56)
        .height(56)
        .backgroundColor($r('app.color.primary'))
        .opacity(0.3)
        .borderRadius(28)
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

        Text('需要添加临时任务？')
          .fontSize(14)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ bottom: 16 })

        Button('快速添加任务')
          .width('100%')
          .height(48)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .borderRadius(12)
          .scale({ x: this.quickAddButtonScale, y: this.quickAddButtonScale })
          .animation({ curve: curves.springMotion(0.35, 0.75) })
          .onClick(() => {
            this.quickAddButtonScale = 0.92
            setTimeout(() => {
              this.quickAddButtonScale = 1.05
              setTimeout(() => {
                this.quickAddButtonScale = 1.0
                this.quickAddSelectedType = ''
                this.quickAddSelectedTime = ''
                this.quickAddSelectedAquarium = this.aquariums.length > 0 ? this.aquariums[0].id : -1
                this.showQuickAddSheet = true
              }, 100)
            }, 80)
          })
      }
      .width('100%')
      .padding(24)
      .backgroundBlurStyle(BlurStyle.Regular)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(28)
      .borderWidth(1)
      .borderColor($r('app.color.primary_green'))
      .borderStyle(BorderStyle.Dashed)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
    .bindSheet($$this.showQuickAddSheet, this.QuickAddSheetContent(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: '快速添加任务' }
    })
  }

  // 单选模式：选中任务类型后弹出时间选择
  handleSingleSelectType(type: ReminderType): void {
    this.quickAddSelectedType = type.id
    const now = new Date()
    TimePickerDialog.show({
      selected: new Date(2024, 0, 1, now.getHours(), now.getMinutes()),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult): void => {
        if (value.hour !== undefined && value.minute !== undefined) {
          this.quickAddSelectedTime =
            `${value.hour.toString().padStart(2, '0')}:${value.minute.toString().padStart(2, '0')}`
          this.showAquariumSelectDialog(type)
        }
      }
    })
  }

  // 显示水族箱选择对话
  showAquariumSelectDialog(type: ReminderType): void {
    if (this.aquariums.length === 0) {
      this.addTaskAndClose(type, -1)
      return
    }
    if (this.aquariums.length === 1) {
      this.addTaskAndClose(type, this.aquariums[0].id)
      return
    }
    const aquariumNames: string[] = this.aquariums.map((a: AquariumData): string => a.name)
    TextPickerDialog.show({
      range: aquariumNames,
      selected: 0,
      canLoop: false,
      onAccept: (value: TextPickerResult): void => {
        if (value.index !== undefined) {
          const idx = value.index as number
          this.addTaskAndClose(type, this.aquariums[idx].id)
        }
      }
    })
  }

  // 添加任务并关闭弹
  async addTaskAndClose(type: ReminderType, aquariumId: number): Promise<void> {
    console.info(`[ReminderPage] addTaskAndClose called: type=${type.name}, aquariumId=${aquariumId}, time=${this.quickAddSelectedTime}`)

    const task = reminderStore.addTempTask(type.icon, type.name, this.quickAddSelectedTime, aquariumId, type.iconColor)
    this.showQuickAddSheet = false

    console.info(`[ReminderPage] addTempTask result: task=${task ? 'created' : 'null'}`)

    // 发布系统提醒通知
    if (task) {
      await this.publishTempTaskReminder(task, type)
    } else {
      console.warn('[ReminderPage] 临时任务创建失败，无法发布系统提醒')
    }

    this.loadData()
  }

  // 为临时任务发布系统提醒
  async publishTempTaskReminder(task: TempTask, type: ReminderType): Promise<void> {
    try {
      // 1. 请求通知权限
      console.info('[ReminderPage] 请求通知权限...')
      try {
        await notificationManager.requestEnableNotification()
        console.info('[ReminderPage] 通知权限已授权')
      } catch (notifyErr) {
        const err = notifyErr as Record<string, Object>
        if (err.code !== 1600004) {
          console.error(`[ReminderPage] 通知权限请求失败: code=${err.code}`)
          return
        }
        console.info('[ReminderPage] 通知权限已存在')
      }

      // 2. 检查代理提醒权限
      const hasPermission = await systemReminderService.checkPermission()
      console.info(`[ReminderPage] 代理提醒权限: ${hasPermission}`)
      if (!hasPermission) {
        const granted = await systemReminderService.requestPermission()
        if (!granted) {
          console.error('[ReminderPage] 代理提醒权限被拒绝')
          return
        }
      }

      // 3. 查询并清理所有提
      const beforeReminders = await reminderAgentManager.getValidReminders()
      console.info(`[ReminderPage] 当前提醒数量: ${beforeReminders.length}`)
      if (beforeReminders.length > 0) {
        await reminderAgentManager.cancelAllReminders()
        await new Promise<void>((resolve) => setTimeout(resolve, 500))
      }

      // 4. 计算倒计时秒
      const timeParts = task.time.split(':')
      const hour = parseInt(timeParts[0])
      const minute = parseInt(timeParts[1])
      const now = new Date()
      const reminderTime = new Date(now.getFullYear(), now.getMonth(), now.getDate(), hour, minute)
      const diffMs = reminderTime.getTime() - now.getTime()

      if (diffMs <= 0) {
        console.info('[ReminderPage] 提醒时间已过，不发布')
        return
      }

      const countdownSeconds = Math.floor(diffMs / 1000)
      console.info(`[ReminderPage] 倒计时秒 ${countdownSeconds}`)

      const aquariumName = task.aquariumName || '我的鱼缸'
      const title = `${type.icon} ${type.name}`
      const content = `${aquariumName} - ${type.name}`

      // 5. 使用 Timer 类型发布提醒（倒计时）
      const timerReminder: reminderAgentManager.ReminderRequestTimer = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
        triggerTimeInSeconds: countdownSeconds,
        title: title,
        content: content,
        ringDuration: 30,
        snoozeTimes: 2,
        notificationId: Date.now() % 100000,
        slotType: 1
      }

      console.info(`[ReminderPage] 发布Timer提醒: ${title}, ${countdownSeconds}秒后`)
      const reminderId = await reminderAgentManager.publishReminder(timerReminder)
      console.info(`[ReminderPage] 提醒已发布，ID: ${reminderId}`)
    } catch (err) {
      const error = err as Record<string, Object>
      console.error(`[ReminderPage] 发布失败: code=${error.code}, message=${error.message}`)
    }
  }

  // 多选模式：切换任务类型选中状态
  toggleMultiSelectType(typeId: string): void {
    const idx = this.selectedTaskTypes.indexOf(typeId)
    if (idx >= 0) {
      this.selectedTaskTypes = this.selectedTaskTypes.filter((id: string): boolean => id !== typeId)
      this.multiTaskConfigs.delete(typeId)
    } else {
      this.selectedTaskTypes = this.selectedTaskTypes.concat([typeId])
      const defaultAquarium = this.aquariums.length > 0 ? this.aquariums[0].id : -1
      this.multiTaskConfigs.set(typeId, new QuickTaskConfig(typeId, '', defaultAquarium))
    }
  }

  // 检查多选任务是否都配置完成
  isMultiTasksReady(): boolean {
    if (this.selectedTaskTypes.length === 0) {
      return false
    }
    for (let i = 0; i < this.selectedTaskTypes.length; i++) {
      const config = this.multiTaskConfigs.get(this.selectedTaskTypes[i])
      if (!config || config.time === '') {
        return false
      }
    }
    return true
  }

  // 批量添加多选任
  async addMultiTasks(): Promise<void> {
    for (let i = 0; i < this.selectedTaskTypes.length; i++) {
      const typeId = this.selectedTaskTypes[i]
      const config = this.multiTaskConfigs.get(typeId)
      const type = reminderStore.getReminderTypeById(typeId)
      if (config && type && config.time !== '') {
        const task = reminderStore.addTempTask(type.icon, type.name, config.time, config.aquariumId, type.iconColor)
        // 发布系统提醒
        if (task) {
          // 临时设置时间用于发布
          const originalTime = this.quickAddSelectedTime
          this.quickAddSelectedTime = config.time
          await this.publishTempTaskReminder(task, type)
          this.quickAddSelectedTime = originalTime
        }
      }
    }
    this.showQuickAddSheet = false
    this.loadData()
  }

  getTypeIcon(typeId: string): string {
    const type = reminderStore.getReminderTypeById(typeId)
    return type ? type.icon : '📋'
  }

  getTypeName(typeId: string): string {
    const type = reminderStore.getReminderTypeById(typeId)
    return type ? type.name : '未知任务'
  }

  getTypeIconColor(typeId: string): string {
    const type = reminderStore.getReminderTypeById(typeId)
    return type ? type.iconColor : '#36e27b'
  }

  getMultiTaskTime(typeId: string): string {
    const config = this.multiTaskConfigs.get(typeId)
    return config ? config.time : ''
  }

  getMultiTaskAquariumName(typeId: string): string {
    const config = this.multiTaskConfigs.get(typeId)
    if (!config || config.aquariumId < 0) {
      return this.aquariums.length > 0 ? this.aquariums[0].name : '无水族箱'
    }
    const aquarium = this.aquariums.find((a: AquariumData): boolean => a.id === config.aquariumId)
    return aquarium ? aquarium.name : '无水族箱'
  }

  showMultiTaskTimePicker(typeId: string): void {
    const now = new Date()
    TimePickerDialog.show({
      selected: new Date(2024, 0, 1, now.getHours(), now.getMinutes()),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult): void => {
        if (value.hour !== undefined && value.minute !== undefined) {
          const time = `${value.hour.toString().padStart(2, '0')}:${value.minute.toString().padStart(2, '0')}`
          const config = this.multiTaskConfigs.get(typeId)
          if (config) {
            config.time = time
            this.multiTaskConfigs = new Map(this.multiTaskConfigs)
          }
        }
      }
    })
  }

  showMultiTaskAquariumPicker(typeId: string): void {
    if (this.aquariums.length === 0) {
      return
    }
    const aquariumNames: string[] = this.aquariums.map((a: AquariumData): string => a.name)
    const config = this.multiTaskConfigs.get(typeId)
    const currentIdx = config ? this.aquariums.findIndex((a: AquariumData): boolean => a.id === config.aquariumId) : 0
    TextPickerDialog.show({
      range: aquariumNames,
      selected: currentIdx >= 0 ? currentIdx : 0,
      canLoop: false,
      onAccept: (value: TextPickerResult): void => {
        if (value.index !== undefined) {
          const idx = value.index as number
          const cfg = this.multiTaskConfigs.get(typeId)
          if (cfg) {
            cfg.aquariumId = this.aquariums[idx].id
            this.multiTaskConfigs = new Map(this.multiTaskConfigs)
          }
        }
      }
    })
  }

  @Builder
  QuickAddSheetContent() {
    Column() {
      // 顶部：模式切
      Row() {
        Text(this.isMultiSelectMode ? '多选模式 ' : '切换单选模式')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(this.isMultiSelectMode ? '单选模式 ' : '切换多选模式')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .padding({
            left: 12,
            right: 12,
            top: 6,
            bottom: 6
          })
          .backgroundColor($r('app.color.primary'))
          .opacity(0.08)
          .borderRadius(10)
          .onClick(() => {
            this.isMultiSelectMode = !this.isMultiSelectMode
            this.selectedTaskTypes = []
            this.multiTaskConfigs = new Map()
            this.quickAddSelectedType = ''
          })
      }
      .width('100%')
      .margin({ bottom: 20 })

      if (this.isMultiSelectMode) {
        this.MultiSelectContent()
      } else {
        this.SingleSelectContent()
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
  }

  @Builder
  SingleSelectContent() {
    Column() {
      Text('点击任务图标即可快速添加')
        .fontSize(13)
        .fontColor($r('app.color.text_tertiary'))
        .width('100%')
        .margin({ bottom: 16 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(this.reminderTypes, (type: ReminderType) => {
          Column() {
            Column() {
              Text(type.icon).fontSize(24)
            }
            .width(52)
            .height(52)
            .backgroundColor(type.iconColor)
            .opacity(0.08)
            .borderRadius(26)
            .justifyContent(FlexAlign.Center)

            Text(type.name)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 8 })
              .maxLines(1)
          }
          .width('25%')
          .padding(8)
          .onClick(() => {
            this.handleSingleSelectType(type)
          })
        })
      }
      .width('100%')
      .backgroundBlurStyle(BlurStyle.Regular)
      .backgroundColor($r('app.color.surface'))
      .opacity(0.85)
      .borderRadius(24)
      .padding(12)
    }
    .width('100%')
  }

  @Builder
  MultiSelectContent() {
    Scroll() {
      Column() {
        Text('选择需要添加的任务（可多选）')
          .fontSize(13)
          .fontColor($r('app.color.text_tertiary'))
          .width('100%')
          .margin({ bottom: 16 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
          ForEach(this.reminderTypes, (type: ReminderType) => {
            Column() {
              Stack() {
                Column() {
                  Text(type.icon).fontSize(20)
                }
                .width(44)
                .height(44)
                .backgroundColor(this.selectedTaskTypes.indexOf(type.id) >= 0 ? $r('app.color.primary') :
                  type.iconColor)
                .opacity(this.selectedTaskTypes.indexOf(type.id) >= 0 ? 0.18 : 0.08)
                .borderRadius(22)
                .justifyContent(FlexAlign.Center)

                if (this.selectedTaskTypes.indexOf(type.id) >= 0) {
                  Column() {
                    Text('').fontSize(10).fontColor(Color.White)
                  }
                  .width(18)
                  .height(18)
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(9)
                  .justifyContent(FlexAlign.Center)
                  .position({ x: 28, y: 0 })
                }
              }
              .width(44)
              .height(44)

              Text(type.name)
                .fontSize(11)
                .fontWeight(this.selectedTaskTypes.indexOf(type.id) >= 0 ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(this.selectedTaskTypes.indexOf(type.id) >= 0 ? $r('app.color.primary') :
                  $r('app.color.text_primary'))
                .margin({ top: 6 })
                .maxLines(1)
            }
            .width('25%')
            .padding(8)
            .onClick(() => {
              this.toggleMultiSelectType(type.id)
            })
          })
        }
        .width('100%')
        .backgroundBlurStyle(BlurStyle.Regular)
        .backgroundColor($r('app.color.surface'))
        .opacity(0.85)
        .borderRadius(24)
        .padding(12)
        .margin({ bottom: 24 })

        if (this.selectedTaskTypes.length > 0) {
          Text('配置具体时间与鱼')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 16 })

          ForEach(this.selectedTaskTypes, (typeId: string) => {
            this.MultiTaskConfigItem(typeId)
          })
        }
      }
      .width('100%')
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)

    if (this.selectedTaskTypes.length > 0) {
      Button(`立即添加 ${this.selectedTaskTypes.length} 项任务`)
        .width('100%')
        .height(52)
        .backgroundColor(this.isMultiTasksReady() ? $r('app.color.primary') : $r('app.color.text_primary'))
        .opacity(this.isMultiTasksReady() ? 1.0 : 0.06)
        .fontColor(this.isMultiTasksReady() ? Color.White : $r('app.color.text_tertiary'))
        .fontWeight(FontWeight.Bold)
        .borderRadius(26)
        .margin({ top: 16 })
        .enabled(this.isMultiTasksReady())
        .onClick(() => {
          this.addMultiTasks()
        })
    }
  }

  @Builder
  MultiTaskConfigItem(typeId: string) {
    Column() {
      Row() {
        Column() {
          Text(this.getTypeIcon(typeId)).fontSize(18)
        }
        .width(36)
        .height(36)
        .backgroundColor(this.getTypeIconColor(typeId))
        .opacity(0.12)
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Text(this.getTypeName(typeId))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 12 })
          .layoutWeight(1)

        Text('')
          .fontSize(14)
          .fontColor($r('app.color.text_tertiary'))
          .padding(8)
          .onClick(() => {
            this.toggleMultiSelectType(typeId)
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      Row({ space: 10 }) {
        Row() {
          Text('🕐').fontSize(14)
          Text(this.getMultiTaskTime(typeId) || '设置时间')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getMultiTaskTime(typeId) ? $r('app.color.primary') : $r('app.color.text_tertiary'))
            .margin({ left: 6 })
        }
        .layoutWeight(1)
        .height(40)
        .padding({ left: 12, right: 12 })
        .backgroundColor($r('app.color.text_primary'))
        .opacity(0.08)
        .borderRadius(10)
        .onClick(() => {
          this.showMultiTaskTimePicker(typeId)
        })

        Row() {
          Text('🐠').fontSize(14)
          Text(this.getMultiTaskAquariumName(typeId))
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 6 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .height(40)
        .padding({ left: 12, right: 12 })
        .backgroundColor($r('app.color.text_primary'))
        .opacity(0.08)
        .borderRadius(10)
        .onClick(() => {
          this.showMultiTaskAquariumPicker(typeId)
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundBlurStyle(BlurStyle.Regular)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .margin({ bottom: 12 })
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
  }

  // ==================== 计划内容 ====================
  @Builder
  PlanContent() {
    Column() {
      this.CalendarSection()
      this.ScheduleSection()
      this.ByAquariumSection()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CalendarSection() {
    Column() {
      Column() {
        // 月份导航
        Row() {
          Text('')
            .fontSize(24)
            .fontColor($r('app.color.text_secondary'))
            .padding(8)
            .onClick(() => this.prevMonth())
          Blank()
          Text(`${this.currentYear}{this.currentMonth}月`)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Blank()
          Text('')
            .fontSize(24)
            .fontColor($r('app.color.text_secondary'))
            .padding(8)
            .onClick(() => this.nextMonth())
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 星期标题
        Row() {
          ForEach(['一', '二', '三 ', ' 四', '五', '六', '日'], (day: string) => {
            Text(day)
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          })
        }
        .width('100%')
        .margin({ bottom: 8 })

        // 日期网格
        this.CalendarGrid()
      }
      .width('100%')
      .padding(16)
      .backgroundBlurStyle(BlurStyle.Regular)
      .backgroundColor($r('app.color.surface'))
      .opacity(0.85)
      .borderRadius(28)
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24 })
  }

  @Builder
  CalendarGrid() {
    Column() {
      ForEach(this.getCalendarWeeks(), (week: number[], weekIndex: number) => {
        Row() {
          ForEach(week, (day: number, dayIndex: number) => {
            this.CalendarDay(day, weekIndex * 7 + dayIndex)
          })
        }
        .width('100%')
      })
    }
    .width('100%')
  }

  @Builder
  CalendarDay(day: number, index: number) {
    Column() {
      if (day > 0) {
        Text(day.toString())
          .fontSize(14)
          .fontWeight(day === this.selectedDay ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(day === this.selectedDay ? Color.White : $r('app.color.text_primary'))
        // 有任务的日期显示小圆
        if (this.hasTaskOnDay(day)) {
          Circle()
            .width(4)
            .height(4)
            .fill(day === this.selectedDay ? Color.White : $r('app.color.primary'))
            .margin({ top: 2 })
        }
      }
    }
    .layoutWeight(1)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(day === this.selectedDay ? $r('app.color.primary') : Color.Transparent)
    .borderRadius(20)
    .onClick(() => {
      if (day > 0) {
        this.selectedDay = day
      }
    })
  }

  hasTaskOnDay(day: number): boolean {
    if (day <= 0) {
      return false
    }
    return reminderStore.hasTasksOnDate(this.currentYear, this.currentMonth, day)
  }

  getCalendarWeeks(): number[][] {
    const weeks: number[][] = []
    const firstDay = new Date(this.currentYear, this.currentMonth - 1, 1).getDay()
    const daysInMonth = new Date(this.currentYear, this.currentMonth, 0).getDate()
    let currentWeek: number[] = []
    // 填充月初空白
    for (let i = 0; i < firstDay; i++) {
      currentWeek.push(0)
    }
    // 填充日期
    for (let day = 1; day <= daysInMonth; day++) {
      currentWeek.push(day)
      if (currentWeek.length === 7) {
        weeks.push(currentWeek)
        currentWeek = []
      }
    }
    // 填充月末空白
    if (currentWeek.length > 0) {
      while (currentWeek.length < 7) {
        currentWeek.push(0)
      }
      weeks.push(currentWeek)
    }
    return weeks
  }

  prevMonth(): void {
    if (this.currentMonth === 1) {
      this.currentMonth = 12
      this.currentYear--
    } else {
      this.currentMonth--
    }
    this.selectedDay = 1
  }

  nextMonth(): void {
    if (this.currentMonth === 12) {
      this.currentMonth = 1
      this.currentYear++
    } else {
      this.currentMonth++
    }
    this.selectedDay = 1
  }

  // 获取选中日期的任
  getSelectedDateTasks(): ScheduledTask[] {
    return reminderStore.getTasksForDate(this.currentYear, this.currentMonth, this.selectedDay)
  }

  // 获取分组后的任务
  getGroupedTasks(): GroupedTask[] {
    const tasks = this.getSelectedDateTasks()
    const groupMap: Map<string, GroupedTask> = new Map()

    for (let i = 0; i < tasks.length; i++) {
      const task = tasks[i]
      const key = task.title

      if (!groupMap.has(key)) {
        groupMap.set(key, new GroupedTask(task.title, task.icon, task.iconColor))
      }

      const group = groupMap.get(key)
      if (group) {
        group.items.push(new TaskSubItem(task.time, task.aquariumName, task.completed))
      }
    }

    // 转换为数
    const result: GroupedTask[] = []
    groupMap.forEach((value: GroupedTask) => {
      result.push(value)
    })
    return result
  }

  // 判断任务是否已过期（选中日期是过去的日期，或者是今天但时间已过）
  isTaskOverdue(taskTime: string): boolean {
    const now = new Date()
    const todayYear = now.getFullYear()
    const todayMonth = now.getMonth() + 1
    const todayDay = now.getDate()

    // 如果选中的日期是过去的日期，任务已过
    if (this.currentYear < todayYear) {
      return true
    }
    if (this.currentYear === todayYear && this.currentMonth < todayMonth) {
      return true
    }
    if (this.currentYear === todayYear && this.currentMonth === todayMonth && this.selectedDay < todayDay) {
      return true
    }

    // 如果选中的日期是今天，检查任务时间是否已
    if (this.currentYear === todayYear && this.currentMonth === todayMonth && this.selectedDay === todayDay) {
      const currentHour = now.getHours()
      const currentMinute = now.getMinutes()
      const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`
      return taskTime < currentTimeStr
    }

    // 选中的日期是未来的日期，任务未过
    return false
  }

  @Builder
  ScheduleSection() {
    Column() {
      Row() {
        Text(`日程 · ${this.currentMonth}{this.selectedDay}日`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(`${this.getSelectedDateTasks().length} 任务`)
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
          .padding({
            left: 10,
            right: 10,
            top: 4,
            bottom: 4
          })
          .backgroundBlurStyle(BlurStyle.Regular)
          .backgroundColor($r('app.color.surface'))
          .opacity(0.6)
          .borderRadius(12)
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 按任务类型分组显
      if (this.getGroupedTasks().length > 0) {
        ForEach(this.getGroupedTasks(), (group: GroupedTask) => {
          this.GroupedTaskCard(group)
        })
      } else {
        Column() {
          Text('📭').fontSize(32).margin({ bottom: 8 })
          Text('当天没有计划任务')
            .fontSize(14)
            .fontColor($r('app.color.text_tertiary'))
        }
        .width('100%')
        .padding(32)
        .backgroundBlurStyle(BlurStyle.Regular)
        .backgroundColor($r('app.color.surface'))
        .opacity(0.8)
        .borderRadius(28)
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  GroupedTaskCard(group: GroupedTask) {
    Column() {
      // 一级标题：任务名称
      Row() {
        Column() {
          Text(group.icon).fontSize(18)
        }
        .width(36)
        .height(36)
        .backgroundColor(group.iconColor)
        .opacity(0.12)
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Text(group.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 12 })

        Blank()

        Text(`${group.items.length}`)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .backgroundColor($r('app.color.card_highlight'))
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          })
          .borderRadius(10)
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 二级标题：时鱼缸名列
      Column() {
        ForEach(group.items, (item: TaskSubItem, index: number) => {
          Row() {
            Text(item.time)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(item.completed ? $r('app.color.text_tertiary') : $r('app.color.primary'))
              .width(50)

            Text(item.aquariumName)
              .fontSize(14)
              .fontColor(item.completed ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
              .margin({ left: 12 })
              .layoutWeight(1)
              .decoration({ type: item.completed ? TextDecorationType.LineThrough : TextDecorationType.None })

            // 完成状
            if (item.completed) {
              // 已完- 绿色
              Column() {
                Text('').fontSize(12).fontColor(Color.White)
              }
              .width(20)
              .height(20)
              .backgroundColor($r('app.color.primary'))
              .borderRadius(10)
              .justifyContent(FlexAlign.Center)
            } else if (this.isTaskOverdue(item.time)) {
              // 未完成且已过- 红色
              Column() {
                Text('').fontSize(12).fontColor(Color.White)
              }
              .width(20)
              .height(20)
              .backgroundColor($r('app.color.error'))
              .borderRadius(10)
              .justifyContent(FlexAlign.Center)
            } else {
              // 未完成且未过- 空心圆圈
              Circle()
                .width(18)
                .height(18)
                .fill(Color.Transparent)
                .stroke($r('app.color.divider'))
                .strokeWidth(2)
            }
          }
          .width('100%')
          .padding({
            left: 12,
            right: 12,
            top: 10,
            bottom: 10
          })
          .backgroundColor(index % 2 === 0 ? Color.Transparent : $r('app.color.text_primary'))
          .opacity(index % 2 === 0 ? 1.0 : 0.02)
          .borderRadius(12)
        })
      }
      .width('100%')
      .backgroundColor(Color.Transparent)
      .opacity(0.1)
      .borderRadius(16)
      .padding(4)
    }
    .width('100%')
    .padding(16)
    .backgroundBlurStyle(BlurStyle.Regular)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(28)
    .margin({ bottom: 12 })
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
  }

  @Builder
  ByAquariumSection() {
    Column() {
      Text('按水族箱')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .padding({ left: 20 })
        .margin({ bottom: 16 })

      // 横向滚动的水族箱卡片
      Scroll() {
        Row({ space: 16 }) {
          // 水族
          this.AquariumPlanCard(
            '🐠', '主缸', '200L 草缸', '#14b8a6',
            [
              new PlanItem('🍽', '喂食', '09:00'),
              new PlanItem('💧', '换水', ''),
              new PlanItem('🧪', '水质测试', ''),
              new PlanItem('💡', '灯光', '08:00')
            ])

          // 水族
          this.AquariumPlanCard('🦐', '虾缸', '30L 造景', '#6366f1', [
            new PlanItem('🍽', '藻片投喂', '10:00'),
            new PlanItem('💧', '换水', '')
          ])

          // 水族
          this.AquariumPlanCard('🐟', '草缸', '60L 水草', '#22c55e', [
            new PlanItem('🍽', '喂食', '09:00'),
            new PlanItem('💊', '施肥', ''),
            new PlanItem('🌿', '修剪', '4')
          ])
        }
        .padding({ left: 20, right: 20 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .padding({ top: 32 })
  }

  @Builder
  AquariumPlanCard(icon: string, name: string, desc: string, color: string, plans: PlanItem[]) {
    Column() {
      // 头部：图+ 名称
      Row() {
        Column() {
          Text(icon).fontSize(24)
        }
        .width(48)
        .height(48)
        .backgroundColor(color)
        .opacity(0.12)
        .borderRadius(24)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(desc)
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 双列任务网格
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(plans, (plan: PlanItem) => {
          Row() {
            Text(plan.icon).fontSize(14)
            Column() {
              Text(plan.name)
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text(plan.time)
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 6 })
          }
          .width('48%')
          .padding(8)
          .backgroundColor($r('app.color.text_primary'))
          .opacity(0.08)
          .borderRadius(12)
          .margin({ bottom: 8 })
        })
      }
      .width('100%')
    }
    .width('75%')
    .constraintSize({ minHeight: 180 })
    .padding(20)
    .backgroundBlurStyle(BlurStyle.Regular)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(32)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
  }

  // ==================== 设置内容 ====================
  @Builder
  SettingsContent() {
    Column() {
      // 水族箱选择
      this.AquariumSelector()

      // 分类标签切换
      this.SettingsCategoryTabs()

      // 当前分类的所有提醒类型列
      this.SettingsCategoryContent()

      // 确认按钮
      this.ConfirmButton()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  SettingsCategoryTabs() {
    Row() {
      ForEach(this.settingsCategories, (category: string, index: number) => {
        Column() {
          Text(category)
            .fontSize(14)
            .fontWeight(this.settingsCategoryTab === index ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.settingsCategoryTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))

          // 下划线指示器
          Row()
            .width(this.settingsCategoryTab === index ? 24 : 0)
            .height(3)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(2)
            .margin({ top: 6 })
            .animation({ duration: 200, curve: Curve.EaseOut })
        }
        .layoutWeight(1)
        .padding({ top: 12, bottom: 8 })
        .onClick(() => {
          animateTo({
            duration: 200,
            curve: Curve.EaseOut
          }, () => {
            this.settingsCategoryTab = index
          })
        })
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
    .margin({ top: 8 })
  }

  // 获取当前分类的所有提醒类
  getReminderTypesByCategory(category: string): ReminderType[] {
    return this.reminderTypes.filter((t: ReminderType) => t.category === category)
  }

  // 获取或创建该类型的用户提醒配
  getOrCreateReminderForType(type: ReminderType): UserReminder {
    // 先查找是否已有该类型的提醒配
    const existing = this.pendingReminders.find((r: UserReminder) =>
    r.typeId === type.id && r.aquariumId === this.selectedAquariumId
    )
    if (existing) {
      return existing
    }
    // 如果没有，创建一个默认禁用的配置
    const newId = this.getNextPendingReminderId()
    let defaultTimes: string[] = ['08:00']
    if (type.id === 'feeding') {
      defaultTimes = ['08:00', '18:00']
    } else if (type.id === 'light') {
      defaultTimes = ['07:00', '21:00']
    }
    const newReminder = new UserReminder(
      newId, type.id, type.icon, type.name, false,
      this.selectedAquariumId, type.defaultFrequency, defaultTimes, type.iconColor
    )
    this.pendingReminders = [...this.pendingReminders, newReminder]
    return newReminder
  }

  @Builder
  SettingsCategoryContent() {
    Column() {
      // 显示当前分类的所有提醒类
      ForEach(this.getReminderTypesByCategory(this.settingsCategories[this.settingsCategoryTab]),
        (type: ReminderType, index: number) => {
          this.ReminderTypeItem(type, index)
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12 })
  }

  @Builder
  ReminderTypeItem(type: ReminderType, index: number) {
    Column() {
      Row() {
        // 图标
        Row() {
          Text(type.icon).fontSize(18)
        }
        .width(36)
        .height(36)
        .backgroundColor(type.iconColor + '20')
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        // 名称和详
        Column() {
          Text(type.name)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isReminderEnabled(type.id) ? $r('app.color.text_primary') : $r('app.color.text_secondary'))

          if (this.isReminderEnabled(type.id)) {
            Row({ space: 8 }) {
              // 频率标签
              Text(this.getReminderFrequency(type.id))
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .padding({
                  left: 6,
                  right: 6,
                  top: 2,
                  bottom: 2
                })
                .backgroundColor($r('app.color.surface'))
                .borderRadius(4)
                .onClick(() => {
                  const reminder = this.findReminderByTypeId(type.id)
                  if (reminder) {
                    this.showFrequencyPickerDialog(reminder.id)
                  }
                })

              // 时间标签
              Text(this.getReminderTimes(type.id))
                .fontSize(11)
                .fontColor($r('app.color.primary'))
                .padding({
                  left: 6,
                  right: 6,
                  top: 2,
                  bottom: 2
                })
                .backgroundColor('#36e27b15')
                .borderRadius(4)
                .onClick(() => {
                  const reminder = this.findReminderByTypeId(type.id)
                  if (reminder) {
                    this.showTimePickerDialog(reminder.id, 0)
                  }
                })
            }
            .margin({ top: 4 })
          } else {
            Text(type.description)
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        // 开
        Toggle({ type: ToggleType.Switch, isOn: this.isReminderEnabled(type.id) })
          .selectedColor($r('app.color.primary'))
          .width(44)
          .height(24)
          .onChange((isOn: boolean): void => {
            this.toggleReminderByTypeId(type.id, type, isOn)
          })
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  // 检查某类型提醒是否启用
  isReminderEnabled(typeId: string): boolean {
    const reminder = this.pendingReminders.find((r: UserReminder) =>
    r.typeId === typeId && r.aquariumId === this.selectedAquariumId
    )
    return reminder !== undefined && reminder.enabled
  }

  // 获取某类型提醒的频率
  getReminderFrequency(typeId: string): string {
    const reminder = this.findReminderByTypeId(typeId)
    return reminder ? reminder.frequency : '每天'
  }

  // 获取某类型提醒的时间
  getReminderTimes(typeId: string): string {
    const reminder = this.findReminderByTypeId(typeId)
    return reminder ? reminder.times.join(', ') : '08:00'
  }

  // 根据类型ID查找提醒
  findReminderByTypeId(typeId: string): UserReminder | undefined {
    return this.pendingReminders.find((r: UserReminder) =>
    r.typeId === typeId && r.aquariumId === this.selectedAquariumId
    )
  }

  // 切换某类型提醒的启用状
  toggleReminderByTypeId(typeId: string, type: ReminderType, isOn: boolean): void {
    let reminder = this.findReminderByTypeId(typeId)
    if (!reminder) {
      // 创建新的提醒配置
      const newId = this.getNextPendingReminderId()
      let defaultTimes: string[] = ['08:00']
      if (typeId === 'feeding') {
        defaultTimes = ['08:00', '18:00']
      } else if (typeId === 'light') {
        defaultTimes = ['07:00', '21:00']
      }
      reminder = new UserReminder(
        newId, type.id, type.icon, type.name, isOn,
        this.selectedAquariumId, type.defaultFrequency, defaultTimes, type.iconColor
      )
      this.pendingReminders = [...this.pendingReminders, reminder]
    } else {
      reminder.enabled = isOn
      this.pendingReminders = [...this.pendingReminders]
    }
    this.hasUnsavedChanges = true
  }

  @Builder
  AddReminderButton() {
    Row() {
      Text('+')
        .fontSize(20)
        .fontColor($r('app.color.primary'))
        .margin({ right: 8 })
      Text('添加提醒')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.Transparent)
    .borderRadius(28)
    .borderWidth(1)
    .borderColor('#36e27b30')
    .borderStyle(BorderStyle.Dashed)
    .margin({ left: 20, right: 20, top: 8 })
    .onClick(() => {
      this.addedTypeIds = []
      this.showAddReminderSheet = true
    })
    .bindSheet($$this.showAddReminderSheet, this.AddReminderSheetContent(), {
      height: SheetSize.MEDIUM,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: `添加${this.settingsCategories[this.settingsCategoryTab]}提醒` },
      onDisappear: (): void => {
        this.addedTypeIds = []
      }
    })
  }

  @Builder
  AddReminderSheetContent() {
    Column() {
      if (this.getUnenabledReminderTypes().length > 0) {
        Scroll() {
          Column() {
            ForEach(this.getUnenabledReminderTypes(), (type: ReminderType) => {
              this.UnenabledReminderItem(type)
            })
          }
          .width('100%')
          .padding(20)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      } else {
        Column() {
          Text('✅').fontSize(40).margin({ bottom: 16 })
          Text('所有提醒类型都已添加')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ConfirmButton() {
    Column() {
      Row() {
        Text('')
          .fontSize(20)
          .fontColor(Color.White)
          .margin({ right: 8 })
        Text('确认设置')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(28)
      .shadow({ radius: 20, color: '#0EA5E940', offsetY: 10 })
    }
    .width('100%')
    .padding({
      left: 20,
      right: 20,
      top: 24,
      bottom: 40
    })
    .onClick(async () => {
      // 保存临时状态到 store（等待保存完成）
      await this.saveAllPendingChanges()
      // 切换到今日标签页
      this.currentTab = 0
    })
  }

  // 保存所有临时更改到 store
  async saveAllPendingChanges(): Promise<void> {
    console.info(`[ReminderPage] saveAllPendingChanges: ${this.pendingReminders.length} reminders, selectedAquariumId=${this.selectedAquariumId}`)
    for (let i = 0; i < this.pendingReminders.length; i++) {
      const pending = this.pendingReminders[i]
      console.info(`[ReminderPage] Processing reminder: id=${pending.id}, name=${pending.name}, enabled=${pending.enabled}, times=${JSON.stringify(pending.times)}, aquariumIds=${JSON.stringify(pending.aquariumIds)}, frequency=${pending.frequency}`)
      // 如果是新添加的提醒（ID >= 1000），需要添加到 store
      if (pending.id >= 1000) {
        pending.id = 0 // 重置ID，让 store 分配新ID
        await reminderStore.addUserReminder(pending)
        console.info(`[ReminderPage] Added new reminder: ${pending.name}`)
      } else {
        await reminderStore.updateUserReminder(pending.id, pending)
        console.info(`[ReminderPage] Updated reminder: ${pending.name}`)
      }
    }
    this.hasUnsavedChanges = false
    // 同步到系统提
    reminderStore.syncAllRemindersToSystem()
    // 重新加载数据
    this.loadData()
    console.info(`[ReminderPage] After loadData: enabledReminders=${this.enabledReminders.length}, allReminders=${this.allReminders.length}`)
  }

  // 切换临时提醒的启用状
  togglePendingReminderEnabled(id: number): void {
    const reminder = this.pendingReminders.find((r: UserReminder): boolean => r.id === id)
    if (reminder) {
      reminder.enabled = !reminder.enabled
      this.hasUnsavedChanges = true
      // 触发UI更新
      this.pendingReminders = [...this.pendingReminders]
    }
  }

  // 添加新提醒到临时状- V2 版本
  addPendingReminder(typeId: string): void {
    const type = reminderStore.getReminderTypeById(typeId)
    if (!type) {
      console.info(`[ReminderPage] addPendingReminder: type not found for ${typeId}`)
      return
    }

    console.info(`[ReminderPage] addPendingReminder: typeId=${typeId}, selectedAquariumId=${this.selectedAquariumId}`)

    // V2: 检查是否已存在该类型的提醒（针对当前水族箱
    const existing = this.pendingReminders.find((r: UserReminder): boolean =>
    r.typeId === typeId && r.aquariumId === this.selectedAquariumId
    )
    if (existing) {
      existing.enabled = true
      this.hasUnsavedChanges = true
      this.pendingReminders = [...this.pendingReminders]
      console.info(`[ReminderPage] addPendingReminder: enabled existing reminder ${existing.name}`)
      return
    }

    // 创建新的临时提醒，设置默认时间
    const newId = this.getNextPendingReminderId()
    // V2: 使用单个 aquariumId
    const aquariumId = this.selectedAquariumId > 0 ? this.selectedAquariumId : 0
    // 根据提醒类型设置默认时间
    let defaultTimes: string[] = ['08:00']
    if (typeId === 'feeding') {
      defaultTimes = ['08:00', '18:00'] // 喂食默认早晚两次
    } else if (typeId === 'light') {
      defaultTimes = ['07:00', '21:00'] // 灯光默认早开晚关
    } else if (typeId === 'water_change' || typeId === 'clean_glass' || typeId === 'trim_plants') {
      defaultTimes = ['10:00'] // 维护类默认上午
    }
    const newReminder = new UserReminder(
      newId, typeId, type.icon, type.name, true, aquariumId,
      type.defaultFrequency, defaultTimes, type.iconColor
    )
    this.pendingReminders = [...this.pendingReminders, newReminder]
    this.hasUnsavedChanges = true
    console.info(`[ReminderPage] addPendingReminder: created new reminder id=${newId}, name=${type.name}, aquariumId=${aquariumId}, times=${JSON.stringify(defaultTimes)}`)
  }

  // 获取下一个临时提醒ID
  getNextPendingReminderId(): number {
    let maxId = 0
    for (let i = 0; i < this.pendingReminders.length; i++) {
      if (this.pendingReminders[i].id > maxId) {
        maxId = this.pendingReminders[i].id
      }
    }
    return maxId + 1000 // 使用大数避免与已有ID冲突
  }

  getEditingReminderFrequency(): string {
    const reminder = this.pendingReminders.find((r: UserReminder): boolean => r.id === this.editingReminderId)
    return reminder ? reminder.frequency : ''
  }

  updateReminderFrequency(frequency: string): void {
    const reminder = this.pendingReminders.find((r: UserReminder): boolean => r.id === this.editingReminderId)
    if (reminder) {
      reminder.frequency = frequency
      // 同步更新 frequencyRule（关键！否则计划页面会显示错误的频率）
      reminder.frequencyRule = FrequencyRule.fromLegacyString(frequency, reminder.frequencyRule.startDate)
      this.hasUnsavedChanges = true
      // 触发UI更新
      this.pendingReminders = [...this.pendingReminders]
    }
  }

  // 显示频率选择器 - 使用 TextPickerDialog
  showFrequencyPickerDialog(reminderId: number): void {
    this.editingReminderId = reminderId
    const currentFreq = this.getEditingReminderFrequency()
    const selectedIdx = this.frequencyOptions.indexOf(currentFreq)

    TextPickerDialog.show({
      range: this.frequencyOptions,
      selected: selectedIdx >= 0 ? selectedIdx : 0,
      canLoop: false,
      disappearTextStyle: { color: $r('app.color.text_secondary'), font: { size: 14 } },
      textStyle: { color: $r('app.color.text_secondary'), font: { size: 16 } },
      selectedTextStyle: { color: $r('app.color.primary'), font: { size: 18, weight: FontWeight.Bold } },
      onAccept: (value: TextPickerResult): void => {
        if (value.index !== undefined) {
          const idx = value.index as number
          this.updateReminderFrequency(this.frequencyOptions[idx])
        }
      }
    })
  }

  // 显示时间选择器 - 使用 TimePickerDialog
  showTimePickerDialog(reminderId: number, timeIndex: number): void {
    this.editingReminderId = reminderId
    this.editingTimeIndex = timeIndex
    const reminder = this.allReminders.find((r: UserReminder): boolean => r.id === reminderId)
    let hour = 9
    let minute = 0
    if (reminder && reminder.times.length > timeIndex) {
      const timeParts = reminder.times[timeIndex].split(':')
      hour = parseInt(timeParts[0]) || 9
      minute = parseInt(timeParts[1]) || 0
    }

    TimePickerDialog.show({
      selected: new Date(2024, 0, 1, hour, minute),
      useMilitaryTime: true,
      disappearTextStyle: { color: $r('app.color.text_secondary'), font: { size: 14 } },
      textStyle: { color: $r('app.color.text_secondary'), font: { size: 16 } },
      selectedTextStyle: { color: $r('app.color.primary'), font: { size: 18, weight: FontWeight.Bold } },
      onAccept: (value: TimePickerResult): void => {
        if (value.hour !== undefined && value.minute !== undefined) {
          const newTime = `${value.hour.toString().padStart(2, '0')}:${value.minute.toString().padStart(2, '0')}`
          this.updateReminderTime(newTime)
        }
      }
    })
  }

  // 启动自动刷新
  private startAutoRefresh(): void {
    // 每秒更新当前时间（用于实时倒计时显示）
    this.refreshTimerId = setInterval(() => {
      const oldTime = this.currentTime
      this.currentTime = new Date()
      // 检查是否跨分钟，如果是则刷新任务列
      if (oldTime.getMinutes() !== this.currentTime.getMinutes()) {
        this.refreshTaskLists()
      }
    }, 1000)
  }

  // 刷新任务列表（检查任务状态变化）
  private refreshTaskLists(): void {
    this.upcomingTempTasks = reminderStore.getUpcomingTempTasks()
    this.tempTasks = reminderStore.getTodayLaterTempTasks()
    this.overdueTempTasks = reminderStore.getOverdueTempTasks()
    this.overdueTasks = reminderStore.getOverdueTasks()
    this.upcomingTasks = reminderStore.getUpcomingTasks()
    this.todayTasks = reminderStore.getTodayTasks()
    this.completedTasks = reminderStore.getTodayCompletedTasks()
  }

  // 停止自动刷新
  private stopAutoRefresh(): void {
    if (this.refreshTimerId !== -1) {
      clearInterval(this.refreshTimerId)
      this.refreshTimerId = -1
    }
  }

  updateReminderTime(newTime: string): void {
    const reminder = this.pendingReminders.find((r: UserReminder): boolean => r.id === this.editingReminderId)
    if (reminder) {
      if (this.editingTimeIndex >= 0 && this.editingTimeIndex < reminder.times.length) {
        reminder.times[this.editingTimeIndex] = newTime
      } else {
        reminder.times.push(newTime)
      }
      this.hasUnsavedChanges = true
      // 触发UI更新
      this.pendingReminders = [...this.pendingReminders]
    }
  }

  // V2: 使用 aquariumId 替代 aquariumIds
  getUnenabledReminderTypes(): ReminderType[] {
    return this.reminderTypes.filter((type: ReminderType) => {
      // 检查当前选中的鱼缸是否已经配置了该类型的提醒
      const existingForAquarium = this.pendingReminders.find((r: UserReminder): boolean =>
      r.typeId === type.id && r.aquariumId === this.selectedAquariumId && r.enabled
      )
      return existingForAquarium === undefined
    })
  }

  // 记录刚添加的提醒类型ID，用于显示✓动画
  // 记录已添加的提醒类型ID集合

  isTypeAdded(typeId: string): boolean {
    return this.addedTypeIds.indexOf(typeId) !== -1
  }

  @Builder
  UnenabledReminderItem(type: ReminderType) {
    Row() {
      Column() {
        Text(type.icon).fontSize(20)
      }
      .width(48)
      .height(48)
      .backgroundColor(type.iconColor + '20')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(type.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isTypeAdded(type.id) ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
        Text(this.isTypeAdded(type.id) ? '已成功添加' : type.description)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      // 右侧图标：添加后显示✓，否则显示+
      if (this.isTypeAdded(type.id)) {
        Column() {
          Text('✓')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width(24)
        .height(24)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
      } else {
        Column() {
          Text('+')
            .fontSize(18)
            .fontColor($r('app.color.primary'))
        }
        .width(32)
        .height(32)
        .backgroundColor('#36e27b15')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.isTypeAdded(type.id) ? '#36e27b08' : Color.Transparent)
    .borderRadius(24)
    .margin({ bottom: 8 })
    .onClick((): void => {
      if (!this.isTypeAdded(type.id)) {
        // 添加到已添加列表
        this.addedTypeIds = [...this.addedTypeIds, type.id]
        // 添加到临时状态而不是直接保存
        this.addPendingReminder(type.id)
      }
    })
    .animation({ duration: 200, curve: Curve.EaseOut })
  }

  @Builder
  AquariumSelector() {
    Column() {
      Text('选择水族箱')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 12 })

      if (this.aquariums.length > 0) {
        Select(this.aquariumSelectOptions)
          .selected(this.selectedAquariumIndex)
          .value(this.getSelectedAquariumName())
          .font({ size: 16, weight: FontWeight.Medium })
          .fontColor($r('app.color.text_primary'))
          .selectedOptionFont({ size: 16, weight: FontWeight.Bold })
          .selectedOptionFontColor($r('app.color.primary'))
          .optionFont({ size: 14 })
          .optionFontColor($r('app.color.text_primary'))
          .width('100%')
          .height(64)
          .backgroundBlurStyle(BlurStyle.Regular)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(20)
          .borderWidth(1)
          .borderColor($r('app.color.divider'))
          .onSelect((index: number): void => {
            this.selectedAquariumIndex = index
            if (index < this.aquariums.length) {
              this.selectedAquariumId = this.aquariums[index].id
            }
          })
      } else {
        Row() {
          Text('📭').fontSize(20)
          Text('暂无水族箱，请先添加')
            .fontSize(14)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ left: 12 })
        }
        .width('100%')
        .padding(20)
        .backgroundBlurStyle(BlurStyle.Regular)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(20)
        .borderWidth(1)
        .borderColor($r('app.color.divider'))
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24 })
  }

  getSelectedAquariumName(): string {
    if (this.aquariums.length === 0) {
      return '暂无水族箱'
    }
    const aquarium = this.aquariums.find((a: AquariumData) => a.id === this.selectedAquariumId)
    if (aquarium) {
      return aquarium.name
    }
    // 如果没找到，返回第一个
    return this.aquariums[0].name
  }
}
