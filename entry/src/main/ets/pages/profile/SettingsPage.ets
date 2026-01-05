// 设置页面
import { router } from '@kit.ArkUI'
import { common, abilityAccessCtrl, Permissions, bundleManager } from '@kit.AbilityKit'
import { Want } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'

/** 提醒权限名称 */
const REMINDER_PERMISSION: Permissions = 'ohos.permission.PUBLISH_AGENT_REMINDER'

// 单位系统类型
type UnitSystem = 'metric' | 'imperial'

// 单位配置
interface UnitConfig {
  system: UnitSystem
  volumeUnit: string
  temperatureUnit: string
  displayName: string
}

const UNIT_CONFIGS: Record<UnitSystem, UnitConfig> = {
  'metric': {
    system: 'metric',
    volumeUnit: 'L',
    temperatureUnit: '°C',
    displayName: '公制 (L, °C)'
  },
  'imperial': {
    system: 'imperial',
    volumeUnit: 'gal',
    temperatureUnit: '°F',
    displayName: '英制 (gal, °F)'
  }
}

@Entry
@Component
struct SettingsPage {
  @State reminderPermissionGranted: boolean = false
  @State showPermissionDialog: boolean = false
  @State showUnitSheet: boolean = false
  @State currentUnitSystem: UnitSystem = 'metric'
  @State isSavingUnit: boolean = false

  aboutToAppear(): void {
    this.checkReminderPermission()
    this.loadUnitPreference()
  }

  /**
   * 加载单位偏好设置
   */
  async loadUnitPreference(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const dataPreferences = await preferences.getPreferences(context, 'app_settings')
      const unitSystem = await dataPreferences.get('unit_system', 'metric') as UnitSystem
      this.currentUnitSystem = unitSystem
    } catch (err) {
      console.error('[SettingsPage] Failed to load unit preference:', err)
    }
  }

  /**
   * 保存单位偏好设置
   * @param unitSystem 单位系统
   * @returns 保存是否成功
   */
  async saveUnitPreference(unitSystem: UnitSystem): Promise<boolean> {
    console.info('[SettingsPage] saveUnitPreference called with:', unitSystem)
    try {
      const context = getContext(this) as common.UIAbilityContext
      console.info('[SettingsPage] Got context')
      const dataPreferences = await preferences.getPreferences(context, 'app_settings')
      console.info('[SettingsPage] Got preferences')
      await dataPreferences.put('unit_system', unitSystem)
      console.info('[SettingsPage] Put value')
      await dataPreferences.flush()
      console.info('[SettingsPage] Flushed')
      this.currentUnitSystem = unitSystem
      console.info('[SettingsPage] Updated currentUnitSystem to:', unitSystem)
      return true
    } catch (err) {
      console.error('[SettingsPage] Failed to save unit preference:', err)
      return false
    }
  }

  /**
   * 处理单位选择
   * 确保保存完成后再关闭弹窗
   */
  handleUnitSelection(unitSystem: UnitSystem): void {
    console.info('[SettingsPage] handleUnitSelection called with:', unitSystem)
    if (this.isSavingUnit) {
      console.info('[SettingsPage] Already saving, skip')
      return
    }
    // 如果选择的是当前单位，直接关闭弹窗
    if (this.currentUnitSystem === unitSystem) {
      console.info('[SettingsPage] Same unit selected, closing sheet')
      this.showUnitSheet = false
      return
    }
    this.isSavingUnit = true
    console.info('[SettingsPage] Saving unit preference...')
    this.saveUnitPreference(unitSystem).then((success: boolean) => {
      console.info('[SettingsPage] Save result:', success)
      if (success) {
        this.showUnitSheet = false
      }
      this.isSavingUnit = false
    }).catch((err: Error) => {
      console.error('[SettingsPage] Save error:', err)
      this.isSavingUnit = false
    })
  }

  /**
   * 检查提醒权限状态
   */
  async checkReminderPermission(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
      const tokenId = bundleInfo.appInfo?.accessTokenId ?? 0
      const grantStatus = atManager.checkAccessTokenSync(tokenId, REMINDER_PERMISSION)
      this.reminderPermissionGranted = grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
    } catch (err) {
      console.error('[SettingsPage] Failed to check permission:', err)
      this.reminderPermissionGranted = false
    }
  }

  /**
   * 打开系统设置页面
   */
  openSystemSettings(): void {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const want: Want = {
        bundleName: 'com.huawei.hmos.settings',
        abilityName: 'com.huawei.hmos.settings.MainAbility',
        uri: 'application_info_entry',
        parameters: {
          pushParams: context.applicationInfo.name
        }
      }
      context.startAbility(want)
    } catch (err) {
      console.error('[SettingsPage] Failed to open settings:', err)
    }
  }

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.NotificationSection()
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
        Image($r('app.media.arrow_left'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('设置')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Blank()

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 56, bottom: 12 })
  }

  @Builder
  NotificationSection() {
    Column() {
      Text('通知设置')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12, left: 4 })

      Column() {
        Row() {
          Column() {
            Image($r('app.media.bell'))
              .width(20)
              .height(20)
              .fillColor('#f97316')
          }
          .width(40)
          .height(40)
          .backgroundColor('#f9731620')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('提醒通知权限')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(this.reminderPermissionGranted ? '已授权 - 可正常接收提醒' : '未授权 - 无法接收提醒通知')
              .fontSize(12)
              .fontColor(this.reminderPermissionGranted ? $r('app.color.text_secondary') : '#ef4444')
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })

          if (this.reminderPermissionGranted) {
            Image($r('app.media.check'))
              .width(16)
              .height(16)
              .fillColor($r('app.color.primary'))
          } else {
            Text('去设置')
              .fontSize(12)
              .fontColor($r('app.color.primary'))
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor('#36e27b20')
              .borderRadius(12)
          }
        }
        .width('100%')
        .padding(16)
        .onClick(() => {
          if (!this.reminderPermissionGranted) {
            this.showPermissionDialog = true
          }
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
    .bindSheet($$this.showPermissionDialog, this.PermissionDialogContent(), {
      height: SheetSize.FIT_CONTENT,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: '通知权限说明' }
    })
  }

  @Builder
  PermissionDialogContent() {
    Column() {
      // 图标
      Column() {
        Image($r('app.media.bell'))
          .width(40)
          .height(40)
          .fillColor('#f97316')
      }
      .width(80)
      .height(80)
      .backgroundColor('#f9731620')
      .borderRadius(40)
      .justifyContent(FlexAlign.Center)
      .margin({ top: 24, bottom: 24 })

      // 说明文字
      Text('为什么需要通知权限？')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 })

      Text('养鱼宝需要通知权限来：')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Start)
        .margin({ bottom: 12 })

      Column() {
        this.PermissionReasonItem($r('app.media.bell'), '在设定时间推送喂食、换水等提醒')
        this.PermissionReasonItem($r('app.media.ic_bell'), '即使 App 关闭也能收到提醒')
        this.PermissionReasonItem($r('app.media.check_circle_fill'), '帮助您按时完成养鱼任务')
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .margin({ bottom: 24 })

      // 操作按钮
      Button('前往系统设置')
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.primary'))
        .fontColor($r('app.color.background'))
        .fontWeight(FontWeight.Bold)
        .borderRadius(12)
        .onClick(() => {
          this.showPermissionDialog = false
          this.openSystemSettings()
        })

      Button('稍后再说')
        .width('100%')
        .height(48)
        .backgroundColor(Color.Transparent)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8, bottom: 24 })
        .onClick(() => {
          this.showPermissionDialog = false
        })
    }
    .width('100%')
    .padding({ left: 24, right: 24 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  PermissionReasonItem(icon: Resource, text: string) {
    Row() {
      Image(icon)
        .width(16)
        .height(16)
        .fillColor($r('app.color.primary'))
        .margin({ right: 12 })
      Text(text)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ bottom: 8 })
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
        Row() {
          Column() {
            Image($r('app.media.gear'))
              .width(20)
              .height(20)
              .fillColor('#a855f7')
          }
          .width(40)
          .height(40)
          .backgroundColor('#a855f720')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('单位')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(this.currentUnitSystem === 'metric' ? '公制 (L, °C)' : '英制 (gal, °F)')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })

          Image($r('app.media.arrow_right'))
            .width(16)
            .height(16)
            .fillColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
      .onClick(() => {
        this.showUnitSheet = true
      })
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
    .bindSheet($$this.showUnitSheet, this.UnitSheetContent(), {
      height: SheetSize.FIT_CONTENT,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: '选择单位系统' }
    })
  }

  @Builder
  UnitSheetContent() {
    Column() {
      // 公制选项
      Row() {
        Column() {
          Image($r('app.media.gear'))
            .width(20)
            .height(20)
            .fillColor('#3b82f6')
        }
        .width(44)
        .height(44)
        .backgroundColor('#3b82f620')
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('公制')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('升 (L)、摄氏度 (°C)')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })

        if (this.isSavingUnit && this.currentUnitSystem !== 'metric') {
          LoadingProgress()
            .width(20)
            .height(20)
            .color($r('app.color.primary'))
        } else if (this.currentUnitSystem === 'metric') {
          Image($r('app.media.check'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.primary'))
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor(this.currentUnitSystem === 'metric' ? '#36e27b15' : $r('app.color.surface'))
      .borderRadius(16)
      .opacity(this.isSavingUnit ? 0.6 : 1)
      .onClick(() => {
        this.handleUnitSelection('metric')
      })

      // 英制选项
      Row() {
        Column() {
          Image($r('app.media.gear'))
            .width(20)
            .height(20)
            .fillColor('#f97316')
        }
        .width(44)
        .height(44)
        .backgroundColor('#f9731620')
        .borderRadius(22)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('英制')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('加仑 (gal)、华氏度 (°F)')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })

        if (this.isSavingUnit && this.currentUnitSystem !== 'imperial') {
          LoadingProgress()
            .width(20)
            .height(20)
            .color($r('app.color.primary'))
        } else if (this.currentUnitSystem === 'imperial') {
          Image($r('app.media.check'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.primary'))
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor(this.currentUnitSystem === 'imperial' ? '#36e27b15' : $r('app.color.surface'))
      .borderRadius(16)
      .margin({ top: 12 })
      .opacity(this.isSavingUnit ? 0.6 : 1)
      .onClick(() => {
        this.handleUnitSelection('imperial')
      })

      // 说明
      Text('单位设置将影响鱼缸容量和温度的显示方式')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 20, bottom: 24 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16 })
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
        this.SettingItemClickableIcon($r('app.media.document'), '新手引导', '#14b8a6', () => {
          router.pushUrl({ url: 'pages/Index', params: { tabIndex: 0, showOnboarding: 1 } })
        })
        Divider().color($r('app.color.divider'))
        this.SettingItemClickableIcon($r('app.media.document'), '常见问题', '#14b8a6', () => {
          router.pushUrl({ url: 'pages/profile/FAQPage' })
        })
        Divider().color($r('app.color.divider'))
        this.SettingItemClickableIcon($r('app.media.locking'), '隐私政策', '#14b8a6', () => {
          this.openPrivacyPolicy()
        })
        Divider().color($r('app.color.divider'))
        this.SettingItemClickableIcon($r('app.media.info'), '关于我们', '#14b8a6', () => {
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
    const want: Want = {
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

      Image($r('app.media.arrow_right'))
        .width(16)
        .height(16)
        .fillColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
    .onClick(onClick)
  }

  @Builder
  SettingItemClickableIcon(icon: Resource, title: string, iconBgColor: string, onClick: () => void) {
    Row() {
      Column() {
        Image(icon)
          .width(20)
          .height(20)
          .fillColor(iconBgColor)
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

      Image($r('app.media.arrow_right'))
        .width(16)
        .height(16)
        .fillColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
    .onClick(onClick)
  }

  @Builder
  SettingItemWithValueIcon(icon: Resource, title: string, value: string, iconBgColor: string) {
    Row() {
      Column() {
        Image(icon)
          .width(20)
          .height(20)
          .fillColor(iconBgColor)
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

      Image($r('app.media.arrow_right'))
        .width(16)
        .height(16)
        .fillColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
  }
}
