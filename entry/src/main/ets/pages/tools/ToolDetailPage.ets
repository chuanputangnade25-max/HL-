// 工具详情页面
import { router } from '@kit.ArkUI'

// 工具数据类
class ToolData {
  id: string = ''
  name: string = ''
  nameEn: string = ''
  category: string = ''
  icon: string = ''
  iconColor: string = ''
  introduction: string = ''
  frequency: string = ''
  frequencyEn: string = ''
  frequencyTip: string = ''
  steps: StepData[] = []

  constructor(id: string, name: string, nameEn: string, category: string, icon: string, iconColor: string,
    introduction: string, frequency: string, frequencyEn: string, frequencyTip: string, steps: StepData[]) {
    this.id = id
    this.name = name
    this.nameEn = nameEn
    this.category = category
    this.icon = icon
    this.iconColor = iconColor
    this.introduction = introduction
    this.frequency = frequency
    this.frequencyEn = frequencyEn
    this.frequencyTip = frequencyTip
    this.steps = steps
  }
}

class StepData {
  step: number = 0
  title: string = ''
  description: string = ''

  constructor(step: number, title: string, description: string) {
    this.step = step
    this.title = title
    this.description = description
  }
}

// 工具数据存储
const toolsData: Map<string, ToolData> = new Map([
  ['water_test', new ToolData(
    'water_test', '水质检测', 'Water Quality Testing', 'Essentials', '🧪', '#3b82f6',
    '水质检测工具是监测水族箱水质参数的必备工具。它们帮助追踪氨、亚硝酸盐、硝酸盐和pH值，确保为鱼类生态系统提供安全的环境。',
    '每周一次', 'Once a Week',
    '对于已建立的鱼缸，建议在换水前每周检测一次。对于正在养水的新缸，建议每天检测。',
    [
      new StepData(1, '取样', '使用注射器或小心浸入的方式，用测试管取5ml鱼缸水。'),
      new StepData(2, '添加试剂', '垂直滴入指定数量的试剂，确保没有气泡。'),
      new StepData(3, '摇匀等待', '盖上试管盖，剧烈摇晃5-10秒，等待5分钟显色。')
    ]
  )],
  ['temperature', new ToolData(
    'temperature', '温度控制', 'Temperature Control', 'Equipment', '🌡️', '#f97316',
    '温度控制是热带鱼养殖的关键。加热棒和温度计帮助维持稳定的水温，避免温度波动对鱼类造成应激。',
    '每日检查', 'Daily Check',
    '每天观察温度计读数，确保温度在目标范围内。季节变化时需特别注意调整。',
    [
      new StepData(1, '安装加热棒', '将加热棒斜放或垂直放置在水流较好的位置，确保完全浸没。'),
      new StepData(2, '设定温度', '根据鱼种需求设定目标温度，热带鱼通常24-28°C。'),
      new StepData(3, '监测调整', '使用独立温度计验证，根据实际情况微调设定。')
    ]
  )],
  ['cleaning', new ToolData(
    'cleaning', '清洁维护', 'Cleaning & Maintenance', 'Maintenance', '🧹', '#14b8a6',
    '定期清洁是保持水质的重要环节。包括换水、清洗滤材、擦拭缸壁和修剪水草等工作。',
    '每周一次', 'Once a Week',
    '建议每周换水20-30%，每月清洗一次滤材（用原缸水），避免同时进行多项维护。',
    [
      new StepData(1, '准备新水', '提前一天准备好除氯的新水，调整到与缸内相近的温度。'),
      new StepData(2, '抽取旧水', '使用虹吸管抽取底部沉积物和20-30%的旧水。'),
      new StepData(3, '缓慢加水', '沿缸壁缓慢注入新水，避免惊扰鱼只和扬起底砂。')
    ]
  )],
  ['disease', new ToolData(
    'disease', '疾病防治', 'Disease Prevention', 'Health', '💊', '#ef4444',
    '预防胜于治疗。了解常见鱼病症状，保持良好水质，新鱼检疫是防病的关键。',
    '持续观察', 'Continuous',
    '每天喂食时观察鱼只状态，注意异常行为、体色变化、食欲下降等早期症状。',
    [
      new StepData(1, '日常观察', '喂食时仔细观察每条鱼的状态、游姿和食欲。'),
      new StepData(2, '隔离检疫', '发现异常立即隔离，新鱼入缸前检疫1-2周。'),
      new StepData(3, '对症治疗', '确认病症后选择合适药物，按说明用药。')
    ]
  )],
  ['feeding', new ToolData(
    'feeding', '喂食管理', 'Feeding Management', 'Daily Care', '🍽️', '#eab308',
    '科学喂食是养鱼的基础。根据鱼种特性选择合适的饲料，控制喂食量和频率。',
    '每天1-2次', '1-2 Times Daily',
    '每次喂食量以2-3分钟内吃完为宜，宁少勿多。每周可停食一天让鱼只清肠。',
    [
      new StepData(1, '选择饲料', '根据鱼种选择合适的饲料类型（薄片、颗粒、冷冻等）。'),
      new StepData(2, '定时定量', '固定喂食时间，每次少量多次投喂。'),
      new StepData(3, '观察进食', '确保所有鱼都能吃到，及时捞出残饵。')
    ]
  )],
  ['aeration', new ToolData(
    'aeration', '增氧设备', 'Aeration Equipment', 'Equipment', '💨', '#06b6d4',
    '增氧泵通过产生气泡增加水中溶解氧，同时促进水体循环，对高密度养殖尤为重要。',
    '24小时运行', '24/7 Operation',
    '增氧泵建议全天运行。夏季高温或鱼只密度大时，增氧尤为重要。',
    [
      new StepData(1, '选择设备', '根据鱼缸大小选择合适功率的增氧泵。'),
      new StepData(2, '安装气石', '将气石放置在缸底，用吸盘固定，连接气管。'),
      new StepData(3, '调节气量', '调整气泵阀门，控制合适的气泡量。')
    ]
  )],
  ['filtration', new ToolData(
    'filtration', '过滤系统', 'Filtration System', 'Equipment', '🔄', '#6366f1',
    '过滤系统是鱼缸的核心设备，负责物理过滤、生化过滤和化学过滤，维持水质稳定。',
    '24小时运行', '24/7 Operation',
    '过滤器需全天运行，每月用原缸水清洗滤材，避免破坏硝化细菌。',
    [
      new StepData(1, '选择滤材', '合理搭配物理滤材（滤棉）和生化滤材（陶瓷环、细菌屋）。'),
      new StepData(2, '定期维护', '每月清洗滤棉，每3-6个月更换部分滤材。'),
      new StepData(3, '检查流量', '定期检查水泵流量，清理进水口杂物。')
    ]
  )]
])

@Entry
@Component
struct ToolDetailPage {
  @State tool: ToolData | null = null

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params.toolId) {
      this.tool = toolsData.get(params.toolId) || null
    }
    if (!this.tool) {
      this.tool = toolsData.get('water_test') || null
    }
  }

  build() {
    Column() {
      this.HeaderSection()
      if (this.tool) {
        Scroll() {
          Column() {
            this.TitleSection()
            this.IntroductionSection()
            this.FrequencySection()
            this.StepsSection()
          }
          .width('100%')
          .padding({ left: 20, right: 20, bottom: 40 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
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
      .onClick(() => {
        router.back()
      })

      Text('工具详情')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Row() {
        Text('↗')
          .fontSize(20)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 20, right: 20, top: 48, bottom: 8 })
  }

  @Builder
  TitleSection() {
    Column() {
      Row() {
        Text(this.tool!.icon)
          .fontSize(14)
        Text(this.tool!.category)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .margin({ left: 6 })
      }
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#36e27b20')
      .borderRadius(16)

      Text(this.tool!.name)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 12 })

      Text(this.tool!.nameEn)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 16 })
  }

  @Builder
  IntroductionSection() {
    Column() {
      Row() {
        Text('ℹ️')
          .fontSize(20)
          .width(40)
          .height(40)
          .textAlign(TextAlign.Center)
          .backgroundColor('#3b82f620')
          .borderRadius(20)

        Text('工具介绍')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 12 })
      }

      Text(this.tool!.introduction)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(24)
        .margin({ top: 16 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(24)
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 24 })
  }

  @Builder
  FrequencySection() {
    Column() {
      Row() {
        Column() {
          Row() {
            Text('🔄')
              .fontSize(14)
            Text('建议频率')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.background'))
              .margin({ left: 6 })
              .opacity(0.8)
          }

          Text(this.tool!.frequency)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ top: 8 })

          Text(this.tool!.frequencyEn)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .opacity(0.7)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('📅')
          .fontSize(24)
          .width(48)
          .height(48)
          .textAlign(TextAlign.Center)
          .backgroundColor('#11211730')
          .borderRadius(16)
      }
      .width('100%')

      Divider()
        .color('#11211730')
        .margin({ top: 20, bottom: 16 })

      Text(this.tool!.frequencyTip)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.background'))
        .opacity(0.9)
        .lineHeight(22)
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.primary'))
    .borderRadius(24)
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 16 })
  }

  @Builder
  StepsSection() {
    Column() {
      Text('使用方法')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 })

      ForEach(this.tool!.steps, (step: StepData, index: number) => {
        this.StepItem(step, index === this.tool!.steps.length - 1)
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 24 })
  }

  @Builder
  StepItem(step: StepData, isLast: boolean) {
    Row() {
      Column() {
        Text('STEP')
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))

        Text(step.step.toString())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.icon_bg'))
          .borderRadius(16)
          .margin({ top: 4 })

        if (!isLast) {
          Column()
            .width(2)
            .height(40)
            .backgroundColor($r('app.color.divider'))
            .borderRadius(1)
            .margin({ top: 8 })
        }
      }
      .alignItems(HorizontalAlign.Center)

      Column() {
        Text(step.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Text(step.description)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(22)
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16 })
      .padding({ top: 4, bottom: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(VerticalAlign.Top)
    .margin({ bottom: 12 })
  }
}
