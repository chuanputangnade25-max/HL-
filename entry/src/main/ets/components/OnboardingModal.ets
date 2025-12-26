// 新手引导弹窗组件 - 玻璃拟态风格
import { curves } from '@kit.ArkUI'

// 引导页数据类
class OnboardingPageData {
  icon: string = ''
  image: string = ''
  title: string = ''
  description: string = ''

  constructor(icon: string, image: string, title: string, description: string) {
    this.icon = icon
    this.image = image
    this.title = title
    this.description = description
  }
}

@Component
export struct OnboardingModal {
  @Link visible: boolean
  @State currentIndex: number = 0
  @State cardScale: number = 0.8
  @State cardOpacity: number = 0
  onClose?: () => void

  private pages: OnboardingPageData[] = [
    new OnboardingPageData('🐠', 'onboarding_welcome', '欢迎使用养鱼宝', '专业的水族箱管理助手，让养鱼变得简单有趣'),
    new OnboardingPageData('🐟', 'onboarding_aquarium', '智能鱼缸管理', '轻松添加鱼缸、记录鱼只信息，一目了然掌握水族状态'),
    new OnboardingPageData('⏰', 'onboarding_reminder', '贴心养护提醒', '喂食、换水、水质检测，智能提醒不遗漏每个养护细节'),
    new OnboardingPageData('💬', 'onboarding_ai', '智能语音助手', '点击气泡获取养鱼知识，长按语音搜索鱼种和疾病信息')
  ]

  aboutToAppear(): void {
    setTimeout(() => {
      animateTo({ duration: 500, curve: curves.springMotion(0.5, 0.8) }, () => {
        this.cardScale = 1
        this.cardOpacity = 1
      })
    }, 100)
  }

  private close(): void {
    animateTo({ duration: 250, curve: Curve.EaseOut }, () => {
      this.cardScale = 0.9
      this.cardOpacity = 0
    })
    setTimeout(() => {
      this.visible = false
      if (this.onClose) {
        this.onClose()
      }
    }, 250)
  }

  private nextPage(): void {
    if (this.currentIndex < this.pages.length - 1) {
      this.currentIndex++
    } else {
      this.close()
    }
  }

  build() {
    if (this.visible) {
      Stack() {
        // 遮罩层 - 普通半透明
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#00000060')

        // 玻璃拟态卡片
        Column() {
          // 跳过按钮
          Row() {
            Blank()
            if (this.currentIndex < this.pages.length - 1) {
              Text('跳过')
                .fontSize(13)
                .fontColor('#9eb7a8')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(12)
                .backgroundColor('#36e27b15')
                .onClick(() => this.close())
            }
          }
          .width('100%')
          .padding({ right: 12, top: 12 })

          // Swiper 轮播
          Swiper() {
            ForEach(this.pages, (page: OnboardingPageData) => {
              Column() {
                // 图片区域 - 长方形玻璃拟态
                Column() {
                  Image($rawfile(`${page.image}.png`))
                    .width('100%')
                    .height('100%')
                    .objectFit(ImageFit.Contain)
                }
                .width('90%')
                .height(120)
                .justifyContent(FlexAlign.Center)
                .borderRadius(16)
                .backgroundBlurStyle(BlurStyle.Thin)
                .backgroundColor('#36e27b20')
                .borderWidth(1)
                .borderColor('#36e27b30')
                .margin({ bottom: 20 })

                // 标题
                Text(page.title)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ bottom: 8 })

                // 描述
                Text(page.description)
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .textAlign(TextAlign.Center)
                  .lineHeight(20)
                  .padding({ left: 16, right: 16 })
              }
              .width('100%')
            })
          }
          .index(this.currentIndex)
          .indicator(false)
          .loop(false)
          .onChange((index: number) => this.currentIndex = index)
          .height(240)

          // 页面指示器
          Row() {
            ForEach(this.pages, (page: OnboardingPageData, index: number) => {
              Column()
                .width(this.currentIndex === index ? 20 : 6)
                .height(6)
                .backgroundColor(this.currentIndex === index ? $r('app.color.primary') : '#36e27b40')
                .borderRadius(3)
                .margin({ left: 3, right: 3 })
                .animation({ duration: 300, curve: curves.springMotion(0.5, 0.8) })
            })
          }
          .margin({ top: 16, bottom: 20 })

          // 玻璃拟态按钮
          Column() {
            Text(this.currentIndex === this.pages.length - 1 ? '开始使用' : '下一步')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
          }
          .width('80%')
          .height(44)
          .justifyContent(FlexAlign.Center)
          .borderRadius(22)
          .backgroundBlurStyle(BlurStyle.Thin)
          .backgroundColor('#36e27b20')
          .borderWidth(1)
          .borderColor('#36e27b40')
          .onClick(() => this.nextPage())

          Column().height(16)
        }
        .width('85%')
        .borderRadius(24)
        .backgroundBlurStyle(BlurStyle.Regular)
        .backgroundColor('#1C2E2490')
        .borderWidth(1)
        .borderColor($r('app.color.divider'))
        .padding({ bottom: 12 })
        .scale({ x: this.cardScale, y: this.cardScale })
        .opacity(this.cardOpacity)
        .shadow({ radius: 40, color: '#00000040', offsetY: 12 })
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }
}
