// 历史日志页面
import { router } from '@kit.ArkUI'

class LogItem {
  icon: string = ''
  title: string = ''
  tank: string = ''
  desc: string = ''
  time: string = ''
  iconBgColor: string = ''
  tags: string[] = []

  constructor(icon: string, title: string, tank: string, desc: string, time: string, iconBgColor: string, tags?: string[]) {
    this.icon = icon
    this.title = title
    this.tank = tank
    this.desc = desc
    this.time = time
    this.iconBgColor = iconBgColor
    this.tags = tags || []
  }
}

@Entry
@Component
struct HistoryLogPage {
  @State selectedFilter: number = 0
  private filterOptions: string[] = ['全部', '换水', '喂食', '水质测试', '异常']

  build() {
    Column() {
      this.HeaderSection()
      this.FilterSection()
      Scroll() {
        Column() {
          this.TodaySection()
          this.YesterdaySection()
          this.OlderSection()
          this.LoadMoreButton()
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

      Text('历史日志')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row() {
        Text('🔍')
          .fontSize(20)
          .fontColor($r('app.color.primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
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
  TodaySection() {
    Column() {
      Text('今天')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.LogItemBuilder(new LogItem('💧', '换水 (30%)', '客厅60L缸', '常规维护，已添加水质调节剂', '10:00', '#14b8a6'))
        Divider().color($r('app.color.divider'))
        this.LogItemBuilder(new LogItem('🍽️', '喂食薄片', '卧室小缸', '标准份量，鱼只活跃', '08:30', '#f97316'))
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
  YesterdaySection() {
    Column() {
      Text('昨天')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.LogItemBuilder(new LogItem('🧪', '水质测试', '客厅60L缸', '', '18:30', '#a855f7', ['pH: 7.0', 'NH3: 0', 'NO3: 10']))
        Divider().color($r('app.color.divider'))
        this.LogItemBuilder(new LogItem('⚠️', '异常报告', '办公室虾缸', '发现1只樱花虾死亡，已检查参数', '14:15', '#ef4444'))
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  OlderSection() {
    Column() {
      Text('10月24日')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.LogItemBuilder(new LogItem('🐟', '添加鱼只', '客厅60L缸', '添加了3只小精灵鱼', '16:45', '#3b82f6'))
        Divider().color($r('app.color.divider'))
        this.LogItemBuilder(new LogItem('🔧', '设备更换', '卧室小缸', '更换了滤芯', '11:00', '#6b7280'))
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  LogItemBuilder(item: LogItem) {
    Row() {
      Column() {
        Text(item.icon).fontSize(18)
      }
      .width(40)
      .height(40)
      .backgroundColor(item.iconBgColor + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .margin({ top: 4 })

      Column() {
        Row() {
          Text(item.title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(item.time)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Text(item.tank)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)
          .margin({ top: 2 })

        if (item.desc.length > 0) {
          Text(item.desc)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }

        if (item.tags.length > 0) {
          Row() {
            ForEach(item.tags, (tag: string) => {
              Text(tag)
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.primary'))
                .backgroundColor('#36e27b20')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(4)
                .margin({ right: 8 })
            })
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

  @Builder
  LoadMoreButton() {
    Column() {
      Text('加载更多历史')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.primary'))
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16 })
  }
}
