// 设置页面
import { router } from '@kit.ArkUI'

@Entry
@Component
struct SettingsPage {
  @State darkModeEnabled: boolean = true
  @State notificationsEnabled: boolean = true

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.AccountSection()
          this.PreferencesSection()
          this.NotificationsSection()
          this.HelpSection()
          this.LogoutSection()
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
  AccountSection() {
    Column() {
      Text('账户')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.SettingItem('👤', '个人资料', '管理个人信息', '#3b82f6', true, false)
        Divider().color($r('app.color.divider'))
        this.SettingItem('🔒', '修改密码', '更新安全设置', '#6366f1', false, false)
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
  NotificationsSection() {
    Column() {
      Text('通知')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        this.SettingItem('⏰', '提醒设置', '喂食、维护提醒', '#f97316', true, false)
        Divider().color($r('app.color.divider'))
        this.SettingItemWithToggle('🔔', '应用通知', '#f97316', this.notificationsEnabled, (isOn: boolean) => {
          this.notificationsEnabled = isOn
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
        this.SettingItemSimple('❓', '常见问题', '#14b8a6', true)
        Divider().color($r('app.color.divider'))
        this.SettingItemSimple('✉️', '联系我们', '#14b8a6', true)
        Divider().color($r('app.color.divider'))
        this.SettingItemSimple('🔐', '隐私政策', '#14b8a6', false)
        Divider().color($r('app.color.divider'))
        this.SettingItemSimple('📄', '服务条款', '#14b8a6', false)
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
  LogoutSection() {
    Column() {
      Row() {
        Text('🚪').fontSize(18)
        Text('退出登录')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ef4444')
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)

      Text('水族管家 v1.2.4 (Build 302)')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 16 })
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
}
