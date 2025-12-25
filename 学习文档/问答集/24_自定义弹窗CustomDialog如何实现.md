# HarmonyOS 自定义弹窗CustomDialog如何实现？弹窗组件开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 系统弹窗样式不满足需求，需要自定义弹窗
- 不清楚CustomDialogController的使用方法
- 希望了解弹窗的打开、关闭和数据传递

## 期望获取的帮助

希望了解HarmonyOS自定义弹窗的完整实现方法

---

## 解决方案

### 1. 基础自定义弹窗

```typescript
// 定义弹窗组件
@CustomDialog
struct ConfirmDialog {
  controller: CustomDialogController
  title: string = '提示'
  message: string = ''
  onConfirm: () => void = () => {}
  
  build() {
    Column({ space: 16 }) {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      
      Text(this.message)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
      
      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .height(44)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.controller.close()
          })
        
        Button('确定')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#36e27b')
          .onClick(() => {
            this.onConfirm()
            this.controller.close()
          })
      }
      .width('100%')
    }
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}

// 使用弹窗
@Entry
@Component
struct DialogPage {
  dialogController: CustomDialogController = new CustomDialogController({
    builder: ConfirmDialog({
      title: '确认删除',
      message: '删除后无法恢复，确定要删除吗？',
      onConfirm: () => {
        console.info('用户点击了确定')
      }
    }),
    alignment: DialogAlignment.Center,
    customStyle: true
  })
  
  build() {
    Column() {
      Button('打开弹窗')
        .onClick(() => {
          this.dialogController.open()
        })
    }
    .padding(16)
  }
}
```

### 2. 输入弹窗

```typescript
@CustomDialog
struct InputDialog {
  controller: CustomDialogController
  title: string = '输入'
  placeholder: string = '请输入内容'
  @State inputValue: string = ''
  onSubmit: (value: string) => void = () => {}
  
  build() {
    Column({ space: 16 }) {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
      
      TextInput({ placeholder: this.placeholder, text: this.inputValue })
        .onChange((value: string) => {
          this.inputValue = value
        })
        .height(44)
        .backgroundColor('#1a3d2a')
        .borderRadius(8)
      
      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => this.controller.close())
        
        Button('确定')
          .layoutWeight(1)
          .backgroundColor('#36e27b')
          .onClick(() => {
            this.onSubmit(this.inputValue)
            this.controller.close()
          })
      }
    }
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
```

### 3. 底部弹窗

```typescript
@CustomDialog
struct BottomSheet {
  controller: CustomDialogController
  @State selectedIndex: number = -1
  options: string[] = []
  onSelect: (index: number) => void = () => {}
  
  build() {
    Column() {
      ForEach(this.options, (option: string, index: number) => {
        Text(option)
          .width('100%')
          .height(56)
          .fontSize(16)
          .textAlign(TextAlign.Center)
          .fontColor(this.selectedIndex === index ? '#36e27b' : $r('app.color.text_primary'))
          .backgroundColor($r('app.color.surface'))
          .onClick(() => {
            this.selectedIndex = index
            this.onSelect(index)
            this.controller.close()
          })
        
        if (index < this.options.length - 1) {
          Divider().color($r('app.color.divider'))
        }
      }, (option: string, index: number) => `${option}_${index}`)
      
      Divider().height(8).color($r('app.color.background'))
      
      Text('取消')
        .width('100%')
        .height(56)
        .fontSize(16)
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.surface'))
        .onClick(() => this.controller.close())
    }
    .borderRadius({ topLeft: 16, topRight: 16 })
  }
}

// 使用底部弹窗
bottomSheetController: CustomDialogController = new CustomDialogController({
  builder: BottomSheet({
    options: ['拍照', '从相册选择', '从文件选择'],
    onSelect: (index: number) => {
      console.info('选择了:', index)
    }
  }),
  alignment: DialogAlignment.Bottom,
  customStyle: true
})
```

### 4. 弹窗配置参数

```typescript
new CustomDialogController({
  builder: MyDialog(),
  alignment: DialogAlignment.Center,  // 对齐方式
  offset: { dx: 0, dy: 0 },          // 偏移
  customStyle: true,                  // 自定义样式
  autoCancel: true,                   // 点击遮罩关闭
  maskColor: 'rgba(0, 0, 0, 0.5)'    // 遮罩颜色
})
```

---

**关键点：** 使用@CustomDialog装饰器定义弹窗，CustomDialogController控制打开关闭
