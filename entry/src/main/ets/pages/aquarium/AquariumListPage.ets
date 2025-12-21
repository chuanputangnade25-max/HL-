// 鱼缸列表页面
import { router } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'

@Entry
@Component
struct AquariumListPage {
  @State aquariums: AquariumData[] = []
  @State totalFish: number = 0
  @State totalVolume: number = 0

  aboutToAppear() {
    this.loadData()
  }

  loadData() {
    this.aquariums = aquariumStore.getAquariums()
    this.totalFish = aquariumStore.getTotalFishCount()
    this.totalVolume = aquariumStore.getTotalVolume()
  }

  build() {
    Column() {
      this.HeaderSection()
      this.StatsSection()
      Scroll() {
        Column() {
          this.AquariumListSection()
        }
        .width('100%')
        .padding({ bottom: 100 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      this.AddButton()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('我的鱼缸')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row() {
        Text('➕')
          .fontSize(20)
          .fontColor($r('app.color.primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' })
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  StatsSection() {
    Row() {
      this.StatItem(this.aquariums.length.toString(), '鱼缸总数')
      Divider().vertical(true).height(40).color($r('app.color.divider'))
      this.StatItem(this.totalFish.toString(), '鱼只总数')
      Divider().vertical(true).height(40).color($r('app.color.divider'))
      this.StatItem(`${this.totalVolume}L`, '总容量')
    }
    .width('100%')
    .padding(20)
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .justifyContent(FlexAlign.SpaceAround)
  }

  @Builder
  StatItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
  }

  @Builder
  AquariumListSection() {
    Column() {
      Text('全部鱼缸')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      ForEach(this.aquariums, (item: AquariumData) => {
        this.AquariumCard(item)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  AquariumCard(data: AquariumData) {
    Row() {
      // 左侧图片区域
      Stack() {
        Column()
          .width(80)
          .height(80)
          .backgroundColor($r('app.color.card_highlight'))
          .borderRadius(16)
        Text(data.type)
          .fontSize(10)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor('#00000060')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
          .position({ x: 4, y: 60 })
      }

      // 中间信息区域
      Column() {
        Row() {
          Text(data.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(data.status)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .backgroundColor(data.statusColor)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(8)
            .margin({ left: 8 })
        }

        Row() {
          this.InfoTag('📦', data.volume)
          this.InfoTag('🐟', `${data.fishCount}只`)
          this.InfoTag('🌡️', data.temperature)
        }
        .margin({ top: 8 })

        Row() {
          Text('上次维护: 3天前')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      // 右侧箭头
      Text('›')
        .fontSize(24)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(20)
    .margin({ bottom: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/aquarium/AquariumReportPage' })
    })
  }

  @Builder
  InfoTag(icon: string, text: string) {
    Row() {
      Text(icon).fontSize(12)
      Text(text)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ left: 4 })
    }
    .padding({ right: 12 })
  }

  @Builder
  AddButton() {
    Column() {
      Button() {
        Row() {
          Text('➕').fontSize(20).fontColor($r('app.color.background'))
          Text('添加新鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(56)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(16)
      .onClick(() => {
        router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' }).then(() => {
          // 返回时刷新数据
        })
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32 })
    .position({ x: 0, y: '100%' })
    .translate({ y: -100 })
  }

  onPageShow() {
    this.loadData()
  }
}
