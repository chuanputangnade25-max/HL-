// 2×4 鱼缸状态卡片
let storageAquarium = new LocalStorage()

@Entry(storageAquarium)
@Component
struct AquariumStatusCard {
  @LocalStorageProp('aquariumId') aquariumId: number = 0
  @LocalStorageProp('aquariumName') aquariumName: string = '我的鱼缸'
  @LocalStorageProp('aquariumType') aquariumType: string = '淡水缸'
  @LocalStorageProp('volume') volume: string = '120L'
  @LocalStorageProp('fishCount') fishCount: number = 0
  @LocalStorageProp('temperature') temperature: string = '--'
  @LocalStorageProp('status') status: string = '良好'
  @LocalStorageProp('totalAquariums') totalAquariums: number = 1

  build() {
    Stack() {
      // 背景图片层
      Image($r('app.media.OIP'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .borderRadius(24)

      // 半透明遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000066')
        .borderRadius(24)

      // 内容层
      Column() {
        // 顶部区域
        Row() {
          // 左侧：鱼缸名称
          Column() {
            Text(this.aquariumName)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(this.aquariumType)
              .fontSize(12)
              .fontColor('#ffffffcc')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          // 右侧：状态标签 + 切换按钮
          Column() {
            // 状态标签
            Row() {
              Circle()
                .width(8)
                .height(8)
                .fill(this.getStatusColor())
              Text(this.status)
                .fontSize(12)
                .fontColor(Color.White)
                .margin({ left: 6 })
            }
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor('#00000066')
            .borderRadius(16)

            // 切换按钮
            if (this.totalAquariums > 1) {
              Row() {
                Text('⟳')
                  .fontSize(12)
                  .fontColor(Color.White)
              }
              .width(24)
              .height(24)
              .backgroundColor('#00000066')
              .borderRadius(12)
              .justifyContent(FlexAlign.Center)
              .margin({ top: 8 })
              .onClick(() => {
                postCardAction(this, {
                  action: 'message',
                  params: { action: 'switchAquarium' }
                })
              })
            }
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')

        Blank()

        // 底部数据栏 - 胶囊形白色20%透明背景
        Row() {
          // 容量
          Column() {
            Text('容量')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(this.volume)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 2 })
          }
          .layoutWeight(1)

          // 分隔线
          Column()
            .width(1)
            .height(32)
            .backgroundColor(Color.White)

          // 鱼数
          Column() {
            Text('鱼数')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(`${this.fishCount}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 2 })
          }
          .layoutWeight(1)

          // 分隔线
          Column()
            .width(1)
            .height(32)
            .backgroundColor(Color.White)

          // 水温
          Column() {
            Text('水温')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(`${this.temperature}°C`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.getTempColor())
              .margin({ top: 2 })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('#00000050')
        .borderRadius(24)
        .border({ width: 1, color: '#ffffff60' })
        .backdropBlur(10)
      }
      .width('100%')
      .height('100%')
      .padding(14)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .height('100%')
    .borderRadius(24)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { targetPage: 'HomePage' }
      })
    })
  }

  getStatusColor(): ResourceColor {
    if (this.status === '优秀' || this.status === '良好') {
      return '#36e27b'
    } else if (this.status === '一般') {
      return '#eab308'
    } else {
      return '#ef4444'
    }
  }

  getTempColor(): ResourceColor {
    const temp = parseFloat(this.temperature)
    if (isNaN(temp)) return Color.White
    if (temp >= 24 && temp <= 28) return '#36e27b'
    if (temp < 20 || temp > 32) return '#ef4444'
    return '#eab308'
  }
}
