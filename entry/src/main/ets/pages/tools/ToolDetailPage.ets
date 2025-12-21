// 工具详情页面
import { router } from '@kit.ArkUI'

// 设备使用步骤
class EquipmentStepData {
  step: number = 0
  title: string = ''
  description: string = ''

  constructor(step: number, title: string, description: string) {
    this.step = step
    this.title = title
    this.description = description
  }
}

// 设备数据类
class EquipmentData {
  name: string = ''
  description: string = ''
  priceRange: string = ''
  rating: number = 0
  steps: EquipmentStepData[] = []

  constructor(name: string, description: string, priceRange: string, rating: number, steps: EquipmentStepData[] = []) {
    this.name = name
    this.description = description
    this.priceRange = priceRange
    this.rating = rating
    this.steps = steps
  }
}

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
  equipments: EquipmentData[] = []

  constructor(id: string, name: string, nameEn: string, category: string, icon: string, iconColor: string,
    introduction: string, frequency: string, frequencyEn: string, frequencyTip: string, steps: StepData[],
    equipments: EquipmentData[]) {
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
    this.equipments = equipments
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
    ],
    [
      new EquipmentData('pH试纸', '快速测量酸碱度，经济实惠', '10-30元', 3, [
        new EquipmentStepData(1, '取样', '用干净容器取少量鱼缸水'),
        new EquipmentStepData(2, '浸泡', '将试纸浸入水中1-2秒'),
        new EquipmentStepData(3, '比色', '取出后与色卡对比读取pH值')
      ]),
      new EquipmentData('数字pH计', '精确测量pH值，读数直观', '50-200元', 5, [
        new EquipmentStepData(1, '校准', '使用标准液校准pH计'),
        new EquipmentStepData(2, '测量', '将探头浸入水中，等待读数稳定'),
        new EquipmentStepData(3, '清洗', '测量后用纯净水冲洗探头')
      ]),
      new EquipmentData('氨氮测试剂', '检测NH₃/NH₄⁺，新缸必备', '30-80元', 5, [
        new EquipmentStepData(1, '取样', '用测试管取5ml鱼缸水'),
        new EquipmentStepData(2, '滴试剂', '按说明滴入试剂，摇匀'),
        new EquipmentStepData(3, '等待比色', '等待5分钟后与色卡对比')
      ]),
      new EquipmentData('亚硝酸盐测试剂', '检测NO₂⁻，判断硝化系统', '30-80元', 5, [
        new EquipmentStepData(1, '取样', '用测试管取5ml鱼缸水'),
        new EquipmentStepData(2, '滴试剂', '滴入指定数量试剂'),
        new EquipmentStepData(3, '比色读数', '摇匀等待后与色卡对比')
      ]),
      new EquipmentData('多合一测试套装', '一次测多项指标，性价比高', '80-200元', 4, [
        new EquipmentStepData(1, '选择项目', '根据需要选择测试项目'),
        new EquipmentStepData(2, '按说明操作', '按各项目说明分别测试'),
        new EquipmentStepData(3, '记录结果', '记录各项指标数值')
      ])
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
    ],
    [
      new EquipmentData('贴片温度计', '贴在缸外，方便查看', '5-15元', 3, [
        new EquipmentStepData(1, '清洁', '清洁鱼缸外壁贴附位置'),
        new EquipmentStepData(2, '粘贴', '撕开背胶贴在水位线以下'),
        new EquipmentStepData(3, '读数', '观察液晶显示的温度')
      ]),
      new EquipmentData('玻璃温度计', '放入缸内，精确度高', '10-30元', 4, [
        new EquipmentStepData(1, '固定', '用吸盘固定在缸壁'),
        new EquipmentStepData(2, '等待', '等待5分钟让温度稳定'),
        new EquipmentStepData(3, '读数', '平视读取刻度')
      ]),
      new EquipmentData('数字温度计', '数显读数，带探头', '20-60元', 5, [
        new EquipmentStepData(1, '安装探头', '将探头放入水中固定'),
        new EquipmentStepData(2, '固定显示器', '将显示器放在便于观察处'),
        new EquipmentStepData(3, '读数', '直接读取数字显示')
      ]),
      new EquipmentData('恒温加热棒', '自动控温，热带鱼必备', '30-100元', 5, [
        new EquipmentStepData(1, '安装', '斜放或垂直放入水中'),
        new EquipmentStepData(2, '设温', '调节旋钮设定目标温度'),
        new EquipmentStepData(3, '通电', '确保完全浸没后再通电')
      ]),
      new EquipmentData('分体式加热器', '控制器+加热棒分离，大型缸适用', '100-300元', 4, [
        new EquipmentStepData(1, '安装加热棒', '将加热棒放入水中'),
        new EquipmentStepData(2, '连接控制器', '连接温度探头和控制器'),
        new EquipmentStepData(3, '设定温度', '在控制器上设定目标温度')
      ]),
      new EquipmentData('冷水机', '降低水温，夏季/冷水鱼必备', '300-1500元', 3, [
        new EquipmentStepData(1, '连接水管', '连接进出水管到鱼缸'),
        new EquipmentStepData(2, '设定温度', '设定目标制冷温度'),
        new EquipmentStepData(3, '开机运行', '确保水流通畅后开机')
      ])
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
    ],
    [
      new EquipmentData('虹吸管/换水器', '抽水+吸底砂杂质，换水必备', '15-50元', 5, [
        new EquipmentStepData(1, '启动虹吸', '将管子灌满水或快速上下抽动'),
        new EquipmentStepData(2, '吸底砂', '将粗管插入底砂吸取杂质'),
        new EquipmentStepData(3, '排水', '将旧水排入水桶')
      ]),
      new EquipmentData('电动换水器', '自动抽水，大型缸适用', '100-300元', 4, [
        new EquipmentStepData(1, '连接', '连接电源和排水管'),
        new EquipmentStepData(2, '开机抽水', '将吸水头放入缸中开机'),
        new EquipmentStepData(3, '清洁底砂', '移动吸水头清洁底部')
      ]),
      new EquipmentData('磁力刷', '隔着玻璃清洁，日常清洁必备', '20-80元', 4, [
        new EquipmentStepData(1, '配对', '将内外两块磁铁对齐'),
        new EquipmentStepData(2, '擦拭', '移动外侧磁铁擦拭缸壁'),
        new EquipmentStepData(3, '清洗', '使用后清洗刷面')
      ]),
      new EquipmentData('刮藻刀', '去除顽固藻斑', '10-30元', 4, [
        new EquipmentStepData(1, '定位', '找到顽固藻斑位置'),
        new EquipmentStepData(2, '刮除', '用刀片轻轻刮除'),
        new EquipmentStepData(3, '清理', '用虹吸管吸走刮落的藻')
      ]),
      new EquipmentData('去氯剂/水质稳定剂', '去除自来水中的氯', '15-50元', 5, [
        new EquipmentStepData(1, '计量', '按说明计算用量'),
        new EquipmentStepData(2, '添加', '加入新水中搅拌均匀'),
        new EquipmentStepData(3, '等待', '等待几分钟后使用')
      ]),
      new EquipmentData('滤材清洗篮', '方便取出滤材清洗', '20-50元', 3, [
        new EquipmentStepData(1, '取出', '将滤材篮从过滤器取出'),
        new EquipmentStepData(2, '清洗', '用原缸水轻轻冲洗'),
        new EquipmentStepData(3, '放回', '清洗后放回过滤器')
      ])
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
    ],
    [
      new EquipmentData('隔离缸', '病鱼隔离治疗，必备', '30-100元', 5, [
        new EquipmentStepData(1, '准备', '准备小型鱼缸，加入原缸水'),
        new EquipmentStepData(2, '转移', '轻柔地将病鱼转移到隔离缸'),
        new EquipmentStepData(3, '观察', '密切观察病情变化')
      ]),
      new EquipmentData('甲基蓝', '治疗白点病、水霉', '10-30元', 4, [
        new EquipmentStepData(1, '计量', '按说明计算用量'),
        new EquipmentStepData(2, '稀释', '先用少量水稀释'),
        new EquipmentStepData(3, '添加', '缓慢加入隔离缸中')
      ]),
      new EquipmentData('黄粉（呋喃西林）', '广谱抗菌，避光保存', '10-30元', 4, [
        new EquipmentStepData(1, '计量', '按说明计算用量'),
        new EquipmentStepData(2, '溶解', '用温水充分溶解'),
        new EquipmentStepData(3, '药浴', '将病鱼放入药液中')
      ]),
      new EquipmentData('大盐（粗盐）', '杀菌、调节渗透压，无碘盐', '5-15元', 4, [
        new EquipmentStepData(1, '计量', '按0.3-0.5%浓度计算'),
        new EquipmentStepData(2, '溶解', '先溶解后再加入'),
        new EquipmentStepData(3, '观察', '观察鱼只反应')
      ]),
      new EquipmentData('UV杀菌灯', '杀灭水中病原，预防为主', '100-300元', 3, [
        new EquipmentStepData(1, '安装', '安装在过滤系统中'),
        new EquipmentStepData(2, '设定', '设定运行时间'),
        new EquipmentStepData(3, '维护', '定期更换灯管')
      ]),
      new EquipmentData('气泵', '用药时增氧，防止缺氧', '30-80元', 4, [
        new EquipmentStepData(1, '连接', '连接气管和气石'),
        new EquipmentStepData(2, '放置', '将气石放入隔离缸'),
        new EquipmentStepData(3, '开机', '开启气泵增氧')
      ])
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
    ],
    [
      new EquipmentData('薄片饲料', '小型鱼适用，漂浮易消化', '15-50元', 4, [
        new EquipmentStepData(1, '取量', '取少量薄片饲料'),
        new EquipmentStepData(2, '投喂', '撒在水面让鱼抢食'),
        new EquipmentStepData(3, '观察', '2-3分钟内吃完为宜')
      ]),
      new EquipmentData('颗粒饲料', '中大型鱼适用，沉底/漂浮可选', '20-80元', 4, [
        new EquipmentStepData(1, '选择', '根据鱼种选择沉浮类型'),
        new EquipmentStepData(2, '投喂', '定点投放颗粒饲料'),
        new EquipmentStepData(3, '清理', '及时捞出残饵')
      ]),
      new EquipmentData('冷冻饲料', '肉食性鱼适用，营养丰富', '20-60元', 4, [
        new EquipmentStepData(1, '解冻', '取出适量自然解冻'),
        new EquipmentStepData(2, '冲洗', '用清水冲洗干净'),
        new EquipmentStepData(3, '投喂', '用镊子夹取投喂')
      ]),
      new EquipmentData('自动喂食器', '定时定量投喂，上班族必备', '50-200元', 4, [
        new EquipmentStepData(1, '安装', '固定在鱼缸边缘'),
        new EquipmentStepData(2, '装料', '加入干燥饲料'),
        new EquipmentStepData(3, '设定', '设定喂食时间和份量')
      ]),
      new EquipmentData('喂食圈', '固定投喂位置，防止饲料漂散', '10-30元', 3, [
        new EquipmentStepData(1, '放置', '将喂食圈放在水面'),
        new EquipmentStepData(2, '投喂', '将饲料投入圈内'),
        new EquipmentStepData(3, '清洁', '定期清洗喂食圈')
      ]),
      new EquipmentData('活饵孵化器', '孵化丰年虾，繁殖玩家适用', '30-100元', 3, [
        new EquipmentStepData(1, '配盐水', '按比例配制盐水'),
        new EquipmentStepData(2, '加卵', '加入丰年虾卵'),
        new EquipmentStepData(3, '孵化', '24-48小时后收集幼虫')
      ])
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
    ],
    [
      new EquipmentData('空气泵（气泵）', '产生气流驱动气石，所有鱼缸适用', '20-100元', 5, [
        new EquipmentStepData(1, '放置', '将气泵放在高于水面处'),
        new EquipmentStepData(2, '连接', '用气管连接气泵和气石'),
        new EquipmentStepData(3, '开机', '插电开机调节气量')
      ]),
      new EquipmentData('气石', '将气流分散成细小气泡', '5-20元', 4, [
        new EquipmentStepData(1, '浸泡', '新气石先浸泡几分钟'),
        new EquipmentStepData(2, '连接', '连接气管'),
        new EquipmentStepData(3, '固定', '用吸盘固定在缸底')
      ]),
      new EquipmentData('气管/气阀', '连接气泵和气石，必备配件', '5-15元', 4, [
        new EquipmentStepData(1, '裁剪', '按需要长度裁剪气管'),
        new EquipmentStepData(2, '连接', '连接气泵、气阀、气石'),
        new EquipmentStepData(3, '调节', '用气阀调节气量')
      ]),
      new EquipmentData('纳米气盘', '产生超细气泡，追求美观', '20-60元', 3, [
        new EquipmentStepData(1, '浸泡', '使用前充分浸泡'),
        new EquipmentStepData(2, '安装', '放置在缸底装饰处'),
        new EquipmentStepData(3, '调节', '调节气量获得最佳效果')
      ]),
      new EquipmentData('增氧泵（交直流）', '停电时应急增氧，备用设备', '50-150元', 4, [
        new EquipmentStepData(1, '充电', '平时保持充满电'),
        new EquipmentStepData(2, '备用', '停电时自动切换'),
        new EquipmentStepData(3, '检查', '定期检查电池状态')
      ]),
      new EquipmentData('造浪泵', '增加水流循环，中大型缸适用', '50-200元', 3, [
        new EquipmentStepData(1, '安装', '用磁铁固定在缸壁'),
        new EquipmentStepData(2, '调向', '调整出水方向'),
        new EquipmentStepData(3, '设定', '设定造浪模式和强度')
      ])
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
    ],
    [
      new EquipmentData('瀑布过滤器', '小型缸适用，安装简单价格便宜', '30-100元', 4, [
        new EquipmentStepData(1, '安装', '挂在鱼缸边缘'),
        new EquipmentStepData(2, '加水', '加水启动水泵'),
        new EquipmentStepData(3, '调节', '调节出水流量')
      ]),
      new EquipmentData('滤筒/桶滤', '中大型缸适用，过滤效率高静音', '200-800元', 5, [
        new EquipmentStepData(1, '组装', '按说明组装滤筒'),
        new EquipmentStepData(2, '装滤材', '按顺序装入滤材'),
        new EquipmentStepData(3, '排气', '启动后排出空气')
      ]),
      new EquipmentData('上滤/滴流盒', '中型缸适用，维护方便增氧效果好', '50-200元', 4, [
        new EquipmentStepData(1, '安装', '放置在鱼缸上方'),
        new EquipmentStepData(2, '装滤材', '铺设滤棉和生化滤材'),
        new EquipmentStepData(3, '调水', '调节进水量')
      ]),
      new EquipmentData('过滤棉（白棉）', '物理过滤，拦截杂质', '10-30元', 5, [
        new EquipmentStepData(1, '裁剪', '按过滤器尺寸裁剪'),
        new EquipmentStepData(2, '放置', '放在滤材最前端'),
        new EquipmentStepData(3, '更换', '脏了及时清洗或更换')
      ]),
      new EquipmentData('陶瓷环', '培养硝化细菌，1-2年更换', '20-80元', 5, [
        new EquipmentStepData(1, '清洗', '新陶瓷环先冲洗'),
        new EquipmentStepData(2, '放置', '放在滤棉后面'),
        new EquipmentStepData(3, '维护', '用原缸水轻轻冲洗')
      ]),
      new EquipmentData('活性炭', '吸附异味药物残留，1-2月更换', '15-50元', 4, [
        new EquipmentStepData(1, '清洗', '使用前冲洗干净'),
        new EquipmentStepData(2, '装袋', '装入滤材袋中'),
        new EquipmentStepData(3, '更换', '1-2个月定期更换')
      ]),
      new EquipmentData('硝化细菌', '快速建立硝化系统', '20-80元', 4, [
        new EquipmentStepData(1, '摇匀', '使用前充分摇匀'),
        new EquipmentStepData(2, '添加', '按说明添加到滤材处'),
        new EquipmentStepData(3, '养护', '保持过滤器运行')
      ])
    ]
  )]
])

@Entry
@Component
struct ToolDetailPage {
  @State tool: ToolData | null = null
  @State currentEquipmentPage: number = 0  // 当前设备页索引
  @State selectedEquipment: EquipmentData | null = null  // 当前选中的设备
  // 翻牌动画状态 - 每个步骤卡片独立的旋转角度（0-180度）
  @State step1RotationAngle: number = 0
  @State step2RotationAngle: number = 0
  @State step3RotationAngle: number = 0
  @State isFlipAnimating: boolean = false  // 是否正在执行翻牌动画
  // 存储旧的步骤数据用于翻牌动画
  @State oldStep1: EquipmentStepData | null = null
  @State oldStep2: EquipmentStepData | null = null
  @State oldStep3: EquipmentStepData | null = null
  private pendingEquipment: EquipmentData | null = null  // 待切换的设备

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params.toolId) {
      this.tool = toolsData.get(params.toolId) || null
    }
    if (!this.tool) {
      this.tool = toolsData.get('water_test') || null
    }
    // 默认选中第一个设备
    if (this.tool && this.tool.equipments.length > 0) {
      this.selectedEquipment = this.tool.equipments[0]
    }
  }

  // 获取步骤的旋转角度
  getStepRotationAngle(index: number): number {
    if (index === 0) return this.step1RotationAngle
    if (index === 1) return this.step2RotationAngle
    return this.step3RotationAngle
  }

  // 判断是否显示正面（角度小于90度显示正面，大于90度显示背面）
  isShowingFront(index: number): boolean {
    const angle = this.getStepRotationAngle(index)
    return angle < 90
  }

  // 获取旧步骤数据
  getOldStep(index: number): EquipmentStepData | null {
    if (index === 0) return this.oldStep1
    if (index === 1) return this.oldStep2
    return this.oldStep3
  }

  // 执行翻牌动画切换设备 - 每个卡片沿X轴依次翻转180度
  flipToEquipment(equipment: EquipmentData) {
    if (this.isFlipAnimating || this.selectedEquipment?.name === equipment.name) {
      return
    }
    this.isFlipAnimating = true
    this.pendingEquipment = equipment

    // 保存旧的步骤数据
    if (this.selectedEquipment && this.selectedEquipment.steps.length > 0) {
      this.oldStep1 = this.selectedEquipment.steps[0] || null
      this.oldStep2 = this.selectedEquipment.steps[1] || null
      this.oldStep3 = this.selectedEquipment.steps[2] || null
    }

    // 切换到新设备（背面内容）
    this.selectedEquipment = equipment

    const flipDuration = 300  // 每个卡片翻转时间
    const staggerDelay = 100   // 卡片之间的延迟

    // 第一个卡片翻转180度
    this.getUIContext()?.animateTo({
      duration: flipDuration,
      curve: Curve.EaseInOut
    }, () => {
      this.step1RotationAngle = 180
    })

    // 第二个卡片延迟翻转
    setTimeout(() => {
      this.getUIContext()?.animateTo({
        duration: flipDuration,
        curve: Curve.EaseInOut
      }, () => {
        this.step2RotationAngle = 180
      })
    }, staggerDelay)

    // 第三个卡片延迟翻转
    setTimeout(() => {
      this.getUIContext()?.animateTo({
        duration: flipDuration,
        curve: Curve.EaseInOut,
        onFinish: () => {
          // 动画完成后重置角度为0，准备下次翻转
          this.step1RotationAngle = 0
          this.step2RotationAngle = 0
          this.step3RotationAngle = 0
          this.oldStep1 = null
          this.oldStep2 = null
          this.oldStep3 = null
          this.isFlipAnimating = false
          this.pendingEquipment = null
        }
      }, () => {
        this.step3RotationAngle = 180
      })
    }, staggerDelay * 2)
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
            this.EquipmentSection()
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

  // 获取设备分页数据（每页3个）
  getEquipmentPages(): EquipmentData[][] {
    if (!this.tool) return []
    const pages: EquipmentData[][] = []
    const equipments = this.tool.equipments
    for (let i = 0; i < equipments.length; i += 3) {
      pages.push(equipments.slice(i, i + 3))
    }
    return pages
  }

  @Builder
  EquipmentSection() {
    if (this.tool && this.tool.equipments.length > 0) {
      Column() {
        // 标题行 + 指示点
        Row() {
          Row() {
            Text('🛠️')
              .fontSize(20)
              .width(40)
              .height(40)
              .textAlign(TextAlign.Center)
              .backgroundColor('#6366f120')
              .borderRadius(20)

            Text('推荐设备')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 12 })
          }

          // 指示点
          Row() {
            ForEach(this.getEquipmentPages(), (_: EquipmentData[], index: number) => {
              Circle()
                .width(this.currentEquipmentPage === index ? 16 : 6)
                .height(6)
                .fill(this.currentEquipmentPage === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
                .margin({ left: index > 0 ? 6 : 0 })
                .animation({ duration: 200, curve: Curve.EaseOut })
            })
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 16 })

        // 使用Swiper实现横向分页
        Swiper() {
          ForEach(this.getEquipmentPages(), (page: EquipmentData[]) => {
            Column() {
              ForEach(page, (equipment: EquipmentData) => {
                this.EquipmentItem(equipment)
              })
            }
            .width('100%')
          })
        }
        .indicator(false)  // 隐藏默认指示器
        .loop(false)
        .onChange((index: number) => {
          this.currentEquipmentPage = index
        })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ top: 24 })
    }
  }

  @Builder
  EquipmentItem(equipment: EquipmentData) {
    Row() {
      Column() {
        Text(equipment.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.selectedEquipment?.name === equipment.name ?
          $r('app.color.primary') : $r('app.color.text_primary'))

        Text(equipment.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(equipment.priceRange)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))

          Row() {
            ForEach([1, 2, 3, 4, 5], (star: number) => {
              Text(star <= equipment.rating ? '★' : '☆')
                .fontSize(10)
                .fontColor(star <= equipment.rating ? '#eab308' : $r('app.color.text_secondary'))
            })
          }
          .margin({ left: 12 })
        }
        .margin({ top: 8 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 选中指示
      if (this.selectedEquipment?.name === equipment.name) {
        Text('✓')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .width(24)
          .height(24)
          .textAlign(TextAlign.Center)
          .backgroundColor('#36e27b20')
          .borderRadius(12)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
    .border({
      width: this.selectedEquipment?.name === equipment.name ? 2 : 0,
      color: $r('app.color.primary')
    })
    .onClick(() => {
      this.flipToEquipment(equipment)
    })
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

      // 占位，保持标题居中
      Row()
        .width(40)
        .height(40)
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
    if (this.selectedEquipment && this.selectedEquipment.steps.length > 0) {
      Column() {
        Row() {
          Text('使用方法')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(this.selectedEquipment.name)
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .backgroundColor('#36e27b20')
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .borderRadius(12)
            .margin({ left: 12 })
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 每个步骤卡片独立翻转
        ForEach(this.selectedEquipment.steps, (step: EquipmentStepData, index: number) => {
          this.FlipCard(step, index, index === this.selectedEquipment!.steps.length - 1)
        })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ top: 24 })
    }
  }

  // 翻牌卡片 - 使用Stack叠加正反面
  @Builder
  FlipCard(step: EquipmentStepData, index: number, isLast: boolean) {
    Stack() {
      // 正面（旧内容）- 角度小于90度时显示
      if (this.isShowingFront(index)) {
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
            Text(this.getOldStep(index)?.title ?? step.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))

            Text(this.getOldStep(index)?.description ?? step.description)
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
      }

      // 背面（新内容）- 角度大于等于90度时显示，需要镜像翻转
      if (!this.isShowingFront(index)) {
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
        .rotate({
          x: 1,
          y: 0,
          z: 0,
          angle: 180,  // 背面需要翻转180度才能正向显示
          centerX: '50%',
          centerY: '50%'
        })
      }
    }
    .width('100%')
    .margin({ bottom: 12 })
    .rotate({
      x: 1,
      y: 0,
      z: 0,
      angle: this.getStepRotationAngle(index),
      centerX: '50%',
      centerY: '50%'
    })
  }

  @Builder
  EquipmentStepItemWithFlip(step: EquipmentStepData, index: number, isLast: boolean) {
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
    .rotate({
      x: 1,
      y: 0,
      z: 0,
      angle: this.getStepRotationAngle(index),
      centerX: '50%',
      centerY: '50%'
    })
  }

  @Builder
  EquipmentStepItem(step: EquipmentStepData, isLast: boolean) {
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
