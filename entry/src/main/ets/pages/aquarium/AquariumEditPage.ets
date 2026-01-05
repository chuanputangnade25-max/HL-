// 水族箱添加/编辑页面
import { router, promptAction } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { bleManager, ScanResult, ConnectionState } from '../../services/BleManager'
import { BleDeviceScanDialog } from '../../components/BleDeviceScanDialog'
import { MockBleDeviceScanDialog } from '../../components/MockBleDeviceScanDialog'

// 是否使用模拟蓝牙模式（模拟器上设为 true）
const USE_MOCK_BLE: boolean = true

@Entry
@Component
struct AquariumEditPage {
  @State aquariumName: string = ''
  @State capacity: string = ''
  @State selectedWaterType: number = 0
  @State selectedTankStyle: number = -1
  @State selectedFilterType: number = -1
  @State selectedSubstrate: number = -1
  @State locationNotes: string = ''
  // 新增字段
  @State targetTemperature: number = 26
  @State tankLength: string = ''
  @State tankWidth: string = ''
  @State tankHeight: string = ''
  @State hasHeater: boolean = true
  @State hasLighting: boolean = true
  @State lightingHours: number = 8
  @State hasAeration: boolean = true
  @State hasCO2: boolean = false
  @State hasWavemaker: boolean = false
  @State hasMister: boolean = false
  // 封面照片
  @State coverImageUri: string = ''
  // 编辑模式
  @State isEditMode: boolean = false
  @State editingAquariumId: number = 0
  // 蓝牙设备绑定
  @State boundDeviceMac: string = ''
  @State boundDeviceName: string = ''
  @State boundDeviceId: string = ''

  // 蓝牙扫描弹窗控制器
  private scanDialogController: CustomDialogController | null = null

  private waterTypes: string[] = ['淡水', '海水']
  private waterTypeDescs: string[] = ['社区缸、草缸、原生缸、南美缸', '珊瑚缸、纯鱼缸、海水缸']
  private waterTypeIcons: string[] = ['💧', '🌊']

  // 鱼缸风格类型
  private tankStyles: string[] = ['原生缸', '草缸', '南美缸', '生态缸', '裸缸']
  private tankStyleDescs: string[] = [
    '模拟溪流环境，饲养国内原生鱼',
    '以水草造景为主，需要CO₂和强光',
    '模拟南美水底环境，沉木为主景',
    '完整生态系统，需要喷淋和雾化',
    '无造景，便于观察和维护'
  ]
  private tankStyleIcons: string[] = ['🏞️', '🌿', '🪵', '🌳', '📦']

  private filterTypes: string[] = [
    '请选择过滤器类型',
    '滤筒过滤器',
    '瀑布/挂滤',
    '水妖精',
    '底缸过滤',
    '上滤/滴流盒',
    '周转箱滴流',
    '内置过滤器',
    '无过滤'
  ]

  // 底材类型
  private substrateTypes: string[] = [
    '请选择底材类型',
    '水草泥',
    '河沙',
    '鹅卵石',
    '化妆沙',
    '珊瑚砂',
    '火山石',
    '陶粒',
    '无底材'
  ]

  // 根据尺寸计算容量
  calculateCapacity(): void {
    const l = parseFloat(this.tankLength)
    const w = parseFloat(this.tankWidth)
    const h = parseFloat(this.tankHeight)
    if (!isNaN(l) && !isNaN(w) && !isNaN(h) && l > 0 && w > 0 && h > 0) {
      // 容量 = 长 × 宽 × 高 / 1000 (cm转L)
      const vol = Math.round(l * w * h / 1000)
      this.capacity = vol.toString()
    }
  }

  // 选择照片 - 直接调用系统选择器
  async selectPhoto(): Promise<void> {
    try {
      const photoPicker = new photoAccessHelper.PhotoViewPicker()
      const result = await photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      })
      if (result.photoUris && result.photoUris.length > 0) {
        this.coverImageUri = result.photoUris[0]
      }
    } catch (err) {
      console.error('Failed to select photo:', err)
    }
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>
    if (params && params.aquariumId) {
      this.isEditMode = true
      this.editingAquariumId = params.aquariumId
      const aquarium = aquariumStore.getAquariumById(params.aquariumId)
      if (aquarium) {
        this.loadAquariumData(aquarium)
      }
    }
  }

  // 加载现有鱼缸数据到表单
  loadAquariumData(aquarium: AquariumData): void {
    this.aquariumName = aquarium.name
    // 解析容量（去掉L后缀）
    const volMatch = aquarium.volume.match(/(\d+)/)
    if (volMatch) {
      this.capacity = volMatch[1]
    }
    // 解析温度（去掉°C后缀）
    const tempMatch = aquarium.temperature.match(/(\d+)/)
    if (tempMatch) {
      this.targetTemperature = parseInt(tempMatch[1])
    }
    // 设置水类型
    const waterTypeIdx = this.waterTypes.indexOf(aquarium.type)
    if (waterTypeIdx >= 0) {
      this.selectedWaterType = waterTypeIdx
    }
    // 设置鱼缸风格
    const tankStyleIdx = this.tankStyles.indexOf(aquarium.type)
    if (tankStyleIdx >= 0) {
      this.selectedTankStyle = tankStyleIdx
    }
    // 设置过滤器类型
    const filterIdx = this.filterTypes.indexOf(aquarium.filterType)
    if (filterIdx >= 0) {
      this.selectedFilterType = filterIdx
    }
    // 设置位置备注
    this.locationNotes = aquarium.locationNotes
    // 设置封面图片
    this.coverImageUri = aquarium.coverImage
    // 加载蓝牙绑定信息
    this.boundDeviceMac = aquarium.boundDeviceMac
    this.boundDeviceName = aquarium.boundDeviceName
    this.boundDeviceId = aquarium.boundDeviceId
  }

  // 打开蓝牙扫描弹窗
  openBleScanDialog(): void {
    if (USE_MOCK_BLE) {
      // 模拟模式
      this.scanDialogController = new CustomDialogController({
        builder: MockBleDeviceScanDialog({
          boundDeviceMac: this.boundDeviceMac,
          aquariumName: this.aquariumName,
          onDeviceSelected: (device) => {
            this.boundDeviceMac = device.macAddress
            this.boundDeviceName = device.deviceName
            this.boundDeviceId = device.macAddress.replace(/:/g, '')
            promptAction.showToast({ message: '设备绑定成功', duration: 2000 })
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
          boundDeviceMac: this.boundDeviceMac,
          onDeviceSelected: (device: ScanResult) => {
            this.boundDeviceMac = device.macAddress
            this.boundDeviceName = device.deviceName
            const deviceInfo = bleManager.connectedDeviceId
            if (deviceInfo) {
              this.boundDeviceId = deviceInfo
            }
            promptAction.showToast({ message: '设备绑定成功', duration: 2000 })
          }
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center,
        customStyle: true
      })
    }
    this.scanDialogController.open()
  }

  // 解绑蓝牙设备
  unbindBleDevice(): void {
    AlertDialog.show({
      title: '解绑设备',
      message: `确定要解绑 ${this.boundDeviceName} 吗？`,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '解绑',
        fontColor: '#ef4444',
        action: () => {
          // 如果当前连接的是这个设备，先断开
          if (bleManager.connectedDeviceMac === this.boundDeviceMac) {
            bleManager.disconnect()
          }
          this.boundDeviceMac = ''
          this.boundDeviceName = ''
          this.boundDeviceId = ''
          promptAction.showToast({ message: '设备已解绑', duration: 2000 })
        }
      }
    })
  }

  build() {
    Stack() {
      Column() {
        this.HeaderSection()
        Scroll() {
          Column() {
            this.CoverPhotoSection()
            this.BasicInfoSection()
            this.TankSizeSection()
            this.EnvironmentSection()
            this.EquipmentSection()
            this.BluetoothDeviceSection()
            this.AdvancedSettingsSection()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 120 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      this.SaveButton()
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  CoverPhotoSection() {
    Column() {
      Text('鱼缸封面')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      if (this.coverImageUri) {
        // 显示已选择的照片
        Stack() {
          Image(this.coverImageUri)
            .width('100%')
            .height(180)
            .objectFit(ImageFit.Cover)
            .borderRadius(16)

          // 删除按钮
          Row() {
            Text('✕')
              .fontSize(14)
              .fontColor(Color.White)
          }
          .width(28)
          .height(28)
          .backgroundColor('#00000080')
          .borderRadius(14)
          .justifyContent(FlexAlign.Center)
          .position({ x: '100%', y: 0 })
          .translate({ x: -36, y: 8 })
          .onClick(() => {
            this.coverImageUri = ''
          })

          // 重新选择按钮
          Row() {
            Text('📷')
              .fontSize(16)
            Text('更换照片')
              .fontSize(12)
              .fontColor(Color.White)
              .margin({ left: 4 })
          }
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#00000060')
          .borderRadius(16)
          .position({ x: '50%', y: '100%' })
          .translate({ x: '-50%', y: -40 })
          .onClick(() => {
            this.selectPhoto()
          })
        }
        .width('100%')
      } else {
        // 添加照片占位
        Column() {
          Text('📷')
            .fontSize(40)
          Text('添加鱼缸照片')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 8 })
          Text('建议比例 16:9')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .height(180)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .borderWidth(2)
        .borderColor($r('app.color.divider'))
        .borderStyle(BorderStyle.Dashed)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectPhoto()
        })
      }
    }
    .width('100%')
    .margin({ top: 24 })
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
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text(this.isEditMode ? '编辑鱼缸' : '添加鱼缸')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Blank()

      Row()
        .width(40)
        .height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 56, bottom: 12 })
  }

  @Builder
  BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 鱼缸名称
      Column() {
        Row() {
          Text('鱼缸名称')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('*')
            .fontSize(16)
            .fontColor($r('app.color.error'))
            .margin({ left: 4 })
        }
        .width('100%')
        .margin({ bottom: 8 })

        TextInput({ placeholder: '例如：客厅鱼缸', text: this.aquariumName })
          .width('100%')
          .height(56)
          .fontSize(16)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.aquariumName = value
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 容量
      Column() {
        Row() {
          Text('容量')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('*')
            .fontSize(16)
            .fontColor($r('app.color.error'))
            .margin({ left: 4 })
          Text('可通过下方尺寸自动计算')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 8 })
        }
        .width('100%')
        .margin({ bottom: 8 })

        Stack() {
          TextInput({ placeholder: '0', text: this.capacity })
            .width('100%')
            .height(56)
            .fontSize(16)
            .padding({ left: 16, right: 48 })
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .placeholderColor($r('app.color.text_secondary'))
            .fontColor($r('app.color.text_primary'))
            .type(InputType.Number)
            .onChange((value: string) => {
              this.capacity = value
            })
          Text('L')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .position({ x: '100%', y: '50%' })
            .translate({ x: -40, y: -10 })
        }
        .width('100%')
      }
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  TankSizeSection() {
    Column() {
      Row() {
        Text('📐')
          .fontSize(16)
        Text('鱼缸尺寸')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8 })
        Text('(可选)')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 4 })
      }
      .width('100%')
      .margin({ bottom: 16 })

      Row() {
        // 长度
        Column() {
          Text('长')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 })
          Row() {
            TextInput({ placeholder: '0', text: this.tankLength })
              .layoutWeight(1)
              .height(48)
              .fontSize(16)
              .padding({ left: 12, right: 8 })
              .backgroundColor(Color.Transparent)
              .placeholderColor($r('app.color.text_secondary'))
              .fontColor($r('app.color.text_primary'))
              .type(InputType.Number)
              .onChange((value: string) => {
                this.tankLength = value
                this.calculateCapacity()
              })
            Text('cm')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ right: 12 })
          }
          .width('100%')
          .height(48)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
        .layoutWeight(1)

        Text('×')
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8, right: 8 })

        // 宽度
        Column() {
          Text('宽')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 })
          Row() {
            TextInput({ placeholder: '0', text: this.tankWidth })
              .layoutWeight(1)
              .height(48)
              .fontSize(16)
              .padding({ left: 12, right: 8 })
              .backgroundColor(Color.Transparent)
              .placeholderColor($r('app.color.text_secondary'))
              .fontColor($r('app.color.text_primary'))
              .type(InputType.Number)
              .onChange((value: string) => {
                this.tankWidth = value
                this.calculateCapacity()
              })
            Text('cm')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ right: 12 })
          }
          .width('100%')
          .height(48)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
        .layoutWeight(1)

        Text('×')
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8, right: 8 })

        // 高度
        Column() {
          Text('高')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 })
          Row() {
            TextInput({ placeholder: '0', text: this.tankHeight })
              .layoutWeight(1)
              .height(48)
              .fontSize(16)
              .padding({ left: 12, right: 8 })
              .backgroundColor(Color.Transparent)
              .placeholderColor($r('app.color.text_secondary'))
              .fontColor($r('app.color.text_primary'))
              .type(InputType.Number)
              .onChange((value: string) => {
                this.tankHeight = value
                this.calculateCapacity()
              })
            Text('cm')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ right: 12 })
          }
          .width('100%')
          .height(48)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  EnvironmentSection() {
    Column() {
      Text('环境设置')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 水类型选择
      ForEach(this.waterTypes, (item: string, index: number) => {
        Row() {
          // 单选按钮
          Stack() {
            Circle()
              .width(20)
              .height(20)
              .fill(Color.Transparent)
              .stroke(this.selectedWaterType === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .strokeWidth(2)
            if (this.selectedWaterType === index) {
              Circle()
                .width(12)
                .height(12)
                .fill($r('app.color.primary'))
            }
          }
          .width(20)
          .height(20)

          Column() {
            Row() {
              Text(this.waterTypeIcons[index])
                .fontSize(18)
              Text(item)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }

            Text(this.waterTypeDescs[index])
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4, left: 26 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 16 })
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .borderWidth(this.selectedWaterType === index ? 2 : 1)
        .borderColor(this.selectedWaterType === index ? $r('app.color.primary') : $r('app.color.divider'))
        .margin({ bottom: 12 })
        .onClick(() => {
          this.selectedWaterType = index
        })
      })

      // 鱼缸风格选择
      Text('鱼缸风格')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ top: 16, bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.tankStyles, (item: string, index: number) => {
          Column() {
            Text(this.tankStyleIcons[index])
              .fontSize(24)
              .margin({ bottom: 4 })
            Text(item)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.selectedTankStyle === index ? $r('app.color.primary') : $r('app.color.text_primary'))
          }
          .width('18%')
          .aspectRatio(1)
          .padding(8)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .borderWidth(this.selectedTankStyle === index ? 2 : 1)
          .borderColor(this.selectedTankStyle === index ? $r('app.color.primary') : $r('app.color.divider'))
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 8 })
          .onClick(() => {
            this.selectedTankStyle = index
            // 根据风格自动调整设备配置
            if (index === 0) {
              // 原生缸：需要造浪，不需要CO2
              this.hasWavemaker = true
              this.hasCO2 = false
            } else if (index === 1) {
              // 草缸：需要CO2和强光
              this.hasCO2 = true
              this.hasLighting = true
              this.lightingHours = 8
            } else if (index === 2) {
              // 南美缸：需要加热棒
              this.hasHeater = true
            } else if (index === 3) {
              // 生态缸：需要雾化器
              this.hasMister = true
            }
          })
        })
      }
      .width('100%')

      // 显示选中风格的描述
      if (this.selectedTankStyle >= 0) {
        Row() {
          Text('💡')
            .fontSize(14)
          Text(this.tankStyleDescs[this.selectedTankStyle])
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 8 })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#36e27b20')
        .borderRadius(8)
        .margin({ top: 8 })
      }

      // 目标温度
      Column() {
        Row() {
          Text('🌡️')
            .fontSize(16)
          Text('目标温度')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 8 })
          Blank()
          Text(`${this.targetTemperature}°C`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
        }
        .width('100%')
        .margin({ bottom: 12 })

        Slider({
          value: this.targetTemperature,
          min: 18,
          max: 32,
          step: 1
        })
          .width('100%')
          .blockColor($r('app.color.primary'))
          .trackColor($r('app.color.surface'))
          .selectedColor($r('app.color.primary'))
          .onChange((value: number) => {
            this.targetTemperature = Math.round(value)
          })

        Row() {
          Text('18°C')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Blank()
          Text('32°C')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
      .margin({ top: 16 })
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  EquipmentSection() {
    Column() {
      Text('设备配置')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 过滤器类型
      Column() {
        Text('过滤器类型')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        Select(this.filterTypes.map((item: string) => {
          let option: SelectOption = { value: item }
          return option
        }))
          .selected(this.selectedFilterType)
          .value(this.selectedFilterType >= 0 ? this.filterTypes[this.selectedFilterType] : '请选择过滤器类型')
          .font({ size: 16 })
          .fontColor($r('app.color.text_primary'))
          .selectedOptionFont({ size: 16 })
          .optionFont({ size: 16 })
          .width('100%')
          .height(56)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .onSelect((index: number) => {
            this.selectedFilterType = index
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 底材类型
      Column() {
        Text('底材类型')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        Select(this.substrateTypes.map((item: string) => {
          let option: SelectOption = { value: item }
          return option
        }))
          .selected(this.selectedSubstrate)
          .value(this.selectedSubstrate >= 0 ? this.substrateTypes[this.selectedSubstrate] : '请选择底材类型')
          .font({ size: 16 })
          .fontColor($r('app.color.text_primary'))
          .selectedOptionFont({ size: 16 })
          .optionFont({ size: 16 })
          .width('100%')
          .height(56)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .onSelect((index: number) => {
            this.selectedSubstrate = index
          })
      }
      .width('100%')
      .margin({ bottom: 16 })

      // 设备开关
      Column() {
        this.EquipmentToggle('🔥', '加热棒', '维持水温稳定', this.hasHeater, (value: boolean) => {
          this.hasHeater = value
        })
        Divider().color($r('app.color.divider'))
        this.EquipmentToggle('💡', '照明', '水草灯/射灯', this.hasLighting, (value: boolean) => {
          this.hasLighting = value
        })
        Divider().color($r('app.color.divider'))
        this.EquipmentToggle('💨', '增氧泵', '增加溶解氧', this.hasAeration, (value: boolean) => {
          this.hasAeration = value
        })
        Divider().color($r('app.color.divider'))
        this.EquipmentToggle('🌿', 'CO₂系统', '草缸必备', this.hasCO2, (value: boolean) => {
          this.hasCO2 = value
        })
        Divider().color($r('app.color.divider'))
        this.EquipmentToggle('🌊', '造浪泵', '模拟自然水流', this.hasWavemaker, (value: boolean) => {
          this.hasWavemaker = value
        })
        Divider().color($r('app.color.divider'))
        this.EquipmentToggle('💧', '喷淋/雾化', '生态缸必备', this.hasMister, (value: boolean) => {
          this.hasMister = value
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)


      // 照明时长（如果开启照明）
      if (this.hasLighting) {
        Column() {
          Row() {
            Text('💡')
              .fontSize(16)
            Text('每日照明时长')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
            Blank()
            Text(`${this.lightingHours}小时`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))
          }
          .width('100%')
          .margin({ bottom: 12 })

          Slider({
            value: this.lightingHours,
            min: 4,
            max: 12,
            step: 1
          })
            .width('100%')
            .blockColor($r('app.color.primary'))
            .trackColor($r('app.color.surface'))
            .selectedColor($r('app.color.primary'))
            .onChange((value: number) => {
              this.lightingHours = Math.round(value)
            })

          Row() {
            Text('4小时')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
            Blank()
            Text('12小时')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  EquipmentToggle(icon: string, title: string, desc: string, isOn: boolean, onChange: (value: boolean) => void) {
    Row() {
      Text(icon)
        .fontSize(20)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor('#36e27b20')
        .borderRadius(20)

      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor($r('app.color.primary'))
        .onChange((value: boolean) => {
          onChange(value)
        })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  BluetoothDeviceSection() {
    Column() {
      Row() {
        Text('📶')
          .fontSize(16)
        Text('蓝牙设备')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 8 })
        Text('(可选)')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 4 })
      }
      .width('100%')
      .margin({ bottom: 16 })

      if (this.boundDeviceMac) {
        // 已绑定设备
        Column() {
          Row() {
            // 蓝牙图标
            Stack() {
              Circle()
                .width(44)
                .height(44)
                .fill('#36e27b20')
              Image($r('app.media.ic_bluetooth'))
                .width(22)
                .height(22)
                .fillColor('#36e27b')
            }

            Column() {
              Text(this.boundDeviceName || '未知设备')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text(this.boundDeviceMac)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 })
            .layoutWeight(1)

            // 解绑按钮
            Button('解绑')
              .fontSize(14)
              .fontColor('#ef4444')
              .backgroundColor('#ef444420')
              .borderRadius(16)
              .height(32)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                this.unbindBleDevice()
              })
          }
          .width('100%')
          .padding(16)

          Divider().color($r('app.color.divider'))

          // 更换设备
          Row() {
            Text('更换设备')
              .fontSize(14)
              .fontColor($r('app.color.primary'))
            Image($r('app.media.ic_bluetooth'))
              .width(16)
              .height(16)
              .fillColor($r('app.color.primary'))
              .margin({ left: 8 })
          }
          .width('100%')
          .padding(16)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.openBleScanDialog()
          })
        }
        .width('100%')
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
      } else {
        // 未绑定设备
        Column() {
          Image($r('app.media.ic_bluetooth'))
            .width(40)
            .height(40)
            .fillColor('#6b7280')
          Text('绑定蓝牙设备')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 12 })
          Text('连接水质检测仪，实时监测水温、pH、TDS')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .width('100%')
        .padding({ top: 32, bottom: 32 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .onClick(() => {
          this.openBleScanDialog()
        })
      }
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  AdvancedSettingsSection() {
    Column() {
      Text('备注信息')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      // 位置备注
      Column() {
        Text('位置备注')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        TextArea({ placeholder: '靠近窗户，避免阳光直射...', text: this.locationNotes })
          .width('100%')
          .height(120)
          .fontSize(16)
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(12)
          .placeholderColor($r('app.color.text_secondary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.locationNotes = value
          })
      }
      .width('100%')
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  SaveButton() {
    Column() {
      Button() {
        Row() {
          Text('💾').fontSize(20)
          Text(this.isEditMode ? '保存修改' : '保存鱼缸')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(56)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(28)
      .onClick(() => {
        // 验证必填项
        if (this.aquariumName.trim() === '') {
          promptAction.showToast({ message: '请输入鱼缸名称', duration: 2000 })
          return
        }
        if (this.capacity.trim() === '' || this.capacity === '0') {
          promptAction.showToast({ message: '请输入鱼缸容量', duration: 2000 })
          return
        }
        // 保存鱼缸数据
        const tankStyle = this.selectedTankStyle >= 0 ? this.tankStyles[this.selectedTankStyle] : ''
        const tankType = tankStyle ? tankStyle : this.waterTypes[this.selectedWaterType]

        if (this.isEditMode) {
          // 编辑模式 - 更新现有鱼缸
          const existingAquarium = aquariumStore.getAquariumById(this.editingAquariumId)
          if (existingAquarium) {
            existingAquarium.name = this.aquariumName
            existingAquarium.volume = `${this.capacity}L`
            existingAquarium.temperature = `${this.targetTemperature}°C`
            existingAquarium.type = tankType
            existingAquarium.filterType = this.selectedFilterType >= 0 ? this.filterTypes[this.selectedFilterType] : ''
            existingAquarium.locationNotes = this.locationNotes
            existingAquarium.coverImage = this.coverImageUri
            // 保存蓝牙绑定信息
            existingAquarium.boundDeviceMac = this.boundDeviceMac
            existingAquarium.boundDeviceName = this.boundDeviceName
            existingAquarium.boundDeviceId = this.boundDeviceId
            aquariumStore.updateAquarium(this.editingAquariumId, existingAquarium)
          }
        } else {
          // 新建模式 - 添加新鱼缸
          const newAquarium = new AquariumData(
            0,
            this.aquariumName,
            `${this.capacity}L`,
            0,
            `${this.targetTemperature}°C`,
            '状态良好',
            '#36e27b',
            tankType
          )
          newAquarium.filterType = this.selectedFilterType >= 0 ? this.filterTypes[this.selectedFilterType] : ''
          newAquarium.locationNotes = this.locationNotes
          newAquarium.coverImage = this.coverImageUri
          // 保存蓝牙绑定信息
          newAquarium.boundDeviceMac = this.boundDeviceMac
          newAquarium.boundDeviceName = this.boundDeviceName
          newAquarium.boundDeviceId = this.boundDeviceId
          aquariumStore.addAquarium(newAquarium)

          // 获取新创建的鱼缸ID（最后一个）
          const aquariums = aquariumStore.getAquariums()
          const createdAquarium = aquariums[aquariums.length - 1]

          // 弹出提示框询问是否设置提醒
          AlertDialog.show({
            title: '设置提醒',
            message: `鱼缸"${this.aquariumName}"创建成功！\n是否现在去设置养护提醒？`,
            primaryButton: {
              value: '稍后设置',
              action: () => {
                router.back()
              }
            },
            secondaryButton: {
              value: '去设置',
              fontColor: '#36e27b',
              action: () => {
                // 跳转到主页的提醒标签页，传递参数
                router.replaceUrl({
                  url: 'pages/Index',
                  params: {
                    tabIndex: 2, // 提醒标签页
                    reminderTab: 2, // 设置子标签页
                    aquariumId: createdAquarium.id
                  }
                })
              }
            }
          })
          return
        }
        router.back()
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32, top: 16 })
    .backgroundColor($r('app.color.background'))
    .position({ x: 0, y: '100%' })
    .translate({ y: -104 })
  }
}
