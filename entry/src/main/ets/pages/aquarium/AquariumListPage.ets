// 鱼缸列表页面
import { router, promptAction } from '@kit.ArkUI'
import { AquariumData, aquariumStore } from '../../model/AquariumModel'

@Entry
@Component
struct AquariumListPage {
  @State aquariums: AquariumData[] = []
  @State totalFish: number = 0
  @State totalVolume: number = 0
  @State isEditMode: boolean = false
  @State selectedIds: number[] = []
  @State showContent: boolean = false  // 入场动画控制

  aboutToAppear() {
    this.loadData()
    // 延迟触发入场动画
    setTimeout(() => {
      this.showContent = true
    }, 50)
  }

  loadData() {
    this.aquariums = aquariumStore.getAquariums()
    this.totalFish = aquariumStore.getTotalFishCount()
    this.totalVolume = aquariumStore.getTotalVolume()
  }

  build() {
    Column() {
      this.HeaderSection()

      if (this.showContent) {
        // 统计区域 - 淡入+缩放
        Column() {
          this.StatsSection()
        }
        .transition(TransitionEffect.OPACITY
          .combine(TransitionEffect.scale({ x: 0.98, y: 0.98 }))
          .animation({ duration: 500, curve: Curve.EaseOut }))

        // 列表区域 - 淡入+上滑
        Scroll() {
          Column() {
            this.AquariumListSection()
          }
          .width('100%')
          .padding({ bottom: 100 })
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
        .transition(TransitionEffect.OPACITY
          .combine(TransitionEffect.translate({ y: 30 }))
          .animation({ duration: 500, curve: Curve.EaseOut, delay: 150 }))
      }

      this.AddButton()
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
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('我的鱼缸')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row() {
        Text('🗑️')
          .fontSize(20)
          .fontColor(this.isEditMode ? $r('app.color.error') : $r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        if (this.isEditMode) {
          // 退出编辑模式
          this.isEditMode = false
          this.selectedIds = []
        } else {
          // 进入编辑模式
          this.isEditMode = true
        }
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  StatsSection() {
    Row() {
      this.StatItem(this.aquariums.length.toString(), '鱼缸总数')
      Divider().vertical(true).height(40).color($r('app.color.divider'))
      this.StatItem(this.totalFish.toString(), '鱼只总数')
      Divider().vertical(true).height(40).color($r('app.color.divider'))
      this.StatItem(`${this.totalVolume}L`, '总容量')
    }
    .width('100%')
    .padding(20)
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .justifyContent(FlexAlign.SpaceAround)
  }

  @Builder
  StatItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
  }

  @Builder
  AquariumListSection() {
    Column() {
      Text('全部鱼缸')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      ForEach(this.aquariums, (item: AquariumData) => {
        this.AquariumCard(item)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  AquariumCard(data: AquariumData) {
    Row() {
      // 编辑模式下显示选择框
      if (this.isEditMode) {
        Checkbox()
          .select(this.selectedIds.includes(data.id))
          .selectedColor($r('app.color.primary'))
          .width(24)
          .height(24)
          .margin({ right: 12 })
          .onChange((value: boolean) => {
            if (value) {
              this.selectedIds.push(data.id)
            } else {
              this.selectedIds = this.selectedIds.filter((id: number) => id !== data.id)
            }
          })
      }

      // 左侧图片区域
      Stack() {
        if (data.coverImage && data.coverImage.length > 0) {
          if (data.coverImage.startsWith('resource://')) {
            // 使用资源图片
            Image($r('app.media.OIP'))
              .width(80)
              .height(80)
              .objectFit(ImageFit.Cover)
              .borderRadius(16)
          } else {
            // 用户选择的照片
            Image(data.coverImage)
              .width(80)
              .height(80)
              .objectFit(ImageFit.Cover)
              .borderRadius(16)
          }
        } else {
          Column()
            .width(80)
            .height(80)
            .backgroundColor($r('app.color.card_highlight'))
            .borderRadius(16)
        }
        Text(data.type)
          .fontSize(10)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor('#00000060')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
          .position({ x: 4, y: 60 })
      }

      // 中间信息区域
      Column() {
        Row() {
          Text(data.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(data.status)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.background'))
            .backgroundColor(data.statusColor)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(8)
            .margin({ left: 8 })
        }

        Row() {
          this.InfoTag('📦', data.volume)
          this.InfoTag('🐟', `${data.fishCount}只`)
          this.InfoTag('🌡️', data.temperature)
        }
        .margin({ top: 8 })

        Row() {
          Text('上次维护: 3天前')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      // 右侧箭头
      Text('›')
        .fontSize(24)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(20)
    .margin({ bottom: 16 })
    .onClick(() => {
      if (this.isEditMode) {
        // 编辑模式下点击切换选中状态
        if (this.selectedIds.includes(data.id)) {
          this.selectedIds = this.selectedIds.filter((id: number) => id !== data.id)
        } else {
          this.selectedIds.push(data.id)
        }
      } else {
        router.pushUrl({ url: 'pages/aquarium/AquariumReportPage', params: { aquariumId: data.id } })
      }
    })
  }

  @Builder
  InfoTag(icon: string, text: string) {
    Row() {
      Text(icon).fontSize(12)
      Text(text)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ left: 4 })
    }
    .padding({ right: 12 })
  }

  @Builder
  AddButton() {
    Column() {
      if (this.isEditMode) {
        // 编辑模式下显示删除按钮
        Button() {
          Row() {
            Text('🗑️').fontSize(20).fontColor(Color.White)
            Text(`删除选中 (${this.selectedIds.length})`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ left: 8 })
          }
        }
        .width('100%')
        .height(56)
        .backgroundColor(this.selectedIds.length > 0 ? $r('app.color.error') : '#666666')
        .borderRadius(16)
        .enabled(this.selectedIds.length > 0)
        .onClick(() => {
          promptAction.showDialog({
            title: '确认删除',
            message: `确定要删除选中的 ${this.selectedIds.length} 个鱼缸吗？`,
            buttons: [
              { text: '取消', color: '#666666' },
              { text: '删除', color: '#ef4444' }
            ]
          }).then((result) => {
            if (result.index === 1) {
              // 执行删除
              for (let i = 0; i < this.selectedIds.length; i++) {
                aquariumStore.deleteAquarium(this.selectedIds[i])
              }
              this.selectedIds = []
              this.isEditMode = false
              this.loadData()
              promptAction.showToast({ message: '删除成功', duration: 2000 })
            }
          })
        })
      } else {
        // 正常模式下显示添加按钮
        Button() {
          Row() {
            Text('➕').fontSize(20).fontColor($r('app.color.background'))
            Text('添加新鱼缸')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.background'))
              .margin({ left: 8 })
          }
        }
        .width('100%')
        .height(56)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(16)
        .onClick(() => {
          router.pushUrl({ url: 'pages/aquarium/AquariumEditPage' }).then(() => {
            // 返回时刷新数据
          })
        })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 32 })
    .position({ x: 0, y: '100%' })
    .translate({ y: -100 })
  }

  onPageShow() {
    this.loadData()
  }
}
