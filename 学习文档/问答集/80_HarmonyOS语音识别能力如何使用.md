# HarmonyOS 语音识别能力如何使用

## 问题描述
如何在 HarmonyOS 应用中实现语音转文字功能？如何实现"点按触发提示，长按触发语音输入"的交互模式？

## 解决方案

### 1. 权限配置

在 `entry/src/main/module.json5` 中添加麦克风权限：

```json
{
  "module": {
    "requestPermissions": [
      {
        "name": "ohos.permission.MICROPHONE",
        "reason": "$string:microphone_reason",
        "usedScene": {
          "abilities": ["EntryAbility"],
          "when": "inuse"
        }
      }
    ]
  }
}
```

### 2. 动态申请权限

在 `EntryAbility.ets` 中动态申请麦克风权限：

```typescript
import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit'

async requestMicrophonePermission(): Promise<boolean> {
  const permissions: Permissions[] = ['ohos.permission.MICROPHONE']
  const atManager = abilityAccessCtrl.createAtManager()
  
  try {
    const result = await atManager.requestPermissionsFromUser(this.context, permissions)
    return result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
  } catch (err) {
    console.error('请求麦克风权限失败:', err)
    return false
  }
}
```

### 3. 语音识别服务封装

创建语音识别服务类 `SpeechService.ets`：

```typescript
import { speechRecognizer } from '@kit.CoreSpeechKit'
import { BusinessError } from '@kit.BasicServicesKit'

// 语音识别回调接口
export interface SpeechCallback {
  onResult: (text: string) => void
  onError?: (error: string) => void
  onStart?: () => void
  onEnd?: () => void
}

export class SpeechService {
  private static instance: SpeechService
  private isRecognizing: boolean = false
  private callback: SpeechCallback | null = null
  private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null

  private constructor() {}

  static getInstance(): SpeechService {
    if (!SpeechService.instance) {
      SpeechService.instance = new SpeechService()
    }
    return SpeechService.instance
  }

  // 初始化语音识别引擎
  async init(): Promise<boolean> {
    try {
      const createParams: speechRecognizer.CreateEngineParams = {
        language: 'zh-CN',
        online: 1  // 0: 离线, 1: 在线
      }
      this.asrEngine = await speechRecognizer.createEngine(createParams)
      this.setupListeners()
      return true
    } catch (err) {
      console.error('初始化语音识别引擎失败:', err)
      return false
    }
  }

  // 设置监听器
  private setupListeners(): void {
    if (!this.asrEngine) return

    this.asrEngine.setListener({
      // 识别开始
      onStart: (sessionId: string, eventMessage: string) => {
        console.info(`语音识别开始: ${sessionId}`)
        this.callback?.onStart?.()
      },
      // 识别事件
      onEvent: (sessionId: string, eventCode: number, eventMessage: string) => {
        console.info(`语音识别事件: ${eventCode}, ${eventMessage}`)
      },
      // 识别结果
      onResult: (sessionId: string, result: speechRecognizer.SpeechRecognitionResult) => {
        if (result.isFinal) {
          // 最终结果
          this.callback?.onResult(result.result)
        }
      },
      // 识别完成
      onComplete: (sessionId: string, eventMessage: string) => {
        console.info(`语音识别完成: ${sessionId}`)
        this.isRecognizing = false
        this.callback?.onEnd?.()
      },
      // 识别错误
      onError: (sessionId: string, errorCode: number, errorMessage: string) => {
        console.error(`语音识别错误: ${errorCode}, ${errorMessage}`)
        this.isRecognizing = false
        this.callback?.onError?.(errorMessage)
      }
    })
  }

  // 开始语音识别
  async startRecognition(callback: SpeechCallback): Promise<void> {
    if (this.isRecognizing) {
      console.warn('语音识别已在进行中')
      return
    }

    if (!this.asrEngine) {
      const success = await this.init()
      if (!success) {
        callback.onError?.('语音识别引擎初始化失败')
        return
      }
    }

    this.callback = callback
    this.isRecognizing = true

    try {
      const recognizerParams: speechRecognizer.StartParams = {
        sessionId: `session_${Date.now()}`,
        audioInfo: {
          audioType: 'pcm',
          sampleRate: 16000,
          soundChannel: 1,
          sampleBit: 16
        },
        extraParams: {
          vadBegin: 2000,  // 静音检测开始时间 (ms)
          vadEnd: 3000,    // 静音检测结束时间 (ms)
          maxAudioDuration: 60000  // 最大录音时长 (ms)
        }
      }
      await this.asrEngine?.startListening(recognizerParams)
    } catch (err) {
      this.isRecognizing = false
      console.error('启动语音识别失败:', err)
      callback.onError?.('启动语音识别失败')
    }
  }

  // 停止语音识别
  async stopRecognition(): Promise<void> {
    if (!this.isRecognizing) return

    try {
      await this.asrEngine?.finish(`session_${Date.now()}`)
      this.isRecognizing = false
    } catch (err) {
      console.error('停止语音识别失败:', err)
    }
  }

  // 取消语音识别
  async cancelRecognition(): Promise<void> {
    if (!this.isRecognizing) return

    try {
      await this.asrEngine?.cancel(`session_${Date.now()}`)
      this.isRecognizing = false
    } catch (err) {
      console.error('取消语音识别失败:', err)
    }
  }

  // 释放资源
  async release(): Promise<void> {
    try {
      await this.asrEngine?.shutdown()
      this.asrEngine = null
      this.isRecognizing = false
    } catch (err) {
      console.error('释放语音识别资源失败:', err)
    }
  }

  // 检查是否正在识别
  isActive(): boolean {
    return this.isRecognizing
  }
}
```

### 4. UI 组件实现

实现"点按提示 + 长按语音输入"的交互：

```typescript
import { promptAction } from '@kit.ArkUI'
import { SpeechService, SpeechCallback } from '../services/SpeechService'

@Component
export struct VoiceInputButton {
  @State isListening: boolean = false
  @State recognizedText: string = ''
  @State waveScale: number = 1.0
  
  private speechService = SpeechService.getInstance()
  private longPressTimerId: number = -1
  private touchDownTime: number = 0
  private readonly LONG_PRESS_DURATION: number = 500  // 长按阈值 500ms
  private waveAnimTimerId: number = -1

  build() {
    Column() {
      // 语音按钮
      Column() {
        Text(this.isListening ? '🎙️' : '🎤')
          .fontSize(24)
      }
      .width(56)
      .height(56)
      .backgroundColor(this.isListening ? '#36e27b30' : '#36e27b20')
      .borderRadius(28)
      .justifyContent(FlexAlign.Center)
      .scale({ x: this.waveScale, y: this.waveScale })
      .animation({ duration: 200, curve: Curve.EaseInOut })
      .onTouch((event: TouchEvent) => {
        this.handleTouch(event)
      })

      // 识别结果显示
      if (this.recognizedText) {
        Text(this.recognizedText)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 12 })
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }

      // 状态提示
      if (this.isListening) {
        Text('正在聆听...')
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .margin({ top: 8 })
      }
    }
    .alignItems(HorizontalAlign.Center)
  }

  private handleTouch(event: TouchEvent): void {
    if (event.type === TouchType.Down) {
      this.touchDownTime = Date.now()
      
      // 启动长按计时器
      this.longPressTimerId = setTimeout(() => {
        this.longPressTimerId = -1
        this.startVoiceInput()
      }, this.LONG_PRESS_DURATION)
      
    } else if (event.type === TouchType.Up) {
      const pressDuration = Date.now() - this.touchDownTime
      
      // 清除长按计时器
      if (this.longPressTimerId !== -1) {
        clearTimeout(this.longPressTimerId)
        this.longPressTimerId = -1
        
        // 短按 - 显示提示
        if (pressDuration < this.LONG_PRESS_DURATION) {
          this.showTip()
        }
      } else {
        // 长按结束 - 停止语音识别
        this.stopVoiceInput()
      }
      
    } else if (event.type === TouchType.Cancel) {
      if (this.longPressTimerId !== -1) {
        clearTimeout(this.longPressTimerId)
        this.longPressTimerId = -1
      }
      if (this.isListening) {
        this.cancelVoiceInput()
      }
    }
  }

  // 短按 - 显示提示
  private showTip(): void {
    promptAction.showToast({ message: '长按可语音输入' })
  }

  // 长按 - 开始语音输入
  private async startVoiceInput(): Promise<void> {
    this.isListening = true
    this.startWaveAnimation()
    
    const callback: SpeechCallback = {
      onResult: (text: string) => {
        this.recognizedText = text
      },
      onError: (error: string) => {
        promptAction.showToast({ message: `识别失败: ${error}` })
        this.isListening = false
        this.stopWaveAnimation()
      },
      onStart: () => {
        console.info('语音识别已开始')
      },
      onEnd: () => {
        this.isListening = false
        this.stopWaveAnimation()
      }
    }
    
    await this.speechService.startRecognition(callback)
  }

  // 停止语音输入
  private async stopVoiceInput(): Promise<void> {
    await this.speechService.stopRecognition()
    this.isListening = false
    this.stopWaveAnimation()
  }

  // 取消语音输入
  private async cancelVoiceInput(): Promise<void> {
    await this.speechService.cancelRecognition()
    this.isListening = false
    this.stopWaveAnimation()
  }

  // 波动动画
  private startWaveAnimation(): void {
    this.waveAnimTimerId = setInterval(() => {
      animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
        this.waveScale = 1.15
      })
      setTimeout(() => {
        animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
          this.waveScale = 0.95
        })
      }, 300)
    }, 600)
  }

  private stopWaveAnimation(): void {
    if (this.waveAnimTimerId !== -1) {
      clearInterval(this.waveAnimTimerId)
      this.waveAnimTimerId = -1
    }
    this.waveScale = 1.0
  }
}
```

### 5. 简化版实现（使用系统 API）

如果不需要自定义 UI，可以使用更简单的方式：

```typescript
import { speechRecognizer, BusinessError } from '@kit.CoreSpeechKit'

// 启动语音识别
async startSpeechRecognizer(): Promise<void> {
  try {
    const params: speechRecognizer.RecognizerParams = {
      language: 'zh-CN',  // 中文普通话
      model: 'offline'    // 离线模式（需要下载模型）
    }
    
    speechRecognizer.start(params, (err: BusinessError, result: speechRecognizer.SpeechRecognitionResult) => {
      if (!err) {
        // 实时填充识别文本
        this.searchText = result.text
      } else {
        console.error('语音识别错误:', err.message)
      }
    })
  } catch (err) {
    console.error('启动语音识别失败:', err)
  }
}

// 停止识别并输出结果
stopSpeechRecognizer(): void {
  speechRecognizer.stop()
  speechRecognizer.shutdown()  // 释放资源
  console.info('识别结果已输出')
}
```

## 约束条件

| 约束项 | 说明 |
|--------|------|
| 设备支持 | 仅限中国境内 Phone/Tablet/PC 设备（不含港澳台） |
| 语音时长 | 短语音模式 ≤ 60秒 |
| 支持语言 | 中文普通话 |
| SDK 要求 | HarmonyOS 6.0.0 Release SDK 及以上，API Version ≥ 20 |

## 注意事项

1. **权限申请**：需要在 `EntryAbility.ets` 中动态申请麦克风权限
2. **离线模型**：离线语音识别需确保设备已下载中文语音模型
3. **资源释放**：使用完毕后调用 `shutdown()` 释放资源
4. **错误处理**：做好网络异常、权限拒绝等错误处理
5. **用户体验**：提供清晰的视觉反馈（如波动动画）表示正在录音

## 相关文档

- [HarmonyOS 语音识别开发指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/speech-recognizer-V5)
- [@kit.CoreSpeechKit API 参考](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-inner-application-speechrecognizer-V5)
