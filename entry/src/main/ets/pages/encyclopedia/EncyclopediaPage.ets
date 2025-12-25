// 百科页 - 查鱼 + 学习 + 混养检查 + 疾病诊断
import { router } from '@kit.ArkUI'
import curves from '@ohos.curves'
import { FishSpecies, fishStore } from '../../model/FishModel'
import { getTagChipBgColor, getTagChipBorderColor, getTagColor } from '../../utils/TagColors'

@Component
export struct EncyclopediaPage {
  @State recommendedFishes: FishSpecies[] = []
  @State showContent: boolean = false // 入场动画控制
  @State searchText: string = ''
  @State selectedCategory: string = '全部'
  @State categories: string[] = ['全部', '小型鱼', '灯科鱼', '慈鲷', '鲶鱼', '虾类', '螺类']

  aboutToAppear() {
    this.recommendedFishes = fishStore.getRecommendedFishes(10)
    // 延迟触发入场动画
    setTimeout(() => {
      this.showContent = true
    }, 50)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          // 顶部占位，留给沉浸式 Header
          Column().height(116)

          if (this.showContent) {
            // 诊断工具 - 玻璃拟态
            Column() {
              this.DiagnosisSection()
            }
            .transition(TransitionEffect.OPACITY
              .combine(TransitionEffect.translate({ y: 20 }))
              .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8) }))

            // 分类选择
            Column() {
              this.CategoriesSection()
            }
            .transition(TransitionEffect.OPACITY
              .combine(TransitionEffect.translate({ y: 20 }))
              .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 100 }))

            // 推荐鱼种
            Column() {
              this.RecommendedSection()
            }
            .transition(TransitionEffect.OPACITY
              .combine(TransitionEffect.translate({ y: 20 }))
              .animation({ duration: 600, curve: curves.springMotion(0.4, 0.8), delay: 200 }))
          }
        }
        .width('100%')
        .padding({ bottom: 100 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      // 沉浸式 Header
      this.HeaderSection()
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HeaderSection() {
    Column() {
      // 状态栏避让
      Column().height(44)

      Row() {
        Column() {
          Text('鱼百科')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('探索水下世界的奥秘')
            .fontSize(13)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Image($r('app.media.avatar_yyb'))
          .width(44)
          .height(44)
          .borderRadius(22)
          .shadow({
            radius: 20,
            color: '#0EA5E940',
            offsetY: 8
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 20 })
    }
    .width('100%')
    .backgroundBlurStyle(BlurStyle.Thin)
    .shadow({
      radius: 30,
      color: '#0000000A',
      offsetY: 4
    })
  }

  @Builder
  DiagnosisSection() {
    Column() {
      Row() {
        Text('诊断工具')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
      }
      .width('100%')
      .margin({ bottom: 16 })

      Row() {
        this.ToolCard('compatibility', '混养检测', '分析鱼种兼容性', $r('app.color.primary_green'))
        this.ToolCard('disease', '疾病诊断', '快速识别症状', $r('app.color.primary_red'))
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 24 })
  }

  @Builder
  ToolCard(type: string, title: string, desc: string, iconColor: Resource) {
    Stack() {
      // 玻璃背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.surface'))
        .backgroundBlurStyle(BlurStyle.Regular)
        .opacity(0.8)

      Column() {
        // 图标圆环
        Stack() {
          Circle({ width: 52, height: 52 })
            .fill(iconColor)
            .opacity(0.15)
          Text(type === 'compatibility' ? '⚖️' : '🩺')
            .fontSize(24)
        }
        .width(52)
        .height(52)

        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 12 })

        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('48%')
    .height(130)
    .borderRadius(24)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .clip(true)
    .onClick(() => {
      if (type === 'compatibility') {
        router.pushUrl({ url: 'pages/tools/CompatibilityCheckPage' })
      } else if (type === 'disease') {
        router.pushUrl({ url: 'pages/tools/DiseaseDiagnosisPage' })
      }
    })
  }

  @Builder
  CategoriesSection() {
    Column() {
      Row() {
        Text('知识分类')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .margin({ bottom: 16 })

      List({ space: 12 }) {
        ForEach(this.categories, (category: string) => {
          ListItem() {
            Text(category)
              .fontSize(14)
              .fontWeight(this.selectedCategory === category ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.selectedCategory === category ? Color.White : $r('app.color.text_secondary'))
              .backgroundColor(this.selectedCategory === category ? $r('app.color.primary_blue') : $r('app.color.surface'))
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .borderRadius(20)
              .borderWidth(1)
              .borderColor(this.selectedCategory === category ? $r('app.color.primary_blue') : $r('app.color.divider'))
              .onClick(() => {
                this.selectedCategory = category
                // 这里可以添加过滤逻辑
              })
          }
        })
      }
      .width('100%')
      .height(40)
      .listDirection(Axis.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  RecommendedSection() {
    Column() {
      Row() {
        Text('推荐鱼种')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text('查看全部')
          .fontSize(13)
          .fontColor($r('app.color.primary_blue'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/fish/FishListPage' })
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      ForEach(this.recommendedFishes, (fish: FishSpecies) => {
        this.FishCard(fish)
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 32 })
  }

  @Builder
  FishCard(fish: FishSpecies) {
    Row() {
      // 鱼种图片/图标
      Stack({ alignContent: Alignment.BottomEnd }) {
        if (fish.imageUrl) {
          Image($r(`app.media.${fish.imageUrl}`))
            .width(90)
            .height(90)
            .objectFit(ImageFit.Cover)
            .borderRadius(20)
            .geometryTransition(`fish_hero_${fish.id}`)
        } else {
          Column() {
            Text(fish.icon).fontSize(36)
          }
          .width(90)
          .height(90)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .geometryTransition(`fish_hero_${fish.id}`)
        }

        // 评分标签
        Row() {
          Text('★')
            .fontSize(10)
            .fontColor($r('app.color.primary_orange'))
          Text(fish.rating.toString())
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ left: 2 })
        }
        .backgroundColor('#00000060')
        .backgroundBlurStyle(BlurStyle.Thin)
        .padding({ left: 6, right: 8, top: 2, bottom: 2 })
        .borderRadius({ topLeft: 12, bottomRight: 20 })
      }

      Column() {
        Row() {
          Text(fish.name)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
          
          Text(fish.category)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
            .backgroundColor($r('app.color.divider'))
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(4)
        }
        .width('100%')

        Row({ space: 6 }) {
          ForEach(fish.tags.slice(0, 2), (tag: string) => {
            Text(tag)
              .fontSize(10)
              .fontColor(getTagColor(tag))
              .backgroundColor(getTagChipBgColor(tag) + '15')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(6)
          })
        }
        .margin({ top: 6 })

        Text(fish.description)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(18)
          .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .margin({ bottom: 16 })
    .shadow({
      radius: 20,
      color: '#00000008',
      offsetY: 8
    })
    .onClick(() => {
      router.pushUrl({
        url: 'pages/fish/FishDetailPage',
        params: { fishId: fish.id }
      })
    })
  }
}
