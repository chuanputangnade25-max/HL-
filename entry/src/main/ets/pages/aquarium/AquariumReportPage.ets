// 水族箱报告页面
import { router, promptAction } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'
import { BleDeviceScanDialog } from '../../components/BleDeviceScanDialog'
import { ScanResult } from '../../services/BleManager'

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
  @State tempInputValue: string = ''
  @State phInputValue: string = ''
  private tabOptions: string[] = ['本周', '本月', '全年']
  // 蓝牙扫描弹窗控制器
  private scanDialogController: CustomDialogController | null = null

  aboutToAppear() {
    const params = router.getParams() as Record<string, number>
    if (params && params.aquariumId) {
      this.aquarium = aquariumStore.getAquariumById(params.aquariumId) || null
    }
    // 如果没有传参，使用第一个鱼缸
    if (!this.aquarium) {
      const aquariums = aquariumStore.getAquariums()
      if (aquariums.length > 0) {
        this.aquarium = aquariums[0]
      }
    }
  }

  build() {
    Column() {
      // 封面照片区域
      this.CoverSection()
      // 日期选择器 - 固定在封面下方
      this.DateFilterSection()
      Scroll() {
        Column() {
          // 蓝牙设备区域
          this.BluetoothSection()
          this.StabilityScoreSection()
          this.StatsGridSection()
          this.InsightBannerSection()
          this.WaterChartSection()
          this.ActivityLogSection()
          this.InhabitantsSection()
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
        .backgroundColor('#00000040')
        .borderRadius(20)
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
        .backgroundColor('#00000040')
        .borderRadius(20)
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
      .padding({ left: 16, right: 16, top: 48 })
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
  DateFilterSection() {
    Row() {
      ForEach(this.tabOptions, (item: string, index: number) => {
        Text(item)
          .fontSize(14)
          .fontWeight(this.selectedTab === index ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
          .backgroundColor(this.selectedTab === index ? $r('app.color.surface') : Color.Transparent)
          .layoutWeight(1)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(8)
          .onClick(() => { this.selectedTab = index })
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
    this.scanDialogController.open()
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
      Text('鱼缸稳定性评分')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        Row() {
          Text('92%')
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
          Text('状态优秀')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 16, bottom: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Bottom)

        // 进度条
        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(12)
            .backgroundColor($r('app.color.icon_bg'))
            .borderRadius(6)
          Row()
            .width('92%')
            .height(12)
            .backgroundColor($r('app.color.primary'))
            .borderRadius(6)
        }
        .width('100%')
        .margin({ top: 12 })

        Text('水质参数处于最佳状态，过去7天内未检测到明显波动。')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 12 })
          .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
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

        // 鱼只数量卡片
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
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .margin({ top: 16 })
    .bindSheet($$this.showTempInputDialog, this.TempInputSheet(), {
      height: 280,
      backgroundColor: $r('app.color.background'),
      showClose: false
    })
    .bindSheet($$this.showPHInputDialog, this.PHInputSheet(), {
      height: 280,
      backgroundColor: $r('app.color.background'),
      showClose: false
    })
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
      Row() {
        Text('水质参数')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('完整历史')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: 16 })

      Column() {
        // 图例
        Row() {
          Row() {
            Circle().width(8).height(8).fill($r('app.color.primary'))
            Text('温度').fontSize(12).fontColor($r('app.color.text_secondary')).margin({ left: 6 })
          }
          Row() {
            Circle().width(8).height(8).fill('#3b82f6')
            Text('pH').fontSize(12).fontColor($r('app.color.text_secondary')).margin({ left: 6 })
          }
          .margin({ left: 16 })
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .margin({ bottom: 16 })

        // 简化的图表区域
        Column() {
          // 模拟折线图的简化显示
          Row() {
            ForEach([65, 55, 70, 50, 60, 55, 58], (height: number, index: number) => {
              Column() {
                Column()
                  .width(8)
                  .height(height)
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(4)
              }
              .height(80)
              .justifyContent(FlexAlign.End)
              .layoutWeight(1)
            })
          }
          .width('100%')
          .height(80)
        }
        .width('100%')
        .margin({ bottom: 8 })

        // X轴标签
        Row() {
          Text('周一').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周二').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周三').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周四').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周五').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周六').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
          Text('周日').fontSize(10).fontColor($r('app.color.text_secondary')).layoutWeight(1).textAlign(TextAlign.Center)
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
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

      Column() {
        this.ActivityItem('💧', '换水 (20%)', '参数稳定', '今天', '10:00', '#14b8a6', true)
        this.ActivityItem('🍽️', '喂食', '薄片 & 血虫', '昨天', '18:30', '#f97316', true)
        this.ActivityItem('🧪', '水质测试', '氨: 0ppm, 亚硝酸盐: 0ppm', '10月24日', '16:15', '#a855f7', false)
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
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
  InhabitantsSection() {
    Column() {
      Text('鱼缸成员')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        this.FishCard('红绿灯', 8)
        this.FishCard('斗鱼', 1)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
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
