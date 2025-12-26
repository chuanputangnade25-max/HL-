// 鱼病数据

export class FishDisease {
  id: number = 0
  name: string = ''
  englishName: string = ''
  icon: string = ''
  description: string = ''
  symptoms: string[] = []
  causes: string[] = []
  treatments: string[] = []
  preventions: string[] = []
  severity: string = ''  // 'mild' | 'moderate' | 'severe'
  isContagious: boolean = false
  recoveryTime: string = ''

  constructor(
    id: number, name: string, englishName: string, icon: string,
    description: string, symptoms: string[], causes: string[],
    treatments: string[], preventions: string[],
    severity: string, isContagious: boolean, recoveryTime: string
  ) {
    this.id = id
    this.name = name
    this.englishName = englishName
    this.icon = icon
    this.description = description
    this.symptoms = symptoms
    this.causes = causes
    this.treatments = treatments
    this.preventions = preventions
    this.severity = severity
    this.isContagious = isContagious
    this.recoveryTime = recoveryTime
  }
}

// 常见鱼病数据
export const fishDiseases: FishDisease[] = [
  new FishDisease(
    1, '白点病', 'Ichthyophthirius (Ich)', '⚪',
    '由小瓜虫寄生引起的常见疾病，表现为体表出现白色小点',
    ['体表白色小点', '蹭缸', '食欲下降', '呼吸急促'],
    ['水温骤变', '新鱼入缸未检疫', '鱼只压力过大', '水质恶化'],
    ['逐渐将水温升至30℃', '添加水族盐（1汤匙/20升）', '使用白点病专用药物', '增加水中溶氧量'],
    ['保持水温稳定', '新鱼检疫', '避免过度拥挤', '定期换水'],
    'moderate', true, '7-14天'
  ),
  new FishDisease(
    2, '烂鳍病', 'Fin Rot', '🩹',
    '细菌感染导致鱼鳍边缘腐烂，常由水质恶化引起',
    ['鳍边缘发白', '鳍逐渐腐烂', '鳍变短', '可能伴有红肿'],
    ['水质恶化', '氨氮过高', '鱼只受伤', '细菌感染'],
    ['改善水质', '使用抗菌药物', '添加水族盐', '隔离治疗'],
    ['保持良好水质', '避免过度拥挤', '定期换水', '避免鱼只受伤'],
    'moderate', false, '2-4周'
  ),
  new FishDisease(
    3, '水霉病', 'Saprolegnia', '☁️',
    '真菌感染导致体表出现白色棉絮状物，常发生在受伤部位',
    ['白色棉絮状物', '体表溃烂', '食欲下降', '行动迟缓'],
    ['鱼只受伤', '水温过低', '水质恶化', '免疫力下降'],
    ['使用甲基蓝', '提高水温', '添加水族盐', '改善水质'],
    ['避免鱼只受伤', '保持适宜水温', '定期换水', '新鱼检疫'],
    'moderate', false, '1-2周'
  ),
  new FishDisease(
    4, '肠炎', 'Enteritis', '🔴',
    '消化系统感染，表现为腹部肿胀、粪便异常',
    ['腹部肿胀', '粪便白色或透明', '食欲不振', '行动迟缓'],
    ['喂食过量', '食物变质', '水质恶化', '细菌感染'],
    ['停食2-3天', '使用肠炎药物', '改善水质', '少量多次喂食'],
    ['定时定量喂食', '使用新鲜饲料', '保持水质', '避免过度喂食'],
    'moderate', false, '1-2周'
  ),
  new FishDisease(
    5, '鳃病', 'Gill Disease', '💨',
    '鳃部感染或寄生虫导致的呼吸困难',
    ['呼吸急促', '鳃盖张开', '鳃部红肿', '浮头'],
    ['水质恶化', '氨氮过高', '寄生虫感染', '细菌感染'],
    ['改善水质', '增加溶氧', '使用杀虫药物', '抗菌治疗'],
    ['保持良好水质', '定期检测水质', '避免过度拥挤', '新鱼检疫'],
    'severe', false, '2-3周'
  ),
  new FishDisease(
    6, '立鳞病', 'Dropsy', '🐟',
    '鳞片竖起如松果状，通常是内脏器官衰竭的表现',
    ['鳞片竖起', '腹部肿胀', '眼睛突出', '行动迟缓'],
    ['细菌感染', '内脏器官衰竭', '水质长期恶化', '免疫力下降'],
    ['隔离治疗', '使用抗菌药物', '添加水族盐', '改善水质'],
    ['保持良好水质', '均衡饮食', '避免压力', '定期观察'],
    'severe', false, '治愈率较低'
  ),
  new FishDisease(
    7, '眼疾', 'Pop Eye', '👁️',
    '眼睛浑浊或突出，可能由细菌感染或水质问题引起',
    ['眼睛浑浊', '眼睛突出', '视力下降', '行动异常'],
    ['细菌感染', '水质恶化', '外伤', '营养不良'],
    ['改善水质', '使用眼部药物', '抗菌治疗', '补充维生素'],
    ['保持水质清洁', '避免外伤', '均衡饮食', '定期换水'],
    'moderate', false, '2-4周'
  ),
  new FishDisease(
    8, '出血病', 'Hemorrhagic Septicemia', '🩸',
    '体表或内脏出血，通常由细菌感染引起',
    ['体表出血点', '鳍基部出血', '食欲下降', '行动迟缓'],
    ['细菌感染', '水质恶化', '应激反应', '免疫力下降'],
    ['隔离治疗', '使用抗菌药物', '改善水质', '减少应激'],
    ['保持水质稳定', '避免温度骤变', '新鱼检疫', '减少压力'],
    'severe', true, '2-3周'
  )
]

// 搜索疾病
export function searchDiseases(keyword: string): FishDisease[] {
  const lowerKeyword = keyword.toLowerCase()
  return fishDiseases.filter(d =>
    d.name.toLowerCase().includes(lowerKeyword) ||
    d.englishName.toLowerCase().includes(lowerKeyword) ||
    d.symptoms.some(s => s.includes(keyword)) ||
    d.description.includes(keyword)
  )
}
