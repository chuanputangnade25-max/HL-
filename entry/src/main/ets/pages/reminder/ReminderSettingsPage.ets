// 提醒设置页面
import { router } from '@kit.ArkUI'

@Entry
@Component
struct ReminderSettingsPage {
  @State feedingEnabled: boolean = true
  @State waterChangeEnabled: boolean = true
  @State waterTestEnabled: boolean = true

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.DailyRoutineSection()
          this.MaintenanceSection()
          this.AddCustomSection()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 32 })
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

      Text('提醒设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  DailyRoutineSection() {
    Column() {
      Text('日常事项')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        // 喂食提醒
        Column() {
          Row() {
            Row() {
              Column() {
                Text('🍽️').fontSize(20)
              }
              .width(40)
              .height(40)
              .backgroundColor('#36e27b20')
              .borderRadius(20)
              .justifyContent(FlexAlign.Center)

              Text('喂食提醒')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 12 })
            }

            Toggle({ type: ToggleType.Switch, isOn: this.feedingEnabled })
              .selectedColor($r('app.color.primary'))
              .onChange((isOn: boolean) => {
                this.feedingEnabled = isOn
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          // 设置项
          Column() {
            this.SettingRow('频率', '每天')
            this.SettingRow('时间', '09:00, 18:00')
          }
          .width('100%')
          .margin({ top: 16, left: 52 })
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  MaintenanceSection() {
    Column() {
      Text('维护事项')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        // 换水提醒
        Column() {
          Row() {
            Row() {
              Column() {
                Text('💧').fontSize(20)
              }
              .width(40)
              .height(40)
              .backgroundColor('#3b82f620')
              .borderRadius(20)
              .justifyContent(FlexAlign.Center)

              Text('换水提醒')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 12 })
            }

            Toggle({ type: ToggleType.Switch, isOn: this.waterChangeEnabled })
              .selectedColor($r('app.color.primary'))
              .onChange((isOn: boolean) => {
                this.waterChangeEnabled = isOn
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Column() {
            this.SettingRow('频率', '每7天')
          }
          .width('100%')
          .margin({ top: 16, left: 52 })
        }
        .width('100%')
        .padding(16)

        Divider().color($r('app.color.divider'))

        // 水质测试提醒
        Column() {
          Row() {
            Row() {
              Column() {
                Text('🧪').fontSize(20)
              }
              .width(40)
              .height(40)
              .backgroundColor('#a855f720')
              .borderRadius(20)
              .justifyContent(FlexAlign.Center)

              Text('水质测试提醒')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 12 })
            }

            Toggle({ type: ToggleType.Switch, isOn: this.waterTestEnabled })
              .selectedColor($r('app.color.primary'))
              .onChange((isOn: boolean) => {
                this.waterTestEnabled = isOn
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Column() {
            this.SettingRow('频率', '每3天')
          }
          .width('100%')
          .margin({ top: 16, left: 52 })
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  SettingRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Row() {
        Text(value)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text('▼')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 4 })
      }
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .backgroundColor($r('app.color.icon_bg'))
      .borderRadius(8)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: 12 })
  }

  @Builder
  AddCustomSection() {
    Row() {
      Row() {
        Text('➕')
          .fontSize(18)
          .fontColor($r('app.color.primary'))
      }
      .width(32)
      .height(32)
      .backgroundColor('#36e27b20')
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)

      Text('添加自定义提醒')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
        .margin({ left: 12 })
    }
    .width('100%')
    .height(64)
    .justifyContent(FlexAlign.Center)
    .borderWidth(2)
    .borderColor('#36e27b40')
    .borderStyle(BorderStyle.Dashed)
    .borderRadius(16)
    .margin({ top: 24 })
  }
}
