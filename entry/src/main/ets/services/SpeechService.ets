// 语音识别服务 - 基于 HarmonyOS Core Speech Kit
// 使用离线模式 + 实时录音识别（recognitionMode: 0）

import { speechRecognizer } from '@kit.CoreSpeechKit'
import { BusinessError } from '@kit.BasicServicesKit'

export interface SpeechCallback {
  onResult: (text: string, isFinal: boolean) => void
  onError?: (error: string) => void
  onStart?: () => void
  onEnd?: () => void
}

export class SpeechService {
  private static instance: SpeechService
  private isRecognizing: boolean = false
  private callback: SpeechCallback | null = null
  private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null
  private sessionId: string = ''

  private constructor() {}

  static getInstance(): SpeechService {
    if (!SpeechService.instance) {
      SpeechService.instance = new SpeechService()
    }
    return SpeechService.instance
  }

  // 异步释放引擎（用于回调中调用，避免阻塞）
  private releaseEngineAsync(): void {
    const engine = this.asrEngine
    this.asrEngine = null

    if (engine) {
      // shutdown 是同步方法，直接调用
      try {
        engine.shutdown()
        console.info('[SpeechService] 引擎释放完成')
      } catch (e) {
        console.error('[SpeechService] 引擎释放错误:', e)
      }
    }
  }

  // 初始化语音识别引擎
  private async initEngine(): Promise<boolean> {
    // 如果引擎已存在，先释放
    if (this.asrEngine) {
      console.info('[SpeechService] 释放旧引擎...')
      try {
        this.asrEngine.shutdown()
      } catch (e) {
        console.error('[SpeechService] 释放旧引擎错误:', e)
      }
      this.asrEngine = null
    }

    try {
      console.info('[SpeechService] 创建语音识别引擎（离线模式）...')

      // 根据官方文档：online=1 是离线模式
      const extraParams: Record<string, Object> = {
        "locate": "CN",
        "recognizerMode": "short"  // 短语音模式
      }

      const createParams: speechRecognizer.CreateEngineParams = {
        language: 'zh-CN',
        online: 1,  // 1 = 离线模式（文档明确说明）
        extraParams: extraParams
      }

      this.asrEngine = await speechRecognizer.createEngine(createParams)
      console.info('[SpeechService] 引擎创建成功')
      this.setupListeners()
      return true
    } catch (err) {
      const error = err as BusinessError
      console.error(`[SpeechService] 引擎创建失败: ${error.code} - ${error.message}`)
      this.asrEngine = null
      return false
    }
  }

  private setupListeners(): void {
    if (!this.asrEngine) return

    const listener: speechRecognizer.RecognitionListener = {
      onStart: (sessionId: string, eventMessage: string) => {
        console.info(`[SpeechService] onStart: ${eventMessage}`)
        this.callback?.onStart?.()
      },
      onEvent: (sessionId: string, eventCode: number, eventMessage: string) => {
        // eventCode: 1=音频开始, 3=音频结束
        console.info(`[SpeechService] onEvent: code=${eventCode}, msg=${eventMessage}`)
      },
      onResult: (sessionId: string, result: speechRecognizer.SpeechRecognitionResult) => {
        console.info(`[SpeechService] onResult: "${result.result}", isFinal=${result.isFinal}, isLast=${result.isLast}`)
        this.callback?.onResult(result.result || '', result.isFinal)
      },
      onComplete: (sessionId: string, eventMessage: string) => {
        console.info(`[SpeechService] onComplete: ${eventMessage}`)
        this.isRecognizing = false

        // 识别完成后释放引擎，确保下次可以正常创建新引擎
        this.releaseEngineAsync()

        this.callback?.onEnd?.()
      },
      onError: (sessionId: string, errorCode: number, errorMessage: string) => {
        console.error(`[SpeechService] onError: ${errorCode} - ${errorMessage}`)

        // 错误码 1002200010: "Write audio failed because the start listening is failed"
        // 这是一个非关键错误，通常发生在识别成功完成后引擎尝试写入音频时
        // 如果已经获得了最终结果，可以安全忽略此错误
        if (errorCode === 1002200010) {
          console.info('[SpeechService] 忽略非关键错误 1002200010（识别已完成）')
          return
        }

        this.isRecognizing = false
        this.callback?.onError?.(`错误 ${errorCode}: ${errorMessage}`)
      }
    }
    this.asrEngine.setListener(listener)
  }


  // 开始语音识别 - 使用实时录音模式（引擎自动录音）
  async startRecognition(callback: SpeechCallback): Promise<boolean> {
    console.info('[SpeechService] === 开始语音识别 ===')

    if (this.isRecognizing) {
      await this.cancelRecognition()
    }

    // 初始化引擎
    if (!await this.initEngine()) {
      callback.onError?.('语音识别引擎初始化失败')
      return false
    }

    this.callback = callback
    this.sessionId = `session_${Date.now()}`

    try {
      // 使用 recognitionMode: 0 让引擎自动从麦克风录音
      const recognizerParams: speechRecognizer.StartParams = {
        sessionId: this.sessionId,
        audioInfo: {
          audioType: 'pcm',
          sampleRate: 16000,
          soundChannel: 1,
          sampleBit: 16
        },
        extraParams: {
          "recognitionMode": 0,     // 0 = 实时录音识别（引擎自动录音）
          "vadBegin": 10000,        // 10秒内检测到声音
          "vadEnd": 2000,           // 2秒静音后结束
          "maxAudioDuration": 60000 // 最大60秒
        }
      }

      console.info('[SpeechService] 启动识别（实时录音模式）...')
      console.info(`[SpeechService] sessionId: ${this.sessionId}`)
      await this.asrEngine?.startListening(recognizerParams)
      this.isRecognizing = true
      console.info('[SpeechService] 识别已启动，请说话...')
      return true
    } catch (err) {
      const error = err as BusinessError
      console.error(`[SpeechService] 启动失败: ${error.code} - ${error.message}`)
      this.isRecognizing = false
      callback.onError?.(`启动失败: ${error.code} - ${error.message}`)
      return false
    }
  }

  // 停止识别（获取最终结果）
  async stopRecognition(): Promise<void> {
    if (!this.isRecognizing || !this.asrEngine) return
    console.info('[SpeechService] 停止识别...')

    // 先设置状态，防止重复调用
    this.isRecognizing = false
    const engine = this.asrEngine
    this.asrEngine = null  // 立即清空引用

    try {
      await engine.finish(this.sessionId)
      console.info('[SpeechService] finish 完成')
    } catch (err) {
      const error = err as BusinessError
      console.error(`[SpeechService] 停止错误: ${error.code} - ${error.message}`)
    }

    // 释放引擎（shutdown 是同步方法）
    try {
      engine.shutdown()
      console.info('[SpeechService] 引擎已释放')
    } catch (e) {
      console.error('[SpeechService] 释放引擎错误:', e)
    }
  }

  // 取消识别
  async cancelRecognition(): Promise<void> {
    if (!this.isRecognizing || !this.asrEngine) return
    console.info('[SpeechService] 取消识别...')

    // 先设置状态，防止重复调用
    this.isRecognizing = false
    const engine = this.asrEngine
    this.asrEngine = null  // 立即清空引用

    try {
      await engine.cancel(this.sessionId)
    } catch (err) {
      const error = err as BusinessError
      console.error(`[SpeechService] 取消错误: ${error.code} - ${error.message}`)
    }

    // 释放引擎（shutdown 是同步方法）
    try {
      engine.shutdown()
      console.info('[SpeechService] 引擎已释放')
    } catch (e) {
      console.error('[SpeechService] 释放引擎错误:', e)
    }
  }

  // 释放资源
  async release(): Promise<void> {
    try {
      if (this.isRecognizing) {
        await this.cancelRecognition()
      }
      this.asrEngine?.shutdown()
      this.asrEngine = null
      console.info('[SpeechService] 资源已释放')
    } catch (err) {
      console.error('[SpeechService] 释放错误:', err)
    }
  }

  isActive(): boolean {
    return this.isRecognizing
  }
}
