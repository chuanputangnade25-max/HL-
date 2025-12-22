// 历史日志页面
import { router } from '@kit.ArkUI'
import { ActivityLog, activityLogStore } from '../../model/ActivityLogModel'
import { aquariumStore } from '../../model/AquariumModel'

// 按日期分组的日志
class DateGroup {
  date: string = ''
  logs: ActivityLog[] = []

  constructor(date: string, logs: ActivityLog[]) {
    this.date = date
    this.logs = logs
  }
}

@Entry
@Component
struct HistoryLogPage {
  @State selectedFilter: number = 0
  @State allLogs: ActivityLog[] = []
  @State filteredLogs: ActivityLog[] = []
  @State dateGroups: DateGroup[] = []
  private filterOptions: string[] = ['全部', '换水', '喂食', '水质测试', '鱼只变动']

  aboutToAppear() {
    this.loadLogs()
  }

  // 加载所有日志
  private loadLogs(): void {
    // 获取所有鱼缸的日志
    const aquariums = aquariumStore.getAquariums()
    let logs: ActivityLog[] = []
    for (let i = 0; i < aquariums.length; i++) {
      const aquariumLogs = activityLogStore.getLogsByAquarium(aquariums[i].id, 100)
      logs = logs.concat(aquariumLogs)
    }
    // 按时间排序
    logs.sort((a: ActivityLog, b: ActivityLog) => b.timestamp - a.timestamp)
    this.allLogs = logs
    this.applyFilter()
  }

  // 应用筛选
  private applyFilter(): void {
    if (this.selectedFilter === 0) {
      this.filteredLogs = this.allLogs
    } else if (this.selectedFilter === 1) {
      this.filteredLogs = this.allLogs.filter((log: ActivityLog) => log.type === 'water_change')
    } else if (this.selectedFilter === 2) {
      this.filteredLogs = this.allLogs.filter((log: ActivityLog) => log.type === 'feeding')
    } else if (this.selectedFilter === 3) {
      this.filteredLogs = this.allLogs.filter((log: ActivityLog) => log.type === 'water_test')
    } else if (this.selectedFilter === 4) {
      this.filteredLogs = this.allLogs.filter((log: ActivityLog) =>
        log.type === 'add_fish' || log.type === 'remove_fish'
      )
    }
    this.groupByDate()
  }


  // 按日期分组
  private groupByDate(): void {
    const groups: Map<string, ActivityLog[]> = new Map()
    const now = new Date()
    const today = this.formatDateKey(now)
    const yesterday = this.formatDateKey(new Date(now.getTime() - 24 * 60 * 60 * 1000))

    for (let i = 0; i < this.filteredLogs.length; i++) {
      const log = this.filteredLogs[i]
      const dateKey = this.formatDateKey(new Date(log.timestamp))
      let displayDate = dateKey

      if (dateKey === today) {
        displayDate = '今天'
      } else if (dateKey === yesterday) {
        displayDate = '昨天'
      }

      if (!groups.has(displayDate)) {
        groups.set(displayDate, [])
      }
      const logsArray = groups.get(displayDate)
      if (logsArray) {
        logsArray.push(log)
      }
    }

    // 转换为数组
    const result: DateGroup[] = []
    groups.forEach((logs: ActivityLog[], date: string) => {
      result.push(new DateGroup(date, logs))
    })
    this.dateGroups = result
  }

  // 格式化日期键
  private formatDateKey(date: Date): string {
    const month = date.getMonth() + 1
    const day = date.getDate()
    return `${month}月${day}日`
  }

  // 格式化时间
  private formatTime(timestamp: number): string {
    const date = new Date(timestamp)
    const hours = date.getHours().toString().padStart(2, '0')
    const minutes = date.getMinutes().toString().padStart(2, '0')
    return `${hours}:${minutes}`
  }

  // 获取鱼缸名称
  private getAquariumName(aquariumId: number): string {
    const aquarium = aquariumStore.getAquariumById(aquariumId)
    return aquarium ? aquarium.name : '未知鱼缸'
  }

  build() {
    Column() {
      this.HeaderSection()
      this.FilterSection()
      Scroll() {
        Column() {
          if (this.dateGroups.length === 0) {
            this.EmptySection()
          } else {
            ForEach(this.dateGroups, (group: DateGroup) => {
              this.DateGroupSection(group)
            })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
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

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('‹')
          .fontSize(24)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('历史日志')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 8, right: 8, top: 48, bottom: 8 })
  }

  @Builder
  FilterSection() {
    Scroll() {
      Row() {
        ForEach(this.filterOptions, (item: string, index: number) => {
          Text(item)
            .fontSize(14)
            .fontWeight(this.selectedFilter === index ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.selectedFilter === index ? $r('app.color.background') : $r('app.color.text_secondary'))
            .backgroundColor(this.selectedFilter === index ? $r('app.color.primary') : $r('app.color.surface'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .borderRadius(20)
            .margin({ right: 8 })
            .onClick(() => {
              this.selectedFilter = index
              this.applyFilter()
            })
        })
      }
      .padding({ left: 16, right: 16 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .height(52)
    .margin({ top: 8 })
  }

  @Builder
  EmptySection() {
    Column() {
      Text('📝')
        .fontSize(48)
        .margin({ bottom: 12 })
      Text('暂无日志记录')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
      Text('养护记录会在这里显示')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .width('100%')
    .padding({ top: 80 })
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  DateGroupSection(group: DateGroup) {
    Column() {
      Text(group.date)
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        ForEach(group.logs, (log: ActivityLog, index: number) => {
          this.LogItemBuilder(log)
          if (index < group.logs.length - 1) {
            Divider().color($r('app.color.divider'))
          }
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ top: 16 })
    .alignItems(HorizontalAlign.Start)
  }


  @Builder
  LogItemBuilder(log: ActivityLog) {
    Row() {
      Column() {
        Text(log.icon || '📝').fontSize(18)
      }
      .width(40)
      .height(40)
      .backgroundColor((log.iconBgColor || '#36e27b') + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .margin({ top: 4 })

      Column() {
        Row() {
          Text(log.title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(this.formatTime(log.timestamp))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Text(this.getAquariumName(log.aquariumId))
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)
          .margin({ top: 2 })

        if (log.description && log.description.length > 0) {
          Text(log.description)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }

        // 水质测试显示标签
        if (log.type === 'water_test' && (log.temperature > 0 || log.ph > 0)) {
          Row() {
            if (log.temperature > 0) {
              Text(`温度: ${log.temperature}°C`)
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.primary'))
                .backgroundColor('#36e27b20')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(4)
                .margin({ right: 8 })
            }
            if (log.ph > 0) {
              Text(`pH: ${log.ph}`)
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.primary'))
                .backgroundColor('#36e27b20')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(4)
                .margin({ right: 8 })
            }
          }
          .margin({ top: 8 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })
    }
    .width('100%')
    .padding(16)
    .alignItems(VerticalAlign.Top)
  }
}
