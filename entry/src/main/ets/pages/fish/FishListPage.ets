// 鱼种列表页面 - 手动实现一镜到底过渡动画
import { router, curves, display } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { FishSpecies, fishStore } from '../../model/FishModel'
import { AquariumData, AquariumFish, aquariumStore } from '../../model/AquariumModel'
import { getTagChipBgColor, getTagChipBorderColor, getTagColor } from '../../utils/TagColors'

// 存储图片位置信息
interface ImagePosition {
  x: number
  y: number
}

// 兼容性检查结果
interface CompatibilityResult {
  tag: string
  color: string
  isCompatible: boolean
}

// LazyForEach 数据源类
class FishDataSource implements IDataSource {
  private fishes: FishSpecies[] = []
  private listeners: DataChangeListener[] = []

  constructor(fishes: FishSpecies[]) {
    this.fishes = fishes
  }

  totalCount(): number {
    return this.fishes.length
  }

  getData(index: number): FishSpecies {
    return this.fishes[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }

  // 更新数据
  updateData(fishes: FishSpecies[]): void {
    this.fishes = fishes
    this.notifyDataReload()
  }

  // 通知数据重新加载
  notifyDataReload(): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataReloaded()
    })
  }
}

// 动画常量
const PULL_DOWN_THRESHOLD: number = 120  // 触发继续下拉的阈值
const MENU_DOWN_Y_MAX: number = 15       // 菜单最大下移距离
const TITLE_DOWN_Y_MAX: number = 25      // 标题最大下移距离
const TITLE_SCALE_MAX: number = 1.08     // 标题最大缩放值
const ANIMATE_DURATION_DRAG: number = 400
const ANIMATE_DURATION_BACK: number = 250

@Entry
@Component
struct FishListPage {
  @State fishes: FishSpecies[] = []
  @State filteredFishes: FishSpecies[] = []
  @State categories: string[] = []
  @State totalCount: number = 0
  @State selectedCategory: string = '全部'
  @State hotCategories: string[] = ['全部', '新手推荐', '小型鱼', '中大型鱼', '灯科鱼', '鼠鱼']
  // 懒加载数据源
  private fishDataSource: FishDataSource = new FishDataSource([])

  // 标题下拉缩放动画状态
  @State @Watch('checkContinuePullDown') isExpanded: boolean = true   // 初始为展开状态
  @State @Watch('checkContinuePullDown') isMoving: boolean = false    // 是否正在拖拽
  @State @Watch('checkContinuePullDown') offsetY: number = 0          // Y轴偏移量
  @State @Watch('checkContinuePullDown') atStart: boolean = true      // 列表是否在顶部
  @State listHeightPercent: string = '68%'  // 初始为展开状态的高度
  @State animDuration: number = ANIMATE_DURATION_DRAG
  private downY: number = 0
  private lastMoveY: number = 0
  private throttleStatus: boolean = true

  // 列表项点击回弹动画
  @State pressedFishId: number = -1  // 当前按下的鱼种ID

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

  // 添加到鱼缸弹窗状态
  @State showAddSheet: boolean = false
  @State aquariums: AquariumData[] = []
  @State selectedAquariumId: number = -1
  @State fishCount: number = 1

  // 搜索状态
  @State showSearchBar: boolean = false
  @State searchBarProgress: number = 0
  @State searchText: string = ''

  // 列表淡入淡出动画
  @State listOpacity: number = 1

  // 判断是否处于"继续下拉"状态
  checkContinuePullDown(): boolean {
    return this.isMoving && this.isExpanded && this.offsetY >= PULL_DOWN_THRESHOLD
  }

  // 获取菜单位移
  getMenuTranslateY(): number {
    if (this.checkContinuePullDown()) {
      return Math.min(this.offsetY - PULL_DOWN_THRESHOLD, MENU_DOWN_Y_MAX)
    }
    return 0
  }

  // 获取标题位移
  getTitleTranslateY(): number {
    if (this.checkContinuePullDown()) {
      return Math.min(this.offsetY - PULL_DOWN_THRESHOLD, TITLE_DOWN_Y_MAX)
    }
    return 0
  }

  // 获取标题缩放
  getTitleScale(): number {
    if (this.checkContinuePullDown()) {
      const progress = Math.min((this.offsetY - PULL_DOWN_THRESHOLD) / 100, 1)
      return 1 + progress * (TITLE_SCALE_MAX - 1)
    }
    return 1
  }

  // 节流动画执行
  animateToThrottle(fn: () => void, delay: number): void {
    if (this.throttleStatus) {
      this.getUIContext()?.animateTo({
        duration: this.animDuration,
        curve: Curve.FastOutLinearIn
      }, fn)
      this.throttleStatus = false
      setTimeout(() => {
        this.throttleStatus = true
      }, delay)
    }
  }

  // 处理触摸事件
  handleTouchEvent(event: TouchEvent): void {
    switch (event.type) {
      case TouchType.Down:
        this.downY = event.touches[0].y
        this.lastMoveY = event.touches[0].y
        this.isMoving = true
        this.animDuration = ANIMATE_DURATION_DRAG
        break

      case TouchType.Move:
        const currentY = event.touches[0].y
        const delta = currentY - this.lastMoveY
        this.offsetY = currentY - this.downY

        // 向上滑动：折叠标题
        if (delta < 0) {
          this.animateToThrottle(() => {
            this.listHeightPercent = '82%'
            this.isExpanded = false
          }, 800)
          this.atStart = false
        }

        // 向下滑动且在顶部：展开标题
        if (delta > 0 && this.atStart) {
          this.animateToThrottle(() => {
            this.listHeightPercent = '68%'
            this.isExpanded = true
          }, 800)
        }

        this.lastMoveY = currentY
        break

      case TouchType.Up:
      case TouchType.Cancel:
        this.isMoving = false
        this.animDuration = ANIMATE_DURATION_BACK
        this.offsetY = 0
        break
    }
  }

  aboutToAppear() {
    this.loadData()

    // 接收路由参数 - 支持搜索关键词
    const params = router.getParams() as Record<string, string>
    if (params && params.searchKeyword) {
      // 延迟执行搜索，确保数据已加载
      setTimeout(() => {
        this.searchFish(params.searchKeyword)
      }, 100)
    }
  }

  loadData() {
    this.fishes = fishStore.getAllFishes()
    this.filteredFishes = this.fishes
    this.categories = fishStore.getCategories()
    this.totalCount = this.fishes.length
    // 初始化懒加载数据源
    this.fishDataSource.updateData(this.filteredFishes)
  }

  filterByCategory(category: string) {
    if (this.selectedCategory === category) return
    
    // 淡出动画
    this.getUIContext()?.animateTo({
      duration: 150,
      curve: Curve.EaseOut
    }, () => {
      this.listOpacity = 0
    })

    // 延迟更新数据并淡入
    setTimeout(() => {
      this.selectedCategory = category
      this.searchText = ''  // 清空搜索
      if (category === '全部') {
        this.filteredFishes = this.fishes
      } else if (category === '新手推荐') {
        this.filteredFishes = this.fishes.filter((f: FishSpecies): boolean => f.difficulty >= 70)
      } else {
        this.filteredFishes = this.fishes.filter((f: FishSpecies): boolean =>
          f.category === category || f.tags.indexOf(category) >= 0
        )
      }
      // 更新懒加载数据源
      this.fishDataSource.updateData(this.filteredFishes)

      // 淡入动画
      this.getUIContext()?.animateTo({
        duration: 200,
        curve: Curve.EaseIn
      }, () => {
        this.listOpacity = 1
      })
    }, 150)
  }

  // 切换搜索栏显示
  toggleSearchBar() {
    if (this.showSearchBar) {
      // 关闭动画
      this.getUIContext()?.animateTo({
        duration: 250,
        curve: curves.cubicBezierCurve(0.2, 0, 0, 1)
      }, () => {
        this.searchBarProgress = 0
      })
      setTimeout(() => {
        this.showSearchBar = false
        // 关闭时清空搜索并恢复列表
        if (this.searchText.length > 0) {
          this.searchText = ''
          this.filterByCategory(this.selectedCategory)
        }
      }, 250)
    } else {
      // 打开动画
      this.showSearchBar = true
      this.getUIContext()?.animateTo({
        duration: 300,
        curve: curves.springMotion(0.5, 0.8)
      }, () => {
        this.searchBarProgress = 1
      })
    }
  }

  // 搜索鱼种 - 直接过滤列表
  searchFish(keyword: string) {
    this.searchText = keyword
    if (keyword.trim().length > 0) {
      // 淡出动画
      this.getUIContext()?.animateTo({
        duration: 100,
        curve: Curve.EaseOut
      }, () => {
        this.listOpacity = 0.3
      })

      // 更新数据
      this.filteredFishes = fishStore.searchFishes(keyword)
      this.fishDataSource.updateData(this.filteredFishes)

      // 淡入动画
      this.getUIContext()?.animateTo({
        duration: 150,
        curve: Curve.EaseIn
      }, () => {
        this.listOpacity = 1
      })
    } else {
      // 恢复到当前分类
      this.filterByCategory(this.selectedCategory)
      return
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
        // 标题区域
        Column() {
          // 顶部菜单栏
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
              if (!this.isDetailShow) {
                router.back()
              }
            })

            // 折叠时显示标题
            if (!this.isExpanded) {
              Text('鱼种百科')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
                .margin({ left: 8 })
            } else {
              Blank().layoutWeight(1)
            }

            Stack() {
              Column()
                .width(40)
                .height(40)
                .backgroundColor(this.showSearchBar ? $r('app.color.primary') : $r('app.color.surface'))
                .borderRadius(20)
              Text('🔍')
                .fontSize(18)
            }
            .width(40)
            .height(40)
            .onClick(() => {
              this.toggleSearchBar()
            })
          }
          .width('100%')
          .translate({ y: this.getMenuTranslateY() })
          .animation({ duration: this.animDuration, curve: Curve.FastOutLinearIn })

          // 展开后的大标题
          if (this.isExpanded) {
            Column() {
              Text('鱼种百科')
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text(`共收录 ${this.totalCount} 种观赏鱼`)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .margin({ top: 8 })
            .translate({ y: this.getTitleTranslateY() })
            .scale({ x: this.getTitleScale(), y: this.getTitleScale(), centerX: 0, centerY: 0 })
            .animation({ duration: this.animDuration, curve: Curve.FastOutLinearIn })
          }

          // 搜索框
          if (this.showSearchBar) {
            Row() {
              Text('🔍')
                .fontSize(16)
                .margin({ right: 8 })
                .opacity(0.6)
              TextInput({ placeholder: '搜索鱼种名称、学名...', text: this.searchText })
                .layoutWeight(1)
                .height(36)
                .fontSize(15)
                .backgroundColor(Color.Transparent)
                .placeholderColor($r('app.color.text_secondary'))
                .fontColor($r('app.color.text_primary'))
                .onChange((value: string) => {
                  this.searchFish(value)
                })
              if (this.searchText.length > 0) {
                Text('✕')
                  .fontSize(16)
                  .fontColor($r('app.color.text_secondary'))
                  .onClick(() => {
                    this.searchText = ''
                    this.filterByCategory(this.selectedCategory)
                  })
              }
            }
            .width('100%')
            .height(44 * this.searchBarProgress)
            .padding({ left: 16, right: 16 })
            .backgroundColor($r('app.color.surface'))
            .borderRadius(22)
            .margin({ top: 12 * this.searchBarProgress })
            .opacity(this.searchBarProgress)
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 56, bottom: 12 })

        // 列表区域
        Column() {
          this.HotCategoriesSection()
          this.StatsSection()
          List() {
            LazyForEach(this.fishDataSource, (fish: FishSpecies) => {
              ListItem() {
                this.FishCardItem(fish)
              }
            }, (fish: FishSpecies) => fish.id.toString())
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .cachedCount(5)
          .padding({ left: 16, right: 16 })
          .opacity(this.listOpacity)
          .onReachStart(() => {
            this.atStart = true
          })
        }
        .width('100%')
        .layoutWeight(1)
        .onTouch((event: TouchEvent) => {
          this.handleTouchEvent(event)
        })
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
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(getTagColor(tag))
                  .backgroundColor(getTagChipBgColor(tag))
                  .borderWidth(1)
                  .borderColor(getTagChipBorderColor(tag))
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .borderRadius(999)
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
            this.CategoryChip(cat)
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
  CategoryChip(label: string) {
    Text(label)
      .fontSize(14)
      .fontWeight(this.selectedCategory === label ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(this.selectedCategory === label ? $r('app.color.background') : $r('app.color.text_primary'))
      .backgroundColor(this.selectedCategory === label ? $r('app.color.primary') : $r('app.color.surface'))
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(16)
      .margin({ right: 10 })
      .animation({ duration: 200, curve: Curve.EaseOut })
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
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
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
      // 左侧圆形图片
      if (fish.imageUrl && fish.imageUrl.length > 0) {
        // 动画过程中隐藏选中的图片
        if (!(this.isAnimating && this.selectedFishId === fish.id)) {
          Image($r(`app.media.${fish.imageUrl}`))
            .width(48)
            .height(48)
            .objectFit(ImageFit.Cover)
            .borderRadius(24)  // 圆形
            .alt($r('app.media.startIcon'))
            .onAreaChange((oldValue: Area, newValue: Area) => {
              // 记录图片在窗口中的位置
              const pos: ImagePosition = {
                x: newValue.globalPosition.x as number,
                y: newValue.globalPosition.y as number
              }
              this.imagePositions.set(fish.id, pos)
            })
        } else {
          // 占位，保持布局稳定
          Column()
            .width(48)
            .height(48)
            .borderRadius(24)
        }
      } else {
        Column() {
          Text(fish.icon).fontSize(24)
        }
        .width(48)
        .height(48)
        .backgroundColor('#36e27b20')
        .borderRadius(24)  // 圆形
        .justifyContent(FlexAlign.Center)
      }

      // 中间信息
      Column() {
        Text(fish.name)
          .fontSize(15)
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
      .margin({ left: 12 })

      // 分类标签
      Text(fish.category)
        .fontSize(11)
        .fontColor($r('app.color.primary'))
        .backgroundColor('#36e27b20')
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .borderRadius(12)

      // 右侧箭头
      Text('›')
        .fontSize(22)
        .fontColor($r('app.color.text_secondary'))
        .margin({ left: 8 })
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(28)  // 胶囊样式
    .margin({ bottom: 8 })
    .scale({
      x: this.pressedFishId === fish.id ? 0.97 : 1,
      y: this.pressedFishId === fish.id ? 0.97 : 1
    })
    .animation({ curve: curves.springMotion(0.4, 0.8) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedFishId = fish.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedFishId = -1
      }
    })
    .onClick(() => {
      if (fish.imageUrl && fish.imageUrl.length > 0) {
        this.onImageClicked(fish)
      } else {
        this.onCardClickedNoImage(fish)
      }
    })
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
    .padding({ left: 16, right: 16, top: 56 })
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
            // 重置状态并打开弹窗
            this.fishCount = 1
            this.aquariums = aquariumStore.getAquariums()
            if (this.aquariums.length > 0 && this.selectedAquariumId < 0) {
              this.selectedAquariumId = this.aquariums[0].id
            }
            this.showAddSheet = true
          }, 150)
        }, 100)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
    .bindSheet($$this.showAddSheet, this.AddToAquariumSheetContent(), {
      height: 380,
      dragBar: true,
      showClose: true,
      backgroundColor: $r('app.color.background'),
      title: { title: '添加到鱼缸' }
    })
  }

  @Builder
  AddToAquariumSheetContent() {
    Column() {
      // 选择鱼缸
      Text('选择鱼缸')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      if (this.aquariums.length > 0) {
        Scroll() {
          Row({ space: 12 }) {
            ForEach(this.aquariums, (aquarium: AquariumData) => {
              this.AquariumSelectCard(aquarium, this.checkCompatibility(aquarium))
            }, (aquarium: AquariumData) => aquarium.id.toString())
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .margin({ left: -16, bottom: 16 })
        .padding({ left: 16 })
      } else {
        Column() {
          Text('🐠').fontSize(40)
          Text('暂无鱼缸')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 12 })
          Text('请先创建一个鱼缸')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 16 })
      }

      // 选择数量
      Row() {
        Text('添加数量')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        // 减少按钮
        Column() {
          Text('−')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.fishCount > 1 ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.fishCount > 1) {
            this.fishCount--
          }
        })

        // 数量显示
        Text(`${this.fishCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width(50)
          .textAlign(TextAlign.Center)

        // 增加按钮
        Column() {
          Text('+')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.fishCount++
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 快捷数量选择
      Row() {
        ForEach([1, 3, 5, 10, 20], (count: number) => {
          Text(`${count}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.fishCount === count ? Color.White : $r('app.color.text_secondary'))
            .backgroundColor(this.fishCount === count ? $r('app.color.primary') : $r('app.color.surface'))
            .width(44)
            .height(32)
            .textAlign(TextAlign.Center)
            .borderRadius(10)
            .onClick(() => {
              this.fishCount = count
            })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 12, bottom: 20 })

      // 确认按钮
      Button() {
        Text(`添加 ${this.fishCount} 条到鱼缸`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(52)
      .backgroundColor(this.selectedAquariumId >= 0 ? $r('app.color.primary') : '#1a3d2a')
      .borderRadius(16)
      .enabled(this.selectedAquariumId >= 0)
      .onClick(() => {
        this.addFishToAquarium()
      })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  AquariumSelectCard(aquarium: AquariumData, compatibility: CompatibilityResult) {
    Row() {
      // 选中指示器
      Column() {
        if (this.selectedAquariumId === aquarium.id) {
          Circle()
            .width(12)
            .height(12)
            .fill($r('app.color.primary'))
        }
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .borderWidth(2)
      .borderColor(this.selectedAquariumId === aquarium.id ? $r('app.color.primary') : $r('app.color.text_secondary'))
      .justifyContent(FlexAlign.Center)

      // 鱼缸信息
      Column() {
        Row() {
          Text(aquarium.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          // 兼容性标签
          if (compatibility.tag !== '') {
            Text(compatibility.tag)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor(compatibility.color)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
              .margin({ left: 8 })
          }
        }
        .alignItems(VerticalAlign.Center)

        Row() {
          Text(aquarium.volume)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          Text(' · ')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          Text(`${aquarium.fishCount}只鱼`)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
        }
        .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Blank()

      // 鱼缸类型标签
      Text(aquarium.type)
        .fontSize(11)
        .fontColor($r('app.color.primary'))
        .backgroundColor('#36e27b20')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .borderRadius(6)
    }
    .width(280)
    .padding(14)
    .backgroundColor(this.selectedAquariumId === aquarium.id ? '#36e27b20' : $r('app.color.surface'))
    .borderRadius(14)
    .borderWidth(this.selectedAquariumId === aquarium.id ? 1 : 0)
    .borderColor($r('app.color.primary'))
    .onClick(() => {
      this.selectedAquariumId = aquarium.id
    })
  }

  // 检查当前鱼种与鱼缸中已有鱼种的兼容性
  private checkCompatibility(aquarium: AquariumData): CompatibilityResult {
    if (!this.selectedFish || aquarium.fishes.length === 0) {
      return { tag: '', color: '', isCompatible: true }
    }

    let hasIncompatible = false
    let hasCaution = false

    for (let i = 0; i < aquarium.fishes.length; i++) {
      const existingFish = aquarium.fishes[i]
      const existingFishName = existingFish.name

      // 检查不兼容
      if (this.selectedFish.incompatibleWith.indexOf(existingFishName) !== -1) {
        hasIncompatible = true
        break
      }

      // 检查谨慎混养
      if (this.selectedFish.cautionWith.indexOf(existingFishName) !== -1) {
        hasCaution = true
      }

      // 反向检查：已有鱼种是否与当前鱼种不兼容
      const existingFishData = fishStore.getFishById(existingFish.fishId)
      if (existingFishData) {
        if (existingFishData.incompatibleWith.indexOf(this.selectedFish.name) !== -1) {
          hasIncompatible = true
          break
        }
        if (existingFishData.cautionWith.indexOf(this.selectedFish.name) !== -1) {
          hasCaution = true
        }
      }
    }

    if (hasIncompatible) {
      return { tag: '不建议', color: '#ef4444', isCompatible: false }
    }

    // 检查是否有推荐混养
    let hasCompatible = false
    for (let i = 0; i < aquarium.fishes.length; i++) {
      const existingFishName = aquarium.fishes[i].name
      if (this.selectedFish.compatibleWith.indexOf(existingFishName) !== -1) {
        hasCompatible = true
        break
      }
    }

    if (hasCompatible && !hasCaution) {
      return { tag: '建议', color: '#36e27b', isCompatible: true }
    }

    if (hasCaution) {
      return { tag: '谨慎', color: '#eab308', isCompatible: true }
    }

    return { tag: '', color: '', isCompatible: true }
  }

  // 添加鱼到选中的鱼缸
  private addFishToAquarium(): void {
    if (!this.selectedFish || this.selectedAquariumId < 0) return

    const aquarium = aquariumStore.getAquariumById(this.selectedAquariumId)
    if (!aquarium) return

    // 检查是否已存在该鱼种
    const existingFish = aquarium.fishes.find((f: AquariumFish) => f.fishId === this.selectedFish!.id)
    if (existingFish) {
      // 增加数量
      existingFish.count += this.fishCount
    } else {
      // 添加新鱼种
      const newFish: AquariumFish = new AquariumFish()
      newFish.fishId = this.selectedFish.id
      newFish.name = this.selectedFish.name
      newFish.scientificName = this.selectedFish.scientificName
      newFish.count = this.fishCount
      newFish.category = this.selectedFish.waterType
      newFish.icon = this.selectedFish.icon
      newFish.iconBgColor = '#36e27b'
      newFish.imageUrl = this.selectedFish.imageUrl
      aquarium.fishes.push(newFish)
    }

    // 更新鱼只总数
    aquarium.fishCount = aquarium.getTotalFishCount()

    // 保存更新
    aquariumStore.updateAquarium(aquarium.id, aquarium)

    // 关闭弹窗并提示
    this.showAddSheet = false
    promptAction.showToast({
      message: `已添加 ${this.fishCount} 条${this.selectedFish.name}到${aquarium.name}`,
      duration: 2000
    })
  }
}
