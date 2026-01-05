/**
 * FloatingTabBar 组件测试页面
 */
import { router } from '@kit.ArkUI'
import {
  FloatingTabBar,
  TabItemConfig,
  SearchCallback,
  BubbleContentProvider,
  FloatingTabTheme
} from 'smartcomponent'

// 测试用的提示内容
const TEST_TIPS: string[] = [
  '这是一个通用的悬浮Tab栏组件',
  '支持玻璃拟态效果和滑动指示器',
  '中间的气泡按钮带有呼吸动画',
  '点击气泡可以显示提示内容',
  '长按气泡可以打开搜索栏',
  '搜索栏支持语音输入回调'
]

@Entry
@Component
struct FloatingTabTestPage {
  @State currentIndex: number = 0
  @State searchKeyword: string = ''
  @State searchResults: string[] = []

  // Tab配置
  private tabItems: TabItemConfig[] = [
    new TabItemConfig('首页', $r('app.media.ic_home'), 0),
    new TabItemConfig('发现', $r('app.media.ic_book'), 1),
    new TabItemConfig('消息', $r('app.media.ic_bell'), 2),
    new TabItemConfig('我的', $r('app.media.ic_person'), 3)
  ]

  // 搜索回调
  private searchCallback: SearchCallback = {
    onSearch: (keyword: string) => {
      console.info('[FloatingTabTest] 搜索关键词:', keyword)
      this.searchKeyword = keyword
      // 模拟搜索结果
      this.searchResults = [
        `搜索结果1: ${keyword}`,
        `搜索结果2: ${keyword}相关`,
        `搜索结果3: 关于${keyword}`
      ]
    },
    onVoiceStart: () => {
      console.info('[FloatingTabTest] 开始语音识别')
    },
    onVoiceEnd: () => {
      console.info('[FloatingTabTest] 结束语音识别')
    }
  }

  // 气泡内容提供者
  private bubbleProvider: BubbleContentProvider = {
    getContent: () => {
      return TEST_TIPS[Math.floor(Math.random() * TEST_TIPS.length)]
    },
    getTitle: () => '组件说明',
    getTitleIcon: () => '💡'
  }

  // 自定义主题
  private customTheme: FloatingTabTheme = new FloatingTabTheme()

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 页面内容
      Column() {
        // 顶部导航栏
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

          Text('FloatingTabBar 测试')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Blank()
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 56, bottom: 12 })

        // 内容区域
        Scroll() {
          Column() {
            // 当前Tab信息
            Column() {
              Text('当前Tab')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ bottom: 8 })

              Text(`Tab ${this.currentIndex}: ${this.tabItems[this.currentIndex].title}`)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)
            .margin({ bottom: 16 })

            // 搜索结果
            if (this.searchKeyword.length > 0) {
              Column() {
                Text('搜索关键词')
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ bottom: 8 })

                Text(this.searchKeyword)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.primary'))
                  .margin({ bottom: 16 })

                ForEach(this.searchResults, (result: string, index: number) => {
                  Row() {
                    Text(`${index + 1}.`)
                      .fontSize(14)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ right: 8 })
                    Text(result)
                      .fontSize(14)
                      .fontColor($r('app.color.text_primary'))
                  }
                  .width('100%')
                  .margin({ bottom: 8 })
                })
              }
              .width('100%')
              .padding(20)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(16)
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 16 })
            }

            // 使用说明
            Column() {
              Text('使用说明')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              this.InstructionItem('1', '点击底部Tab切换页面')
              this.InstructionItem('2', '点击中间气泡显示提示')
              this.InstructionItem('3', '长按气泡打开搜索栏')
              this.InstructionItem('4', '在搜索栏输入关键词搜索')
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)
            .alignItems(HorizontalAlign.Start)
            .margin({ bottom: 120 })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      // 悬浮Tab栏
      FloatingTabBar({
        tabItems: this.tabItems,
        currentIndex: $currentIndex,
        bubbleIcon: $r('app.media.bubble'),
        theme: this.customTheme,
        searchCallback: this.searchCallback,
        bubbleContentProvider: this.bubbleProvider,
        onTabChange: (index: number) => {
          console.info('[FloatingTabTest] 切换到Tab:', index)
        }
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  InstructionItem(num: string, text: string) {
    Row() {
      Column() {
        Text(num)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.background'))
      }
      .width(24)
      .height(24)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)

      Text(text)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .margin({ left: 12 })
    }
    .width('100%')
    .margin({ bottom: 12 })
  }
}
