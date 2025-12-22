// 常见问题页面
import { router } from '@kit.ArkUI'

interface FAQItem {
  question: string
  answer: string
}

@Entry
@Component
struct FAQPage {
  @State expandedIndex: number = -1

  private faqList: FAQItem[] = [
    {
      question: '如何添加新鱼缸？',
      answer: '在首页点击右上角的"+"按钮，填写鱼缸名称、容量等信息即可创建新鱼缸。'
    },
    {
      question: '如何添加鱼到鱼缸？',
      answer: '进入百科页面，选择想要添加的鱼种，点击"添加到我的鱼缸"按钮，选择目标鱼缸和数量即可。'
    },
    {
      question: '混养检测是什么？',
      answer: '混养检测可以分析您鱼缸中不同鱼种之间的兼容性，帮助您避免将不适合混养的鱼放在一起，减少鱼只伤亡。'
    },
    {
      question: '如何设置喂食提醒？',
      answer: '进入提醒页面，点击"+"添加新提醒，选择提醒类型为"喂食"，设置时间和重复周期即可。'
    },
    {
      question: '水质参数的正常范围是多少？',
      answer: 'pH值：6.5-8.0\n温度：24-28°C\n氨氮：0 ppm\n亚硝酸盐：0 ppm\n硝酸盐：<40 ppm\n具体数值因鱼种而异，请参考各鱼种的详情页面。'
    },
    {
      question: '如何记录换水？',
      answer: '在鱼缸详情页面，点击"记录活动"按钮，选择"换水"类型，填写换水量和备注即可记录。'
    },
    {
      question: '疾病诊断功能如何使用？',
      answer: '进入百科页面，点击"疾病诊断"卡片，根据鱼只的症状进行选择，系统会给出可能的疾病和治疗建议。'
    },
    {
      question: '数据会自动同步吗？',
      answer: '目前数据存储在本地设备上，暂不支持云端同步。请注意定期备份重要数据。'
    }
  ]

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          ForEach(this.faqList, (item: FAQItem, index: number) => {
            this.FAQCard(item, index)
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('常见问题')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 16 })
  }

  @Builder
  FAQCard(item: FAQItem, index: number) {
    Column() {
      Row() {
        Column() {
          Text('❓').fontSize(16)
        }
        .width(32)
        .height(32)
        .backgroundColor('#14b8a620')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)

        Text(item.question)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .margin({ left: 12 })

        Text(this.expandedIndex === index ? '▲' : '▼')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .onClick(() => {
        if (this.expandedIndex === index) {
          this.expandedIndex = -1
        } else {
          this.expandedIndex = index
        }
      })

      if (this.expandedIndex === index) {
        Text(item.answer)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(20)
          .width('100%')
          .margin({ top: 12, left: 44 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ top: 12 })
  }
}
