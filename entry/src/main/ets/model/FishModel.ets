// 鱼种数据模型

export class FishSpecies {
  id: number = 0
  name: string = ''
  scientificName: string = ''
  category: string = ''
  waterType: string = ''
  temperament: string = ''
  minTankSize: string = ''
  temperatureRange: string = ''
  phRange: string = ''
  adultSize: string = ''
  lifespan: string = ''
  difficulty: number = 0
  feedingType: string = ''
  feedingFrequency: string = ''
  feedingAmount: string = ''
  description: string = ''
  compatibleWith: string[] = []
  cautionWith: string[] = []
  incompatibleWith: string[] = []
  tags: string[] = []
  rating: number = 0
  icon: string = ''
  iconBgColor: string = ''
  imageUrl: string = ''

  constructor(
    id: number, name: string, scientificName: string, category: string,
    waterType: string, temperament: string, minTankSize: string,
    temperatureRange: string, phRange: string, adultSize: string,
    lifespan: string, difficulty: number, feedingType: string,
    feedingFrequency: string, feedingAmount: string, description: string,
    compatibleWith: string[], cautionWith: string[], incompatibleWith: string[],
    tags: string[], rating: number, icon: string, iconBgColor: string,
    imageUrl: string = ''
  ) {
    this.id = id
    this.name = name
    this.scientificName = scientificName
    this.category = category
    this.waterType = waterType
    this.temperament = temperament
    this.minTankSize = minTankSize
    this.temperatureRange = temperatureRange
    this.phRange = phRange
    this.adultSize = adultSize
    this.lifespan = lifespan
    this.difficulty = difficulty
    this.feedingType = feedingType
    this.feedingFrequency = feedingFrequency
    this.feedingAmount = feedingAmount
    this.description = description
    this.compatibleWith = compatibleWith
    this.cautionWith = cautionWith
    this.incompatibleWith = incompatibleWith
    this.tags = tags
    this.rating = rating
    this.icon = icon
    this.iconBgColor = iconBgColor
    this.imageUrl = imageUrl
  }
}

// 全局鱼种数据存储
class FishStore {
  private static instance: FishStore
  private fishes: FishSpecies[] = []

  private constructor() {
    this.initData()
  }

  public static getInstance(): FishStore {
    if (!FishStore.instance) {
      FishStore.instance = new FishStore()
    }
    return FishStore.instance
  }

  private initData(): void {
    this.fishes = [
      new FishSpecies(1, '孔雀鱼', 'Poecilia reticulata', '小型鱼', '淡水', '温和', '40L', '22-28°C', '6.8-7.8', '3-6cm', '2-3年', 95, '杂食性', '每天1-2次', '2分钟内吃完', '色彩艳丽的小型热带鱼，繁殖力强，非常适合新手饲养。', ['红绿灯', '鼠鱼', '玛丽鱼', '月光鱼'], ['斗鱼', '丽丽鱼'], ['慈鲷', '金鱼', '虎皮鱼'], ['新手', '群游'], 4.8, '🐠', '#f97316', 'fish_guppy'),
      new FishSpecies(2, '红绿灯', 'Paracheirodon innesi', '灯科鱼', '淡水', '温和', '60L', '20-26°C', '6.0-7.0', '3-4cm', '5-8年', 85, '杂食性', '每天1-2次', '少量多次', '经典的群游鱼，身体有红蓝两色条纹，适合草缸群养。', ['孔雀鱼', '鼠鱼', '小型灯鱼'], ['神仙鱼'], ['大型慈鲷', '食肉鱼'], ['新手', '群游'], 4.8, '🐟', '#3b82f6', 'fish_neon_tetra'),
      new FishSpecies(3, '斗鱼', 'Betta splendens', '迷鳃鱼', '淡水', '好斗', '20L', '24-30°C', '6.5-7.5', '6-7cm', '3-5年', 80, '肉食性', '每天1-2次', '3-4颗颗粒', '色彩华丽的观赏鱼，雄性之间有强烈领地意识，需单独饲养。', ['鼠鱼', '小型鲶鱼'], ['孔雀鱼', '长鳍鱼'], ['其他斗鱼', '虎皮鱼'], ['进阶', '独居'], 4.5, '🐠', '#ec4899', 'fish_betta'),
      new FishSpecies(4, '金鱼', 'Carassius auratus', '冷水鱼', '淡水', '温和', '100L', '10-24°C', '7.0-8.0', '15-30cm', '10-15年', 70, '杂食性', '每天1-2次', '适量', '经典观赏鱼，品种繁多，需要较大空间和良好过滤。', ['其他金鱼', '锦鲤'], [], ['热带鱼', '小型鱼'], ['冷水', '大型'], 4.2, '🐠', '#eab308', 'fish_goldfish'),
      new FishSpecies(5, '熊猫鼠', 'Corydoras panda', '鼠鱼', '淡水', '温和', '60L', '20-25°C', '6.0-7.5', '4-5cm', '10年', 85, '杂食性', '每天1-2次', '沉底饲料', '可爱的底栖鱼，有黑白相间的花纹，喜欢群居。', ['灯科鱼', '孔雀鱼', '小型鱼'], [], ['大型慈鲷'], ['新手', '底栖'], 4.6, '🐡', '#10b981', 'fish_panda_cory'),
      new FishSpecies(6, '神仙鱼', 'Pterophyllum scalare', '慈鲷', '淡水', '半攻击性', '150L', '24-30°C', '6.0-7.5', '15cm', '10年', 65, '杂食性', '每天2次', '适量', '优雅的中型鱼，体型扁平如三角形，需要高缸。', ['鼠鱼', '大型灯鱼'], ['小型灯鱼', '虾'], ['斗鱼', '虎皮鱼'], ['进阶', '中型'], 4.4, '🐠', '#8b5cf6', 'fish_angelfish'),
      new FishSpecies(7, '虎皮鱼', 'Puntigrus tetrazona', '鲤科', '淡水', '好斗', '80L', '20-26°C', '6.0-8.0', '7cm', '6年', 75, '杂食性', '每天2次', '适量', '活泼好动的鱼，有咬鳍习性，需要群养6只以上。', ['同类', '快速游动的鱼'], ['慢游鱼'], ['长鳍鱼', '斗鱼', '神仙鱼'], ['进阶', '群游'], 3.8, '🐟', '#f97316', 'fish_tiger_barb'),
      new FishSpecies(8, '玛丽鱼', 'Poecilia sphenops', '小型鱼', '淡水', '温和', '60L', '22-28°C', '7.0-8.5', '6-10cm', '3-5年', 90, '杂食性', '每天2次', '适量', '容易饲养的胎生鱼，有多种颜色变种。', ['孔雀鱼', '月光鱼', '剑尾鱼'], [], ['攻击性鱼'], ['新手', '群游'], 4.3, '🐠', '#06b6d4', 'fish_molly'),
      new FishSpecies(9, '月光鱼', 'Xiphophorus maculatus', '小型鱼', '淡水', '温和', '40L', '18-25°C', '7.0-8.2', '4-6cm', '3-5年', 95, '杂食性', '每天1-2次', '少量', '色彩丰富的小型胎生鱼，非常适合新手。', ['孔雀鱼', '玛丽鱼', '剑尾鱼'], [], ['攻击性鱼'], ['新手', '群游'], 4.5, '🐠', '#f43f5e', 'fish_platy'),
      new FishSpecies(10, '剑尾鱼', 'Xiphophorus hellerii', '小型鱼', '淡水', '温和', '80L', '22-28°C', '7.0-8.3', '10-12cm', '3-5年', 85, '杂食性', '每天2次', '适量', '雄性有剑状尾鳍，活泼好动，繁殖容易。', ['月光鱼', '玛丽鱼', '孔雀鱼'], ['同种雄性'], ['攻击性鱼'], ['新手', '群游'], 4.4, '🐟', '#ef4444', 'fish_swordtail'),
      new FishSpecies(11, '樱花虾', 'Neocaridina davidi', '虾类', '淡水', '温和', '20L', '18-28°C', '6.5-8.0', '2-3cm', '1-2年', 80, '杂食性', '每天1次', '少量', '美丽的观赏虾，可以帮助清理藻类，繁殖容易。', ['小型温和鱼', '鼠鱼'], ['中型鱼'], ['大型鱼', '慈鲷'], ['新手', '清洁'], 4.6, '🦐', '#ec4899', 'fish_cherry_shrimp'),
      new FishSpecies(12, '黑壳虾', 'Neocaridina heteropoda', '虾类', '淡水', '温和', '20L', '15-28°C', '6.5-8.0', '2-3cm', '1-2年', 90, '杂食性', '每天1次', '少量', '优秀的除藻帮手，适应性强，价格实惠。', ['小型温和鱼'], ['中型鱼'], ['大型鱼'], ['新手', '清洁'], 4.4, '🦐', '#6b7280', 'fish_black_shrimp'),
      new FishSpecies(13, '胡子异型', 'Ancistrus cirrhosus', '异型', '淡水', '温和', '80L', '23-27°C', '6.5-7.5', '12-15cm', '10-15年', 80, '杂食性', '每天1次', '沉底饲料', '优秀的除藻鱼，夜行性，需要沉木。', ['大多数社区鱼'], ['同种雄性'], [], ['进阶', '清洁'], 4.3, '🐋', '#6b7280', 'fish_bristlenose_pleco'),
      new FishSpecies(14, '小精灵鱼', 'Otocinclus affinis', '异型', '淡水', '温和', '40L', '21-26°C', '6.0-7.5', '3-4cm', '3-5年', 70, '草食性', '持续', '藻类为主', '小型除藻鱼，需要成熟的缸和充足的藻类。', ['小型温和鱼', '虾'], [], ['攻击性鱼'], ['进阶', '清洁'], 4.2, '🐟', '#84cc16', 'fish_otocinclus'),
      new FishSpecies(15, '三角灯', 'Trigonostigma heteromorpha', '灯科鱼', '淡水', '温和', '60L', '22-27°C', '5.5-7.0', '4-5cm', '5-6年', 80, '杂食性', '每天2次', '少量', '美丽的群游鱼，身体有三角形黑斑。', ['灯科鱼', '鼠鱼', '小型鱼'], [], ['大型鱼'], ['新手', '群游'], 4.5, '🐟', '#f97316', 'fish_harlequin_rasbora'),
      new FishSpecies(16, '宝莲灯', 'Paracheirodon axelrodi', '灯科鱼', '淡水', '温和', '60L', '24-28°C', '5.0-6.5', '4-5cm', '4-5年', 70, '杂食性', '每天2次', '少量', '比红绿灯更鲜艳，红色延伸到腹部，需要软水。', ['灯科鱼', '鼠鱼'], ['神仙鱼'], ['大型鱼'], ['进阶', '群游'], 4.7, '🐟', '#ef4444', 'fish_cardinal_tetra'),
      new FishSpecies(17, '黑裙鱼', 'Gymnocorymbus ternetzi', '灯科鱼', '淡水', '温和', '60L', '20-26°C', '6.0-7.5', '5-6cm', '5年', 90, '杂食性', '每天2次', '适量', '黑色裙状臀鳍，容易饲养，适合新手。', ['灯科鱼', '鼠鱼', '小型鱼'], ['长鳍鱼'], [], ['新手', '群游'], 4.3, '🐟', '#1f2937', 'fish_black_skirt_tetra'),
      new FishSpecies(18, '珍珠马甲', 'Trichopodus leerii', '迷鳃鱼', '淡水', '温和', '100L', '24-28°C', '6.0-8.0', '12cm', '4-5年', 75, '杂食性', '每天2次', '适量', '美丽的迷鳃鱼，身上有珍珠般的斑点。', ['温和的中型鱼'], ['同种雄性'], ['攻击性鱼'], ['进阶', '中型'], 4.4, '🐠', '#06b6d4', 'fish_pearl_gourami'),
      new FishSpecies(19, '丽丽鱼', 'Trichogaster lalius', '迷鳃鱼', '淡水', '温和', '40L', '22-28°C', '6.0-7.5', '5-6cm', '4年', 70, '杂食性', '每天2次', '少量', '小型迷鳃鱼，色彩艳丽，但较为胆小。', ['小型温和鱼'], ['活泼的鱼'], ['攻击性鱼', '斗鱼'], ['进阶', '小型'], 4.2, '🐠', '#3b82f6', 'fish_dwarf_gourami'),
      new FishSpecies(20, '电光美人', 'Melanotaenia praecox', '彩虹鱼', '淡水', '温和', '80L', '22-28°C', '6.5-7.5', '6-8cm', '4-5年', 80, '杂食性', '每天2次', '适量', '闪亮的蓝色身体，活泼好动，需要群养。', ['彩虹鱼', '灯科鱼', '鼠鱼'], [], ['攻击性鱼'], ['进阶', '群游'], 4.5, '🐟', '#3b82f6', 'fish_dwarf_neon_rainbow'),
      new FishSpecies(21, '红鼻剪刀', 'Hemigrammus rhodostomus', '灯科鱼', '淡水', '温和', '80L', '24-28°C', '5.5-7.0', '4-5cm', '5年', 65, '杂食性', '每天2次', '少量', '红色鼻子和黑白条纹尾巴，群游效果极佳。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['进阶', '群游'], 4.6, '🐟', '#ef4444', 'fish_rummy_nose_tetra'),
      new FishSpecies(22, '白云金丝', 'Tanichthys albonubes', '鲤科', '淡水', '温和', '40L', '15-22°C', '6.0-8.0', '3-4cm', '5年', 95, '杂食性', '每天1-2次', '少量', '耐寒的小型鱼，不需要加热器，非常适合新手。', ['小型温和鱼'], [], ['热带鱼', '大型鱼'], ['新手', '冷水'], 4.5, '🐟', '#eab308', 'fish_white_cloud'),
      new FishSpecies(23, '斑马鱼', 'Danio rerio', '鲤科', '淡水', '活泼', '60L', '18-26°C', '6.5-7.5', '4-5cm', '3-5年', 95, '杂食性', '每天2次', '少量', '活泼好动的小型鱼，有蓝色条纹，非常耐养。', ['小型活泼鱼', '鼠鱼'], ['慢游鱼'], ['长鳍鱼'], ['新手', '群游'], 4.4, '🐟', '#3b82f6', 'fish_zebra_danio'),
      new FishSpecies(24, '青苔鼠', 'Gyrinocheilus aymonieri', '鲤科', '淡水', '半攻击性', '100L', '22-28°C', '6.0-8.0', '15-28cm', '10年', 60, '杂食性', '每天1次', '沉底饲料', '幼鱼时是优秀的除藻鱼，成年后可能变得攻击性。', ['大型鱼'], ['中型鱼'], ['小型鱼', '扁平鱼'], ['进阶', '清洁'], 3.5, '🐟', '#84cc16', 'fish_chinese_algae_eater'),
      new FishSpecies(25, '神秘螺', 'Pomacea bridgesii', '螺类', '淡水', '温和', '20L', '20-28°C', '7.0-8.0', '5-6cm', '1-2年', 90, '杂食性', '每天1次', '蔬菜/饲料', '美丽的观赏螺，有多种颜色，不吃水草。', ['大多数鱼'], ['河豚', '慈鲷'], ['吃螺的鱼'], ['新手', '清洁'], 4.3, '🐚', '#eab308', 'fish_mystery_snail'),
      new FishSpecies(26, '苹果螺', 'Planorbella duryi', '螺类', '淡水', '温和', '10L', '18-28°C', '7.0-8.0', '1-2cm', '1年', 95, '杂食性', '自然觅食', '藻类残渣', '小型清洁螺，繁殖力强，帮助清理残渣。', ['大多数鱼'], [], ['吃螺的鱼'], ['新手', '清洁'], 4.0, '🐚', '#ef4444', 'fish_ramshorn_snail'),
      new FishSpecies(27, '七彩神仙', 'Symphysodon', '慈鲷', '淡水', '温和', '200L', '28-32°C', '5.5-6.5', '15-20cm', '10-15年', 40, '杂食性', '每天3次', '少量多次', '淡水鱼之王，色彩绚丽，但对水质要求极高。', ['鼠鱼', '灯科鱼'], [], ['攻击性鱼', '活泼的鱼'], ['专家', '大型'], 4.9, '🐠', '#8b5cf6', 'fish_discus'),
      new FishSpecies(28, '红尾黑鲨', 'Epalzeorhynchos bicolor', '鲤科', '淡水', '半攻击性', '100L', '22-26°C', '6.5-7.5', '12-15cm', '5-8年', 65, '杂食性', '每天1-2次', '适量', '黑色身体红色尾巴，有领地意识，需要躲藏处。', ['中大型鱼'], ['底栖鱼'], ['同种', '相似外形的鱼'], ['进阶', '中型'], 4.1, '🐟', '#1f2937', 'fish_red_tail_shark'),
      new FishSpecies(29, '银鲨', 'Balantiocheilos melanopterus', '鲤科', '淡水', '温和', '300L', '22-28°C', '6.5-7.5', '25-35cm', '10年', 55, '杂食性', '每天2次', '适量', '银色身体黑边鳍，需要非常大的鱼缸，群养更好。', ['大型温和鱼'], [], ['小型鱼'], ['专家', '大型'], 4.0, '🐟', '#9ca3af', 'fish_bala_shark'),
      new FishSpecies(30, '接吻鱼', 'Helostoma temminckii', '迷鳃鱼', '淡水', '半攻击性', '150L', '22-28°C', '6.0-8.0', '20-30cm', '5-7年', 60, '杂食性', '每天2次', '适量', '以"接吻"行为闻名，实际是争斗行为，需要大缸。', ['大型温和鱼'], ['同种'], ['小型鱼'], ['进阶', '大型'], 3.8, '🐠', '#fda4af', 'fish_kissing_gourami'),
      new FishSpecies(31, '蓝曼龙', 'Trichopodus trichopterus', '迷鳃鱼', '淡水', '半攻击性', '80L', '22-28°C', '6.0-8.0', '10-15cm', '4-6年', 75, '杂食性', '每天2次', '适量', '蓝色身体带深色斑点，适应性强，但可能追逐小鱼。', ['中型鱼'], ['小型鱼'], ['同种雄性'], ['进阶', '中型'], 4.0, '🐠', '#3b82f6', 'fish_blue_gourami'),
      new FishSpecies(32, '黄金马甲', 'Trichopodus trichopterus', '迷鳃鱼', '淡水', '半攻击性', '80L', '22-28°C', '6.0-8.0', '10-15cm', '4-6年', 75, '杂食性', '每天2次', '适量', '蓝曼龙的金色变种，性格相似。', ['中型鱼'], ['小型鱼'], ['同种雄性'], ['进阶', '中型'], 4.1, '🐠', '#eab308', 'fish_gold_gourami'),
      new FishSpecies(33, '火焰鼠', 'Corydoras sterbai', '鼠鱼', '淡水', '温和', '60L', '24-28°C', '6.0-7.5', '5-6cm', '10年', 80, '杂食性', '每天1-2次', '沉底饲料', '橙色胸鳍非常漂亮，耐高温的鼠鱼品种。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['进阶', '底栖'], 4.7, '🐡', '#f97316', 'fish_sterbai_cory'),
      new FishSpecies(34, '青铜鼠', 'Corydoras aeneus', '鼠鱼', '淡水', '温和', '60L', '22-26°C', '6.0-7.5', '6-7cm', '10年', 90, '杂食性', '每天1-2次', '沉底饲料', '最常见的鼠鱼品种，非常耐养。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['新手', '底栖'], 4.5, '🐡', '#a3a3a3', 'fish_bronze_cory'),
      new FishSpecies(35, '白鼠', 'Corydoras aeneus albino', '鼠鱼', '淡水', '温和', '60L', '22-26°C', '6.0-7.5', '6-7cm', '10年', 90, '杂食性', '每天1-2次', '沉底饲料', '青铜鼠的白化品种，粉白色身体红眼睛。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['新手', '底栖'], 4.4, '🐡', '#fef3c7', 'fish_albino_cory'),
      new FishSpecies(36, '花椒鼠', 'Corydoras paleatus', '鼠鱼', '淡水', '温和', '60L', '18-24°C', '6.0-7.5', '5-6cm', '10年', 95, '杂食性', '每天1-2次', '沉底饲料', '耐低温的鼠鱼，身上有黑色斑点。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['新手', '底栖'], 4.5, '🐡', '#6b7280', 'fish_peppered_cory'),
      new FishSpecies(37, '帝王灯', 'Nematobrycon palmeri', '灯科鱼', '淡水', '温和', '60L', '23-27°C', '5.0-7.0', '5-6cm', '5年', 75, '杂食性', '每天2次', '少量', '紫蓝色身体，雄性有延长的尾鳍中央。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['进阶', '群游'], 4.6, '🐟', '#8b5cf6', 'fish_emperor_tetra'),
      new FishSpecies(38, '刚果灯', 'Phenacogrammus interruptus', '灯科鱼', '淡水', '温和', '100L', '23-27°C', '6.0-7.5', '8-10cm', '5年', 70, '杂食性', '每天2次', '适量', '彩虹色泽的大型灯鱼，雄性鳍很华丽。', ['中型温和鱼'], [], ['小型鱼'], ['进阶', '群游'], 4.5, '🐟', '#06b6d4', 'fish_congo_tetra'),
      new FishSpecies(39, '红肚铅笔', 'Nannostomus beckfordi', '灯科鱼', '淡水', '温和', '40L', '24-28°C', '5.5-7.0', '4-5cm', '4年', 75, '杂食性', '每天2次', '少量', '细长身体，腹部红色，喜欢静水。', ['小型温和鱼'], [], ['活泼的鱼'], ['进阶', '小型'], 4.3, '🐟', '#ef4444', 'fish_golden_pencilfish'),
      new FishSpecies(40, '一眉道人', 'Sahyadria denisonii', '鲤科', '淡水', '温和', '150L', '15-25°C', '6.5-7.8', '10-15cm', '5-8年', 65, '杂食性', '每天2次', '适量', '红黑条纹非常漂亮，需要高氧水流。', ['中型温和鱼'], [], ['小型鱼'], ['进阶', '群游'], 4.7, '🐟', '#ef4444', 'fish_denison_barb'),
      new FishSpecies(41, '玫瑰鲫', 'Pethia conchonius', '鲤科', '淡水', '活泼', '80L', '18-25°C', '6.0-8.0', '8-10cm', '5年', 90, '杂食性', '每天2次', '适量', '雄性繁殖期呈玫瑰红色，非常耐寒。', ['中型活泼鱼'], ['长鳍鱼'], [], ['新手', '群游'], 4.3, '🐟', '#f43f5e', 'fish_rosy_barb'),
      new FishSpecies(42, '樱桃鲫', 'Puntius titteya', '鲤科', '淡水', '温和', '60L', '23-27°C', '6.0-7.5', '4-5cm', '5年', 85, '杂食性', '每天2次', '少量', '雄性呈樱桃红色，性格温和适合社区缸。', ['小型温和鱼'], [], [], ['新手', '群游'], 4.4, '🐟', '#dc2626', 'fish_cherry_barb'),
      new FishSpecies(43, '金波子', 'Mikrogeophagus ramirezi', '慈鲷', '淡水', '温和', '60L', '25-30°C', '5.5-7.0', '5-7cm', '2-3年', 55, '杂食性', '每天2次', '少量', '金色变种的荷兰凤凰，非常漂亮但娇贵。', ['小型温和鱼'], [], ['攻击性鱼'], ['专家', '小型'], 4.6, '🐠', '#eab308', 'fish_gold_ram'),
      new FishSpecies(44, '荷兰凤凰', 'Mikrogeophagus ramirezi', '慈鲷', '淡水', '温和', '60L', '25-30°C', '5.5-7.0', '5-7cm', '2-3年', 50, '杂食性', '每天2次', '少量', '蓝色身体带黑斑，小型慈鲷中的明星。', ['小型温和鱼'], [], ['攻击性鱼'], ['专家', '小型'], 4.7, '🐠', '#3b82f6', 'fish_german_ram'),
      new FishSpecies(45, '阿卡西短鲷', 'Apistogramma cacatuoides', '慈鲷', '淡水', '半攻击性', '60L', '24-28°C', '5.5-7.0', '6-8cm', '3-5年', 65, '杂食性', '每天2次', '少量', '雄性背鳍高耸如鸡冠，颜色艳丽。', ['小型鱼'], ['同种'], ['其他短鲷'], ['进阶', '小型'], 4.5, '🐠', '#f97316', 'fish_apistogramma'),
      new FishSpecies(46, '红肚凤凰', 'Pelvicachromis pulcher', '慈鲷', '淡水', '半攻击性', '80L', '24-27°C', '6.0-7.5', '8-10cm', '5年', 75, '杂食性', '每天2次', '适量', '雌性腹部呈红色，繁殖行为有趣。', ['中型鱼'], ['底栖鱼'], ['小型鱼'], ['进阶', '中型'], 4.4, '🐠', '#ec4899', 'fish_kribensis'),
      new FishSpecies(47, '血鹦鹉', 'Hybrid Cichlid', '慈鲷', '淡水', '半攻击性', '200L', '25-30°C', '6.5-7.5', '15-20cm', '10-15年', 70, '杂食性', '每天2次', '适量', '人工杂交品种，橙红色圆润体型。', ['中大型鱼'], [], ['小型鱼'], ['进阶', '大型'], 4.2, '🐠', '#f97316', 'fish_blood_parrot'),
      new FishSpecies(48, '地图鱼', 'Astronotus ocellatus', '慈鲷', '淡水', '攻击性', '400L', '22-28°C', '6.0-8.0', '30-40cm', '10-15年', 60, '肉食性', '每天1次', '适量', '大型慈鲷，智商高，会认主人。', ['大型鱼'], [], ['小型鱼', '中型鱼'], ['进阶', '大型'], 4.3, '🐠', '#1f2937', 'fish_oscar'),
      new FishSpecies(49, '罗汉鱼', 'Hybrid Cichlid', '慈鲷', '淡水', '攻击性', '300L', '26-30°C', '6.5-7.5', '25-35cm', '8-12年', 55, '杂食性', '每天2次', '适量', '人工杂交品种，头部隆起，颜色艳丽。', [], [], ['所有鱼'], ['进阶', '大型'], 4.4, '🐠', '#ef4444', 'fish_flowerhorn'),
      new FishSpecies(50, '非洲王子', 'Labidochromis caeruleus', '慈鲷', '淡水', '半攻击性', '150L', '24-28°C', '7.5-8.5', '10-12cm', '6-10年', 75, '杂食性', '每天2次', '适量', '黄色身体黑色背鳍边缘，马拉维湖慈鲷。', ['其他马湖慈鲷'], [], ['小型鱼'], ['进阶', '中型'], 4.5, '🐠', '#eab308', 'fish_yellow_lab'),
      new FishSpecies(51, '蓝阿里', 'Sciaenochromis fryeri', '慈鲷', '淡水', '攻击性', '200L', '24-28°C', '7.5-8.5', '15-18cm', '8-10年', 65, '肉食性', '每天2次', '适量', '电蓝色雄性非常漂亮，马拉维湖慈鲷。', ['其他马湖慈鲷'], [], ['小型鱼'], ['进阶', '大型'], 4.6, '🐠', '#2563eb', 'fish_electric_blue'),
      new FishSpecies(52, '红宝石', 'Hemichromis bimaculatus', '慈鲷', '淡水', '攻击性', '150L', '22-28°C', '6.5-7.5', '10-15cm', '5年', 70, '杂食性', '每天2次', '适量', '繁殖期全身呈红色，非常漂亮但攻击性强。', ['大型鱼'], [], ['小型鱼', '中型鱼'], ['进阶', '中型'], 4.2, '🐠', '#dc2626', 'fish_jewel_cichlid'),
      new FishSpecies(53, '蓝眼灯', 'Aplocheilichthys normani', '鳉鱼', '淡水', '温和', '40L', '22-26°C', '6.5-7.5', '3-4cm', '3年', 80, '杂食性', '每天2次', '少量', '眼睛上方有蓝色荧光，非常特别。', ['小型温和鱼'], [], ['大型鱼'], ['进阶', '小型'], 4.4, '🐟', '#3b82f6', 'fish_lampeye'),
      new FishSpecies(54, '黄金鳉', 'Aplocheilus lineatus', '鳉鱼', '淡水', '半攻击性', '60L', '22-28°C', '6.0-7.5', '8-10cm', '4年', 75, '肉食性', '每天2次', '适量', '金色身体，表层游动，会跳缸。', ['中型鱼'], ['小型鱼'], [], ['进阶', '中型'], 4.3, '🐟', '#eab308', 'fish_golden_wonder'),
      new FishSpecies(55, '火翅金钻', 'Hyphessobrycon amandae', '灯科鱼', '淡水', '温和', '40L', '24-28°C', '5.5-7.0', '2-3cm', '3年', 80, '杂食性', '每天2次', '少量', '橙红色迷你灯鱼，非常适合小缸。', ['小型温和鱼', '虾'], [], ['大型鱼'], ['进阶', '小型'], 4.5, '🐟', '#f97316', 'fish_ember_tetra'),
      new FishSpecies(56, '绿莲灯', 'Hemigrammus hyanuary', '灯科鱼', '淡水', '温和', '60L', '23-27°C', '5.5-7.0', '4-5cm', '5年', 80, '杂食性', '每天2次', '少量', '身体有绿色光泽，尾柄有黑斑。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['进阶', '群游'], 4.3, '🐟', '#22c55e', 'fish_green_neon_tetra'),
      new FishSpecies(57, '柠檬灯', 'Hyphessobrycon pulchripinnis', '灯科鱼', '淡水', '温和', '60L', '23-28°C', '5.5-7.5', '4-5cm', '5年', 85, '杂食性', '每天2次', '少量', '淡黄色身体，鳍边缘黑色。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.2, '🐟', '#fde047', 'fish_lemon_tetra'),
      new FishSpecies(58, '红旗', 'Hyphessobrycon eques', '灯科鱼', '淡水', '温和', '60L', '22-28°C', '5.5-7.5', '4-5cm', '5年', 85, '杂食性', '每天2次', '少量', '红色身体，背鳍像旗帜。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.3, '🐟', '#ef4444', 'fish_serpae_tetra'),
      new FishSpecies(59, '玻璃猫', 'Kryptopterus vitreolus', '鲶鱼', '淡水', '温和', '80L', '22-26°C', '6.5-7.5', '8-10cm', '8年', 65, '肉食性', '每天2次', '活食/冷冻', '透明身体可见骨骼内脏，非常独特。', ['温和中型鱼'], [], ['攻击性鱼'], ['进阶', '中型'], 4.4, '🐟', '#e5e7eb', 'fish_glass_catfish'),
      new FishSpecies(60, '倒吊猫', 'Synodontis nigriventris', '鲶鱼', '淡水', '温和', '80L', '22-26°C', '6.5-7.5', '8-10cm', '10年', 80, '杂食性', '每天1次', '沉底饲料', '喜欢倒着游泳，非常有趣。', ['中型鱼'], [], ['小型鱼'], ['进阶', '中型'], 4.5, '🐋', '#6b7280', 'fish_upside_down_catfish'),
      new FishSpecies(61, '皇冠豹', 'Panaqolus maccus', '异型', '淡水', '温和', '60L', '24-28°C', '6.5-7.5', '8-10cm', '10年', 75, '草食性', '每天1次', '沉木/蔬菜', '黑底黄色条纹，小型异型。', ['社区鱼'], [], [], ['进阶', '底栖'], 4.4, '🐋', '#eab308', 'fish_clown_pleco'),
      new FishSpecies(62, '黄金大帆', 'Pterygoplichthys gibbiceps', '异型', '淡水', '温和', '300L', '23-27°C', '6.5-7.5', '40-50cm', '15-20年', 70, '草食性', '每天1次', '沉底饲料', '大型异型，除藻能力强但会长很大。', ['大型鱼'], [], ['小型鱼'], ['进阶', '大型'], 3.8, '🐋', '#eab308', 'fish_sailfin_pleco'),

      new FishSpecies(64, '极火虾', 'Neocaridina davidi var.', '虾类', '淡水', '温和', '20L', '20-26°C', '6.5-7.5', '2-3cm', '1-2年', 75, '杂食性', '每天1次', '少量', '深红色的樱花虾变种，颜色更浓。', ['小型温和鱼'], ['中型鱼'], ['大型鱼'], ['进阶', '清洁'], 4.7, '🦐', '#dc2626', 'fish_fire_red_shrimp'),
      new FishSpecies(65, '水晶虾', 'Caridina cantonensis', '虾类', '淡水', '温和', '20L', '20-24°C', '5.5-6.8', '2-3cm', '1-2年', 50, '杂食性', '每天1次', '少量', '红白或黑白条纹，对水质要求高。', ['小型温和鱼'], [], ['大型鱼', '中型鱼'], ['专家', '清洁'], 4.8, '🦐', '#ef4444', 'fish_crystal_shrimp'),
      new FishSpecies(66, '大和藻虾', 'Caridina multidentata', '虾类', '淡水', '温和', '40L', '18-26°C', '6.5-7.5', '4-5cm', '2-3年', 85, '杂食性', '每天1次', '少量', '最强除藻虾，透明身体带斑点。', ['温和鱼'], [], ['大型鱼'], ['新手', '清洁'], 4.6, '🦐', '#a3a3a3', 'fish_amano_shrimp'),
      new FishSpecies(67, '蓝魔虾', 'Procambarus alleni', '虾类', '淡水', '攻击性', '60L', '18-26°C', '6.5-8.0', '10-15cm', '3-5年', 75, '杂食性', '每天1次', '适量', '蓝色螯虾，会挖掘和攻击鱼。', [], [], ['所有鱼', '虾'], ['进阶', '独居'], 4.0, '🦞', '#3b82f6', 'fish_blue_crayfish'),

      new FishSpecies(69, '角螺', 'Clithon corona', '螺类', '淡水', '温和', '20L', '22-28°C', '7.0-8.0', '1-2cm', '2-3年', 90, '杂食性', '自然觅食', '藻类', '有角状突起的小型螺，不繁殖。', ['所有鱼'], [], ['吃螺的鱼'], ['新手', '清洁'], 4.4, '🐚', '#78716c', 'fish_horned_nerite'),
      new FishSpecies(70, '斑马螺', 'Neritina natalensis', '螺类', '淡水', '温和', '20L', '22-28°C', '7.0-8.0', '2-3cm', '2-3年', 90, '杂食性', '自然觅食', '藻类', '黑黄条纹，优秀除藻螺。', ['所有鱼'], [], ['吃螺的鱼'], ['新手', '清洁'], 4.5, '🐚', '#eab308', 'fish_zebra_nerite'),
      new FishSpecies(71, '彩虹鲨', 'Epalzeorhynchos frenatum', '鲤科', '淡水', '半攻击性', '100L', '22-26°C', '6.5-7.5', '12-15cm', '6-8年', 70, '杂食性', '每天2次', '适量', '灰色身体红色鳍，有领地意识。', ['中大型鱼'], ['底栖鱼'], ['同种'], ['进阶', '中型'], 4.1, '🐟', '#ef4444', 'fish_rainbow_shark'),
      new FishSpecies(72, '飞狐', 'Epalzeorhynchos kalopterum', '鲤科', '淡水', '温和', '100L', '22-26°C', '6.0-7.5', '12-15cm', '8-10年', 75, '杂食性', '每天1次', '藻类/饲料', '优秀的黑毛藻清除者。', ['中型鱼'], [], ['同种'], ['进阶', '清洁'], 4.3, '🐟', '#a3a3a3', 'fish_flying_fox'),
      new FishSpecies(73, '小猴飞狐', 'Crossocheilus oblongus', '鲤科', '淡水', '温和', '80L', '24-26°C', '6.0-7.5', '10-12cm', '8-10年', 80, '杂食性', '每天1次', '藻类/饲料', '真正的黑毛藻克星。', ['中型鱼'], [], [], ['进阶', '清洁'], 4.5, '🐟', '#78716c', 'fish_siamese_algae_eater'),
      new FishSpecies(74, '红尾鲶', 'Phractocephalus hemioliopterus', '鲶鱼', '淡水', '攻击性', '1000L', '22-28°C', '6.0-7.5', '100-130cm', '15-20年', 30, '肉食性', '每周2-3次', '大量', '巨型鲶鱼，只适合超大型缸或池塘。', [], [], ['所有鱼'], ['专家', '大型'], 3.5, '🐋', '#ef4444', 'fish_red_tail_catfish'),
      new FishSpecies(75, '招财猫', 'Pimelodus pictus', '鲶鱼', '淡水', '半攻击性', '150L', '22-28°C', '6.5-7.5', '10-12cm', '8-10年', 70, '肉食性', '每天1次', '活食/冷冻', '银色身体黑色斑点，夜行性。', ['中大型鱼'], [], ['小型鱼'], ['进阶', '中型'], 4.2, '🐋', '#a3a3a3', 'fish_pictus_catfish'),
      new FishSpecies(76, '红剑', 'Xiphophorus hellerii var.', '小型鱼', '淡水', '温和', '80L', '22-28°C', '7.0-8.3', '10-12cm', '3-5年', 85, '杂食性', '每天2次', '适量', '全红色的剑尾鱼变种。', ['月光鱼', '玛丽鱼'], ['同种雄性'], ['攻击性鱼'], ['新手', '群游'], 4.4, '🐟', '#dc2626', 'fish_red_swordtail'),
      new FishSpecies(77, '菠萝鱼', 'Heros severus', '慈鲷', '淡水', '半攻击性', '200L', '24-28°C', '6.0-7.5', '20-25cm', '10年', 65, '杂食性', '每天2次', '适量', '金黄色身体，性格相对温和的慈鲷。', ['中大型鱼'], [], ['小型鱼'], ['进阶', '大型'], 4.3, '🐠', '#eab308', 'fish_severum'),
      new FishSpecies(78, '火口鱼', 'Thorichthys meeki', '慈鲷', '淡水', '半攻击性', '150L', '24-28°C', '6.5-7.5', '12-15cm', '10年', 70, '杂食性', '每天2次', '适量', '喉部红色，会展开鳃盖威吓。', ['中型鱼'], [], ['小型鱼'], ['进阶', '中型'], 4.2, '🐠', '#ef4444', 'fish_firemouth'),
      new FishSpecies(79, '蓝宝石', 'Andinoacara pulcher', '慈鲷', '淡水', '半攻击性', '150L', '22-28°C', '6.5-7.5', '15-18cm', '8-10年', 70, '杂食性', '每天2次', '适量', '蓝绿色身体带闪光斑点。', ['中大型鱼'], [], ['小型鱼'], ['进阶', '中型'], 4.4, '🐠', '#06b6d4', 'fish_green_terror'),
      new FishSpecies(80, '德州豹', 'Herichthys cyanoguttatus', '慈鲷', '淡水', '攻击性', '300L', '20-28°C', '6.5-8.0', '25-30cm', '10-15年', 60, '杂食性', '每天2次', '适量', '北美最大的慈鲷，非常强壮。', ['大型鱼'], [], ['中小型鱼'], ['进阶', '大型'], 4.0, '🐠', '#22c55e', 'fish_texas_cichlid'),
      new FishSpecies(81, '澳洲彩虹', 'Melanotaenia boesemani', '彩虹鱼', '淡水', '温和', '100L', '24-28°C', '7.0-8.0', '10-12cm', '5-8年', 75, '杂食性', '每天2次', '适量', '前半身蓝色后半身橙色，非常漂亮。', ['彩虹鱼', '中型鱼'], [], ['小型鱼'], ['进阶', '群游'], 4.7, '🐟', '#f97316', 'fish_boesemani_rainbow'),
      new FishSpecies(82, '红彩虹', 'Glossolepis incisus', '彩虹鱼', '淡水', '温和', '100L', '24-28°C', '7.0-8.0', '12-15cm', '5-8年', 75, '杂食性', '每天2次', '适量', '雄性全身红色，非常壮观。', ['彩虹鱼', '中型鱼'], [], ['小型鱼'], ['进阶', '群游'], 4.6, '🐟', '#dc2626', 'fish_red_rainbow'),
      new FishSpecies(83, '石美人', 'Melanotaenia splendida', '彩虹鱼', '淡水', '温和', '100L', '22-28°C', '7.0-8.0', '10-12cm', '5-8年', 80, '杂食性', '每天2次', '适量', '多种颜色变种，适应性强。', ['彩虹鱼', '中型鱼'], [], ['小型鱼'], ['进阶', '群游'], 4.4, '🐟', '#8b5cf6', 'fish_splendid_rainbow'),
      new FishSpecies(84, '蓝眼鳉', 'Pseudomugil furcatus', '彩虹鱼', '淡水', '温和', '40L', '24-28°C', '7.0-8.0', '4-5cm', '2-3年', 70, '杂食性', '每天2次', '少量', '黄色身体蓝色眼睛，小型彩虹鱼。', ['小型温和鱼'], [], ['大型鱼'], ['进阶', '小型'], 4.5, '🐟', '#eab308', 'fish_forktail_blue_eye'),
      new FishSpecies(85, '霓虹燕子', 'Pseudomugil gertrudae', '彩虹鱼', '淡水', '温和', '40L', '24-30°C', '6.5-7.5', '3-4cm', '2-3年', 65, '杂食性', '每天2次', '少量', '透明身体带黄色斑点，鳍很漂亮。', ['小型温和鱼'], [], ['大型鱼'], ['进阶', '小型'], 4.6, '🐟', '#fde047', 'fish_spotted_blue_eye'),
      new FishSpecies(86, '泰国鲫', 'Barbonymus schwanenfeldii', '鲤科', '淡水', '活泼', '500L', '22-28°C', '6.5-7.5', '30-35cm', '10年', 60, '杂食性', '每天2次', '大量', '银色大型鲤科鱼，需要超大缸。', ['大型鱼'], [], ['小型鱼'], ['进阶', '大型'], 3.8, '🐟', '#a3a3a3', 'fish_tinfoil_barb'),
      new FishSpecies(87, '黑线飞狐', 'Garra cambodgiensis', '鲤科', '淡水', '温和', '80L', '22-26°C', '6.5-7.5', '10-12cm', '8年', 80, '杂食性', '每天1次', '藻类/饲料', '身体有黑色纵线，除藻能力强。', ['中型鱼'], [], [], ['进阶', '清洁'], 4.2, '🐟', '#1f2937', 'fish_garra'),
      new FishSpecies(88, '红尾金线', 'Tanichthys micagemmae', '鲤科', '淡水', '温和', '40L', '18-24°C', '6.5-7.5', '3-4cm', '3-5年', 90, '杂食性', '每天2次', '少量', '类似白云金丝但尾鳍红色。', ['小型温和鱼'], [], ['大型鱼'], ['新手', '冷水'], 4.4, '🐟', '#ef4444', 'fish_vietnam_cardinal'),
      new FishSpecies(89, '珍珠鼠', 'Corydoras gossei', '鼠鱼', '淡水', '温和', '60L', '22-26°C', '6.0-7.5', '5-6cm', '10年', 75, '杂食性', '每天1-2次', '沉底饲料', '身上有珍珠般的斑点。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['进阶', '底栖'], 4.5, '🐡', '#e5e7eb', 'fish_gossei_cory'),


      new FishSpecies(92, '红头鼠', 'Corydoras adolfoi', '鼠鱼', '淡水', '温和', '60L', '24-28°C', '6.0-7.0', '5-6cm', '10年', 70, '杂食性', '每天1-2次', '沉底饲料', '头部有橙红色斑块。', ['灯科鱼', '小型鱼'], [], ['大型慈鲷'], ['进阶', '底栖'], 4.7, '🐡', '#f97316', 'fish_adolfoi_cory'),

      new FishSpecies(94, '红眼鱼', 'Moenkhausia sanctaefilomenae', '灯科鱼', '淡水', '温和', '80L', '22-28°C', '6.0-8.0', '6-7cm', '5年', 85, '杂食性', '每天2次', '适量', '眼睛上半部红色，尾柄有黑斑。', ['灯科鱼', '中型鱼'], [], ['小型鱼'], ['新手', '群游'], 4.3, '🐟', '#ef4444', 'fish_red_eye_tetra'),
      new FishSpecies(95, '银屏灯', 'Moenkhausia pittieri', '灯科鱼', '淡水', '温和', '80L', '24-28°C', '6.0-7.5', '5-6cm', '5年', 80, '杂食性', '每天2次', '少量', '银色身体带钻石般闪光。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['进阶', '群游'], 4.4, '🐟', '#e5e7eb', 'fish_diamond_tetra'),
      new FishSpecies(96, '黑莲灯', 'Hyphessobrycon herbertaxelrodi', '灯科鱼', '淡水', '温和', '60L', '23-27°C', '5.5-7.0', '4-5cm', '5年', 85, '杂食性', '每天2次', '少量', '黑色身体带金色条纹。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.5, '🐟', '#1f2937', 'fish_black_neon_tetra'),
      new FishSpecies(97, '红尾玻璃', 'Prionobrama filigera', '灯科鱼', '淡水', '温和', '60L', '22-28°C', '6.0-7.5', '5-6cm', '5年', 85, '杂食性', '每天2次', '少量', '透明身体红色尾鳍。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.3, '🐟', '#ef4444', 'fish_glass_bloodfin'),
      new FishSpecies(98, '企鹅灯', 'Thayeria boehlkei', '灯科鱼', '淡水', '温和', '60L', '22-28°C', '6.0-7.5', '6-7cm', '5年', 85, '杂食性', '每天2次', '少量', '斜着游泳像企鹅，非常有趣。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.4, '🐟', '#1f2937', 'fish_penguin_tetra'),
      new FishSpecies(99, '玫瑰扯旗', 'Hyphessobrycon rosaceus', '灯科鱼', '淡水', '温和', '60L', '24-28°C', '6.0-7.5', '4-5cm', '5年', 85, '杂食性', '每天2次', '少量', '粉红色身体，背鳍高耸。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['新手', '群游'], 4.5, '🐟', '#f472b6', 'fish_rosy_tetra'),
      new FishSpecies(100, '血心灯', 'Hyphessobrycon erythrostigma', '灯科鱼', '淡水', '温和', '80L', '23-28°C', '5.5-7.0', '6-8cm', '5年', 75, '杂食性', '每天2次', '少量', '身体中央有红色心形斑点。', ['灯科鱼', '鼠鱼'], [], ['大型鱼'], ['进阶', '群游'], 4.6, '🐟', '#ef4444', 'fish_bleeding_heart_tetra')
    ]
  }

  public getAllFishes(): FishSpecies[] {
    return this.fishes
  }

  public getFishById(id: number): FishSpecies | undefined {
    return this.fishes.find(f => f.id === id)
  }

  public getFishesByCategory(category: string): FishSpecies[] {
    return this.fishes.filter(f => f.category === category)
  }

  public getFishesByTag(tag: string): FishSpecies[] {
    return this.fishes.filter(f => f.tags.includes(tag))
  }

  public searchFishes(keyword: string): FishSpecies[] {
    const lowerKeyword = keyword.toLowerCase()
    return this.fishes.filter(f =>
      f.name.toLowerCase().includes(lowerKeyword) ||
      f.scientificName.toLowerCase().includes(lowerKeyword) ||
      f.category.toLowerCase().includes(lowerKeyword) ||
      f.tags.some(t => t.toLowerCase().includes(lowerKeyword))
    )
  }

  public getCategories(): string[] {
    const result: string[] = []
    for (let i = 0; i < this.fishes.length; i++) {
      const cat = this.fishes[i].category
      if (result.indexOf(cat) === -1) {
        result.push(cat)
      }
    }
    return result
  }

  public getRecommendedFishes(limit: number = 5): FishSpecies[] {
    const sorted = this.fishes.slice().sort((a, b) => b.rating - a.rating)
    return sorted.slice(0, limit)
  }

  public getBeginnerFishes(): FishSpecies[] {
    return this.fishes.filter(f => f.tags.includes('新手'))
  }
}

export const fishStore = FishStore.getInstance()
