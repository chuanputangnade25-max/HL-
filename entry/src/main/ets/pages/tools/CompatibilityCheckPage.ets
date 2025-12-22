// 混养兼容性检测页面
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'
import {
  SelectedFish,
  CompatibilityResult,
  OptimizationSuggestion,
  FishPairCompatibility,
  compatibilityService
} from '../../services/CompatibilityService'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'

// 用于网格布局的鱼种行项目
class FishRowItem {
  fish: SelectedFish
  index: number

  constructor(fish: SelectedFish, index: number) {
    this.fish = fish
    this.index = index
  }
}

@Entry
@Component
struct CompatibilityCheckPage {
  @State selectedTank: number = 0
  @State tankVolume: number = 60
  @State selectedFishes: SelectedFish[] = []
  @State compatibilityResult: CompatibilityResult = new CompatibilityResult()
  @State showFishSelector: boolean = false
  @State showTankSelector: boolean = false
  @State searchKeyword: string = ''
  @State selectedCategory: string = '全部'
  @State aquariums: AquariumData[] = []
  @State totalFishCount: number = 0
  @State fishListScrollIndex: number = 0

  private categories: string[] = ['全部', '小型鱼', '灯科鱼', '鼠鱼', '慈鲷', '迷鳃鱼', '虾类', '螺类', '异型', '鲤科']
  private fishListScroller: Scroller = new Scroller()

  aboutToAppear() {
    this.aquariums = aquariumStore.getAquariums()
    this.initTankVolume()
    this.initSampleData()
    this.runCompatibilityCheck()
  }

  private initTankVolume(): void {
    if (this.aquariums.length > 0) {
      const volumeMatch = this.aquariums[0].volume.match(/(\d+)/)
      if (volumeMatch) {
        this.tankVolume = parseInt(volumeMatch[1])
      }
    }
  }

  private initSampleData(): void {
    const guppy = fishStore.getFishById(1)
    const neonTetra = fishStore.getFishById(2)
    if (guppy) {
      this.selectedFishes.push(SelectedFish.fromFishSpecies(guppy, 3))
    }
    if (neonTetra) {
      this.selectedFishes.push(SelectedFish.fromFishSpecies(neonTetra, 5))
    }
    this.updateTotalFishCount()
  }


  private runCompatibilityCheck(): void {
    this.compatibilityResult = compatibilityService.checkCompatibility(this.selectedFishes, this.tankVolume)
  }

  private updateTotalFishCount(): void {
    let total = 0
    for (let i = 0; i < this.selectedFishes.length; i++) {
      total += this.selectedFishes[i].count
    }
    this.totalFishCount = total
  }

  private selectTank(index: number): void {
    this.selectedTank = index
    if (this.aquariums.length > index) {
      const volumeMatch = this.aquariums[index].volume.match(/(\d+)/)
      if (volumeMatch) {
        this.tankVolume = parseInt(volumeMatch[1])
      }
    }
    this.showTankSelector = false
    this.runCompatibilityCheck()
  }

  private getFilteredFishes(): FishSpecies[] {
    let fishes = fishStore.getAllFishes()
    if (this.selectedCategory !== '全部') {
      fishes = fishes.filter((f: FishSpecies) => f.category === this.selectedCategory)
    }
    if (this.searchKeyword.length > 0) {
      const keyword = this.searchKeyword.toLowerCase()
      fishes = fishes.filter((f: FishSpecies) =>
        f.name.toLowerCase().includes(keyword) ||
        f.scientificName.toLowerCase().includes(keyword)
      )
    }
    return fishes
  }

  private addFish(fish: FishSpecies): void {
    const existingIndex = this.selectedFishes.findIndex((f: SelectedFish) => f.id === fish.id)
    if (existingIndex >= 0) {
      this.selectedFishes[existingIndex].count++
    } else {
      this.selectedFishes.push(SelectedFish.fromFishSpecies(fish, 1))
    }
    this.selectedFishes = [...this.selectedFishes]
    this.updateTotalFishCount()
    this.runCompatibilityCheck()
    // 关闭弹窗并显示提示
    this.showFishSelector = false
    promptAction.showToast({
      message: `已添加 ${fish.name}`,
      duration: 1500
    })
  }

  private removeFish(index: number): void {
    this.selectedFishes.splice(index, 1)
    this.selectedFishes = [...this.selectedFishes]
    this.updateTotalFishCount()
    this.runCompatibilityCheck()
  }

  private updateFishCount(index: number, delta: number): void {
    const newCount = this.selectedFishes[index].count + delta
    if (newCount <= 0) {
      this.removeFish(index)
    } else {
      this.selectedFishes[index].count = newCount
      this.selectedFishes = [...this.selectedFishes]
      this.updateTotalFishCount()
      this.runCompatibilityCheck()
    }
  }

  private resetAll(): void {
    this.selectedFishes = []
    this.updateTotalFishCount()
    this.runCompatibilityCheck()
  }

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.TankSelectorSection()
          this.SpeciesListSection()
          this.ResultSection()
          this.CompatibilityDetailsSection()
          this.SuggestionsSection()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 32 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
      .bindSheet($$this.showTankSelector, this.TankSelectorSheet(), {
        height: 320,
        backgroundColor: $r('app.color.background'),
        showClose: false
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .bindSheet($$this.showFishSelector, this.FishSelectorSheet(), {
      height: SheetSize.LARGE,
      backgroundColor: $r('app.color.background'),
      showClose: false
    })
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor($r('app.color.text_primary'))
      }
      .width(48)
      .height(40)
      .justifyContent(FlexAlign.Start)
      .onClick(() => {
        router.back()
      })

      Text('混养检测')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Text('重置')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
        .width(48)
        .onClick(() => {
          this.resetAll()
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  TankSelectorSection() {
    Column() {
      Text('目标鱼缸')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      Row() {
        Column() {
          Text('🐠').fontSize(24)
        }
        .width(48)
        .height(48)
        .backgroundColor('#36e27b20')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(this.aquariums.length > 0 ? this.aquariums[this.selectedTank].name : '默认鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`容量: ${this.tankVolume}L`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        Text('▼')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
      .onClick(() => {
        this.showTankSelector = true
      })
    }
    .width('100%')
    .margin({ top: 16 })
  }


  @Builder
  SpeciesListSection() {
    Column() {
      Row() {
        Text('已选鱼种')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))

        Text(`共${this.totalFishCount}只`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.icon_bg'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(12)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 })

      // 3行多列横向滚动网格
      if (this.selectedFishes.length > 0) {
        Scroll(this.fishListScroller) {
          Row() {
            // 按列排列，每列最多3个鱼
            ForEach(this.getColumnIndices(), (colIndex: number) => {
              Column() {
                ForEach(this.getColumnFishes(colIndex), (item: FishRowItem) => {
                  this.FishGridItem(item.fish, item.index)
                })
              }
              .width('100%')
              .margin({ right: 16 })
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Start)
            })
          }
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.Start)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(288)
        .scrollSnap({
          snapAlign: ScrollSnapAlign.START,
          snapPagination: '100%'
        })
        .clip(true)
        .align(Alignment.TopStart)
      }

      Row() {
        Text('➕').fontSize(16).fontColor($r('app.color.text_secondary'))
        Text('添加鱼种')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8 })
      }
      .width('100%')
      .height(48)
      .justifyContent(FlexAlign.Center)
      .borderWidth(2)
      .borderColor($r('app.color.divider'))
      .borderStyle(BorderStyle.Dashed)
      .borderRadius(12)
      .margin({ top: 8 })
      .onClick(() => {
        this.showFishSelector = true
      })
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  // 获取列索引数组
  private getColumnIndices(): number[] {
    const colCount = Math.ceil(this.selectedFishes.length / 3)
    const indices: number[] = []
    for (let i = 0; i < colCount; i++) {
      indices.push(i)
    }
    return indices
  }

  // 获取指定列的鱼种数据（每列最多3个）
  private getColumnFishes(colIndex: number): FishRowItem[] {
    const result: FishRowItem[] = []
    const startIndex = colIndex * 3
    for (let row = 0; row < 3; row++) {
      const index = startIndex + row
      if (index < this.selectedFishes.length) {
        result.push(new FishRowItem(this.selectedFishes[index], index))
      }
    }
    return result
  }

  @Builder
  FishGridItem(fish: SelectedFish, index: number) {
    Row() {
      // 左侧：图片或图标
      if (fish.imageUrl && fish.imageUrl.length > 0) {
        Image($r(`app.media.${fish.imageUrl}`))
          .width(64)
          .height(64)
          .objectFit(ImageFit.Cover)
          .borderRadius(16)
      } else {
        Column() {
          Text(fish.icon).fontSize(32)
        }
        .width(64)
        .height(64)
        .backgroundColor(fish.iconBgColor ? fish.iconBgColor + '20' : '#36e27b20')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }

      // 中间：名称和学名
      Column() {
        Text(fish.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.primary'))
        Text(fish.scientificName || '')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .fontStyle(FontStyle.Italic)
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // 右侧：数量控制器
      Row() {
        Text('－')
          .fontSize(18)
          .fontColor($r('app.color.text_secondary'))
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.updateFishCount(index, -1)
          })

        Text(fish.count.toString())
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .textAlign(TextAlign.Center)

        Text('＋')
          .fontSize(18)
          .fontColor(Color.White)
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(8)
          .onClick(() => {
            this.updateFishCount(index, 1)
          })
      }
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(88)
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 8 })
  }


  @Builder
  ResultSection() {
    Column() {
      Text('检测结果')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        Row() {
          Column() {
            Text(this.compatibilityResult.overallIcon).fontSize(28)
          }
          .width(56)
          .height(56)
          .backgroundColor(this.compatibilityResult.overallColor + '20')
          .borderRadius(28)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text(this.compatibilityResult.overallText)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(`综合评分: ${this.compatibilityResult.overallScore}分`)
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
        }
        .width('100%')

        Divider().color($r('app.color.divider')).margin({ top: 20, bottom: 20 })

        Row() {
          Column() {
            Row() {
              Text('饲养密度')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
              Text(`${this.compatibilityResult.density.densityPercent}%`)
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.compatibilityResult.density.levelColor)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            Stack({ alignContent: Alignment.Start }) {
              Row()
                .width('100%')
                .height(8)
                .backgroundColor($r('app.color.icon_bg'))
                .borderRadius(4)
              Row()
                .width(`${Math.min(100, this.compatibilityResult.density.densityPercent)}%`)
                .height(8)
                .backgroundColor(this.compatibilityResult.density.levelColor)
                .borderRadius(4)
            }
            .width('100%')
            .margin({ top: 8 })

            Text(this.compatibilityResult.density.levelText)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .width('48%')

          Column() {
            Row() {
              Text('攻击性')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
              Text(this.compatibilityResult.aggressionText)
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.compatibilityResult.aggressionPercent <= 30 ? '#36e27b' :
                  this.compatibilityResult.aggressionPercent <= 60 ? '#eab308' : '#ef4444')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            Stack({ alignContent: Alignment.Start }) {
              Row()
                .width('100%')
                .height(8)
                .backgroundColor($r('app.color.icon_bg'))
                .borderRadius(4)
              Row()
                .width(`${this.compatibilityResult.aggressionPercent}%`)
                .height(8)
                .backgroundColor(this.compatibilityResult.aggressionPercent <= 30 ? '#36e27b' :
                  this.compatibilityResult.aggressionPercent <= 60 ? '#eab308' : '#ef4444')
                .borderRadius(4)
            }
            .width('100%')
            .margin({ top: 8 })

            Text(this.compatibilityResult.aggressionLevel === 'low' ? '和平社区' : '需观察')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .width('48%')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Row() {
          Row() {
            Text('🌡️').fontSize(14)
            Text(this.compatibilityResult.temperatureRange.isValid ?
              `${this.compatibilityResult.temperatureRange.min}-${this.compatibilityResult.temperatureRange.max}°C` : '冲突')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.compatibilityResult.temperatureRange.isValid ? $r('app.color.primary') : '#ef4444')
              .margin({ left: 4 })
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor(this.compatibilityResult.temperatureRange.isValid ? '#36e27b20' : '#ef444420')
          .borderRadius(8)

          Row() {
            Text('🧪').fontSize(14)
            Text(this.compatibilityResult.phRange.isValid ?
              `pH ${this.compatibilityResult.phRange.min.toFixed(1)}-${this.compatibilityResult.phRange.max.toFixed(1)}` : '冲突')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.compatibilityResult.phRange.isValid ? $r('app.color.primary') : '#ef4444')
              .margin({ left: 4 })
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor(this.compatibilityResult.phRange.isValid ? '#36e27b20' : '#ef444420')
          .borderRadius(8)
          .margin({ left: 8 })
        }
        .width('100%')
        .margin({ top: 16 })
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .margin({ top: 24 })
  }


  @Builder
  CompatibilityDetailsSection() {
    if (this.compatibilityResult.pairResults.length > 0) {
      Column() {
        Text('兼容性详情')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .margin({ bottom: 12 })

        Column() {
          ForEach(this.compatibilityResult.pairResults, (pair: FishPairCompatibility) => {
            Row() {
              Row() {
                Text(pair.level === 'compatible' ? '✅' : pair.level === 'caution' ? '⚠️' :
                  pair.level === 'incompatible' ? '🚫' : '❓')
                  .fontSize(16)
              }
              .width(32)
              .height(32)
              .backgroundColor(compatibilityService.getLevelColor(pair.level) + '20')
              .borderRadius(16)
              .justifyContent(FlexAlign.Center)

              Column() {
                Text(`${pair.fish1Name} ↔ ${pair.fish2Name}`)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(pair.reason)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })

              Text(pair.level === 'compatible' ? '兼容' : pair.level === 'caution' ? '谨慎' :
                pair.level === 'incompatible' ? '不兼容' : '未知')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(compatibilityService.getLevelColor(pair.level))
            }
            .width('100%')
            .padding(12)
            .margin({ bottom: 8 })
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
      }
      .width('100%')
      .margin({ top: 24 })
    }
  }

  @Builder
  TankSelectorSheet() {
    Column() {
      Row() {
        Text('选择鱼缸')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text('✕')
          .fontSize(24)
          .fontColor($r('app.color.text_secondary'))
          .onClick(() => {
            this.showTankSelector = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 16 })

      Scroll() {
        Column() {
          ForEach(this.aquariums, (tank: AquariumData, index: number) => {
            Row() {
              Column() {
                Text('🐠').fontSize(20)
              }
              .width(44)
              .height(44)
              .backgroundColor(this.selectedTank === index ? '#36e27b30' : '#36e27b20')
              .borderRadius(12)
              .justifyContent(FlexAlign.Center)

              Column() {
                Text(tank.name)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(`容量: ${tank.volume}`)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })

              if (this.selectedTank === index) {
                Text('✓')
                  .fontSize(18)
                  .fontColor($r('app.color.primary'))
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.selectedTank === index ? '#36e27b20' : $r('app.color.surface'))
            .borderRadius(12)
            .borderWidth(this.selectedTank === index ? 1 : 0)
            .borderColor($r('app.color.primary'))
            .margin({ bottom: 8 })
            .onClick(() => {
              this.selectTank(index)
            })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start)
  }


  @Builder
  SuggestionsSection() {
    Column() {
      Text('详细建议')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      ForEach(this.compatibilityResult.suggestions, (suggestion: OptimizationSuggestion) => {
        this.SuggestionItem(suggestion)
      })
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  SuggestionItem(suggestion: OptimizationSuggestion) {
    Row() {
      Text(suggestion.icon).fontSize(18).margin({ top: 2 })
      Column() {
        Text(suggestion.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(suggestion.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
        if (suggestion.action.length > 0) {
          Text(suggestion.action)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(compatibilityService.getSuggestionColor(suggestion.type))
            .margin({ top: 8 })
            .onClick(() => {
              this.handleSuggestionAction(suggestion)
            })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(compatibilityService.getSuggestionBgColor(suggestion.type))
    .borderRadius(12)
    .border({ width: { left: 4 }, color: compatibilityService.getSuggestionColor(suggestion.type) })
    .margin({ bottom: 12 })
  }

  private handleSuggestionAction(suggestion: OptimizationSuggestion): void {
    if (suggestion.actionData.length === 0) return

    try {
      const data = JSON.parse(suggestion.actionData) as Record<string, number>
      if (data.fishId && data.addCount) {
        const fishIndex = this.selectedFishes.findIndex((f: SelectedFish) => f.id === data.fishId)
        if (fishIndex >= 0) {
          this.selectedFishes[fishIndex].count += data.addCount
          this.selectedFishes = [...this.selectedFishes]
          this.updateTotalFishCount()
          this.runCompatibilityCheck()
        }
      }
    } catch (e) {
      console.error('Failed to parse suggestion action data')
    }
  }


  @Builder
  FishSelectorSheet() {
    Column() {
      Row() {
        Text('选择鱼种')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text('✕')
          .fontSize(24)
          .fontColor($r('app.color.text_secondary'))
          .onClick(() => {
            this.showFishSelector = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 16 })

      Row() {
        TextInput({ placeholder: '搜索鱼种名称...', text: this.searchKeyword })
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.searchKeyword = value
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Scroll() {
        Row() {
          ForEach(this.categories, (cat: string) => {
            Text(cat)
              .fontSize(12)
              .fontColor(this.selectedCategory === cat ? $r('app.color.background') : $r('app.color.text_secondary'))
              .backgroundColor(this.selectedCategory === cat ? $r('app.color.primary') : $r('app.color.surface'))
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(16)
              .margin({ right: 8 })
              .onClick(() => {
                this.selectedCategory = cat
              })
          })
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .height(44)
      .margin({ top: 12 })

      Scroll() {
        Column() {
          ForEach(this.getFilteredFishes(), (fish: FishSpecies) => {
            this.FishSelectorItem(fish)
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  FishSelectorItem(fish: FishSpecies) {
    Row() {
      // 鱼种图片或图标
      if (fish.imageUrl && fish.imageUrl.length > 0) {
        Image($r(`app.media.${fish.imageUrl}`))
          .width(48)
          .height(48)
          .objectFit(ImageFit.Cover)
          .borderRadius(12)
      } else {
        Column() {
          Text(fish.icon).fontSize(24)
        }
        .width(48)
        .height(48)
        .backgroundColor(fish.iconBgColor ? fish.iconBgColor + '20' : '#36e27b20')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
      }

      Column() {
        Text(fish.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(fish.scientificName)
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
          .fontStyle(FontStyle.Italic)
          .margin({ top: 2 })
        Row() {
          Text(fish.temperament)
            .fontSize(10)
            .fontColor(fish.temperament === '温和' ? '#36e27b' :
              fish.temperament === '好斗' || fish.temperament === '攻击性' ? '#ef4444' : '#eab308')
            .backgroundColor(fish.temperament === '温和' ? '#36e27b20' :
              fish.temperament === '好斗' || fish.temperament === '攻击性' ? '#ef444420' : '#eab30820')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
          Text(fish.temperatureRange)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 6 })
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Button('添加')
        .fontSize(12)
        .fontColor(Color.White)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(12)
        .height(32)
        .onClick(() => {
          this.addFish(fish)
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .margin({ top: 8 })
  }
}
