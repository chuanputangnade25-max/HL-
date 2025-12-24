// 骨架屏加载组件
// 用于页面数据加载时显示占位效果

@Component
export struct SkeletonLoader {
  // 骨架屏类型
  @Prop type: string = 'card'  // card | list | profile | home
  // 闪烁动画状态
  @State shimmerOpacity: number = 0.4

  aboutToAppear() {
    this.startShimmerAnimation()
  }

  // 启动闪烁动画
  private startShimmerAnimation(): void {
    animateTo({
      duration: 1000,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.shimmerOpacity = 0.8
    })
  }

  build() {
    Column() {
      if (this.type === 'home') {
        this.HomeSkeleton()
      } else if (this.type === 'list') {
        this.ListSkeleton()
      } else if (this.type === 'profile') {
        this.ProfileSkeleton()
      } else {
        this.CardSkeleton()
      }
    }
    .width('100%')
  }

  // 首页骨架屏 - 精确对齐实际组件
  @Builder
  HomeSkeleton() {
    Column() {
      // HeaderSection - 顶部导航
      Row() {
        Row() {
          // 头像
          Row()
            .width(40)
            .height(40)
            .backgroundColor('#1C2E24')
            .borderRadius(20)
            .opacity(this.shimmerOpacity)
          // 问候语
          Column() {
            Row()
              .width(50)
              .height(12)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
            Row()
              .width(80)
              .height(18)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
        }

        // 铃铛图标
        Row()
          .width(40)
          .height(40)
          .backgroundColor('#1C2E24')
          .borderRadius(20)
          .opacity(this.shimmerOpacity)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 20, right: 20, top: 48, bottom: 8 })

      // OverviewSection - 今日概览
      Column() {
        Row()
          .width(80)
          .height(20)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ bottom: 16 })

        Row() {
          // 左卡片：综合评分
          Column() {
            Row() {
              Row()
                .width(36)
                .height(36)
                .backgroundColor('#36e27b20')
                .borderRadius(18)
                .opacity(this.shimmerOpacity)
              Row()
                .width(40)
                .height(20)
                .backgroundColor('#1C2E24')
                .borderRadius(12)
                .opacity(this.shimmerOpacity)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            Row()
              .width(60)
              .height(14)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 12 })

            Row()
              .width(50)
              .height(28)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 4 })

            Row()
              .width(80)
              .height(11)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 4 })
          }
          .width('48%')
          .padding(20)
          .backgroundColor($r('app.color.surface'))
          .borderRadius('25%')
          .borderWidth(1)
          .borderColor($r('app.color.divider'))
          .alignItems(HorizontalAlign.Start)

          // 右卡片：今日任务
          Column() {
            Row() {
              Row()
                .width(36)
                .height(36)
                .backgroundColor('#36e27b20')
                .borderRadius(18)
                .opacity(this.shimmerOpacity)
              Row()
                .width(40)
                .height(20)
                .backgroundColor('#1C2E24')
                .borderRadius(12)
                .opacity(this.shimmerOpacity)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            Row()
              .width(60)
              .height(14)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 12 })

            Row()
              .width(30)
              .height(28)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 4 })

            Row()
              .width(60)
              .height(11)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 4 })
          }
          .width('48%')
          .padding(20)
          .backgroundColor($r('app.color.surface'))
          .borderRadius('25%')
          .borderWidth(1)
          .borderColor($r('app.color.divider'))
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 24 })
      .alignItems(HorizontalAlign.Start)

      // ToolboxSection - 养鱼工具箱
      Column() {
        Row()
          .width(100)
          .height(20)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ bottom: 16 })

        // 第一行工具
        Row() {
          ForEach([1, 2, 3, 4], () => {
            Column() {
              Row()
                .width(56)
                .height(56)
                .backgroundColor('#1C2E24')
                .borderRadius(28)
                .opacity(this.shimmerOpacity)
              Row()
                .width(40)
                .height(10)
                .backgroundColor('#1C2E24')
                .borderRadius(4)
                .opacity(this.shimmerOpacity)
                .margin({ top: 8 })
            }
            .width('22%')
            .alignItems(HorizontalAlign.Center)
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 第二行工具
        Row() {
          ForEach([1, 2, 3, 4], () => {
            Column() {
              Row()
                .width(56)
                .height(56)
                .backgroundColor('#1C2E24')
                .borderRadius(28)
                .opacity(this.shimmerOpacity)
              Row()
                .width(40)
                .height(10)
                .backgroundColor('#1C2E24')
                .borderRadius(4)
                .opacity(this.shimmerOpacity)
                .margin({ top: 8 })
            }
            .width('22%')
            .alignItems(HorizontalAlign.Center)
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 16 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 32 })
      .alignItems(HorizontalAlign.Start)

      // AquariumsSection - 我的鱼缸
      Column() {
        Row() {
          Row()
            .width(80)
            .height(20)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
          Row()
            .width(60)
            .height(14)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 16 })

        // 鱼缸卡片
        Row() {
          // 鱼缸卡片骨架
          Column() {
            // 封面图
            Row()
              .width('100%')
              .height(120)
              .backgroundColor('#1C2E24')
              .borderRadius({ topLeft: 20, topRight: 20 })
              .opacity(this.shimmerOpacity)

            Column() {
              Row()
                .width(100)
                .height(16)
                .backgroundColor('#1C2E24')
                .borderRadius(4)
                .opacity(this.shimmerOpacity)

              Row() {
                Column() {
                  Row()
                    .width(24)
                    .height(10)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                  Row()
                    .width(40)
                    .height(14)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Center)

                Divider().vertical(true).height(28).color($r('app.color.divider')).margin({ left: 12, right: 12 })

                Column() {
                  Row()
                    .width(24)
                    .height(10)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                  Row()
                    .width(24)
                    .height(14)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Center)

                Divider().vertical(true).height(28).color($r('app.color.divider')).margin({ left: 12, right: 12 })

                Column() {
                  Row()
                    .width(24)
                    .height(10)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                  Row()
                    .width(40)
                    .height(14)
                    .backgroundColor('#1C2E24')
                    .borderRadius(4)
                    .opacity(this.shimmerOpacity)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Center)
              }
              .margin({ top: 12 })
            }
            .width('100%')
            .padding(16)
            .alignItems(HorizontalAlign.Start)
          }
          .width(260)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(24)
          .borderWidth(1)
          .borderColor($r('app.color.divider'))
          .margin({ right: 16 })

          // 添加卡片骨架
          Column() {
            Row()
              .width(32)
              .height(32)
              .backgroundColor('#1C2E24')
              .borderRadius(16)
              .opacity(this.shimmerOpacity)
            Row()
              .width(60)
              .height(14)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 8 })
          }
          .width(120)
          .height(200)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(20)
          .borderWidth(2)
          .borderColor($r('app.color.divider'))
          .borderStyle(BorderStyle.Dashed)
          .justifyContent(FlexAlign.Center)
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 32 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
  }

  // 列表骨架屏
  @Builder
  ListSkeleton() {
    Column() {
      ForEach([1, 2, 3, 4, 5], () => {
        Row() {
          Row()
            .width(44)
            .height(44)
            .backgroundColor('#1C2E24')
            .borderRadius(22)
            .opacity(this.shimmerOpacity)

          Column() {
            Row()
              .width(140)
              .height(16)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
            Row()
              .width(200)
              .height(12)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 8 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
          .layoutWeight(1)

          Row()
            .width(60)
            .height(14)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ bottom: 12 })
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  // 个人中心骨架屏
  @Builder
  ProfileSkeleton() {
    Column() {
      // 头像区域
      Column() {
        Row()
          .width(80)
          .height(80)
          .backgroundColor('#1C2E24')
          .borderRadius(40)
          .opacity(this.shimmerOpacity)
        Row()
          .width(100)
          .height(20)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ top: 16 })
        Row()
          .width(80)
          .height(14)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ top: 8 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 40, bottom: 24 })

      // 统计卡片
      Row() {
        ForEach([1, 2, 3], () => {
          Column() {
            Row()
              .width(48)
              .height(32)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
            Row()
              .width(50)
              .height(12)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ top: 8 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        })
      }
      .width('100%')
      .padding(20)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .margin({ left: 16, right: 16 })

      // 菜单列表
      Column() {
        ForEach([1, 2, 3, 4], () => {
          Row() {
            Row()
              .width(40)
              .height(40)
              .backgroundColor('#1C2E24')
              .borderRadius(20)
              .opacity(this.shimmerOpacity)
            Row()
              .width(100)
              .height(16)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
              .margin({ left: 12 })
            Blank()
            Row()
              .width(20)
              .height(20)
              .backgroundColor('#1C2E24')
              .borderRadius(4)
              .opacity(this.shimmerOpacity)
          }
          .width('100%')
          .padding({ top: 16, bottom: 16 })
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .margin({ left: 16, right: 16, top: 16 })
    }
  }

  // 卡片骨架屏
  @Builder
  CardSkeleton() {
    Column() {
      Row()
        .width('100%')
        .height(120)
        .backgroundColor('#1C2E24')
        .borderRadius(12)
        .opacity(this.shimmerOpacity)

      Column() {
        Row()
          .width(160)
          .height(18)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
        Row()
          .width('100%')
          .height(14)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ top: 12 })
        Row()
          .width('80%')
          .height(14)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ top: 8 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ left: 16, right: 16 })
  }
}


// 提醒页骨架屏
@Component
export struct ReminderSkeleton {
  @State shimmerOpacity: number = 0.4

  aboutToAppear() {
    this.startAnimation()
  }

  private startAnimation(): void {
    animateTo({
      duration: 1000,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.shimmerOpacity = 0.8
    })
  }

  build() {
    Column() {
      // Tab切换器骨架
      Row() {
        ForEach([1, 2, 3], () => {
          Row()
            .width(60)
            .height(36)
            .backgroundColor('#1C2E24')
            .borderRadius(18)
            .opacity(this.shimmerOpacity)
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })

      // 今日待办骨架
      Column() {
        Row() {
          Row()
            .width(24)
            .height(24)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
          Row()
            .width(80)
            .height(18)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
            .margin({ left: 8 })
        }
        .margin({ bottom: 16 })

        // 任务卡片
        Column() {
          Row()
            .width(56)
            .height(56)
            .backgroundColor('#1C2E24')
            .borderRadius(28)
            .opacity(this.shimmerOpacity)
          Row()
            .width(120)
            .height(16)
            .backgroundColor('#1C2E24')
            .borderRadius(4)
            .opacity(this.shimmerOpacity)
            .margin({ top: 16 })
        }
        .width('100%')
        .padding(24)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)

      // 快速添加骨架
      Column() {
        Row()
          .width(56)
          .height(56)
          .backgroundColor('#1C2E24')
          .borderRadius(28)
          .opacity(this.shimmerOpacity)
        Row()
          .width(140)
          .height(14)
          .backgroundColor('#1C2E24')
          .borderRadius(4)
          .opacity(this.shimmerOpacity)
          .margin({ top: 16 })
        Row()
          .width('100%')
          .height(48)
          .backgroundColor('#1C2E24')
          .borderRadius(24)
          .opacity(this.shimmerOpacity)
          .margin({ top: 16 })
      }
      .width('100%')
      .padding(24)
      .margin({ left: 16, right: 16 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
  }
}
