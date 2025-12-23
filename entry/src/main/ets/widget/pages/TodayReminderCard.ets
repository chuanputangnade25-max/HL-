// 2×2 今日提醒卡片
let storageReminder = new LocalStorage()

@Entry(storageReminder)
@Component
struct TodayReminderCard {
  // 绑定卡片数据
  @LocalStorageProp('totalCount') totalCount: number = 0
  @LocalStorageProp('completedCount') completedCount: number = 0
  @LocalStorageProp('nextTaskIcon') nextTaskIcon: string = '🐟'
  @LocalStorageProp('nextTaskName') nextTaskName: string = '暂无任务'
  @LocalStorageProp('nextTaskTime') nextTaskTime: string = '--:--'

  build() {
    Column() {
      // 顶部：标题和进度
      Row() {
        Text('今日提醒')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)

        Blank()

        // 进度标签
        Text(`${this.completedCount}/${this.totalCount}`)
          .fontSize(12)
          .fontColor('#36e27b')
          .backgroundColor('#36e27b33')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(8)
      }
      .width('100%')

      // 中间：下一个任务
      Row() {
        // 任务图标
        Text(this.nextTaskIcon)
          .fontSize(24)
          .width(44)
          .height(44)
          .backgroundColor('#36e27b33')
          .borderRadius(22)
          .textAlign(TextAlign.Center)

        Column() {
          Text(this.nextTaskName)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.nextTaskTime)
            .fontSize(12)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ top: 12 })

      Blank()

      // 底部：进度条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .backgroundColor('#36e27b33')
          .borderRadius(3)

        Row()
          .width(this.totalCount > 0 ? `${Math.min(100, Math.round((this.completedCount / this.totalCount) * 100))}%` : '2%')
          .height(6)
          .backgroundColor('#36e27b')
          .borderRadius(3)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(14)
    .backgroundColor('#1C2E24')
    .borderRadius(24)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { targetPage: 'ReminderPage' }
      })
    })
  }
}
