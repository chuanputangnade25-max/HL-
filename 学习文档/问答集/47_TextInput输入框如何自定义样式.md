# HarmonyOS TextInput输入框如何自定义样式？表单输入控件指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现各种表单输入场景
- 系统默认输入框样式不满足设计需求
- 希望了解TextInput的自定义方法

## 期望获取的帮助

希望了解HarmonyOS TextInput组件的自定义方法，实现个性化输入框

---

## 解决方案

### 1. 基础输入框

arkts
@Entry
@Component
struct BasicInputDemo {
  @State inputValue: string = ''

  build() {
    Column({ space: 16 }) {
      TextInput({ text: this.inputValue, placeholder: '请输入内容' })
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .fontSize(16)
        .placeholderColor($r('app.color.text_secondary'))
        .fontColor($r('app.color.text_primary'))
        .onChange((value: string) => {
          this.inputValue = value
        })
    }
    .padding(16)
  }
}
```

### 2. 带标签的输入框

arkts
@Entry
@Component
struct LabeledInputDemo {
  @State fishName: string = ''

  build() {
    Column({ space: 8 }) {
      Text('鱼种名称')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      TextInput({ text: this.fishName, placeholder: '请输入鱼种名称' })
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .onChange((value: string) => {
          this.fishName = value
        })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
  }
}
```

### 3. 带图标的输入框

arkts
@Entry
@Component
struct IconInputDemo {
  @State searchText: string = ''

  build() {
    Column({ space: 16 }) {
      // 搜索框
      Row() {
        Image($r('app.media.ic_search'))
          .width(20)
          .height(20)
          .fillColor($r('app.color.text_secondary'))

        TextInput({ text: this.searchText, placeholder: '搜索鱼种' })
          .layoutWeight(1)
          .height(44)
          .backgroundColor(Color.Transparent)
          .padding({ left: 12 })
          .onChange((value: string) => {
            this.searchText = value
          })

        if (this.searchText.length > 0) {
          Image($r('app.media.ic_close'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.text_secondary'))
            .onClick(() => {
              this.searchText = ''
            })
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(24)
      .padding({ left: 16, right: 16 })
    }
    .padding(16)
  }
}
```

### 4. 密码输入框

arkts
@Entry
@Component
struct PasswordInputDemo {
  @State password: string = ''
  @State showPassword: boolean = false

  build() {
    Column({ space: 16 }) {
      Row() {
        TextInput({ text: this.password, placeholder: '请输入密码' })
          .layoutWeight(1)
          .height(48)
          .backgroundColor(Color.Transparent)
          .type(this.showPassword ? InputType.Normal : InputType.Password)
          .onChange((value: string) => {
            this.password = value
          })

        Image(this.showPassword ? $r('app.media.ic_eye_open') : $r('app.media.ic_eye_close'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_secondary'))
          .onClick(() => {
            this.showPassword = !this.showPassword
          })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
      .padding({ left: 16, right: 16 })
    }
    .padding(16)
  }
}
```

### 5. 数字输入框

arkts
@Entry
@Component
struct NumberInputDemo {
  @State temperature: string = '25'

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('温度')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Row() {
          TextInput({ text: this.temperature })
            .width(60)
            .height(40)
            .backgroundColor($r('app.color.card_highlight'))
            .borderRadius(8)
            .textAlign(TextAlign.Center)
            .type(InputType.Number)
            .onChange((value: string) => {
              this.temperature = value
            })
          Text('°C')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
    }
    .padding(16)
  }
}
```

### 6. 多行文本输入

arkts
@Entry
@Component
struct TextAreaDemo {
  @State note: string = ''
  @State charCount: number = 0
  private maxLength: number = 200

  build() {
    Column({ space: 8 }) {
      Text('备注')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      TextArea({ text: this.note, placeholder: '请输入备注信息...' })
        .width('100%')
        .height(120)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .padding(16)
        .maxLength(this.maxLength)
        .onChange((value: string) => {
          this.note = value
          this.charCount = value.length
        })

      Text(`${this.charCount}/${this.maxLength}`)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .alignSelf(ItemAlign.End)
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
  }
}
```

### 7. 表单验证

arkts
@Entry
@Component
struct ValidationInputDemo {
  @State email: string = ''
  @State isValid: boolean = true
  @State errorMessage: string = ''

  private validateEmail(value: string): void {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    if (value.length === 0) {
      this.isValid = true
      this.errorMessage = ''
    } else if (!emailRegex.test(value)) {
      this.isValid = false
      this.errorMessage = '请输入有效的邮箱地址'
    } else {
      this.isValid = true
      this.errorMessage = ''
    }
  }

  build() {
    Column({ space: 8 }) {
      Text('邮箱')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      TextInput({ text: this.email, placeholder: '请输入邮箱' })
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .borderWidth(this.isValid ? 0 : 1)
        .borderColor('#ef4444')
        .type(InputType.Email)
        .onChange((value: string) => {
          this.email = value
          this.validateEmail(value)
        })

      if (!this.isValid) {
        Text(this.errorMessage)
          .fontSize(12)
          .fontColor('#ef4444')
      }
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
  }
}
```

### 8. 输入类型说明

| 类型 | 说明 | 键盘类型 |
|------|------|----------|
| Normal | 普通文本 | 全键盘 |
| Password | 密码 | 全键盘+隐藏 |
| Email | 邮箱 | 带@键盘 |
| Number | 数字 | 数字键盘 |
| PhoneNumber | 电话 | 电话键盘 |

### 9. 常用属性

| 属性 | 说明 |
|------|------|
| placeholder | 占位文本 |
| placeholderColor | 占位文本颜色 |
| caretColor | 光标颜色 |
| maxLength | 最大长度 |
| type | 输入类型 |
| enterKeyType | 回车键类型 |
| onSubmit | 提交回调 |

---

**关键点：** type属性控制输入类型和键盘，配合Row实现带图标输入框，TextArea用于多行输入
