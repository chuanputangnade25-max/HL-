// 鱼种详情页面 - 配合一镜到底动效
import { router } from '@kit.ArkUI'
import { curves } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'

@Entry
@Component
struct FishDetailPage {
  @State isFavorite: boolean = false
  @State fish: FishSpecies | null = null
  @State favoriteScale: number = 1.0
  @State addButtonScale: number = 1.0
  @State fromList: boolean = false

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    if (params && params.fishId) {
      this.fish = fishStore.getFishById(params.fishId as number) || null
    }
    if (params && params.fromList) {
      this.fromList = params.fromList as boolean
    }
    if (!this.fish) {
      this.fish = fishStore.getAllFishes()[0]
    }
  }

  build() {
    Stack() {
      Column() {
        Scroll() {
          Column() {
            if (this.fish) {
              this.HeroSection()
              this.BasicInfoSection()
              this.DifficultySection()
              this.FeedingSection()
              this.CompatibilitySection()
            }
          }
          .width('100%')
          .padding({ bottom: 100 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      this.HeaderOverlay()
      this.AddButton()
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderOverlay() {
    Row() {
      Row() {
        Text('‹')
          .fontSize(28)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
      }
      .width(40)
      .height(40)
      .backgroundColor('#00000040')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Row() {
        Text(this.isFavorite ? '❤️' : '🤍')
          .fontSize(20)
          .scale({ x: this.favoriteScale, y: this.favoriteScale })
          .animation({ curve: curves.springMotion(0.4, 0.7) })
      }
      .width(40)
      .height(40)
      .backgroundColor('#00000040')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.favoriteScale = 0.6
        setTimeout(() => {
          this.isFavorite = !this.isFavorite
          this.favoriteScale = 1.3
          setTimeout(() => {
            this.favoriteScale = 1.0
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 16, right: 16, top: 48 })
    .position({ x: 0, y: 0 })
  }

  @Builder
  HeroSection() {
    Stack() {
      if (this.fish!.imageUrl) {
        Image($r(`app.media.${this.fish!.imageUrl}`))
          .width('100%')
          .height(400)
          .objectFit(ImageFit.Cover)
          .geometryTransition(`fish_hero_${this.fish!.id}`, { follow: true })
          .transition(TransitionEffect.OPACITY.animation({
            duration: 350,
            curve: curves.interpolatingSpring(0, 1, 342, 38)
          }))
      } else {
        Column() {
          Text(this.fish!.icon).fontSize(80)
        }
        .width('100%')
        .height(400)
        .backgroundColor($r('app.color.card_highlight'))
        .justifyContent(FlexAlign.Center)
        .geometryTransition(`fish_hero_${this.fish!.id}`, { follow: true })
        .transition(TransitionEffect.OPACITY.animation({
          duration: 350,
          curve: curves.interpolatingSpring(0, 1, 342, 38)
        }))
      }

      Column()
        .width('100%')
        .height(400)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#11211730', 0], ['#11211760', 0.4], ['#112117', 0.85]]
        })

      Column() {
        Text(this.fish!.waterType)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.background'))
          .backgroundColor($r('app.color.primary'))
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .borderRadius(12)

        Text(this.fish!.name)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ top: 8 })

        Text(this.fish!.scientificName)
          .fontSize(16)
          .fontColor('#ffffffb0')
          .fontStyle(FontStyle.Italic)
          .margin({ top: 4 })

        Row() {
          ForEach(this.fish!.tags, (tag: string) => {
            Text(tag)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor('#36e27b30')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .borderRadius(12)
              .margin({ right: 8 })
          })
        }
        .margin({ top: 12 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, bottom: 24 })
      .position({ x: 0, y: 280 })
    }
    .width('100%')
    .height(400)
  }

  @Builder
  BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Column() {
        Row() {
          this.InfoCard('💧', '水质类型', this.fish!.waterType)
          this.InfoCard('📏', '成体大小', this.fish!.adultSize)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Row() {
          this.InfoCard('🐟', '最小鱼缸', this.fish!.minTankSize)
          this.InfoCard('🌡️', '温度范围', this.fish!.temperatureRange)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 12 })

        Row() {
          this.InfoCard('🧪', 'pH范围', this.fish!.phRange)
          this.InfoCard('⏳', '寿命', this.fish!.lifespan)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 12 })

        Row() {
          Column() {
            Text('😊').fontSize(24)
          }
          .width(40)
          .height(40)
          .backgroundColor('#36e27b20')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('性格特点')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
            Text(this.fish!.temperament)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  InfoCard(icon: string, label: string, value: string) {
    Column() {
      Text(icon).fontSize(24).fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 4 })
    }
    .width('48%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  DifficultySection() {
    Column() {
      Row() {
        Text('新手友好度')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`${this.fish!.difficulty}%`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(12)
          .backgroundColor($r('app.color.icon_bg'))
          .borderRadius(6)
        Row()
          .width(`${this.fish!.difficulty}%`)
          .height(12)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(6)
      }
      .width('100%')
      .margin({ top: 12 })

      Text(this.fish!.description)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .padding(20)
    .margin({ left: 16, right: 16, top: 24 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  FeedingSection() {
    Column() {
      Text('喂食建议')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Column() {
        this.FeedingItem('🍽️', '食物类型', this.fish!.feedingType, '#3b82f6', true)
        this.FeedingItem('⏰', '喂食频率', this.fish!.feedingFrequency, '#a855f7', true)
        this.FeedingItem('🌾', '喂食量', this.fish!.feedingAmount, '#f97316', false)
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  FeedingItem(icon: string, label: string, value: string, iconBgColor: string, showDivider: boolean) {
    Column() {
      Row() {
        Column() {
          Text(icon).fontSize(18)
        }
        .width(40)
        .height(40)
        .backgroundColor(iconBgColor + '20')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(label)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text(value)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })
      }
      .width('100%')
      .padding(16)

      if (showDivider) {
        Divider().color($r('app.color.divider'))
      }
    }
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CompatibilitySection() {
    Column() {
      Text('混养兼容性')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      if (this.fish!.compatibleWith.length > 0) {
        Column() {
          Row() {
            Text('✅').fontSize(14)
            Text('推荐混养')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
          }
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.fish!.compatibleWith, (name: string) => {
              this.CompatTag(name, '#36e27b')
            })
          }
        }
        .width('100%')
        .margin({ bottom: 16 })
        .alignItems(HorizontalAlign.Start)
      }

      if (this.fish!.cautionWith.length > 0) {
        Column() {
          Row() {
            Text('⚠️').fontSize(14)
            Text('谨慎混养')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
          }
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.fish!.cautionWith, (name: string) => {
              this.CompatTag(name, '#eab308')
            })
          }
        }
        .width('100%')
        .margin({ bottom: 16 })
        .alignItems(HorizontalAlign.Start)
      }

      if (this.fish!.incompatibleWith.length > 0) {
        Column() {
          Row() {
            Text('🚫').fontSize(14)
            Text('不建议混养')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
          }
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.fish!.incompatibleWith, (name: string) => {
              this.CompatTag(name, '#ef4444')
            })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CompatTag(name: string, color: string) {
    Text(name)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(color)
      .backgroundColor(color + '20')
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(8)
      .margin({ right: 8, bottom: 8 })
  }

  @Builder
  AddButton() {
    Column() {
      Button() {
        Row() {
          Text('➕').fontSize(18).fontColor($r('app.color.background'))
          Text('添加到我的鱼缸')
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
      .scale({ x: this.addButtonScale, y: this.addButtonScale })
      .animation({ curve: curves.springMotion(0.35, 0.75) })
      .onClick(() => {
        this.addButtonScale = 0.95
        setTimeout(() => {
          this.addButtonScale = 1.05
          setTimeout(() => {
            this.addButtonScale = 1.0
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
  }
}
