// 混养兼容性检测页面
import { router } from '@kit.ArkUI'

// 选中的鱼种数据类
class SelectedFish {
  id: number = 0
  name: string = ''
  scientificName: string = ''
  count: number = 0
  icon: string = ''

  constructor(id: number, name: string, scientificName: string, count: number, icon: string) {
    this.id = id
    this.name = name
    this.scientificName = scientificName
    this.count = count
    this.icon = icon
  }
}

@Entry
@Component
struct CompatibilityCheckPage {
  @State selectedTank: number = 0
  @State selectedFishes: SelectedFish[] = [
    new SelectedFish(1, '孔雀鱼', 'Poecilia reticulata', 3, '🐠'),
    new SelectedFish(2, '红绿灯', 'Paracheirodon innesi', 5, '🐟')
  ]

  private tankOptions: string[] = ['客厅60L鱼缸', '卧室小鱼缸', '新鱼缸（空）']

  build() {
    Stack() {
      Column() {
        this.HeaderSection()
        Scroll() {
          Column() {
            this.TankSelectorSection()
            this.SpeciesListSection()
            this.ResultSection()
            this.SuggestionsSection()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 100 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      this.SaveButton()
    }
    .width('100%')
    .height('100%')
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
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  TankSelectorSection() {
    Column() {
      Text('目标环境')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      Select(this.tankOptions.map((item: string) => {
        let option: SelectOption = { value: item }
        return option
      }))
        .selected(this.selectedTank)
        .value(this.tankOptions[this.selectedTank])
        .font({ size: 16 })
        .fontColor($r('app.color.text_primary'))
        .selectedOptionFont({ size: 16 })
        .optionFont({ size: 16 })
        .width('100%')
        .height(56)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .onSelect((index: number) => {
          this.selectedTank = index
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

        Text('共8只')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.icon_bg'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(12)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 })

      ForEach(this.selectedFishes, (fish: SelectedFish, index: number) => {
        this.FishItem(fish, index)
      })

      // 添加鱼种按钮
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
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  FishItem(fish: SelectedFish, index: number) {
    Row() {
      // 图标
      Column() {
        Text(fish.icon).fontSize(24)
      }
      .width(48)
      .height(48)
      .backgroundColor($r('app.color.card_highlight'))
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)

      // 信息
      Column() {
        Text(fish.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(fish.scientificName)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      // 数量控制
      Row() {
        Row() {
          Text('－')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
        }
        .width(32)
        .height(32)
        .justifyContent(FlexAlign.Center)
        .borderRadius(8)
        .onClick(() => {
          if (fish.count > 1) {
            this.selectedFishes[index].count--
            this.selectedFishes = [...this.selectedFishes]
          }
        })

        Text(fish.count.toString())
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .textAlign(TextAlign.Center)

        Row() {
          Text('＋')
            .fontSize(18)
            .fontColor($r('app.color.background'))
        }
        .width(32)
        .height(32)
        .backgroundColor($r('app.color.primary'))
        .justifyContent(FlexAlign.Center)
        .borderRadius(8)
        .onClick(() => {
          this.selectedFishes[index].count++
          this.selectedFishes = [...this.selectedFishes]
        })
      }
      .padding(4)
      .backgroundColor($r('app.color.icon_bg'))
      .borderRadius(12)
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .margin({ bottom: 12 })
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
        // 顶部总结
        Row() {
          Column() {
            Text('✅').fontSize(28)
          }
          .width(56)
          .height(56)
          .backgroundColor('#36e27b20')
          .borderRadius(28)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('兼容性良好')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('您的鱼群组合基本平衡')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
        }
        .width('100%')

        Divider().color($r('app.color.divider')).margin({ top: 20, bottom: 20 })

        // 指标网格
        Row() {
          // 密度指标
          Column() {
            Row() {
              Text('饲养密度')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
              Text('85%')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor('#eab308')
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
                .width('85%')
                .height(8)
                .backgroundColor('#eab308')
                .borderRadius(4)
            }
            .width('100%')
            .margin({ top: 8 })

            Text('对新缸略高')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .width('48%')

          // 攻击性指标
          Column() {
            Row() {
              Text('攻击性')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
              Text('低')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary'))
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
                .width('15%')
                .height(8)
                .backgroundColor($r('app.color.primary'))
                .borderRadius(4)
            }
            .width('100%')
            .margin({ top: 8 })

            Text('和平社区')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .width('48%')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 参数标签
        Row() {
          Row() {
            Text('🌡️').fontSize(14)
            Text('24-26°C')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
              .margin({ left: 4 })
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor('#36e27b15')
          .borderRadius(8)

          Row() {
            Text('🧪').fontSize(14)
            Text('pH 6.5-7.5')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
              .margin({ left: 4 })
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor('#36e27b15')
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
  SuggestionsSection() {
    Column() {
      Text('详细建议')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      // 警告建议
      Row() {
        Text('⚠️').fontSize(18).margin({ top: 2 })
        Column() {
          Text('群游需求')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('红绿灯是群游鱼，建议6只以上群养。当前5只，建议再添加1只。')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
          Text('自动修复 (+1 红绿灯)')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#eab308')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fef3c720')
      .borderRadius(12)
      .border({ width: { left: 4 }, color: '#eab308' })
      .margin({ bottom: 12 })

      // 信息建议
      Row() {
        Text('ℹ️').fontSize(18).margin({ top: 2 })
        Column() {
          Text('鱼缸容量建议')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('8只小型鱼，60L鱼缸足够。确保过滤器流量至少100L/小时以处理生物负荷。')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  SaveButton() {
    Column() {
      Button() {
        Row() {
          Text('💾').fontSize(18).fontColor($r('app.color.background'))
          Text('保存方案到鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(12)
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -96 })
  }
}
