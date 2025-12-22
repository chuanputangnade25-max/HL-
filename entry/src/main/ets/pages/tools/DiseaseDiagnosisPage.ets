// 疾病诊断页面
import { router } from '@kit.ArkUI'

// 症状数据类
class SymptomData {
  id: number = 0
  name: string = ''
  icon: string = ''
  category: string = ''
  isSelected: boolean = false

  constructor(id: number, name: string, icon: string, category: string, isSelected: boolean = false) {
    this.id = id
    this.name = name
    this.icon = icon
    this.category = category
    this.isSelected = isSelected
  }
}

// 疾病诊断结果类
class DiagnosisResult {
  name: string = ''
  englishName: string = ''
  probability: number = 0
  description: string = ''
  causes: string[] = []
  treatments: string[] = []
  isContagious: boolean = false
  contagiousLevel: string = ''
  isolationAdvice: string = ''
  preventions: string[] = []
  recoveryTime: string = ''
  severity: string = '' // 'mild' | 'moderate' | 'severe'

  constructor(
    name: string,
    englishName: string,
    probability: number,
    description: string,
    causes: string[],
    treatments: string[],
    isContagious: boolean,
    contagiousLevel: string,
    isolationAdvice: string,
    preventions: string[],
    recoveryTime: string,
    severity: string
  ) {
    this.name = name
    this.englishName = englishName
    this.probability = probability
    this.description = description
    this.causes = causes
    this.treatments = treatments
    this.isContagious = isContagious
    this.contagiousLevel = contagiousLevel
    this.isolationAdvice = isolationAdvice
    this.preventions = preventions
    this.recoveryTime = recoveryTime
    this.severity = severity
  }
}

@Entry
@Component
struct DiseaseDiagnosisPage {
  @State symptoms: SymptomData[] = [
    // 外观症状
    new SymptomData(1, '白点', '⚪', '外观'),
    new SymptomData(2, '烂鳍', '🩹', '外观'),
    new SymptomData(3, '眼睛浑浊', '👁️', '外观'),
    new SymptomData(4, '腹部肿胀', '🔴', '外观'),
    new SymptomData(5, '体表出血', '🩸', '外观'),
    new SymptomData(6, '鳞片竖起', '🐟', '外观'),
    new SymptomData(7, '体色变淡', '🎨', '外观'),
    new SymptomData(8, '白色絮状物', '☁️', '外观'),
    // 行为症状
    new SymptomData(9, '食欲不振', '🍽️', '行为'),
    new SymptomData(10, '行动迟缓', '😴', '行为'),
    new SymptomData(11, '蹭缸', '💫', '行为'),
    new SymptomData(12, '浮头', '⬆️', '行为'),
    new SymptomData(13, '沉底', '⬇️', '行为'),
    new SymptomData(14, '游姿异常', '🔄', '行为'),
    // 鳃部症状
    new SymptomData(15, '鳃部红肿', '💨', '鳃部'),
    new SymptomData(16, '呼吸急促', '💨', '鳃部'),
    new SymptomData(17, '鳃盖张开', '😮', '鳃部')
  ]
  @State showResult: boolean = false
  @State diagnosisResults: DiagnosisResult[] = []
  @State expandedResultIndex: number = -1
  @State selectedCategory: string = '全部'
  @State currentPageIndex: number = 0

  private categories: string[] = ['全部', '外观', '行为', '鳃部']

  build() {
    Column() {
      this.HeaderSection()
      Scroll() {
        Column() {
          this.InstructionSection()
          this.CategoryTabs()
          this.SymptomGridSection()
          this.AnalyzeButton()
          if (this.showResult && this.diagnosisResults.length > 0) {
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
          this.resetAll()
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  private resetAll(): void {
    this.symptoms.forEach((item) => {
      item.isSelected = false
    })
    this.symptoms = [...this.symptoms]
    this.showResult = false
    this.diagnosisResults = []
    this.expandedResultIndex = 0
  }

  @Builder
  InstructionSection() {
    Column() {
      Row() {
        Text('🔍').fontSize(20)
        Text('智能诊断')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 8 })
      }
      .margin({ bottom: 8 })

      Text('选择您观察到的鱼只症状，系统将分析可能的疾病并提供治疗建议。选择的症状越多，诊断越准确。')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(20)
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .margin({ top: 16, bottom: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  CategoryTabs() {
    Scroll() {
      Row() {
        ForEach(this.categories, (cat: string) => {
          Text(cat)
            .fontSize(13)
            .fontColor(this.selectedCategory === cat ? $r('app.color.background') : $r('app.color.text_secondary'))
            .backgroundColor(this.selectedCategory === cat ? $r('app.color.primary') : $r('app.color.surface'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .borderRadius(20)
            .margin({ right: 8 })
            .onClick(() => {
              this.selectedCategory = cat
            })
        })
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .margin({ bottom: 16 })
  }

  private getFilteredSymptoms(): SymptomData[] {
    if (this.selectedCategory === '全部') {
      return this.symptoms
    }
    return this.symptoms.filter((s: SymptomData) => s.category === this.selectedCategory)
  }

  private getSelectedCount(): number {
    let count = 0
    for (let i = 0; i < this.symptoms.length; i++) {
      if (this.symptoms[i].isSelected) {
        count++
      }
    }
    return count
  }

  // 获取页面索引数组（每页6个症状）
  private getPageIndices(): number[] {
    const filteredSymptoms = this.getFilteredSymptoms()
    const pageCount = Math.ceil(filteredSymptoms.length / 6)
    const indices: number[] = []
    for (let i = 0; i < pageCount; i++) {
      indices.push(i)
    }
    return indices
  }

  // 获取指定页面指定列的症状（每列3个）
  private getPageColumnSymptoms(pageIndex: number, colIndex: number): SymptomData[] {
    const filteredSymptoms = this.getFilteredSymptoms()
    const result: SymptomData[] = []
    const startIndex = pageIndex * 6 + colIndex * 3
    for (let row = 0; row < 3; row++) {
      const index = startIndex + row
      if (index < filteredSymptoms.length) {
        result.push(filteredSymptoms[index])
      }
    }
    return result
  }

  @Builder
  SymptomGridSection() {
    Column() {
      Row() {
        Text('症状列表')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))

        Text(`已选 ${this.getSelectedCount()} 项`)
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(12)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 12 })

      // 使用Swiper实现每次只滑动一页
      Swiper() {
        ForEach(this.getPageIndices(), (pageIndex: number) => {
          // 每页包含2列
          Row() {
            // 左列（3个症状）
            Column() {
              ForEach(this.getPageColumnSymptoms(pageIndex, 0), (item: SymptomData) => {
                this.SymptomCard(item)
              })
            }
            .width('48%')
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Start)

            // 右列（3个症状）
            Column() {
              ForEach(this.getPageColumnSymptoms(pageIndex, 1), (item: SymptomData) => {
                this.SymptomCard(item)
              })
            }
            .width('48%')
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Start)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Top)
        })
      }
      .width('100%')
      .height(348)
      .index(this.currentPageIndex)
      .indicator(this.getPageIndices().length > 1 ?
        new DotIndicator()
          .itemWidth(8)
          .itemHeight(8)
          .selectedItemWidth(20)
          .selectedItemHeight(8)
          .color($r('app.color.divider'))
          .selectedColor($r('app.color.primary'))
        : false)
      .loop(false)
      .onChange((index: number) => {
        this.currentPageIndex = index
      })
    }
    .width('100%')
  }

  @Builder
  SymptomCard(symptom: SymptomData) {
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
    .width('100%')
    .height(104)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .borderWidth(symptom.isSelected ? 2 : 0)
    .borderColor($r('app.color.primary'))
    .margin({ bottom: 8 })
    .onClick(() => {
      const index = this.symptoms.findIndex((s: SymptomData) => s.id === symptom.id)
      if (index >= 0) {
        this.symptoms[index].isSelected = !this.symptoms[index].isSelected
        this.symptoms = [...this.symptoms]
      }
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
    .backgroundColor(this.getSelectedCount() > 0 ? $r('app.color.primary') : '#36e27b50')
    .borderRadius(12)
    .margin({ top: 16, bottom: 24 })
    .enabled(this.getSelectedCount() > 0)
    .onClick(() => {
      this.analyzeDiagnosis()
    })
  }

  private analyzeDiagnosis(): void {
    const selectedSymptoms = this.symptoms.filter((s: SymptomData) => s.isSelected)
    const selectedIds = selectedSymptoms.map((s: SymptomData) => s.id)
    const results: DiagnosisResult[] = []

    // 白点病诊断
    if (selectedIds.includes(1) || selectedIds.includes(11)) {
      let prob = 0
      if (selectedIds.includes(1)) prob += 50 // 白点
      if (selectedIds.includes(11)) prob += 25 // 蹭缸
      if (selectedIds.includes(9)) prob += 10 // 食欲不振
      if (selectedIds.includes(10)) prob += 10 // 行动迟缓
      if (selectedIds.includes(16)) prob += 5 // 呼吸急促
      results.push(new DiagnosisResult(
        '白点病',
        'Ichthyophthirius (Ich)',
        Math.min(prob, 95),
        '由小瓜虫寄生引起的常见疾病，表现为体表出现白色小点',
        ['水温骤变', '新鱼入缸未检疫', '鱼只压力过大', '水质恶化'],
        ['逐渐将水温升至30℃', '添加水族盐（1汤匙/20升）', '使用白点病专用药物', '增加水中溶氧量', '保持水质稳定'],
        true,
        '高',
        '建议立即隔离患病鱼只，防止传染给其他鱼',
        ['新鱼入缸前检疫2周', '保持水温稳定', '避免过度喂食', '定期换水'],
        '7-14天',
        'moderate'
      ))
    }

    // 烂鳍病诊断
    if (selectedIds.includes(2) || selectedIds.includes(5)) {
      let prob = 0
      if (selectedIds.includes(2)) prob += 55 // 烂鳍
      if (selectedIds.includes(5)) prob += 20 // 体表出血
      if (selectedIds.includes(9)) prob += 10 // 食欲不振
      if (selectedIds.includes(10)) prob += 10 // 行动迟缓
      results.push(new DiagnosisResult(
        '烂鳍病',
        'Fin Rot',
        Math.min(prob, 90),
        '细菌感染导致的鳍部腐烂，通常由水质问题引起',
        ['水质恶化', '氨氮超标', '鱼只受伤', '细菌感染'],
        ['改善水质，增加换水频率', '使用抗菌药物', '添加水族盐辅助治疗', '保持水温稳定在26-28℃', '移除可能造成伤害的装饰物'],
        true,
        '中',
        '建议隔离治疗，避免细菌扩散',
        ['保持良好水质', '避免过度拥挤', '定期检测水质参数', '及时处理受伤鱼只'],
        '14-21天',
        'moderate'
      ))
    }

    // 水霉病诊断
    if (selectedIds.includes(8)) {
      let prob = 0
      if (selectedIds.includes(8)) prob += 60 // 白色絮状物
      if (selectedIds.includes(9)) prob += 15 // 食欲不振
      if (selectedIds.includes(10)) prob += 15 // 行动迟缓
      if (selectedIds.includes(5)) prob += 10 // 体表出血
      results.push(new DiagnosisResult(
        '水霉病',
        'Saprolegnia (Cotton Wool Disease)',
        Math.min(prob, 90),
        '真菌感染导致体表出现白色棉絮状物，常发生在受伤部位',
        ['鱼体受伤', '水温过低', '水质恶化', '免疫力下降'],
        ['使用抗真菌药物（如亚甲基蓝）', '提高水温至28℃', '添加水族盐', '改善水质', '用棉签轻轻清除患处霉菌'],
        false,
        '低',
        '水霉病传染性较低，但建议隔离治疗',
        ['避免鱼只受伤', '保持适宜水温', '定期换水', '新鱼检疫'],
        '7-14天',
        'moderate'
      ))
    }

    // 腹水病/松鳞病诊断
    if (selectedIds.includes(4) || selectedIds.includes(6)) {
      let prob = 0
      if (selectedIds.includes(4)) prob += 45 // 腹部肿胀
      if (selectedIds.includes(6)) prob += 40 // 鳞片竖起
      if (selectedIds.includes(9)) prob += 10 // 食欲不振
      if (selectedIds.includes(13)) prob += 5 // 沉底
      results.push(new DiagnosisResult(
        '腹水病/松鳞病',
        'Dropsy',
        Math.min(prob, 85),
        '内脏器官感染导致体液积聚，表现为腹部肿胀和鳞片竖起',
        ['细菌感染', '内脏器官衰竭', '水质长期恶化', '营养不良'],
        ['使用广谱抗生素', '添加泻盐帮助排水', '改善水质', '提供易消化的食物', '保持水温稳定'],
        false,
        '低',
        '腹水病通常不传染，但建议隔离观察',
        ['保持良好水质', '提供均衡营养', '避免过度喂食', '定期观察鱼只状态'],
        '治愈率较低，需长期治疗',
        'severe'
      ))
    }

    // 鳃病诊断
    if (selectedIds.includes(15) || selectedIds.includes(16) || selectedIds.includes(17)) {
      let prob = 0
      if (selectedIds.includes(15)) prob += 40 // 鳃部红肿
      if (selectedIds.includes(16)) prob += 35 // 呼吸急促
      if (selectedIds.includes(17)) prob += 20 // 鳃盖张开
      if (selectedIds.includes(12)) prob += 5 // 浮头
      results.push(new DiagnosisResult(
        '鳃病',
        'Gill Disease',
        Math.min(prob, 90),
        '鳃部感染或寄生虫导致的呼吸困难',
        ['水质恶化', '氨氮超标', '寄生虫感染', '细菌感染'],
        ['改善水质，大量换水', '增加溶氧量', '使用鳃病专用药物', '检查并处理寄生虫', '保持水温稳定'],
        true,
        '中',
        '建议隔离治疗，同时检查整缸水质',
        ['保持良好水质', '定期检测氨氮', '避免过度喂食', '保持适当的养殖密度'],
        '7-14天',
        'severe'
      ))
    }

    // 眼病诊断
    if (selectedIds.includes(3)) {
      let prob = 0
      if (selectedIds.includes(3)) prob += 60 // 眼睛浑浊
      if (selectedIds.includes(9)) prob += 15 // 食欲不振
      if (selectedIds.includes(10)) prob += 15 // 行动迟缓
      results.push(new DiagnosisResult(
        '眼病/蒙眼',
        'Cloudy Eye',
        Math.min(prob, 85),
        '眼睛出现白色浑浊，可能由细菌感染或水质问题引起',
        ['水质恶化', '细菌感染', '营养缺乏', '眼部受伤'],
        ['改善水质', '使用抗菌药物', '补充维生素', '避免强光刺激', '保持水温稳定'],
        false,
        '低',
        '眼病通常不传染，但需要及时治疗',
        ['保持良好水质', '提供均衡营养', '避免尖锐装饰物', '定期观察'],
        '14-21天',
        'mild'
      ))
    }

    // 如果没有匹配到任何疾病，给出通用建议
    if (results.length === 0 && selectedIds.length > 0) {
      results.push(new DiagnosisResult(
        '症状不明确',
        'Unspecified',
        50,
        '根据所选症状无法确定具体疾病，建议继续观察或咨询专业人士',
        ['多种可能原因'],
        ['改善水质', '保持水温稳定', '减少喂食量', '增加溶氧', '继续观察症状变化'],
        false,
        '未知',
        '建议隔离观察',
        ['保持良好水质', '定期观察鱼只状态'],
        '视情况而定',
        'mild'
      ))
    }

    // 按概率排序
    results.sort((a: DiagnosisResult, b: DiagnosisResult) => b.probability - a.probability)
    this.diagnosisResults = results
    this.showResult = true
    this.expandedResultIndex = -1 // 默认全部折叠
  }


  @Builder
  ResultSection() {
    Column() {
      // 分隔线标题
      Row() {
        Divider().layoutWeight(1).color($r('app.color.divider'))
        Text(`诊断结果 (${this.diagnosisResults.length}种可能)`)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .padding({ left: 16, right: 16 })
        Divider().layoutWeight(1).color($r('app.color.divider'))
      }
      .width('100%')
      .margin({ bottom: 24 })

      ForEach(this.diagnosisResults, (result: DiagnosisResult, index: number) => {
        this.DiagnosisCard(result, index)
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  DiagnosisCard(result: DiagnosisResult, index: number) {
    Column() {
      Row() {
        // 左侧颜色条
        Column()
          .width(4)
          .height('100%')
          .backgroundColor(this.getSeverityColor(result.severity))
          .borderRadius(2)

        if (this.expandedResultIndex === index) {
          // 展开状态：显示完整内容
          Column() {
            // 标题行
            Row() {
              Column() {
                Row() {
                  Text(result.name)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                  Text(this.getSeverityText(result.severity))
                    .fontSize(10)
                    .fontColor(this.getSeverityColor(result.severity))
                    .backgroundColor(this.getSeverityBgColor(result.severity))
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(4)
                    .margin({ left: 8 })
                }

                Text(result.englishName)
                  .fontSize(11)
                  .fontColor($r('app.color.text_secondary'))
                  .fontStyle(FontStyle.Italic)
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              // 概率圆环
              Stack() {
                Progress({ value: result.probability, total: 100, type: ProgressType.Ring })
                  .width(52)
                  .height(52)
                  .color(this.getProbabilityColor(result.probability))
                  .backgroundColor($r('app.color.icon_bg'))
                  .style({ strokeWidth: 5 })
                Text(`${result.probability}%`)
                  .fontSize(11)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
              }
            }
            .width('100%')

            // 描述
            Text(result.description)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 12 })
              .lineHeight(18)

            // 诱因标签
            Column() {
              Text('可能诱因')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
                .margin({ bottom: 8 })

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(result.causes, (cause: string) => {
                  this.TriggerTag(cause)
                })
              }
            }
            .width('100%')
            .margin({ top: 16 })
            .alignItems(HorizontalAlign.Start)

            // 治疗建议
            Column() {
              Row() {
                Text('💊').fontSize(16)
                Text('治疗方案')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.primary'))
                  .margin({ left: 8 })
              }
              .margin({ bottom: 12 })

              ForEach(result.treatments, (treatment: string, idx: number) => {
                this.TreatmentStep(idx + 1, treatment)
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#36e27b10')
            .borderRadius(12)
            .margin({ top: 16 })
            .alignItems(HorizontalAlign.Start)

            // 预防措施
            Column() {
              Row() {
                Text('🛡️').fontSize(16)
                Text('预防措施')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#3b82f6')
                  .margin({ left: 8 })
              }
              .margin({ bottom: 12 })

              ForEach(result.preventions, (prevention: string) => {
                Row() {
                  Text('•')
                    .fontSize(14)
                    .fontColor('#3b82f6')
                    .width(16)
                  Text(prevention)
                    .fontSize(13)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                }
                .width('100%')
                .margin({ bottom: 6 })
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#3b82f610')
            .borderRadius(12)
            .margin({ top: 12 })
            .alignItems(HorizontalAlign.Start)

            // 恢复时间
            Row() {
              Text('⏱️').fontSize(16)
              Column() {
                Text('预计恢复时间')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_secondary'))
                Text(result.recoveryTime)
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.icon_bg'))
            .borderRadius(12)
            .margin({ top: 12 })

            // 隔离警告
            if (result.isContagious) {
              Row() {
                Text('🦠').fontSize(18)
                Column() {
                  Text(`传染性: ${result.contagiousLevel}`)
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#b45309')
                  Text(result.isolationAdvice)
                    .fontSize(12)
                    .fontColor('#d97706')
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 12 })
                .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#fef3c720')
              .borderRadius(12)
              .borderWidth(1)
              .borderColor('#fef3c750')
              .margin({ top: 12 })
            }

            // 收起按钮
            Row() {
              Text('收起详情')
                .fontSize(13)
                .fontColor($r('app.color.primary'))
              Text('▲')
                .fontSize(10)
                .fontColor($r('app.color.primary'))
                .margin({ left: 4 })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 16 })
            .onClick(() => {
              this.expandedResultIndex = -1
            })
          }
          .layoutWeight(1)
          .padding({ left: 16, top: 16, right: 16, bottom: 16 })
          .alignItems(HorizontalAlign.Start)
        } else {
          // 折叠状态：只显示一行摘要
          Row() {
            Column() {
              Text(result.name)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text(result.englishName)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .fontStyle(FontStyle.Italic)
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Row() {
              Text(this.getSeverityText(result.severity))
                .fontSize(10)
                .fontColor(this.getSeverityColor(result.severity))
                .backgroundColor(this.getSeverityBgColor(result.severity))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(4)

              Text(`${result.probability}%`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.getProbabilityColor(result.probability))
                .margin({ left: 12 })

              Text('▼')
                .fontSize(10)
                .fontColor($r('app.color.primary'))
                .margin({ left: 8 })
            }
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, top: 14, right: 16, bottom: 14 })
          .onClick(() => {
            this.expandedResultIndex = index
          })
        }
      }
      .width('100%')
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }

  private getSeverityColor(severity: string): string {
    if (severity === 'mild') return '#36e27b'
    if (severity === 'moderate') return '#eab308'
    return '#ef4444'
  }

  private getSeverityBgColor(severity: string): string {
    if (severity === 'mild') return '#36e27b20'
    if (severity === 'moderate') return '#eab30820'
    return '#ef444420'
  }

  private getSeverityText(severity: string): string {
    if (severity === 'mild') return '轻度'
    if (severity === 'moderate') return '中度'
    return '严重'
  }

  private getProbabilityColor(probability: number): ResourceColor {
    if (probability >= 70) return '#ef4444'
    if (probability >= 50) return '#eab308'
    return '#36e27b'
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
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
        .margin({ left: 12 })
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ bottom: 10 })
    .alignItems(VerticalAlign.Top)
  }
}
