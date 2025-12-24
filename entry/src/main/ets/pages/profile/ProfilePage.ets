// 我的页 - 个人中心
import { router } from '@kit.ArkUI'
import { aquariumStore } from '../../model/AquariumModel'
import { activityLogStore } from '../../model/ActivityLogModel'
import { achievementStore, AchievementStats } from '../../model/AchievementModel'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { common } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'
import { SkeletonLoader } from '../../components/SkeletonLoader'

@Component
export struct ProfilePage {
  @State aquariumCount: number = 0
  @State fishCount: number = 0
  @State fishingDays: number = 0
  @State feedingCount: number = 0
  @State waterChangeCount: number = 0
  @State survivalRate: number = 100
  @State avatarUri: string = ''
  @State isLoading: boolean = true  // 加载状态
  @State achievementStats: AchievementStats = {
    totalCompleted: 0,
    monthlyCompleted: 0,
    inProgress: 0,
    firstUseDate: 0
  }
  @Prop @Watch('onRefresh') refreshKey: number = 0

  aboutToAppear() {
    this.loadData()
    this.loadAvatar()
  }

  onRefresh() {
    this.loadData()
  }

  // 加载保存的头像
  async loadAvatar() {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const store = await preferences.getPreferences(context, 'user_settings')
      const savedUri = await store.get('avatar_uri', '') as string
      if (savedUri) {
        this.avatarUri = savedUri
      }
    } catch (e) {
      console.error('加载头像失败:', e)
    }
  }

  // 保存头像URI
  async saveAvatar(uri: string) {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const store = await preferences.getPreferences(context, 'user_settings')
      await store.put('avatar_uri', uri)
      await store.flush()
    } catch (e) {
      console.error('保存头像失败:', e)
    }
  }

  // 选择头像
  async selectAvatar() {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const photoPicker = new photoAccessHelper.PhotoViewPicker()
      const result = await photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      })

      if (result && result.photoUris && result.photoUris.length > 0) {
        this.avatarUri = result.photoUris[0]
        await this.saveAvatar(this.avatarUri)
      }
    } catch (e) {
      console.error('选择头像失败:', e)
    }
  }

  loadData() {
    // 只在首次加载时显示骨架屏
    const isFirstLoad = this.aquariumCount === 0 && this.isLoading
    // 鱼缸数和鱼只数
    this.aquariumCount = aquariumStore.getAquariums().length
    this.fishCount = aquariumStore.getTotalFishCount()

    // 计算养鱼天数（从最早创建的鱼缸开始）
    this.fishingDays = this.calculateFishingDays()

    // 喂食次数和换水次数
    this.feedingCount = activityLogStore.getTotalFeedingCount()
    this.waterChangeCount = activityLogStore.getTotalWaterChangeCount()

    // 计算存活率
    this.survivalRate = this.calculateSurvivalRate()

    // 加载成绩统计
    this.achievementStats = achievementStore.getStats()

    // 首次加载完成后关闭骨架屏
    if (isFirstLoad) {
      this.isLoading = false
    }
  }

  // 计算养鱼天数
  private calculateFishingDays(): number {
    const aquariums = aquariumStore.getAquariums()
    if (aquariums.length === 0) {
      return 0
    }

    let earliestDate: Date | null = null
    for (let i = 0; i < aquariums.length; i++) {
      const aquarium = aquariums[i]
      if (aquarium.createdAt) {
        const parts = aquarium.createdAt.split('-')
        const date = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]))
        if (!earliestDate || date < earliestDate) {
          earliestDate = date
        }
      }
    }

    if (!earliestDate) {
      return 0
    }

    const now = new Date()
    const diffTime = now.getTime() - earliestDate.getTime()
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))
    return Math.max(1, diffDays) // 至少1天
  }

  // 计算存活率
  private calculateSurvivalRate(): number {
    const currentFishCount = this.fishCount
    const removedFishCount = activityLogStore.getTotalRemovedFishCount()
    const totalFish = currentFishCount + removedFishCount

    if (totalFish === 0) {
      return 100 // 没有鱼时默认100%
    }

    return Math.round((currentFishCount / totalFish) * 100)
  }

  // 获取存活率状态文本
  private getSurvivalRateStatus(): string {
    if (this.survivalRate >= 95) {
      return '状态优秀'
    } else if (this.survivalRate >= 80) {
      return '状态良好'
    } else if (this.survivalRate >= 60) {
      return '状态一般'
    } else {
      return '需要关注'
    }
  }

  // 获取存活率状态颜色
  private getSurvivalRateColor(): Resource {
    if (this.survivalRate >= 80) {
      return $r('app.color.primary')
    } else if (this.survivalRate >= 60) {
      return $r('app.color.text_secondary')
    } else {
      return $r('app.color.error')
    }
  }

  // 格式化数字显示
  private formatNumber(num: number): string {
    if (num >= 1000) {
      return (num / 1000).toFixed(1) + 'k'
    }
    return num.toString()
  }

  build() {
    Column() {
      this.HeaderSection()

      if (this.isLoading) {
        // 骨架屏
        SkeletonLoader({ type: 'profile' })
      } else {
        Scroll() {
          Column() {
            this.ProfileSection()
            this.MilestonesSection()
            this.AchievementEntrySection()
            this.DataStatsSection()
            this.MenuSection()
          }
          .width('100%')
          .padding({ bottom: 120 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Row() {
      Text('我的')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  ProfileSection() {
    Column() {
      Stack() {
        if (this.avatarUri) {
          Image(this.avatarUri)
            .width(100)
            .height(100)
            .borderRadius(50)
            .border({ width: 4, color: $r('app.color.background') })
            .objectFit(ImageFit.Cover)
        } else {
          Image($r('app.media.avatar_yyb'))
            .width(100)
            .height(100)
            .borderRadius(50)
            .border({ width: 4, color: $r('app.color.background') })
        }
        Column() {
          Text('📷').fontSize(12)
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
      .onClick(() => {
        this.selectAvatar()
      })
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
      this.MilestoneItem(this.fishingDays.toString(), '养鱼天数')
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
  AchievementEntrySection() {
    Column() {
      Row() {
        Row() {
          Column() {
            Text('🏆').fontSize(24)
          }
          .width(48)
          .height(48)
          .backgroundColor('#36e27b20')
          .borderRadius(24)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('我的养鱼成绩')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Row() {
              Text(`已达成 ${this.achievementStats.totalCompleted} 项`)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
              if (this.achievementStats.inProgress > 0) {
                Text(' · ')
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                Text(`${this.achievementStats.inProgress} 项进行中`)
                  .fontSize(13)
                  .fontColor('#eab308')
              }
            }
            .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
        }

        Blank()

        Text('›')
          .fontSize(20)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .onClick(() => {
        router.pushUrl({ url: 'pages/profile/AchievementPage' })
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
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
        this.StatCard('🍽️', '喂食次数', this.formatNumber(this.feedingCount), '#36e27b')
        this.StatCard('💧', '换水次数', this.formatNumber(this.waterChangeCount), '#3b82f6')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 })
      Row() {
        Column() {
          Text('鱼只存活率')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text(`${this.survivalRate}%`)
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
          Row() {
            Text(this.survivalRate >= 80 ? '📈' : (this.survivalRate >= 60 ? '📊' : '📉')).fontSize(12)
            Text(this.getSurvivalRateStatus())
              .fontSize(12)
              .fontColor(this.getSurvivalRateColor())
              .margin({ left: 4 })
          }
          .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Stack() {
          Progress({ value: this.survivalRate, total: 100, type: ProgressType.Ring })
            .width(72)
            .height(72)
            .color(this.getSurvivalRateColor())
            .backgroundColor($r('app.color.icon_bg'))
            .style({ strokeWidth: 8 })
          Text(this.survivalRate >= 80 ? '💚' : (this.survivalRate >= 60 ? '💛' : '❤️')).fontSize(24)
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
        this.MenuItem('📝', '历史日志', true, 'pages/profile/HistoryLogPage')
        this.MenuItem('⚙️', '设置', true, 'pages/profile/SettingsPage')
        this.MenuItem('ℹ️', '关于', false, 'pages/profile/AboutPage')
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
