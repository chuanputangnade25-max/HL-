/**
 * 我的养鱼成绩页面
 * 参照截图设计重构
 */

import { router } from '@kit.ArkUI'
import {
  achievementStore,
  AchievementDefinition,
  UserAchievement,
  AchievementStats,
  AchievementTypeColors,
  AchievementWithUser,
  AchievementType
} from '../../model/AchievementModel'

// 分类标签配置
class CategoryTab {
  id: string = ''
  name: string = ''
  type: AchievementType | 'all' = 'all'

  constructor(id: string, name: string, type: AchievementType | 'all') {
    this.id = id
    this.name = name
    this.type = type
  }
}

@Entry
@Component
struct AchievementPage {
  @State selectedCategory: string = 'all'
  @State stats: AchievementStats = new AchievementStats()
  @State allAchievements: AchievementWithUser[] = []
  private listener: () => void = () => {}

  // 分类标签
  private categories: CategoryTab[] = [
    new CategoryTab('all', '全部成绩', 'all'),
    new CategoryTab('maintenance', '维护型', 'maintenance'),
    new CategoryTab('stability', '稳定型', 'stability'),
    new CategoryTab('experience', '经验型', 'experience'),
    new CategoryTab('quality', '质量型', 'quality')
  ]

  // 分组名称映射
  private groupNames: Map<string, string> = new Map([
    ['maintenance', '维护型成绩'],
    ['stability', '稳定型成绩'],
    ['experience', '经验型成绩'],
    ['quality', '质量型成绩']
  ])

  aboutToAppear(): void {
    this.loadData()
    this.listener = (): void => this.loadData()
    achievementStore.addListener(this.listener)
  }

  aboutToDisappear(): void {
    achievementStore.removeListener(this.listener)
  }

  loadData(): void {
    this.stats = achievementStore.getStats()
    this.allAchievements = achievementStore.getAllAchievements()
  }

  // 获取筛选后的成绩列表
  getFilteredAchievements(): AchievementWithUser[] {
    if (this.selectedCategory === 'all') {
      return this.allAchievements
    }
    return this.allAchievements.filter((item: AchievementWithUser) =>
      item.definition.type === this.selectedCategory
    )
  }

  // 按类型分组
  getGroupedAchievements(): Map<string, AchievementWithUser[]> {
    const filtered = this.getFilteredAchievements()
    const grouped = new Map<string, AchievementWithUser[]>()

    for (let i = 0; i < filtered.length; i++) {
      const item = filtered[i]
      const type = item.definition.type
      if (!grouped.has(type)) {
        grouped.set(type, [])
      }
      const list = grouped.get(type)
      if (list) {
        list.push(item)
      }
    }
    return grouped
  }

  // 格式化达成时间
  formatEarnedTime(timestamp: number): string {
    if (timestamp === 0) return ''
    const now = Date.now()
    const diff = now - timestamp
    const days = Math.floor(diff / (24 * 60 * 60 * 1000))

    if (days === 0) return '刚刚达成'
    if (days === 1) return '1 天前达成'
    if (days < 7) return `${days} 天前达成`
    if (days < 30) return `${Math.floor(days / 7)} 周前达成`
    return `${Math.floor(days / 30)} 月前达成`
  }

  // 判断是否为新达成（7天内）
  isNewlyEarned(timestamp: number): boolean {
    if (timestamp === 0) return false
    const days = Math.floor((Date.now() - timestamp) / (24 * 60 * 60 * 1000))
    return days <= 7
  }

  // 获取稀有度标签
  getRarityLabel(type: AchievementType): string {
    if (type === 'quality') return '稀有'
    if (type === 'stability') return '进阶'
    if (type === 'experience') return '里程碑'
    return '基础'
  }

  build() {
    Column() {
      this.HeaderSection()
      this.CategoryTabsSection()
      this.AchievementListSection()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('‹')
          .fontSize(28)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => router.back())

      Column() {
        Text('养鱼成绩')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`已达成 ${this.stats.totalCompleted}/20 项`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 12 })
  }

  @Builder
  CategoryTabsSection() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.categories, (tab: CategoryTab) => {
          Text(tab.name)
            .fontSize(13)
            .fontWeight(this.selectedCategory === tab.id ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.selectedCategory === tab.id ? '#112117' : $r('app.color.text_secondary'))
            .backgroundColor(this.selectedCategory === tab.id ? $r('app.color.primary') : $r('app.color.surface'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .borderRadius(20)
            .onClick(() => {
              this.selectedCategory = tab.id
            })
        }, (tab: CategoryTab) => tab.id)
      }
      .padding({ left: 16, right: 16 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .height(52)
  }

  @Builder
  AchievementListSection() {
    Scroll() {
      Column() {
        if (this.selectedCategory === 'all') {
          // 分组显示
          ForEach(Array.from(this.getGroupedAchievements().entries()), (entry: [string, AchievementWithUser[]]) => {
            this.GroupSection(entry[0], entry[1])
          }, (entry: [string, AchievementWithUser[]]) => entry[0])
        } else {
          // 单类型显示
          ForEach(this.getFilteredAchievements(), (item: AchievementWithUser) => {
            this.AchievementCard(item.definition, item.userAchievement)
          }, (item: AchievementWithUser) => item.definition.id)
        }

        if (this.getFilteredAchievements().length === 0) {
          Column() {
            Text('📋').fontSize(48).margin({ bottom: 12 })
            Text('暂无成绩')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(60)
          .justifyContent(FlexAlign.Center)
        }

        // 底部间距
        Row().height(20)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  GroupSection(type: string, items: AchievementWithUser[]) {
    Column() {
      // 分组标题
      Text(this.groupNames.get(type) || type)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ top: 16, bottom: 12 })

      // 成绩卡片列表
      ForEach(items, (item: AchievementWithUser) => {
        this.AchievementCard(item.definition, item.userAchievement)
      }, (item: AchievementWithUser) => item.definition.id)
    }
    .width('100%')
  }

  @Builder
  AchievementCard(definition: AchievementDefinition, userAchievement: UserAchievement) {
    if (userAchievement.status === 'completed') {
      this.CompletedCard(definition, userAchievement)
    } else if (userAchievement.status === 'in_progress') {
      this.InProgressCard(definition, userAchievement)
    } else {
      this.LockedCard(definition, userAchievement)
    }
  }

  // 已完成卡片
  @Builder
  CompletedCard(definition: AchievementDefinition, userAchievement: UserAchievement) {
    Column() {
      Row() {
        // 左侧图标
        Stack() {
          Column() {
            Text(definition.icon).fontSize(24)
          }
          .width(52)
          .height(52)
          .backgroundColor(AchievementTypeColors.getColor(definition.type) + '30')
          .borderRadius(26)
          .justifyContent(FlexAlign.Center)
        }

        // 中间内容
        Column() {
          Row() {
            Text(definition.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))

            if (this.isNewlyEarned(userAchievement.achievedAt)) {
              Text('NEW')
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor('#112117')
                .backgroundColor($r('app.color.primary'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(4)
                .margin({ left: 8 })
            }
          }

          Text(definition.description)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })

        // 右侧奖杯
        Text('🏆')
          .fontSize(20)
      }
      .width('100%')

      // 底部信息
      Row() {
        Row() {
          Text('✓')
            .fontSize(12)
            .fontColor($r('app.color.primary'))
          Text(this.formatEarnedTime(userAchievement.achievedAt))
            .fontSize(11)
            .fontColor($r('app.color.primary'))
            .margin({ left: 4 })
        }

        Blank()

        Text(this.getRarityLabel(definition.type))
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(4)
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .border({
      width: this.isNewlyEarned(userAchievement.achievedAt) ? 1 : 0,
      color: $r('app.color.primary')
    })
    .margin({ bottom: 12 })
  }

  // 进行中卡片
  @Builder
  InProgressCard(definition: AchievementDefinition, userAchievement: UserAchievement) {
    Column() {
      Row() {
        // 左侧图标
        Column() {
          Text(definition.icon).fontSize(24)
        }
        .width(52)
        .height(52)
        .backgroundColor(AchievementTypeColors.getColor(definition.type) + '20')
        .borderRadius(26)
        .justifyContent(FlexAlign.Center)

        // 中间内容
        Column() {
          Text(definition.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(definition.description)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')

      // 进度条区域
      Column() {
        Row() {
          Text('进度')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))

          Blank()

          Text(`${userAchievement.currentValue}/${definition.targetValue} ${definition.unit}`)
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
        }
        .width('100%')

        // 进度条
        Row() {
          Row()
            .width(`${Math.min(100, (userAchievement.currentValue / definition.targetValue) * 100)}%`)
            .height(4)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(2)
        }
        .width('100%')
        .height(4)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(2)
        .margin({ top: 8 })
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 锁定卡片
  @Builder
  LockedCard(definition: AchievementDefinition, userAchievement: UserAchievement) {
    Stack() {
      // 背景内容（模糊）
      Row() {
        // 左侧图标
        Column() {
          Text(definition.icon).fontSize(24)
        }
        .width(52)
        .height(52)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(26)
        .justifyContent(FlexAlign.Center)

        // 中间内容
        Column() {
          Text(definition.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(definition.description)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .opacity(0.4)

      // 锁定标签
      Row() {
        Text('🔒')
          .fontSize(12)
        Text('未解锁')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 4 })
      }
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor($r('app.color.card_highlight'))
      .borderRadius(12)
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }
}
