// 关于页面
import { router } from '@kit.ArkUI'

@Entry
@Component
struct AboutPage {
  private appVersion: string = '1.0.0'

  build() {
    Column() {
      // 顶部导航栏
      this.HeaderSection()

      Scroll() {
        Column() {
          // App Logo 和名称
          this.AppInfoSection()

          // 功能介绍
          this.FeaturesSection()

          // 详细信息
          this.DetailsSection()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 40 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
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

      Text('关于')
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
  AppInfoSection() {
    Column() {
      // App 图标
      Image($rawfile('foreground.png'))
        .width(120)
        .height(120)
        .borderRadius(24)
        .objectFit(ImageFit.Cover)

      // App 名称
      Text('养鱼宝')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 20 })

      // 副标题
      Text('您的智能养鱼助手')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ top: 40, bottom: 40 })
  }

  @Builder
  FeaturesSection() {
    Column() {
      Text('功能介绍')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Column() {
        Text('养鱼宝是一款专为观赏鱼爱好者打造的智能养鱼管理应用。无论您是养鱼新手还是资深玩家，都能在这里找到贴心的养鱼助手。')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(24)
          .margin({ bottom: 20 })

        this.FeatureItem('🐟', '鱼缸管理', '轻松管理多个鱼缸，记录水质参数、鱼只信息，随时掌握鱼缸状态')
        this.FeatureItem('📊', '稳定性评分', '智能分析鱼缸环境，从水质、温度、密度等维度评估鱼缸健康状况')
        this.FeatureItem('🔬', '混养检测', '基于鱼类习性数据，智能判断不同鱼种的混养兼容性，避免冲突')
        this.FeatureItem('📚', '鱼类百科', '收录丰富的观赏鱼资料，了解每种鱼的习性、饲养要点')
        this.FeatureItem('⏰', '智能提醒', '自动生成喂食、换水等养护任务，再也不会忘记照顾您的爱鱼')
        this.FeatureItem('📶', '蓝牙连接', '支持连接智能水质检测设备，自动同步温度、pH等实时数据')
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .margin({ bottom: 24 })
  }

  @Builder
  FeatureItem(icon: string, title: string, description: string) {
    Row() {
      Column() {
        Text(icon).fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor('#36e27b20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(description)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(20)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .margin({ bottom: 16 })
  }

  @Builder
  DetailsSection() {
    Column() {
      // 发布者
      this.DetailItem('发布者', '黄亮')
      Divider().color($r('app.color.divider')).opacity(0.5).margin({ left: 16, right: 16 })
      
      // 联系方式
      this.DetailItem('联系方式', '13476141346')
      Divider().color($r('app.color.divider')).opacity(0.5).margin({ left: 16, right: 16 })

      // 版本号
      this.DetailItem('版本号', `v${this.appVersion}`)
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }

  @Builder
  DetailItem(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
      Blank()
      Text(value)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .padding(16)
  }
}
