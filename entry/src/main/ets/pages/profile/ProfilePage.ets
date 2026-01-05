// 我的页 - 个人中心
import { router } from '@kit.ArkUI'
import curves from '@ohos.curves'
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
  @State showContent: boolean = false  // 入场动画控制
  @State achievementStats: AchievementStats = {
    totalCompleted: 0,
    monthlyCompleted: 0,
    inProgress: 0,
    firstUseDate: 0
  }
  @Prop @Watch('onRefresh') refreshKey: number = 0

  // 监听器引用，用于移除
  private aquariumListener: () => void = (): void => { this.loadData() }

  aboutToAppear() {
    this.loadData()
    this.loadAvatar()
    // 注册鱼缸数据变更监听器
    aquariumStore.addListener(this.aquariumListener)
  }

  aboutToDisappear() {
    // 移除监听器
    aquariumStore.removeListener(this.aquariumListener)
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
      // 延迟触发入场动画
      setTimeout(() => {
        this.showContent = true
      }, 50)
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
    Stack({ alignContent: Alignment.Top }) {
      if (this.isLoading) {
        // 骨架屏
        SkeletonLoader({ type: 'profile' })
      } else {
        Scroll() {
          Column() {
            if (this.showContent) {
              // 个人信息卡片 - 采用沉浸式背景
              Column() {
                this.ProfileSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8) }))

              // 数据里程碑 - 玻璃拟态水平滚动
              Column() {
                this.MilestonesSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 100 }))

              // 成绩入口 - 精致卡片
              Column() {
                this.AchievementEntrySection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 200 }))

              // 数据可视化统计
              Column() {
                this.DataStatsSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 300 }))

              // 设置与功能菜单
              Column() {
                this.MenuSection()
              }
              .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 20 }))
                .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 400 }))
            }
          }
          .width('100%')
          .padding({ bottom: 120 })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }

      // 顶部标题
      this.HeaderSection()
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Column() {
      Row() {
        Text('我的空间')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        // 可以放个设置快捷入口
        Image($r('app.media.gear'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/profile/SettingsPage' })
          })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 56, bottom: 12 })
    }
    .width('100%')
  }

  @Builder
  ProfileSection() {
    Column() {
      // 占位
      Column().height(100)

      Stack({ alignContent: Alignment.Bottom }) {
        // 头像装饰环
        Circle()
          .width(116)
          .height(116)
          .fill(Color.Transparent)
          .stroke($r('app.color.primary'))
          .strokeWidth(2)
          .strokeDashArray([6, 4])
          .opacity(0.3)

        // 头像
        Stack({ alignContent: Alignment.BottomEnd }) {
          if (this.avatarUri) {
            Image(this.avatarUri)
              .width(100)
              .height(100)
              .borderRadius(50)
              .objectFit(ImageFit.Cover)
              .shadow({ radius: 20, color: '#00000010', offsetY: 10 })
          } else {
            Image($r('app.media.avatar_yyb'))
              .width(100)
              .height(100)
              .borderRadius(50)
              .shadow({ radius: 20, color: '#00000010', offsetY: 10 })
          }

          // 编辑图标
          Column() {
            Image($r('app.media.document')) // 借用文档图标作为编辑
              .width(14)
              .height(14)
              .fillColor(Color.White)
          }
          .width(30)
          .height(30)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(15)
          .border({ width: 3, color: $r('app.color.surface') })
          .justifyContent(FlexAlign.Center)
        }
        .onClick(() => {
          this.selectAvatar()
        })
      }
      .width(120)
      .height(120)

      Text('养鱼达人')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 20 })

      Text('让生命在指尖律动')
        .fontSize(14)
        .fontColor($r('app.color.text_tertiary'))
        .margin({ top: 6 })
    }
    .width('100%')
    .padding({ bottom: 32 })
  }

  @Builder
  MilestonesSection() {
    Row({ space: 12 }) {
      this.MilestoneItem(this.fishingDays.toString(), '养鱼天数', '🗓️')
      this.MilestoneItem(this.aquariumCount.toString(), '鱼缸总数', '🐠')
      this.MilestoneItem(this.fishCount.toString(), '鱼只规模', '🌊')
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
  }

  @Builder
  MilestoneItem(value: string, label: string, emoji: string) {
    Column() {
      Text(emoji).fontSize(20).margin({ bottom: 8 })
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_tertiary'))
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding({ top: 20, bottom: 20 })
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
  }

  @Builder
  AchievementEntrySection() {
    Column() {
      Row() {
        Row() {
          Stack() {
            Circle().width(52).height(52).fill($r('app.color.primary')).opacity(0.1)
            Text('🏆').fontSize(26)
          }

          Column() {
            Text('我的水族成就')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(`已解锁 ${this.achievementStats.totalCompleted} 枚勋章`)
              .fontSize(13)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
        }

        Blank()

        Image($r('app.media.arrow_right'))
          .width(16)
          .height(16)
          .fillColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .padding(20)
      .backgroundBlurStyle(BlurStyle.Thin)
      .backgroundColor(Color.Transparent)
      .borderRadius(28)
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
      .onClick(() => {
        router.pushUrl({ url: 'pages/profile/AchievementPage' })
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 28 })
  }

  @Builder
  DataStatsSection() {
    Column() {
      Text('生命体征统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 18 })

      Row({ space: 12 }) {
        this.StatCard('🍽️', '累计喂食', this.formatNumber(this.feedingCount), $r('app.color.primary_orange'))
        this.StatCard('💧', '定期换水', this.formatNumber(this.waterChangeCount), $r('app.color.primary_blue'))
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 存活率大卡片
      Row() {
        Column() {
          Text('整体存活率')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text(`${this.survivalRate}%`)
            .fontSize(38)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 6 })
          
          Row() {
            Circle().width(8).height(8).fill(this.getSurvivalRateColor())
            Text(this.getSurvivalRateStatus())
              .fontSize(13)
              .fontColor(this.getSurvivalRateColor())
              .margin({ left: 6 })
          }
          .margin({ top: 10 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Stack() {
          DataPanel({ values: [this.survivalRate], max: 100, type: DataPanelType.Circle })
            .width(90)
            .height(90)
          Text('🌱').fontSize(28)
        }
      }
      .width('100%')
      .padding(24)
      .backgroundBlurStyle(BlurStyle.Thin)
      .backgroundColor(Color.Transparent)
      .borderRadius(32)
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  StatCard(icon: string, label: string, value: string, iconColor: Resource) {
    Column() {
      Row() {
        Text(icon).fontSize(18)
        Text(label)
          .fontSize(13)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ left: 8 })
      }
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 12 })
    }
    .layoutWeight(1)
    .padding(20)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  MenuSection() {
    Column() {
      Text('常规功能')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 18 })

      Column() {
        this.MenuItem('📝', '水族历史日志', true, 'pages/profile/HistoryLogPage')
        this.MenuItem('⚙️', '偏好设置', true, 'pages/profile/SettingsPage')
        this.MenuItem('ℹ️', '关于养鱼宝', false, 'pages/profile/AboutPage')
      }
      .width('100%')
      .backgroundBlurStyle(BlurStyle.Thin)
      .backgroundColor(Color.Transparent)
      .borderRadius(28)
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  MenuItem(icon: string, title: string, showDivider: boolean, route?: string) {
    Column() {
      Row() {
        Stack() {
          Circle().width(36).height(36).fill($r('app.color.surface')).opacity(0.5)
          Text(icon).fontSize(18)
        }
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .margin({ left: 16 })
        Image($r('app.media.arrow_right'))
          .width(14)
          .height(14)
          .fillColor($r('app.color.text_tertiary'))
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 18 })
      .onClick(() => {
        if (route) {
          router.pushUrl({ url: route })
        }
      })
      if (showDivider) {
        Divider().color($r('app.color.divider')).opacity(0.5).margin({ left: 72, right: 20 })
      }
    }
  }
}
