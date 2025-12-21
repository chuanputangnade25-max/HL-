// 我的页 - 个人中心
import { router } from '@kit.ArkUI'
import { aquariumStore } from '../../model/AquariumModel'

@Component
export struct ProfilePage {
  @State aquariumCount: number = 0
  @State fishCount: number = 0
  @Prop @Watch('onRefresh') refreshKey: number = 0

  aboutToAppear() {
    this.loadData()
  }

  onRefresh() {
    this.loadData()
  }

  loadData() {
    this.aquariumCount = aquariumStore.getAquariums().length
    this.fishCount = aquariumStore.getTotalFishCount()
  }

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.ProfileSection()
          this.MilestonesSection()
          this.DataStatsSection()
          this.MenuSection()
        }
        .width('100%')
        .padding({ bottom: 20 })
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
      Text('我的')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      Button() {
        Image($r('app.media.ic_bell'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  ProfileSection() {
    Column() {
      Stack() {
        Image($r('app.media.avatar_yyb'))
          .width(100)
          .height(100)
          .borderRadius(50)
          .border({ width: 4, color: $r('app.color.background') })
        Column() {
          Text('✏️').fontSize(12)
        }
        .width(28)
        .height(28)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(14)
        .justifyContent(FlexAlign.Center)
        .position({ x: 72, y: 72 })
      }
      .width(100)
      .height(100)
      Text('养鱼达人')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 16 })
      Text('2023年加入')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .width('100%')
    .padding({ top: 24, bottom: 32 })
  }

  @Builder
  MilestonesSection() {
    Row() {
      this.MilestoneItem('365', '养鱼天数')
      this.MilestoneItem(this.aquariumCount.toString(), '鱼缸数')
      this.MilestoneItem(this.fishCount.toString(), '鱼只数')
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
    .padding({ left: 16, right: 16 })
  }

  @Builder
  MilestoneItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ left: 6, right: 6 })
  }

  @Builder
  DataStatsSection() {
    Column() {
      Text('数据统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })
      Row() {
        this.StatCard('🍽️', '喂食次数', '1,204', '#36e27b')
        this.StatCard('💧', '换水次数', '52', '#3b82f6')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 })
      Row() {
        Column() {
          Text('鱼只存活率')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text('98%')
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
          Row() {
            Text('📈').fontSize(12)
            Text('状态优秀')
              .fontSize(12)
              .fontColor($r('app.color.primary'))
              .margin({ left: 4 })
          }
          .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Stack() {
          Progress({ value: 98, total: 100, type: ProgressType.Ring })
            .width(72)
            .height(72)
            .color($r('app.color.primary'))
            .backgroundColor($r('app.color.icon_bg'))
            .style({ strokeWidth: 8 })
          Text('💚').fontSize(24)
        }
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 32 })
  }

  @Builder
  StatCard(icon: string, label: string, value: string, iconColor: string) {
    Column() {
      Row() {
        Column() {
          Text(icon).fontSize(16)
        }
        .width(32)
        .height(32)
        .backgroundColor(iconColor + '20')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
        Text(label)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8 })
      }
      Text(value)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 12 })
    }
    .width('48%')
    .height(120)
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  MenuSection() {
    Column() {
      Text('菜单')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })
      Column() {
        this.MenuItem('📊', '养鱼报告', true, 'pages/aquarium/AquariumReportPage')
        this.MenuItem('📝', '历史日志', true, 'pages/profile/HistoryLogPage')
        this.MenuItem('⚙️', '设置', true, 'pages/profile/SettingsPage')
        this.MenuItem('💬', '反馈建议', true)
        this.MenuItem('ℹ️', '关于', false)
      }
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 32 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  MenuItem(icon: string, title: string, showDivider: boolean, route?: string) {
    Column() {
      Row() {
        Column() {
          Text(icon).fontSize(18)
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.icon_bg'))
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .margin({ left: 16 })
        Text('›')
          .fontSize(20)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .padding(16)
      .onClick(() => {
        if (route) {
          router.pushUrl({ url: route })
        }
      })
      if (showDivider) {
        Divider().color($r('app.color.divider')).margin({ left: 72 })
      }
    }
  }
}
