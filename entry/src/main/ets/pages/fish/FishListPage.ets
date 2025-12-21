// 鱼种列表页面 - 手动实现一镜到底过渡动画
import { router, curves, display } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'

// 存储图片位置信息
interface ImagePosition {
  x: number
  y: number
}

@Entry
@Component
struct FishListPage {
  @State fishes: FishSpecies[] = []
  @State filteredFishes: FishSpecies[] = []
  @State categories: string[] = []
  @State totalCount: number = 0
  @State selectedCategory: string = '全部'
  @State hotCategories: string[] = ['全部', '新手推荐', '小型鱼', '中大型鱼', '灯科鱼', '鼠鱼']
  // 一镜到底动效相关
  @State isDetailShow: boolean = false
  @State selectedFishId: number = -1
  @State selectedFish: FishSpecies | null = null
  @State isFavorite: boolean = false
  @State favoriteScale: number = 1.0
  @State addButtonScale: number = 1.0
  // 手动过渡动画状态
  @State isAnimating: boolean = false
  @State showHeroImage: boolean = false  // 控制详情页大图显示
  @State transitionImageWidth: number = 56
  @State transitionImageHeight: number = 56
  @State transitionImageX: number = 0
  @State transitionImageY: number = 0
  @State transitionImageRadius: number = 12
  @State detailContentOpacity: number = 0
  @State detailContentTranslateY: number = 50  // 详情页内容Y轴偏移
  @State listContentOpacity: number = 1
  @State infoSectionMarginTop: number = -16  // 基本信息区域的顶部margin，动画时向上延伸
  // 目标位置（详情页大图）
  private targetWidth: number = 0
  private targetHeight: number = 400
  private targetX: number = 0
  private targetY: number = 0
  // 源位置（列表小图）
  private sourceX: number = 0
  private sourceY: number = 0
  // 存储每个图片的位置
  private imagePositions: Map<number, ImagePosition> = new Map()
  // 列表图片圆角
  private listImageRadius: number = 12

  aboutToAppear() {
    this.loadData()
  }

  loadData() {
    this.fishes = fishStore.getAllFishes()
    this.filteredFishes = this.fishes
    this.categories = fishStore.getCategories()
    this.totalCount = this.fishes.length
  }

  filterByCategory(category: string) {
    this.selectedCategory = category
    if (category === '全部') {
      this.filteredFishes = this.fishes
    } else if (category === '新手推荐') {
      this.filteredFishes = this.fishes.filter((f: FishSpecies): boolean => f.difficulty >= 70)
    } else {
      this.filteredFishes = this.fishes.filter((f: FishSpecies): boolean =>
        f.category === category || f.tags.indexOf(category) >= 0
      )
    }
  }

  getFishesByCategory(category: string): FishSpecies[] {
    return this.filteredFishes.filter((f: FishSpecies): boolean => f.category === category)
  }

  getDisplayCategories(): string[] {
    const cats: string[] = []
    this.categories.forEach((cat: string) => {
      if (this.getFishesByCategory(cat).length > 0) {
        cats.push(cat)
      }
    })
    return cats
  }

  // 关闭详情返回列表
  onDetailBack(): void {
    // 隐藏详情页大图，显示过渡图片
    this.showHeroImage = false
    this.isDetailShow = false
    this.isAnimating = true

    // 设置过渡图片初始状态（从大图位置开始）
    this.transitionImageWidth = this.targetWidth
    this.transitionImageHeight = this.targetHeight
    this.transitionImageX = this.targetX
    this.transitionImageY = this.targetY
    this.transitionImageRadius = this.listImageRadius  // 保持圆角12

    // 反向动画：从大图回到小图位置
    this.getUIContext()?.animateTo({
      duration: 300,
      curve: Curve.EaseIn
    }, () => {
      this.transitionImageWidth = 56
      this.transitionImageHeight = 56
      this.transitionImageX = this.sourceX
      this.transitionImageY = this.sourceY
      this.transitionImageRadius = this.listImageRadius
      this.listContentOpacity = 1
    })

    // 动画结束后清理状态
    setTimeout(() => {
      this.isAnimating = false
      this.selectedFishId = -1
      // 重置详情内容状态（从上往下的初始位置）
      this.detailContentOpacity = 0
      this.detailContentTranslateY = -50
      this.infoSectionMarginTop = -16  // 重置为初始值
    }, 300)
  }

  // 全屏模态页面内容（已废弃，使用 DetailContentOverlay 替代）

  build() {
    Stack() {
      // 主列表内容
      Column() {
        this.HeaderSection()
        this.HotCategoriesSection()
        this.StatsSection()
        Scroll() {
          Column() {
            ForEach(this.getDisplayCategories(), (category: string) => {
              this.CategorySection(category)
            })
          }
          .width('100%')
          .padding({ bottom: 100 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))
      .opacity(this.listContentOpacity)

      // 详情页背景层（在过渡图片下面）
      if (this.isDetailShow) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor($r('app.color.background'))
          .opacity(this.detailContentOpacity)
      }

      // 过渡动画图片层
      if (this.isAnimating && this.selectedFish && this.selectedFish.imageUrl) {
        Image($r(`app.media.${this.selectedFish.imageUrl}`))
          .width(this.transitionImageWidth)
          .height(this.transitionImageHeight)
          .objectFit(ImageFit.Cover)
          .borderRadius(this.transitionImageRadius)
          .position({ x: this.transitionImageX, y: this.transitionImageY })
      }

      // 详情页内容层（在过渡图片上面）- 文字介绍、基本信息等
      if (this.isDetailShow) {
        Column() {
          this.DetailContentOverlay()
        }
        .width('100%')
        .height('100%')
        .opacity(this.detailContentOpacity)
        .translate({ y: this.detailContentTranslateY })
      }
    }
    .width('100%')
    .height('100%')
  }

  // 详情页内容覆盖层（在过渡图片上面）
  @Builder
  DetailContentOverlay() {
    Stack() {
      Column() {
        Scroll() {
          Column() {
            this.HeroWithInfoSection()  // 合并后的组件
            this.DifficultySection()
            this.FeedingSection()
            this.CompatibilitySection()
          }
          .width('100%')
          .padding({ bottom: 100 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')

      this.DetailHeaderOverlay()
      this.DetailAddButton()
    }
    .width('100%')
    .height('100%')
  }

  // 合并的文字介绍和基本信息组件（作为整体淡入）
  @Builder
  HeroWithInfoSection() {
    Column() {
      // Hero 区域（图片占位 + 渐变 + 文字介绍）
      Stack() {
        // 详情页大图 - 动画过程中隐藏，等过渡图片到位后再显示
        if (this.selectedFish && this.selectedFish.imageUrl && this.showHeroImage) {
          Image($r(`app.media.${this.selectedFish.imageUrl}`))
            .width('100%')
            .height(400)
            .objectFit(ImageFit.Cover)
        } else if (this.selectedFish && !this.selectedFish.imageUrl) {
          Column() {
            Text(this.selectedFish.icon).fontSize(80)
          }
          .width('100%')
          .height(400)
          .backgroundColor($r('app.color.card_highlight'))
          .justifyContent(FlexAlign.Center)
        } else {
          // 占位区域，保持布局
          Column()
            .width('100%')
            .height(400)
        }

        Column()
          .width('100%')
          .height(400)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [['#11211730', 0], ['#11211760', 0.4], ['#112117', 0.85]]
          })

        if (this.selectedFish) {
          Column() {
            Text(this.selectedFish.waterType)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.background'))
              .backgroundColor($r('app.color.primary'))
              .padding({ left: 12, right: 12, top: 4, bottom: 4 })
              .borderRadius(12)

            Text(this.selectedFish.name)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 8 })

            Text(this.selectedFish.scientificName)
              .fontSize(16)
              .fontColor('#ffffffb0')
              .fontStyle(FontStyle.Italic)
              .margin({ top: 4 })

            Row() {
              ForEach(this.selectedFish.tags, (tag: string) => {
                Text(tag)
                  .fontSize(10)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .backgroundColor('#36e27b30')
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .borderRadius(12)
                  .margin({ right: 8 })
              })
            }
            .margin({ top: 12 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 16, right: 16, bottom: 24 })
          .position({ x: 0, y: 280 })
        }
      }
      .width('100%')
      .height(400)

      // 基本信息区域 - 使用负margin让背景向上延伸覆盖交界处
      if (this.selectedFish) {
        Column() {
          Text('基本信息')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 16 })

          Column() {
            Row() {
              this.InfoCard('💧', '水质类型', this.selectedFish.waterType)
              this.InfoCard('📏', '成体大小', this.selectedFish.adultSize)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            Row() {
              this.InfoCard('🐟', '最小鱼缸', this.selectedFish.minTankSize)
              this.InfoCard('🌡️', '温度范围', this.selectedFish.temperatureRange)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ top: 12 })

            Row() {
              this.InfoCard('🧪', 'pH范围', this.selectedFish.phRange)
              this.InfoCard('⏳', '寿命', this.selectedFish.lifespan)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ top: 12 })

            Row() {
              Column() {
                Text('😊').fontSize(24)
              }
              .width(40)
              .height(40)
              .backgroundColor('#36e27b20')
              .borderRadius(20)
              .justifyContent(FlexAlign.Center)

              Column() {
                Text('性格特点')
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                Text(this.selectedFish.temperament)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 16 })
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)
            .margin({ top: 12 })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 40 })
        .margin({ top: this.infoSectionMarginTop })  // 动画控制的margin
        .backgroundColor($r('app.color.background'))
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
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
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        // 只有在列表状态时才响应返回
        if (!this.isDetailShow) {
          router.back()
        }
      })

      Column() {
        Text('鱼种百科')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('查看各类观赏鱼信息')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)

      Row() {
        Text('🔍')
          .fontSize(20)
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  HotCategoriesSection() {
    Column() {
      Text('热门分类')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Scroll() {
        Row() {
          ForEach(this.hotCategories, (cat: string) => {
            this.CategoryChip(cat, this.selectedCategory === cat)
          })
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
  }

  @Builder
  CategoryChip(label: string, isSelected: boolean) {
    Text(label)
      .fontSize(14)
      .fontWeight(isSelected ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(isSelected ? $r('app.color.background') : $r('app.color.text_primary'))
      .backgroundColor(isSelected ? $r('app.color.primary') : $r('app.color.surface'))
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(16)
      .margin({ right: 10 })
      .onClick(() => {
        this.filterByCategory(label)
      })
  }

  @Builder
  StatsSection() {
    Row() {
      Column() {
        Text(this.filteredFishes.length.toString())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
        Text('当前筛选')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
      }
      .width('48%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)

      Column() {
        Text(this.totalCount.toString())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('鱼种总数')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
      }
      .width('48%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  CategorySection(category: string) {
    Column() {
      Text(category)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ top: 24, bottom: 12 })

      ForEach(this.getFishesByCategory(category), (fish: FishSpecies) => {
        this.FishCardItem(fish)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  FishCardItem(fish: FishSpecies) {
    Row() {
      // 左侧图片
      if (fish.imageUrl && fish.imageUrl.length > 0) {
        // 动画过程中隐藏选中的图片
        if (!(this.isAnimating && this.selectedFishId === fish.id)) {
          Image($r(`app.media.${fish.imageUrl}`))
            .width(56)
            .height(56)
            .objectFit(ImageFit.Cover)
            .borderRadius(this.listImageRadius)
            .alt($r('app.media.startIcon'))
            .onAreaChange((oldValue: Area, newValue: Area) => {
              // 记录图片在窗口中的位置
              const pos: ImagePosition = {
                x: newValue.globalPosition.x as number,
                y: newValue.globalPosition.y as number
              }
              this.imagePositions.set(fish.id, pos)
            })
            .onClick(() => {
              this.onImageClicked(fish)
            })
        } else {
          // 占位，保持布局稳定
          Column()
            .width(56)
            .height(56)
        }
      } else {
        Column() {
          Text(fish.icon).fontSize(28)
        }
        .width(56)
        .height(56)
        .backgroundColor('#36e27b20')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.onCardClickedNoImage(fish)
        })
      }

      // 中间信息 - 点击也能打开详情
      Column() {
        Text(fish.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Text(fish.scientificName)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .fontStyle(FontStyle.Italic)
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })
      .onClick(() => {
        this.onImageClicked(fish)
      })

      // 右侧箭头
      Text('›')
        .fontSize(24)
        .fontColor($r('app.color.text_secondary'))
        .onClick(() => {
          this.onImageClicked(fish)
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 点击图片时触发，使用记录的位置
  onImageClicked(fish: FishSpecies): void {
    this.selectedFishId = fish.id
    this.selectedFish = fish
    this.isFavorite = false

    // 获取屏幕宽度
    const displayWidth = px2vp(display.getDefaultDisplaySync().width)
    this.targetWidth = displayWidth

    // 从记录中获取图片位置
    const pos = this.imagePositions.get(fish.id)
    if (pos) {
      this.sourceX = pos.x
      this.sourceY = pos.y
    } else {
      // 如果没有记录，使用估算位置
      this.sourceX = 32
      this.sourceY = 300
    }

    this.startTransitionAnimation()
  }

  // 点击非图片区域时，使用估算位置
  onCardClickedNoImage(fish: FishSpecies): void {
    this.selectedFishId = fish.id
    this.selectedFish = fish
    this.isFavorite = false

    // 获取屏幕宽度
    const displayWidth = px2vp(display.getDefaultDisplaySync().width)
    this.targetWidth = displayWidth

    // 使用估算位置（无法获取精确位置）
    this.sourceX = 32
    this.sourceY = 300

    this.startTransitionAnimation()
  }

  // 执行过渡动画
  startTransitionAnimation(): void {
    // 设置初始过渡状态 - 从列表小图位置开始
    this.transitionImageWidth = 56
    this.transitionImageHeight = 56
    this.transitionImageX = this.sourceX
    this.transitionImageY = this.sourceY
    this.transitionImageRadius = this.listImageRadius  // 使用列表图片的圆角（12px）

    // 目标位置
    this.targetX = 0
    this.targetY = 0

    // 开始动画前：显示过渡图片，不隐藏列表，隐藏详情页大图
    this.isAnimating = true
    this.showHeroImage = false  // 隐藏详情页大图
    this.listContentOpacity = 1  // 保持列表可见
    this.detailContentOpacity = 0
    this.detailContentTranslateY = -50  // 详情页内容初始在上方
    this.infoSectionMarginTop = -16  // 初始向上延伸覆盖交界处
    this.isDetailShow = true  // 同时显示详情页

    // 同步执行：图片放大 + 详情内容从上往下淡入
    this.getUIContext()?.animateTo({
      duration: 300,
      curve: Curve.EaseOut
    }, () => {
      // 图片放大动画
      this.transitionImageWidth = this.targetWidth
      this.transitionImageHeight = this.targetHeight
      this.transitionImageX = this.targetX
      this.transitionImageY = this.targetY
      this.transitionImageRadius = this.listImageRadius  // 保持圆角不变
      // 详情内容从上往下淡入
      this.detailContentOpacity = 1
      this.detailContentTranslateY = 0
      // 基本信息区域margin恢复正常
      this.infoSectionMarginTop = 0
      // 列表淡出
      this.listContentOpacity = 0
    })

    // 动画结束后：显示详情页大图，隐藏过渡图片
    setTimeout(() => {
      this.showHeroImage = true  // 显示详情页大图
      this.isAnimating = false   // 隐藏过渡图片
    }, 300)
  }


  @Builder
  DetailHeaderOverlay() {
    Row() {
      Row() {
        Text('‹')
          .fontSize(28)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
      }
      .width(40)
      .height(40)
      .backgroundColor('#00000040')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.onDetailBack()
      })

      Row() {
        Text(this.isFavorite ? '❤️' : '🤍')
          .fontSize(20)
          .scale({ x: this.favoriteScale, y: this.favoriteScale })
          .animation({ curve: curves.springMotion(0.4, 0.7) })
      }
      .width(40)
      .height(40)
      .backgroundColor('#00000040')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.favoriteScale = 0.6
        setTimeout(() => {
          this.isFavorite = !this.isFavorite
          this.favoriteScale = 1.3
          setTimeout(() => {
            this.favoriteScale = 1.0
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 16, right: 16, top: 48 })
    .position({ x: 0, y: 0 })
  }

  // HeroSection 和 BasicInfoSection 已合并到 HeroWithInfoSection

  @Builder
  InfoCard(icon: string, label: string, value: string) {
    Column() {
      Text(icon).fontSize(24).fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 4 })
    }
    .width('48%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  DifficultySection() {
    if (this.selectedFish) {
      Column() {
        Row() {
          Text('新手友好度')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(`${this.selectedFish.difficulty}%`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(12)
            .backgroundColor($r('app.color.icon_bg'))
            .borderRadius(6)
          Row()
            .width(`${this.selectedFish.difficulty}%`)
            .height(12)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(6)
        }
        .width('100%')
        .margin({ top: 12 })

        Text(this.selectedFish.description)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 12 })
      }
      .width('100%')
      .padding(20)
      .margin({ left: 16, right: 16, top: 24 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
  }


  @Builder
  FeedingSection() {
    if (this.selectedFish) {
      Column() {
        Text('喂食建议')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 16 })

        Column() {
          this.FeedingItem('🍽️', '食物类型', this.selectedFish.feedingType, '#3b82f6', true)
          this.FeedingItem('⏰', '喂食频率', this.selectedFish.feedingFrequency, '#a855f7', true)
          this.FeedingItem('🌾', '喂食量', this.selectedFish.feedingAmount, '#f97316', false)
        }
        .width('100%')
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 24 })
      .alignItems(HorizontalAlign.Start)
    }
  }

  @Builder
  FeedingItem(icon: string, label: string, value: string, iconBgColor: string, showDivider: boolean) {
    Column() {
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
          Text(label)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text(value)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })
      }
      .width('100%')
      .padding(16)

      if (showDivider) {
        Divider().color($r('app.color.divider'))
      }
    }
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CompatibilitySection() {
    if (this.selectedFish) {
      Column() {
        Text('混养兼容性')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 16 })

        if (this.selectedFish.compatibleWith.length > 0) {
          Column() {
            Row() {
              Text('✅').fontSize(14)
              Text('推荐混养')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.selectedFish.compatibleWith, (name: string) => {
                this.CompatTag(name, '#36e27b')
              })
            }
          }
          .width('100%')
          .margin({ bottom: 16 })
          .alignItems(HorizontalAlign.Start)
        }

        if (this.selectedFish.cautionWith.length > 0) {
          Column() {
            Row() {
              Text('⚠️').fontSize(14)
              Text('谨慎混养')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.selectedFish.cautionWith, (name: string) => {
                this.CompatTag(name, '#eab308')
              })
            }
          }
          .width('100%')
          .margin({ bottom: 16 })
          .alignItems(HorizontalAlign.Start)
        }

        if (this.selectedFish.incompatibleWith.length > 0) {
          Column() {
            Row() {
              Text('🚫').fontSize(14)
              Text('不建议混养')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.selectedFish.incompatibleWith, (name: string) => {
                this.CompatTag(name, '#ef4444')
              })
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 24 })
      .alignItems(HorizontalAlign.Start)
    }
  }

  @Builder
  CompatTag(name: string, color: string) {
    Text(name)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(color)
      .backgroundColor(color + '20')
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(8)
      .margin({ right: 8, bottom: 8 })
  }

  @Builder
  DetailAddButton() {
    Column() {
      Button() {
        Row() {
          Text('➕').fontSize(18).fontColor($r('app.color.background'))
          Text('添加到我的鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(56)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(16)
      .scale({ x: this.addButtonScale, y: this.addButtonScale })
      .animation({ curve: curves.springMotion(0.35, 0.75) })
      .onClick(() => {
        this.addButtonScale = 0.95
        setTimeout(() => {
          this.addButtonScale = 1.05
          setTimeout(() => {
            this.addButtonScale = 1.0
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
  }
}
