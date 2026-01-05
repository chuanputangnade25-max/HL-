// 水族箱报告页面
import { router, promptAction } from '@kit.ArkUI'
import { AquariumData, AquariumFish, aquariumStore } from '../../model/AquariumModel'
import { BleDeviceScanDialog } from '../../components/BleDeviceScanDialog'
import { MockBleDeviceScanDialog } from '../../components/MockBleDeviceScanDialog'
import { ScanResult } from '../../services/BleManager'
import { WaterQualityChart, WaterQualityDataPoint, TimeRange } from '../../components/WaterQualityChart'
import { waterQualityStore } from '../../model/WaterQualityModel'
import { StabilityScoreCard } from '../../components/StabilityScoreCard'
import { StabilityScore, stabilityScoreService } from '../../services/StabilityScoreService'
import { ActivityLog, activityLogStore } from '../../model/ActivityLogModel'

// 是否使用模拟蓝牙模式（模拟器上设为 true）
const USE_MOCK_BLE: boolean = true

@Entry
@Component
struct AquariumReportPage {
  @State selectedTab: number = 0
  @State aquarium: AquariumData | null = null
  // 手动输入数据
  @State manualTemperature: string = '26'
  @State manualPH: string = '7.0'
  @State showTempInputDialog: boolean = false
  @State showPHInputDialog: boolean = false
  @State showFishListDialog: boolean = false
  @State tempInputValue: string = ''
  @State phInputValue: string = ''
  private tabOptions: string[] = ['本周', '本月', '全年']
  // 功能切换器
  @State selectedFeatureTab: number = 0
  private featureTabOptions: string[] = ['鱼缸', '鱼类', '日志']
  // 蓝牙扫描弹窗控制器
  private scanDialogController: CustomDialogController | null = null
  // 水质图表数据
  @State waterQualityData: WaterQualityDataPoint[] = []
  @State chartTimeRange: TimeRange = 'week'
  // 稳定性评分
  @State stabilityScore: StabilityScore | null = null
  // 活动日志
  @State activityLogs: ActivityLog[] = []
  // 保存当前鱼缸ID，用于页面返回时刷新
  private currentAquariumId: number = 0

  aboutToAppear() {
    const params = router.getParams() as Record<string, number>
    if (params && params.aquariumId) {
      this.currentAquariumId = params.aquariumId
      this.aquarium = aquariumStore.getAquariumById(params.aquariumId) || null
    }
    // 如果没有传参，使用第一个鱼缸
    if (!this.aquarium) {
      const aquariums = aquariumStore.getAquariums()
      if (aquariums.length > 0) {
        this.aquarium = aquariums[0]
        this.currentAquariumId = this.aquarium.id
      }
    }
    // 从鱼缸数据加载温度和pH初始值
    if (this.aquarium) {
      // 解析温度值（去掉°C后缀）
      const tempStr = this.aquarium.temperature.replace('°C', '').trim()
      this.manualTemperature = tempStr || '26'
      // 加载pH值
      this.manualPH = this.aquarium.ph || '7.0'
    }
    // 初始化水质图表数据
    this.loadWaterQualityData()
    // 计算稳定性评分
    this.calculateStabilityScore()
    // 加载活动日志
    this.loadActivityLogs()
  }

  // 页面显示时刷新数据（从其他页面返回时触发）
  onPageShow() {
    // 重新加载鱼缸数据，确保鱼种数量等信息实时同步
    if (this.currentAquariumId > 0) {
      this.aquarium = aquariumStore.getAquariumById(this.currentAquariumId) || null
      // 重新计算稳定性评分
      this.calculateStabilityScore()
    }
  }

  // 加载水质数据
  private loadWaterQualityData(): void {
    if (this.aquarium) {
      // 使用当前手动输入的数据生成图表
      this.waterQualityData = this.generateCurrentDataChart(this.chartTimeRange)
    } else {
      this.waterQualityData = []
    }
  }

  // 根据当前手动输入的数据生成图表数据
  private generateCurrentDataChart(range: TimeRange): WaterQualityDataPoint[] {
    const data: WaterQualityDataPoint[] = []
    const now = Date.now()
    const currentTemp = parseFloat(this.manualTemperature) || 26
    const currentPh = parseFloat(this.manualPH) || 7.0

    if (range === 'week') {
      const weekLabels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
      for (let i = 0; i < 7; i++) {
        data.push({
          timestamp: now - (6 - i) * 24 * 60 * 60 * 1000,
          temperature: currentTemp,  // 使用当前输入的温度
          ph: currentPh,             // 使用当前输入的pH
          label: weekLabels[i]
        })
      }
    } else if (range === 'month') {
      for (let i = 0; i < 30; i++) {
        const day = i + 1
        data.push({
          timestamp: now - (29 - i) * 24 * 60 * 60 * 1000,
          temperature: currentTemp,
          ph: currentPh,
          label: i % 5 === 0 ? `${day}日` : ''
        })
      }
    } else {
      const months = ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月']
      for (let i = 0; i < 12; i++) {
        data.push({
          timestamp: now - (11 - i) * 30 * 24 * 60 * 60 * 1000,
          temperature: currentTemp,
          ph: currentPh,
          label: months[i]
        })
      }
    }

    return data
  }

  // 切换时间范围
  private onTimeRangeChange(index: number): void {
    this.selectedTab = index
    const ranges: TimeRange[] = ['week', 'month', 'year']
    this.chartTimeRange = ranges[index]
    this.loadWaterQualityData()
  }

  // 计算稳定性评分
  private calculateStabilityScore(): void {
    if (!this.aquarium) {
      this.stabilityScore = null
      return
    }

    // 获取水质记录
    const records = waterQualityStore.getWeeklyData(this.aquarium.id)

    // 获取当前温度和pH
    const currentTemp = parseFloat(this.manualTemperature) || 26
    const currentPh = parseFloat(this.manualPH) || 7.0

    // 计算评分
    this.stabilityScore = stabilityScoreService.calculateScore(
      this.aquarium,
      currentTemp,
      currentPh,
      records
    )

    // 同步评分状态到鱼缸数据，以便首页显示
    this.syncStatusToAquarium()
  }

  // 同步稳定性评分状态到鱼缸数据
  private syncStatusToAquarium(): void {
    if (!this.aquarium || !this.stabilityScore) {
      return
    }

    const previousStatus = this.aquarium.status
    const currentStatus = this.stabilityScore.levelText

    // 检查状态是否有变化，避免不必要的更新
    if (this.aquarium.status !== this.stabilityScore.levelText ||
        this.aquarium.statusColor !== this.stabilityScore.levelColor) {
      this.aquarium.status = this.stabilityScore.levelText
      this.aquarium.statusColor = this.stabilityScore.levelColor
      // 持久化更新
      aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)

      // 触发成绩检测
      this.checkStabilityAchievements(this.stabilityScore.totalScore, previousStatus, currentStatus)
    }
  }

  // 检测稳定性相关成绩
  private async checkStabilityAchievements(score: number, previousStatus: string, currentStatus: string): Promise<void> {
    try {
      const achievementServiceModule = await import('../../services/AchievementService')
      await achievementServiceModule.achievementService.onStabilityScoreUpdated(score, previousStatus, currentStatus)
    } catch (err) {
      console.error('AquariumReportPage: checkStabilityAchievements error', JSON.stringify(err))
    }
  }

  // 加载活动日志
  private loadActivityLogs(): void {
    if (!this.aquarium) {
      this.activityLogs = []
      return
    }
    this.activityLogs = activityLogStore.getLogsByAquarium(this.aquarium.id, 10)
  }

  // 格式化日期显示
  private formatLogDate(timestamp: number): string {
    const now = new Date()
    const date = new Date(timestamp)
    const diffDays = Math.floor((now.getTime() - timestamp) / (24 * 60 * 60 * 1000))

    if (diffDays === 0) {
      return '今天'
    } else if (diffDays === 1) {
      return '昨天'
    } else if (diffDays < 7) {
      return `${diffDays}天前`
    } else {
      return `${date.getMonth() + 1}月${date.getDate()}日`
    }
  }

  // 格式化时间显示
  private formatLogTime(timestamp: number): string {
    const date = new Date(timestamp)
    const hours = date.getHours().toString().padStart(2, '0')
    const minutes = date.getMinutes().toString().padStart(2, '0')
    return `${hours}:${minutes}`
  }

  build() {
    Column() {
      // 封面照片区域
      this.CoverSection()
      // 功能切换器 - 固定在封面下方
      this.FeatureTabSection()
      Scroll() {
        Column() {
          // 根据选中的功能Tab显示不同内容
          if (this.selectedFeatureTab === 0) {
            // 鱼缸Tab：蓝牙设备、稳定性评分、鱼缸信息、水质参数
            this.BluetoothSection()
            this.StabilityScoreSection()
            this.StatsGridSection()
            this.InsightBannerSection()
            this.WaterChartSection()
          } else if (this.selectedFeatureTab === 1) {
            // 鱼类Tab：只有鱼缸成员
            this.InhabitantsFullSection()
          } else {
            // 日志Tab：只有活动日志
            this.ActivityLogFullSection()
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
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
  FeatureTabSection() {
    Row() {
      ForEach(this.featureTabOptions, (item: string, index: number) => {
        Text(item)
          .fontSize(14)
          .fontWeight(this.selectedFeatureTab === index ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.selectedFeatureTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
          .backgroundColor(this.selectedFeatureTab === index ? '#36e27b20' : Color.Transparent)
          .layoutWeight(1)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(8)
          .onClick(() => {
            this.selectedFeatureTab = index
          })
      })
    }
    .width('100%')
    .height(44)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .padding(4)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder
  CoverSection() {
    Stack() {
      // 封面照片或默认背景
      if (this.aquarium && this.aquarium.coverImage && this.aquarium.coverImage.length > 0) {
        if (this.aquarium.coverImage.startsWith('resource://')) {
          // 使用资源图片
          Image($r('app.media.OIP'))
            .width('100%')
            .height(220)
            .objectFit(ImageFit.Cover)
        } else {
          // 用户选择的照片
          Image(this.aquarium.coverImage)
            .width('100%')
            .height(220)
            .objectFit(ImageFit.Cover)
        }
      } else {
        Column()
          .width('100%')
          .height(220)
          .backgroundColor($r('app.color.card_highlight'))
      }

      // 渐变遮罩
      Column()
        .width('100%')
        .height(220)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#00000000', 0], ['#00000080', 1]]
        })

      // 顶部导航栏
      Row() {
        Row() {
          Text('‹')
            .fontSize(28)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          router.back()
        })

        Blank()

        Row() {
          Text('✏️')
            .fontSize(18)
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.aquarium) {
            router.pushUrl({
              url: 'pages/aquarium/AquariumEditPage',
              params: { aquariumId: this.aquarium.id }
            })
          }
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 56 })
      .position({ x: 0, y: 0 })

      // 底部鱼缸信息
      Column() {
        Text(this.aquarium?.name || '我的鱼缸')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Row() {
          Text(this.aquarium?.volume || '0L')
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
          Text(' · ')
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
          Text(this.aquarium?.type || '淡水')
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
          Text(' · ')
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
          Text(this.aquarium?.temperature || '26°C')
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
        }
        .margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
      .alignItems(HorizontalAlign.Start)
      .position({ x: 0, y: '100%' })
      .translate({ y: '-100%' })
    }
    .width('100%')
    .height(220)
  }

  @Builder
  BluetoothSection() {
    Column() {
      Row() {
        Text('蓝牙设备')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.aquarium?.hasBoundDevice()) {
        // 已绑定设备
        Row() {
          Row() {
            Column() {
              Text('📶').fontSize(20)
            }
            .width(40)
            .height(40)
            .backgroundColor('#36e27b20')
            .borderRadius(20)
            .justifyContent(FlexAlign.Center)

            Column() {
              Text(this.aquarium.boundDeviceName || '蓝牙设备')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text('已绑定')
                .fontSize(12)
                .fontColor($r('app.color.primary'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 })
          }

          Blank()

          Row({ space: 8 }) {
            Button('更换')
              .fontSize(12)
              .fontColor($r('app.color.primary'))
              .backgroundColor('#36e27b20')
              .borderRadius(12)
              .height(28)
              .onClick(() => {
                this.openScanDialog()
              })

            Button('解绑')
              .fontSize(12)
              .fontColor('#ef4444')
              .backgroundColor('#1a3d2a')
              .borderRadius(12)
              .height(28)
              .onClick(() => {
                this.unbindDevice()
              })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
      } else {
        // 未绑定设备
        Row() {
          Row() {
            Column() {
              Text('📡').fontSize(20)
            }
            .width(40)
            .height(40)
            .backgroundColor('#36e27b20')
            .borderRadius(20)
            .justifyContent(FlexAlign.Center)

            Column() {
              Text('连接蓝牙设备')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text('自动获取水温、pH等数据')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 })
          }

          Blank()

          Button('扫描')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(12)
            .height(28)
            .onClick(() => {
              this.openScanDialog()
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
      }
    }
    .width('100%')
    .margin({ top: 16 })
  }

  // 打开蓝牙扫描弹窗
  private openScanDialog(): void {
    if (USE_MOCK_BLE) {
      // 模拟模式
      this.scanDialogController = new CustomDialogController({
        builder: MockBleDeviceScanDialog({
          boundDeviceMac: this.aquarium?.boundDeviceMac || '',
          aquariumName: this.aquarium?.name || '',
          onDeviceSelected: (device) => {
            this.bindMockDevice(device.macAddress, device.deviceName)
          }
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center,
        customStyle: true
      })
    } else {
      // 真实蓝牙模式
      this.scanDialogController = new CustomDialogController({
        builder: BleDeviceScanDialog({
          boundDeviceMac: this.aquarium?.boundDeviceMac,
          onDeviceSelected: (device: ScanResult) => {
            this.bindDevice(device)
          }
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center,
        customStyle: true
      })
    }
    this.scanDialogController.open()
  }

  // 绑定模拟设备
  private bindMockDevice(macAddress: string, deviceName: string): void {
    if (!this.aquarium) return

    this.aquarium.boundDeviceMac = macAddress
    this.aquarium.boundDeviceName = deviceName
    this.aquarium.boundDeviceId = macAddress.replace(/:/g, '')

    aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
    promptAction.showToast({ message: '设备绑定成功（模拟）', duration: 2000 })
  }

  // 绑定设备
  private bindDevice(device: ScanResult): void {
    if (!this.aquarium) return

    this.aquarium.boundDeviceMac = device.macAddress
    this.aquarium.boundDeviceName = device.deviceName
    this.aquarium.boundDeviceId = ''

    aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
    promptAction.showToast({ message: '设备绑定成功', duration: 2000 })
  }

  // 解绑设备
  private unbindDevice(): void {
    AlertDialog.show({
      title: '解绑设备',
      message: '确定要解绑当前蓝牙设备吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '解绑',
        fontColor: '#ef4444',
        action: () => {
          if (!this.aquarium) return

          this.aquarium.boundDeviceMac = ''
          this.aquarium.boundDeviceName = ''
          this.aquarium.boundDeviceId = ''
          this.aquarium.lastBleStatus = null

          aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
          promptAction.showToast({ message: '设备已解绑', duration: 2000 })
        }
      }
    })
  }

  @Builder
  StabilityScoreSection() {
    Column() {
      if (this.stabilityScore) {
        StabilityScoreCard({ score: this.stabilityScore })
      } else {
        // 加载中或无数据状态
        Column() {
          Text('鱼缸稳定性评分')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 12 })

          Column() {
            Text('📊')
              .fontSize(32)
              .margin({ bottom: 8 })
            Text('正在计算评分...')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .padding(40)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(16)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
      }
    }
    .width('100%')
    .margin({ top: 16 })
  }

  @Builder
  StatsGridSection() {
    Column() {
      Row() {
        // 温度卡片 - 可点击
        Column() {
          Column() {
            Text('🌡️').fontSize(20)
          }
          .width(40)
          .height(40)
          .backgroundColor('#36e27b20')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 8 })

          Text('平均温度')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
          Text(`${this.manualTemperature}°C`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
        }
        .width('31%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.tempInputValue = this.manualTemperature
          this.showTempInputDialog = true
        })
        .bindSheet($$this.showTempInputDialog, this.TempInputSheet(), {
          height: 280,
          backgroundColor: $r('app.color.background'),
          showClose: false
        })

        // pH卡片 - 可点击
        Column() {
          Column() {
            Text('💧').fontSize(20)
          }
          .width(40)
          .height(40)
          .backgroundColor('#36e27b20')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 8 })

          Text('当前pH')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
          Text(this.manualPH)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
        }
        .width('31%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.phInputValue = this.manualPH
          this.showPHInputDialog = true
        })
        .bindSheet($$this.showPHInputDialog, this.PHInputSheet(), {
          height: 280,
          backgroundColor: $r('app.color.background'),
          showClose: false
        })

        // 鱼只数量卡片 - 可点击查看鱼种
        Column() {
          Column() {
            Text('🐟').fontSize(20)
          }
          .width(40)
          .height(40)
          .backgroundColor('#36e27b20')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 8 })

          Text('鱼只数量')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
          Text(`${this.aquarium?.getTotalFishCount() || 0}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })
        }
        .width('31%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.showFishListDialog = true
        })
        .bindSheet($$this.showFishListDialog, this.FishListSheet(), {
          height: SheetSize.MEDIUM,
          backgroundColor: $r('app.color.background'),
          showClose: false
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      // 蓝牙数据提示
      Row() {
        Text(this.aquarium?.hasBoundDevice() ? '📶 数据已通过蓝牙自动同步' : '💡 点击卡片可手动输入，连接蓝牙后自动同步')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 12 })
    }
    .width('100%')
    .margin({ top: 16 })
  }

  @Builder
  TempInputSheet() {
    Column() {
      Row() {
        Text('设置平均温度')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 16 })

      Row() {
        TextInput({ placeholder: '请输入温度', text: this.tempInputValue })
          .layoutWeight(1)
          .height(56)
          .fontSize(18)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .type(InputType.NUMBER_DECIMAL)
          .onChange((value: string) => {
            this.tempInputValue = value
          })
        Text('°C')
          .fontSize(18)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 12 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Row() {
        Button('取消')
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.surface'))
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            this.showTempInputDialog = false
          })

        Button('确定')
          .fontSize(16)
          .fontColor($r('app.color.background'))
          .backgroundColor($r('app.color.primary'))
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .margin({ left: 12 })
          .onClick(() => {
            if (this.tempInputValue.trim()) {
              this.manualTemperature = this.tempInputValue.trim()
              // 保存到鱼缸数据并持久化
              if (this.aquarium) {
                this.aquarium.temperature = `${this.manualTemperature}°C`
                aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
              }
              // 更新图表数据
              this.loadWaterQualityData()
              // 重新计算稳定性评分
              this.calculateStabilityScore()
            }
            this.showTempInputDialog = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 24 })
    }
    .width('100%')
  }

  @Builder
  PHInputSheet() {
    Column() {
      Row() {
        Text('设置pH值')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 16 })

      Row() {
        TextInput({ placeholder: '请输入pH值', text: this.phInputValue })
          .layoutWeight(1)
          .height(56)
          .fontSize(18)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .type(InputType.NUMBER_DECIMAL)
          .onChange((value: string) => {
            this.phInputValue = value
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Row() {
        Button('取消')
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.surface'))
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            this.showPHInputDialog = false
          })

        Button('确定')
          .fontSize(16)
          .fontColor($r('app.color.background'))
          .backgroundColor($r('app.color.primary'))
          .borderRadius(24)
          .height(48)
          .layoutWeight(1)
          .margin({ left: 12 })
          .onClick(() => {
            if (this.phInputValue.trim()) {
              this.manualPH = this.phInputValue.trim()
              // 保存到鱼缸数据并持久化
              if (this.aquarium) {
                this.aquarium.ph = this.manualPH
                aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
              }
              // 更新图表数据
              this.loadWaterQualityData()
              // 重新计算稳定性评分
              this.calculateStabilityScore()
            }
            this.showPHInputDialog = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 24 })
    }
    .width('100%')
  }

  @Builder
  FishListSheet() {
    Column() {
      // 标题栏
      Row() {
        Text('鱼缸成员')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text('×')
          .fontSize(24)
          .fontColor($r('app.color.text_secondary'))
          .onClick(() => {
            this.showFishListDialog = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 16 })

      // 鱼种列表
      if (this.aquarium && this.aquarium.fishes.length > 0) {
        Scroll() {
          Column() {
            ForEach(this.aquarium.fishes, (fish: AquariumFish, index: number) => {
              Row() {
                // 鱼种图片或图标
                if (fish.imageUrl && fish.imageUrl.length > 0) {
                  Image($r(`app.media.${fish.imageUrl}`))
                    .width(44)
                    .height(44)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(22)
                } else {
                  Column() {
                    Text(fish.icon || '🐟').fontSize(20)
                  }
                  .width(44)
                  .height(44)
                  .backgroundColor(fish.iconBgColor ? fish.iconBgColor + '20' : '#36e27b20')
                  .borderRadius(22)
                  .justifyContent(FlexAlign.Center)
                }

                Column() {
                  Text(fish.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                  if (fish.scientificName) {
                    Text(fish.scientificName)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .fontStyle(FontStyle.Italic)
                      .margin({ top: 2 })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12 })

                // 加减按钮
                Row() {
                  // 减少按钮
                  Column() {
                    Text('−')
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(fish.count > 1 ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
                  }
                  .width(32)
                  .height(32)
                  .backgroundColor($r('app.color.card_highlight'))
                  .borderRadius(16)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    if (this.aquarium && fish.count > 1) {
                      this.aquarium.fishes[index].count -= 1
                      // 同步更新fishCount字段
                      this.aquarium.fishCount = this.aquarium.getTotalFishCount()
                      aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
                      // 触发UI刷新
                      this.aquarium = aquariumStore.getAquariumById(this.aquarium.id) || null
                    } else if (this.aquarium && fish.count === 1) {
                      // 数量为1时，移除该鱼种
                      this.aquarium.fishes.splice(index, 1)
                      // 同步更新fishCount字段
                      this.aquarium.fishCount = this.aquarium.getTotalFishCount()
                      aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
                      this.aquarium = aquariumStore.getAquariumById(this.aquarium.id) || null
                    }
                  })

                  // 数量显示
                  Text(`${fish.count}`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.primary'))
                    .margin({ left: 12, right: 12 })
                    .width(32)
                    .textAlign(TextAlign.Center)

                  // 增加按钮
                  Column() {
                    Text('+')
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor($r('app.color.text_primary'))
                  }
                  .width(32)
                  .height(32)
                  .backgroundColor($r('app.color.card_highlight'))
                  .borderRadius(16)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    if (this.aquarium) {
                      this.aquarium.fishes[index].count += 1
                      // 同步更新fishCount字段
                      this.aquarium.fishCount = this.aquarium.getTotalFishCount()
                      aquariumStore.updateAquarium(this.aquarium.id, this.aquarium)
                      // 触发UI刷新
                      this.aquarium = aquariumStore.getAquariumById(this.aquarium.id) || null
                    }
                  })
                }
              }
              .width('100%')
              .padding(12)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(12)
              .margin({ bottom: 8 })
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
      } else {
        Column() {
          Text('🐠')
            .fontSize(48)
            .margin({ bottom: 12 })
          Text('暂无鱼只')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
          Text('在编辑页面添加鱼种')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }

      // 底部统计和编辑按钮
      Row() {
        Column() {
          Text(`共 ${this.aquarium?.fishes.length || 0} 种`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text(`${this.aquarium?.getTotalFishCount() || 0} 只`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Button('选择鱼种')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor($r('app.color.primary'))
          .borderRadius(20)
          .height(40)
          .onClick(() => {
            this.showFishListDialog = false
            if (this.aquarium) {
              router.pushUrl({
                url: 'pages/fish/FishListPage',
                params: { aquariumId: this.aquarium.id }
              })
            }
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  StatCard(icon: string, label: string, value: string, iconBgColor: string) {
    Column() {
      Column() {
        Text(icon).fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor(iconBgColor + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 8 })

      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .fontWeight(FontWeight.Medium)
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 4 })
    }
    .width('31%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  InsightBannerSection() {
    Row() {
      Text('ℹ️')
        .fontSize(20)
        .margin({ right: 12 })
      Column() {
        Text('轻微pH波动')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ca8a04')
        Text('周二晚间pH略有下降，建议检查CO2注入速率。')
          .fontSize(12)
          .fontColor('#a16207')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#fef3c720')
    .borderRadius(16)
    .borderWidth(1)
    .borderColor('#fef3c750')
    .margin({ top: 16 })
  }

  @Builder
  WaterChartSection() {
    Column() {
      Text('水质参数')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        // 时间范围选择器
        Row() {
          ForEach(this.tabOptions, (item: string, index: number) => {
            Text(item)
              .fontSize(12)
              .fontWeight(this.selectedTab === index ? FontWeight.Bold : FontWeight.Medium)
              .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .backgroundColor(this.selectedTab === index ? '#36e27b20' : Color.Transparent)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(12)
              .onClick(() => { this.onTimeRangeChange(index) })
          })

          Blank()

          // 图例
          Row() {
            Circle().width(8).height(8).fill($r('app.color.primary'))
            Text('温度').fontSize(11).fontColor($r('app.color.text_secondary')).margin({ left: 4 })
          }
          Row() {
            Circle().width(8).height(8).fill('#3b82f6')
            Text('pH').fontSize(11).fontColor($r('app.color.text_secondary')).margin({ left: 4 })
          }
          .margin({ left: 12 })
        }
        .width('100%')
        .margin({ bottom: 12 })

        // MPChart 折线图
        WaterQualityChart({
          dataPoints: this.waterQualityData,
          timeRange: this.chartTimeRange,
          chartHeight: 180
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 16, bottom: 16 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  ActivityLogSection() {
    Column() {
      Text('活动日志')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      if (this.activityLogs.length > 0) {
        Column() {
          ForEach(this.activityLogs, (log: ActivityLog, index: number) => {
            this.ActivityItemFromLog(log, index < this.activityLogs.length - 1)
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Start)
      } else {
        Column() {
          Text('📋')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('暂无活动记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          Text('在提醒页完成任务后将自动记录')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(32)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  ActivityItemFromLog(log: ActivityLog, showDivider: boolean) {
    Column() {
      Row() {
        Column() {
          Text(log.icon).fontSize(18)
        }
        .width(40)
        .height(40)
        .backgroundColor(log.iconBgColor + '20')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(log.title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(log.description)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })

        Column() {
          Text(this.formatLogDate(log.timestamp))
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(this.formatLogTime(log.timestamp))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding(16)

      if (showDivider) {
        Divider().color($r('app.color.divider')).margin({ left: 72 })
      }
    }
  }

  @Builder
  ActivityItem(icon: string, title: string, desc: string, date: string, time: string, iconBgColor: string, showDivider: boolean) {
    Column() {
      Row() {
        Column() {
          Text(icon).fontSize(18)
        }
        .width(40)
        .height(40)
        .backgroundColor(iconBgColor + '20')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(desc)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })

        Column() {
          Text(date)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(time)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding(16)

      if (showDivider) {
        Divider().color($r('app.color.divider')).margin({ left: 72 })
      }
    }
  }

  @Builder
  InhabitantsFullSection() {
    Column() {
      Row() {
        Text('鱼缸成员')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Button('编辑')
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .borderRadius(12)
          .height(28)
          .onClick(() => {
            if (this.aquarium) {
              // 跳转到鱼种列表页面，传入当前鱼缸ID用于添加/管理鱼种
              router.pushUrl({
                url: 'pages/fish/FishListPage',
                params: { aquariumId: this.aquarium.id }
              })
            }
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      if (this.aquarium && this.aquarium.fishes.length > 0) {
        // 显示所有鱼种数据
        Column() {
          ForEach(this.aquarium.fishes, (fish: AquariumFish) => {
            Row() {
              // 鱼种图片或图标
              if (fish.imageUrl && fish.imageUrl.length > 0) {
                Image($r(`app.media.${fish.imageUrl}`))
                  .width(52)
                  .height(52)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(16)
              } else {
                Column() {
                  Text(fish.icon || '🐟').fontSize(24)
                }
                .width(52)
                .height(52)
                .backgroundColor(fish.iconBgColor ? fish.iconBgColor + '20' : '#36e27b20')
                .borderRadius(16)
                .justifyContent(FlexAlign.Center)
              }

              Column() {
                Text(fish.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                if (fish.scientificName) {
                  Text(fish.scientificName)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .fontStyle(FontStyle.Italic)
                    .margin({ top: 2 })
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 12 })

              Text(`× ${fish.count}`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary'))
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)
            .margin({ bottom: 12 })
            .onClick(() => {
              if (fish.fishId > 0) {
                router.pushUrl({
                  url: 'pages/fish/FishDetailPage',
                  params: { fishId: fish.fishId }
                })
              }
            })
          })
        }
        .width('100%')

        // 底部统计
        Row() {
          Text(`共 ${this.aquarium.fishes.length} 种，${this.aquarium.getTotalFishCount()} 只`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 8 })
      } else {
        // 无鱼种时显示提示
        Column() {
          Text('🐠')
            .fontSize(48)
            .margin({ bottom: 12 })
          Text('暂无鱼只')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
          Text('去鱼种百科添加您喜欢的鱼种吧')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
          Button('添加鱼种')
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(20)
            .height(40)
            .margin({ top: 16 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/fish/FishListPage' })
            })
        }
        .width('100%')
        .padding(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .margin({ top: 16 })
  }

  @Builder
  ActivityLogFullSection() {
    Column() {
      Text('活动日志')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      if (this.activityLogs.length > 0) {
        Column() {
          ForEach(this.activityLogs, (log: ActivityLog, index: number) => {
            this.ActivityItemFromLog(log, index < this.activityLogs.length - 1)
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Start)

        // 底部统计
        Row() {
          Text(`共 ${this.activityLogs.length} 条记录`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 12 })
      } else {
        Column() {
          Text('📋')
            .fontSize(48)
            .margin({ bottom: 12 })
          Text('暂无活动记录')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
          Text('在提醒页完成任务后将自动记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(40)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .margin({ top: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  InhabitantsSection() {
    Column() {
      Row() {
        Text('鱼缸成员')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        if (this.aquarium && this.aquarium.fishes.length > 0) {
          Text('查看全部 ›')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              this.showFishListDialog = true
            })
        }
      }
      .width('100%')
      .margin({ bottom: 16 })

      if (this.aquarium && this.aquarium.fishes.length > 0) {
        // 显示真实鱼种数据（最多显示4个）
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.aquarium.fishes.slice(0, 4), (fish: AquariumFish) => {
            Row() {
              // 鱼种图片或图标
              if (fish.imageUrl && fish.imageUrl.length > 0) {
                Image($r(`app.media.${fish.imageUrl}`))
                  .width(44)
                  .height(44)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(12)
              } else {
                Column() {
                  Text(fish.icon || '🐟').fontSize(20)
                }
                .width(44)
                .height(44)
                .backgroundColor(fish.iconBgColor ? fish.iconBgColor + '20' : '#36e27b20')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
              }

              Column() {
                Text(fish.name)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(`数量: ${fish.count}`)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 10 })
            }
            .width('48%')
            .padding(12)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(16)
            .margin({ bottom: 8 })
            .onClick(() => {
              // 跳转到鱼种详情页
              if (fish.fishId > 0) {
                router.pushUrl({
                  url: 'pages/fish/FishDetailPage',
                  params: { fishId: fish.fishId }
                })
              }
            })
          })
        }
        .width('100%')
      } else {
        // 无鱼种时显示提示去鱼种百科添加
        Row() {
          Text('💡')
            .fontSize(20)
            .margin({ right: 12 })
          Text('去鱼种百科添加您喜欢的鱼种吧')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .layoutWeight(1)
          Text('›')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .onClick(() => {
          router.pushUrl({ url: 'pages/fish/FishListPage' })
        })
      }
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  FishCard(name: string, count: number) {
    Row() {
      Column()
        .width(48)
        .height(48)
        .backgroundColor($r('app.color.card_highlight'))
        .borderRadius(12)

      Column() {
        Text(name)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`数量: ${count}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
    }
    .width('48%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
