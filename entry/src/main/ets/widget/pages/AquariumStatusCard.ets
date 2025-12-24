// 2×4 鱼缸状态卡片
let storageAquarium = new LocalStorage()

@Entry(storageAquarium)
@Component
struct AquariumStatusCard {
  // 卡片 ID（由 EntryFormAbility 传入）
  @LocalStorageProp('formId') formId: string = ''
  // 鱼缸数据 - 使用空字符串作为默认值，避免显示旧数据
  @LocalStorageProp('aquariumId') aquariumId: number = 0
  @LocalStorageProp('aquariumName') aquariumName: string = ''
  @LocalStorageProp('aquariumType') aquariumType: string = ''
  @LocalStorageProp('volume') volume: string = ''
  @LocalStorageProp('fishCount') fishCount: number = 0
  @LocalStorageProp('temperature') temperature: string = ''
  @LocalStorageProp('status') status: string = ''
  @LocalStorageProp('currentIndex') currentIndex: number = 1
  @LocalStorageProp('totalAquariums') totalAquariums: number = 1
  @LocalStorageProp('coverImage') coverImage: string = 'OIP'

  build() {
    Stack() {
      // 背景图片层 - 使用默认图片
      Image($r('app.media.OIP'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .borderRadius(24)

      // 半透明遮罩层 - 根据鱼缸类型使用不同颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(this.getOverlayColor())
        .borderRadius(24)

      // 内容层
      Column() {
        // 顶部区域：鱼缸名称 + 状态
        Row() {
          Text(this.aquariumName || '加载中...')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          // 状态标签
          Row() {
            Circle()
              .width(8)
              .height(8)
              .fill(this.getStatusColor())
            Text(this.status || '--')
              .fontSize(12)
              .fontColor(Color.White)
              .margin({ left: 6 })
          }
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor('#00000066')
          .borderRadius(16)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 鱼缸类型 + 切换按钮
        Row() {
          Text(this.aquariumType || '--')
            .fontSize(12)
            .fontColor('#ffffffcc')
            .layoutWeight(1)

          // 切换按钮区域 - 使用 Button 确保点击事件正常工作
          if (this.totalAquariums > 1) {
            Button(`切换 ${this.currentIndex}/${this.totalAquariums}`)
              .fontSize(11)
              .fontColor(Color.White)
              .backgroundColor('#36e27b')
              .borderRadius(12)
              .height(24)
              .padding({ left: 12, right: 12 })
              .onClick(() => {
                this.switchAquarium()
              })
          }
        }
        .width('100%')
        .margin({ top: 4 })

        Blank()

        // 底部数据栏 - 直接内联，不使用 @Builder
        Row() {
          // 容量
          Column() {
            Text('容量')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(this.volume || '--')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 2 })
          }
          .layoutWeight(1)

          Column()
            .width(1)
            .height(32)
            .backgroundColor(Color.White)

          // 鱼数
          Column() {
            Text('鱼数')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(`${this.fishCount}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 2 })
          }
          .layoutWeight(1)

          Column()
            .width(1)
            .height(32)
            .backgroundColor(Color.White)

          // 水温
          Column() {
            Text('水温')
              .fontSize(10)
              .fontColor('#ffffffcc')
            Text(this.temperature ? `${this.temperature}°C` : '--')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.getTempColor())
              .margin({ top: 2 })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        .backgroundColor('#00000050')
        .borderRadius(24)
        .border({ width: 1, color: Color.White })
        .backdropBlur(10)
      }
      .width('100%')
      .height('100%')
      .padding(14)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .height('100%')
    .borderRadius(24)
  }

  /**
   * 切换鱼缸
   * 使用 message action 触发 EntryFormAbility.onFormEvent
   * 这种方式不需要应用在后台运行
   */
  switchAquarium(): void {
    console.info(`[AquariumStatusCard] switchAquarium clicked, formId=${this.formId}`)
    postCardAction(this, {
      action: 'message',
      abilityName: 'EntryFormAbility',
      params: {
        action: 'switchAquarium'
      }
    })
  }

  /**
   * 根据鱼缸类型获取遮罩层颜色
   * 不同类型的鱼缸使用不同的主题色
   */
  getOverlayColor(): string {
    switch (this.aquariumType) {
      case '草缸':
        return '#00000066'  // 默认黑色遮罩
      case '海水缸':
        return '#0066aa88'  // 蓝色调
      case '淡水缸':
      case '淡水':  // 兼容简写
        return '#00664488'  // 绿色调
      case '原生缸':
        return '#44330088'  // 棕色调
      case '虾缸':
        return '#aa220088'  // 红色调
      default:
        return '#00000066'  // 默认黑色遮罩
    }
  }

  getStatusColor(): ResourceColor {
    if (this.status === '优秀' || this.status === '良好' || this.status.includes('良好')) {
      return '#36e27b'
    } else if (this.status === '一般') {
      return '#eab308'
    } else {
      return '#ef4444'
    }
  }

  getTempColor(): ResourceColor {
    const temp = parseFloat(this.temperature)
    if (isNaN(temp)) return Color.White
    if (temp >= 24 && temp <= 28) return '#36e27b'
    if (temp < 20 || temp > 32) return '#ef4444'
    return '#eab308'
  }
}
