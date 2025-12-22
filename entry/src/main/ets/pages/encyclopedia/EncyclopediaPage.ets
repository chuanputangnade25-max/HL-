// 百科页 - 查鱼 + 学习 + 混养检查 + 疾病诊断
import { router } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'
import { getTagChipBgColor, getTagChipBorderColor, getTagColor } from '../../utils/TagColors'

@Component
export struct EncyclopediaPage {
  @State recommendedFishes: FishSpecies[] = []

  aboutToAppear() {
    this.recommendedFishes = fishStore.getRecommendedFishes(5)
  }

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.DiagnosisSection()
          this.RecommendedSection()
        }
        .width('100%')
        .padding({ bottom: 100 })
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
      Text('百科')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Image($r('app.media.avatar_yyb'))
        .width(36)
        .height(36)
        .borderRadius(18)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  DiagnosisSection() {
    Column() {
      Text('诊断工具')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })
      Row() {
        this.ToolCard('compatibility', '混养检测', '鱼种兼容分析', '#36e27b')
        this.ToolCard('disease', '疾病诊断', '症状检查器', '#ef4444')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
  }

  @Builder
  ToolCard(type: string, title: string, desc: string, iconColor: string) {
    Stack() {
      // 渐变背景层 - 柔和的深绿色渐变，两个卡片基本一致
      if (type === 'compatibility') {
        // 混养检测 - 带轻微绿色高光
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 135,
            colors: [
              ['#1C2E24', 0.0],
              ['#243d2e', 0.5],
              ['#2a4535', 0.8],
              ['#1C2E24', 1.0]
            ]
          })
          .borderRadius(24)
      } else {
        // 疾病诊断 - 中性深色
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 135,
            colors: [
              ['#1C2E24', 0.0],
              ['#232f28', 0.5],
              ['#283530', 0.8],
              ['#1C2E24', 1.0]
            ]
          })
          .borderRadius(24)
      }

      // 内容层
      Column() {
        // 图标
        Column() {
          if (type === 'compatibility') {
            Text('🐟')
              .fontSize(24)
          } else {
            Text('🩹')
              .fontSize(24)
          }
        }
        .width(56)
        .height(56)
        .backgroundColor(iconColor + '30')
        .borderRadius(28)
        .justifyContent(FlexAlign.Center)

        // 标题
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 20 })

        // 描述
        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 6 })
      }
      .width('100%')
      .height('100%')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
    }
    .width('48%')
    .height(160)
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .clip(true)
    .onClick(() => {
      if (type === 'compatibility') {
        router.pushUrl({ url: 'pages/tools/CompatibilityCheckPage' })
      } else if (type === 'disease') {
        router.pushUrl({ url: 'pages/tools/DiseaseDiagnosisPage' })
      }
    })
  }

  @Builder
  RecommendedSection() {
    Column() {
      Row() {
        Text('推荐鱼种')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('查看更多')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/fish/FishListPage' })
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 16 })

      ForEach(this.recommendedFishes, (fish: FishSpecies) => {
        this.FishCard(fish)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 32 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  FishCard(fish: FishSpecies) {
    Row() {
      Stack() {
        if (fish.imageUrl) {
          Image($r(`app.media.${fish.imageUrl}`))
            .width(80)
            .height(80)
            .objectFit(ImageFit.Cover)
            .borderRadius(16)
        } else {
          Column() {
            Text(fish.icon).fontSize(32)
          }
          .width(80)
          .height(80)
          .backgroundColor(fish.iconBgColor + '20')
          .borderRadius(16)
          .justifyContent(FlexAlign.Center)
        }
        Row() {
          Text('⭐').fontSize(10)
          Text(fish.rating.toString())
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ left: 2 })
        }
        .backgroundColor('#00000080')
        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        .borderRadius(8)
        .position({ x: 4, y: 4 })
      }

      Column() {
        Text(fish.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Row() {
          ForEach(fish.tags.slice(0, 2), (tag: string) => {
            Text(tag)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(getTagColor(tag))
              .backgroundColor(getTagChipBgColor(tag))
              .borderWidth(1)
              .borderColor(getTagChipBorderColor(tag))
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .borderRadius(999)
              .margin({ right: 6 })
          })
        }
        .margin({ top: 4 })

        Text(fish.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      Text('›')
        .fontSize(24)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .margin({ bottom: 16 })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/fish/FishDetailPage',
        params: { fishId: fish.id }
      })
    })
  }
}
