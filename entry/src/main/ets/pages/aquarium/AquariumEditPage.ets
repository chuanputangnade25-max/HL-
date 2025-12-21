// 水族箱添加/编辑页面
import { router } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'

@Entry
@Component
struct AquariumEditPage {
  @State aquariumName: string = ''
  @State capacity: string = ''
  @State selectedWaterType: number = 0
  @State selectedFilterType: number = -1
  @State locationNotes: string = ''

  private waterTypes: string[] = ['淡水', '海水']
  private waterTypeDescs: string[] = ['社区缸、草缸、慈鲷缸', '珊瑚缸、纯鱼缸、海水缸']
  private waterTypeIcons: string[] = ['💧', '🌊']
  private filterTypes: string[] = ['请选择过滤器类型', '滤筒过滤器', '瀑布过滤器', '水妖精', '底缸过滤', '内置过滤器', '无过滤/生态缸']

  build() {
    Stack() {
      Column() {
        this.HeaderSection()
        Scroll() {
          Column() {
            this.BasicInfoSection()
            this.EnvironmentSection()
            this.EquipmentSection()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 120 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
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
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('添加鱼缸')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row()
        .width(40)
        .height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 鱼缸名称
      Column() {
        Text('鱼缸名称')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        TextInput({ placeholder: '例如：客厅鱼缸', text: this.aquariumName })
          .width('100%')
          .height(56)
          .fontSize(16)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.aquariumName = value
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 容量
      Column() {
        Text('容量 (L)')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        Stack() {
          TextInput({ placeholder: '0', text: this.capacity })
            .width('100%')
            .height(56)
            .fontSize(16)
            .padding({ left: 16, right: 48 })
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .placeholderColor($r('app.color.text_secondary'))
            .fontColor($r('app.color.text_primary'))
            .type(InputType.Number)
            .onChange((value: string) => {
              this.capacity = value
            })
          Text('L')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .position({ x: '100%', y: '50%' })
            .translate({ x: -40, y: -10 })
        }
        .width('100%')
      }
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  EnvironmentSection() {
    Column() {
      Text('环境设置')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 水类型选择
      ForEach(this.waterTypes, (item: string, index: number) => {
        Row() {
          // 单选按钮
          Stack() {
            Circle()
              .width(20)
              .height(20)
              .fill(Color.Transparent)
              .stroke(this.selectedWaterType === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .strokeWidth(2)
            if (this.selectedWaterType === index) {
              Circle()
                .width(12)
                .height(12)
                .fill($r('app.color.primary'))
            }
          }
          .width(20)
          .height(20)

          Column() {
            Row() {
              Text(this.waterTypeIcons[index])
                .fontSize(18)
              Text(item)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }

            Text(this.waterTypeDescs[index])
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4, left: 26 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .borderWidth(this.selectedWaterType === index ? 2 : 1)
        .borderColor(this.selectedWaterType === index ? $r('app.color.primary') : $r('app.color.divider'))
        .margin({ bottom: 12 })
        .onClick(() => {
          this.selectedWaterType = index
        })
      })
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  EquipmentSection() {
    Column() {
      Text('设备与详情')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 过滤器类型
      Column() {
        Text('过滤器类型')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        Select(this.filterTypes.map((item: string) => {
          let option: SelectOption = { value: item }
          return option
        }))
          .selected(this.selectedFilterType)
          .value(this.selectedFilterType >= 0 ? this.filterTypes[this.selectedFilterType] : '请选择过滤器类型')
          .font({ size: 16 })
          .fontColor($r('app.color.text_primary'))
          .selectedOptionFont({ size: 16 })
          .optionFont({ size: 16 })
          .width('100%')
          .height(56)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .onSelect((index: number) => {
            this.selectedFilterType = index
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 位置备注
      Column() {
        Text('位置备注')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        TextArea({ placeholder: '靠近窗户，避免阳光直射...', text: this.locationNotes })
          .width('100%')
          .height(120)
          .fontSize(16)
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.locationNotes = value
          })
      }
      .width('100%')
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  SaveButton() {
    Column() {
      Button() {
        Row() {
          Text('💾').fontSize(20)
          Text('保存鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(56)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(28)
      .onClick(() => {
        // 保存鱼缸数据
        if (this.aquariumName.trim() !== '') {
          const newAquarium = new AquariumData(
            0,
            this.aquariumName,
            this.capacity ? `${this.capacity}L` : '0L',
            0,
            '25°C',
            '状态良好',
            '#36e27b',
            this.waterTypes[this.selectedWaterType]
          )
          newAquarium.filterType = this.selectedFilterType >= 0 ? this.filterTypes[this.selectedFilterType] : ''
          newAquarium.locationNotes = this.locationNotes
          aquariumStore.addAquarium(newAquarium)
        }
        router.back()
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
  }
}
