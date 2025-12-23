// 设置页面
import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'

@Entry
@Component
struct SettingsPage {
  @State darkModeEnabled: boolean = true

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.PreferencesSection()
          this.HelpSection()
          this.VersionSection()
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

      Text('设置')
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
  PreferencesSection() {
    Column() {
      Text('应用偏好')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.SettingItemWithValue('📏', '单位', '公制 (L, °C)', '#a855f7')
        Divider().color($r('app.color.divider'))
        this.SettingItemWithToggle('🌙', '深色模式', '#a855f7', this.darkModeEnabled, (isOn: boolean) => {
          this.darkModeEnabled = isOn
        })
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
  HelpSection() {
    Column() {
      Text('帮助与支持')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.SettingItemClickable('❓', '常见问题', '#14b8a6', () => {
          router.pushUrl({ url: 'pages/profile/FAQPage' })
        })
        Divider().color($r('app.color.divider'))
        this.SettingItemClickable('🔒', '隐私政策', '#14b8a6', () => {
          this.openPrivacyPolicy()
        })
        Divider().color($r('app.color.divider'))
        this.SettingItemClickable('ℹ️', '关于我们', '#14b8a6', () => {
          router.pushUrl({ url: 'pages/profile/AboutPage' })
        })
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

  // 打开隐私政策
  openPrivacyPolicy() {
    const context = getContext(this) as common.UIAbilityContext
    const want: common.Want = {
      action: 'ohos.want.action.viewData',
      uri: 'https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1847131907687513984'
    }
    context.startAbility(want)
  }

  @Builder
  VersionSection() {
    Column() {
      Text('养鱼宝 v1.0.0')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  SettingItem(icon: string, title: string, desc: string, iconBgColor: string, showArrow: boolean, isExternal: boolean) {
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
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      Text(isExternal ? '↗' : '›')
        .fontSize(18)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  SettingItemWithValue(icon: string, title: string, value: string, iconBgColor: string) {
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
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(value)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      Text('›')
        .fontSize(18)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  SettingItemWithToggle(icon: string, title: string, iconBgColor: string, isOn: boolean, onChange: (isOn: boolean) => void) {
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
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(isOn ? '已开启' : '已关闭')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor($r('app.color.primary'))
        .onChange(onChange)
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  SettingItemSimple(icon: string, title: string, iconBgColor: string, showArrow: boolean) {
    Row() {
      Column() {
        Text(icon).fontSize(18)
      }
      .width(40)
      .height(40)
      .backgroundColor(iconBgColor + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)

      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .margin({ left: 16 })

      Text(showArrow ? '›' : '↗')
        .fontSize(18)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  SettingItemClickable(icon: string, title: string, iconBgColor: string, onClick: () => void) {
    Row() {
      Column() {
        Text(icon).fontSize(18)
      }
      .width(40)
      .height(40)
      .backgroundColor(iconBgColor + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)

      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .margin({ left: 16 })

      Text('›')
        .fontSize(18)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
    .onClick(onClick)
  }
}
