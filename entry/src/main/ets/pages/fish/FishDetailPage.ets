// 鱼种详情页面 - 配合一镜到底动效
import { router } from '@kit.ArkUI'
import { curves } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'
import { AquariumData, AquariumFish, aquariumStore } from '../../model/AquariumModel'
import { getTagChipBgColor, getTagChipBorderColor, getTagColor } from '../../utils/TagColors'

// 兼容性检查结果
interface CompatibilityResult {
  tag: string
  color: string
  isCompatible: boolean
}

@Entry
@Component
struct FishDetailPage {
  @State isFavorite: boolean = false
  @State fish: FishSpecies | null = null
  @State favoriteScale: number = 1.0
  @State addButtonScale: number = 1.0
  @State fromList: boolean = false

  // 添加到鱼缸弹窗状态
  @State showAddSheet: boolean = false
  @State aquariums: AquariumData[] = []
  @State selectedAquariumId: number = -1
  @State fishCount: number = 1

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
    // 加载鱼缸列表
    this.aquariums = aquariumStore.getAquariums()
    if (this.aquariums.length > 0) {
      this.selectedAquariumId = this.aquariums[0].id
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
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(getTagColor(tag))
              .backgroundColor(getTagChipBgColor(tag))
              .borderWidth(1)
              .borderColor(getTagChipBorderColor(tag))
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .borderRadius(999)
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
            // 重置状态并打开弹窗
            this.fishCount = 1
            this.aquariums = aquariumStore.getAquariums()
            if (this.aquariums.length > 0 && this.selectedAquariumId < 0) {
              this.selectedAquariumId = this.aquariums[0].id
            }
            this.showAddSheet = true
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
    .bindSheet($$this.showAddSheet, this.AddToAquariumSheetContent(), {
      height: 380,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: '添加到鱼缸' }
    })
  }

  @Builder
  AddToAquariumSheetContent() {
    Column() {
      // 选择鱼缸
      Text('选择鱼缸')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      if (this.aquariums.length > 0) {
        Scroll() {
          Row({ space: 12 }) {
            ForEach(this.aquariums, (aquarium: AquariumData) => {
              this.AquariumSelectCard(aquarium, this.checkCompatibility(aquarium))
            }, (aquarium: AquariumData) => aquarium.id.toString())
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .margin({ left: -16, bottom: 16 })
        .padding({ left: 16 })
      } else {
        Column() {
          Text('🐠').fontSize(40)
          Text('暂无鱼缸')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })
          Text('请先创建一个鱼缸')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 16 })
      }

      // 选择数量
      Row() {
        Text('添加数量')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        // 减少按钮
        Column() {
          Text('−')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.fishCount > 1 ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.fishCount > 1) {
            this.fishCount--
          }
        })

        // 数量显示
        Text(`${this.fishCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width(50)
          .textAlign(TextAlign.Center)

        // 增加按钮
        Column() {
          Text('+')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.fishCount++
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 快捷数量选择
      Row() {
        ForEach([1, 3, 5, 10, 20], (count: number) => {
          Text(`${count}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.fishCount === count ? Color.White : $r('app.color.text_secondary'))
            .backgroundColor(this.fishCount === count ? $r('app.color.primary') : $r('app.color.surface'))
            .width(44)
            .height(32)
            .textAlign(TextAlign.Center)
            .borderRadius(10)
            .onClick(() => {
              this.fishCount = count
            })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 12, bottom: 20 })

      // 确认按钮
      Button() {
        Text(`添加 ${this.fishCount} 条到鱼缸`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(52)
      .backgroundColor(this.selectedAquariumId >= 0 ? $r('app.color.primary') : '#1a3d2a')
      .borderRadius(16)
      .enabled(this.selectedAquariumId >= 0)
      .onClick(() => {
        this.addFishToAquarium()
      })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  AquariumSelectCard(aquarium: AquariumData, compatibility: CompatibilityResult) {
    Row() {
      // 选中指示器
      Column() {
        if (this.selectedAquariumId === aquarium.id) {
          Circle()
            .width(12)
            .height(12)
            .fill($r('app.color.primary'))
        }
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .borderWidth(2)
      .borderColor(this.selectedAquariumId === aquarium.id ? $r('app.color.primary') : $r('app.color.text_secondary'))
      .justifyContent(FlexAlign.Center)

      // 鱼缸信息
      Column() {
        Row() {
          Text(aquarium.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          // 兼容性标签
          if (compatibility.tag !== '') {
            Text(compatibility.tag)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor(compatibility.color)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
              .margin({ left: 8 })
          }
        }
        .alignItems(VerticalAlign.Center)

        Row() {
          Text(aquarium.volume)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          Text(' · ')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          Text(`${aquarium.fishCount}只鱼`)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
        }
        .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Blank()

      // 鱼缸类型标签
      Text(aquarium.type)
        .fontSize(11)
        .fontColor($r('app.color.primary'))
        .backgroundColor('#36e27b20')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .borderRadius(6)
    }
    .width(280)
    .padding(14)
    .backgroundColor(this.selectedAquariumId === aquarium.id ? '#36e27b20' : $r('app.color.surface'))
    .borderRadius(14)
    .borderWidth(this.selectedAquariumId === aquarium.id ? 1 : 0)
    .borderColor($r('app.color.primary'))
    .onClick(() => {
      this.selectedAquariumId = aquarium.id
    })
  }

  // 检查当前鱼种与鱼缸中已有鱼种的兼容性
  private checkCompatibility(aquarium: AquariumData): CompatibilityResult {
    if (!this.fish || aquarium.fishes.length === 0) {
      return { tag: '', color: '', isCompatible: true }
    }

    let hasIncompatible = false
    let hasCaution = false

    for (let i = 0; i < aquarium.fishes.length; i++) {
      const existingFish = aquarium.fishes[i]
      const existingFishName = existingFish.name

      // 检查不兼容
      if (this.fish.incompatibleWith.indexOf(existingFishName) !== -1) {
        hasIncompatible = true
        break
      }

      // 检查谨慎混养
      if (this.fish.cautionWith.indexOf(existingFishName) !== -1) {
        hasCaution = true
      }

      // 反向检查：已有鱼种是否与当前鱼种不兼容
      const existingFishData = fishStore.getFishById(existingFish.fishId)
      if (existingFishData) {
        if (existingFishData.incompatibleWith.indexOf(this.fish.name) !== -1) {
          hasIncompatible = true
          break
        }
        if (existingFishData.cautionWith.indexOf(this.fish.name) !== -1) {
          hasCaution = true
        }
      }
    }

    if (hasIncompatible) {
      return { tag: '不建议', color: '#ef4444', isCompatible: false }
    }

    // 检查是否有推荐混养
    let hasCompatible = false
    for (let i = 0; i < aquarium.fishes.length; i++) {
      const existingFishName = aquarium.fishes[i].name
      if (this.fish.compatibleWith.indexOf(existingFishName) !== -1) {
        hasCompatible = true
        break
      }
    }

    if (hasCompatible && !hasCaution) {
      return { tag: '建议', color: '#36e27b', isCompatible: true }
    }

    if (hasCaution) {
      return { tag: '谨慎', color: '#eab308', isCompatible: true }
    }

    return { tag: '', color: '', isCompatible: true }
  }

  // 添加鱼到选中的鱼缸
  private addFishToAquarium(): void {
    if (!this.fish || this.selectedAquariumId < 0) return

    const aquarium = aquariumStore.getAquariumById(this.selectedAquariumId)
    if (!aquarium) return

    // 检查是否已存在该鱼种
    const existingFish = aquarium.fishes.find((f: AquariumFish) => f.fishId === this.fish!.id)
    if (existingFish) {
      // 增加数量
      existingFish.count += this.fishCount
    } else {
      // 添加新鱼种
      const newFish: AquariumFish = new AquariumFish()
      newFish.fishId = this.fish.id
      newFish.name = this.fish.name
      newFish.scientificName = this.fish.scientificName
      newFish.count = this.fishCount
      newFish.category = this.fish.waterType
      newFish.icon = this.fish.icon
      newFish.iconBgColor = '#36e27b'
      newFish.imageUrl = this.fish.imageUrl
      aquarium.fishes.push(newFish)
    }

    // 更新鱼只总数
    aquarium.fishCount = aquarium.getTotalFishCount()

    // 保存更新
    aquariumStore.updateAquarium(aquarium.id, aquarium)

    // 关闭弹窗并提示
    this.showAddSheet = false
    promptAction.showToast({
      message: `已添加 ${this.fishCount} 条${this.fish.name}到${aquarium.name}`,
      duration: 2000
    })
  }
}
