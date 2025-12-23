// 2×4 鱼缸状态卡片
let storageAquarium = new LocalStorage()

@Entry(storageAquarium)
@Component
struct AquariumStatusCard {
  @LocalStorageProp('aquariumId') aquariumId: number = 0
  @LocalStorageProp('aquariumName') aquariumName: string = '我的鱼缸'
  @LocalStorageProp('fishCount') fishCount: number = 0
  @LocalStorageProp('temperature') temperature: string = '--'
  @LocalStorageProp('lastFeedTime') lastFeedTime: string = '--:--'
  @LocalStorageProp('stabilityScore') stabilityScore: number = 0
  @LocalStorageProp('taskCount') taskCount: number = 0
  @LocalStorageProp('completedCount') completedCount: number = 0
  @LocalStorageProp('totalAquariums') totalAquariums: number = 1

  build() {
    Column() {
      // 顶部：鱼缸名称 + 切换按钮
      Row() {
        Column() {
          Row() {
            Text(this.aquariumName)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)

            // 切换按钮（仅当有多个鱼缸时显示）
            if (this.totalAquariums > 1) {
              Row() {
                Text('⟳')
                  .fontSize(14)
                  .fontColor('#36e27b')
              }
              .width(28)
              .height(28)
              .backgroundColor('#36e27b33')
              .borderRadius(14)
              .justifyContent(FlexAlign.Center)
              .margin({ left: 8 })
              .onClick(() => {
                postCardAction(this, {
                  action: 'message',
                  params: { action: 'switchAquarium' }
                })
              })
            }
          }
          .width('100%')

          Text(`🐠 ${this.fishCount} 条鱼`)
            .fontSize(12)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 稳定性评分
        Column() {
          Text(`${this.stabilityScore}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#36e27b')
          Text('稳定分')
            .fontSize(10)
            .fontColor('#9eb7a8')
        }
        .width(56)
        .height(56)
        .backgroundColor('#36e27b33')
        .borderRadius(28)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')

      // 分隔线
      Row()
        .width('100%')
        .height(1)
        .backgroundColor('#36e27b33')
        .margin({ top: 10, bottom: 10 })

      // 状态指标
      Row() {
        // 水温
        Column() {
          Text('🌡️')
            .fontSize(18)
          Text('水温')
            .fontSize(10)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
          Text(`${this.temperature}°C`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .layoutWeight(1)

        // 喂食
        Column() {
          Text('🍽️')
            .fontSize(18)
          Text('上次喂食')
            .fontSize(10)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
          Text(this.lastFeedTime)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .layoutWeight(1)

        // 任务
        Column() {
          Text('📋')
            .fontSize(18)
          Text('今日任务')
            .fontSize(10)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
          Text(`${this.completedCount}/${this.taskCount}`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .layoutWeight(1)
      }
      .width('100%')

      Blank()

      // 进度条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .backgroundColor('#36e27b33')
          .borderRadius(3)
        Row()
          .width(this.taskCount > 0 ? `${Math.min(100, Math.round((this.completedCount / this.taskCount) * 100))}%` : '0%')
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
        params: { targetPage: 'HomePage' }
      })
    })
  }
}
