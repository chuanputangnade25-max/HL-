// 疾病诊断页面
import { router } from '@kit.ArkUI'

// 症状数据类
class SymptomData {
  id: number = 0
  name: string = ''
  icon: string = ''
  isSelected: boolean = false

  constructor(id: number, name: string, icon: string, isSelected: boolean) {
    this.id = id
    this.name = name
    this.icon = icon
    this.isSelected = isSelected
  }
}

@Entry
@Component
struct DiseaseDiagnosisPage {
  @State symptoms: SymptomData[] = [
    new SymptomData(1, '白点', '⚪', true),
    new SymptomData(2, '烂鳍', '🩹', false),
    new SymptomData(3, '眼睛浑浊', '👁️', false),
    new SymptomData(4, '腹部肿胀', '🔴', false),
    new SymptomData(5, '食欲不振', '🍽️', false),
    new SymptomData(6, '行动迟缓', '😴', true),
    new SymptomData(7, '出血', '🩸', false),
    new SymptomData(8, '鳃部异常', '💨', false)
  ]
  @State showResult: boolean = true

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.InstructionSection()
          this.SymptomGridSection()
          this.AnalyzeButton()
          if (this.showResult) {
            this.ResultSection()
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 32 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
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
      .width(48)
      .height(40)
      .justifyContent(FlexAlign.Start)
      .onClick(() => {
        router.back()
      })

      Text('症状检查')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Text('重置')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
        .width(48)
        .onClick(() => {
          this.symptoms.forEach((item) => {
            item.isSelected = false
          })
          this.symptoms = [...this.symptoms]
          this.showResult = false
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  InstructionSection() {
    Text('选择您观察到的鱼只症状，以识别可能的疾病和治疗方法。')
      .fontSize(14)
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
      .margin({ top: 16, bottom: 16 })
  }

  @Builder
  SymptomGridSection() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
      ForEach(this.symptoms, (item: SymptomData, index: number) => {
        this.SymptomCard(item, index)
      })
    }
    .width('100%')
  }

  @Builder
  SymptomCard(symptom: SymptomData, index: number) {
    Stack() {
      Column() {
        Text(symptom.icon)
          .fontSize(28)
          .fontColor(symptom.isSelected ? $r('app.color.primary') : $r('app.color.text_secondary'))
          .margin({ bottom: 8 })
        Text(symptom.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(symptom.isSelected ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      if (symptom.isSelected) {
        Row() {
          Text('✓')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
        }
        .width(20)
        .height(20)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(10)
        .justifyContent(FlexAlign.Center)
        .position({ x: '100%', y: 0 })
        .translate({ x: -28, y: 8 })
      }
    }
    .width('48%')
    .height(100)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .borderWidth(symptom.isSelected ? 2 : 0)
    .borderColor($r('app.color.primary'))
    .margin({ bottom: 12 })
    .onClick(() => {
      this.symptoms[index].isSelected = !this.symptoms[index].isSelected
      this.symptoms = [...this.symptoms]
    })
  }

  @Builder
  AnalyzeButton() {
    Button() {
      Row() {
        Text('🩺').fontSize(18)
        Text('分析症状')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.background'))
          .margin({ left: 8 })
      }
    }
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.primary'))
    .borderRadius(12)
    .margin({ top: 16, bottom: 24 })
    .onClick(() => {
      this.showResult = true
    })
  }

  @Builder
  ResultSection() {
    Column() {
      // 分隔线标题
      Row() {
        Divider().layoutWeight(1).color($r('app.color.divider'))
        Text('诊断结果')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 16, right: 16 })
        Divider().layoutWeight(1).color($r('app.color.divider'))
      }
      .width('100%')
      .margin({ bottom: 24 })

      // 主要诊断卡片
      Column() {
        // 左侧绿色边框
        Row() {
          Column()
            .width(4)
            .height('100%')
            .backgroundColor($r('app.color.primary'))
            .borderRadius(2)

          Column() {
            // 标题和概率
            Row() {
              Column() {
                Row() {
                  Text('白点病')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                  Text('Ich')
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .backgroundColor($r('app.color.icon_bg'))
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .borderRadius(4)
                    .margin({ left: 8 })
                }

                Text('寄生虫感染导致的白色囊肿')
                  .fontSize(14)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              // 概率圆环
              Stack() {
                Progress({ value: 80, total: 100, type: ProgressType.Ring })
                  .width(48)
                  .height(48)
                  .color($r('app.color.primary'))
                  .backgroundColor($r('app.color.icon_bg'))
                  .style({ strokeWidth: 4 })
                Text('80%')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
              }
            }
            .width('100%')

            // 诱因标签
            Column() {
              Text('诱因')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
                .margin({ bottom: 8 })

              Flex({ wrap: FlexWrap.Wrap }) {
                this.TriggerTag('压力')
                this.TriggerTag('温度波动')
                this.TriggerTag('新鱼入缸')
              }
            }
            .width('100%')
            .margin({ top: 16 })
            .alignItems(HorizontalAlign.Start)

            // 治疗建议
            Column() {
              Row() {
                Text('💊').fontSize(16)
                Text('推荐治疗')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.primary'))
                  .margin({ left: 8 })
              }
              .margin({ bottom: 12 })

              this.TreatmentStep(1, '逐渐将水温升至30℃')
              this.TreatmentStep(2, '添加水族盐（1汤匙/20升）')
              this.TreatmentStep(3, '增加水中溶氧量')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#36e27b10')
            .borderRadius(12)
            .margin({ top: 16 })
            .alignItems(HorizontalAlign.Start)

            // 隔离警告
            Row() {
              Text('🦠').fontSize(18)
              Column() {
                Text('建议隔离')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#b45309')
                Text('对缸内其他鱼只具有高度传染性')
                  .fontSize(12)
                  .fontColor('#d97706')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#fef3c720')
            .borderRadius(12)
            .borderWidth(1)
            .borderColor('#fef3c750')
            .margin({ top: 16 })
          }
          .layoutWeight(1)
          .padding({ left: 16, top: 20, right: 20, bottom: 20 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)

      // 更多可能性按钮
      Row() {
        Text('更多可能性...')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))
        Text('▼')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
      .margin({ top: 16 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  TriggerTag(text: string) {
    Text(text)
      .fontSize(12)
      .fontColor($r('app.color.text_secondary'))
      .backgroundColor($r('app.color.icon_bg'))
      .padding({ left: 10, right: 10, top: 6, bottom: 6 })
      .borderRadius(6)
      .margin({ right: 8, bottom: 8 })
  }

  @Builder
  TreatmentStep(step: number, text: string) {
    Row() {
      Text(step.toString())
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
        .width(20)
        .height(20)
        .textAlign(TextAlign.Center)
        .backgroundColor('#36e27b30')
        .borderRadius(10)

      Text(text)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .margin({ left: 12 })
    }
    .width('100%')
    .margin({ bottom: 10 })
  }
}
