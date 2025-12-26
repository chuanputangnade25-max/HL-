// 录音测试页面 - 测试麦克风录音和播放功能

import { router, promptAction } from '@kit.ArkUI'
import { audio } from '@kit.AudioKit'
import { common, abilityAccessCtrl, Permissions } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { fileIo } from '@kit.CoreFileKit'

@Entry
@Component
struct AudioRecordTestPage {
  @State isRecording: boolean = false
  @State isPlaying: boolean = false
  @State recordingTime: number = 0
  @State status: string = '点击录音按钮开始'
  @State audioFilePath: string = ''
  @State hasRecording: boolean = false

  private audioCapturer: audio.AudioCapturer | null = null
  private audioRenderer: audio.AudioRenderer | null = null
  private recordTimer: number = -1
  private audioData: ArrayBuffer[] = []

  aboutToDisappear(): void {
    this.cleanup()
  }

  private async cleanup(): Promise<void> {
    if (this.recordTimer !== -1) {
      clearInterval(this.recordTimer)
      this.recordTimer = -1
    }
    try {
      await this.audioCapturer?.release()
      await this.audioRenderer?.release()
    } catch (e) { /* ignore */ }
  }

  // 检查麦克风权限
  private async checkPermission(): Promise<boolean> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()
      const permissions: Permissions[] = ['ohos.permission.MICROPHONE']

      const grantStatus = await atManager.checkAccessToken(
        context.applicationInfo.accessTokenId,
        'ohos.permission.MICROPHONE'
      )

      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true
      }

      const result = await atManager.requestPermissionsFromUser(context, permissions)
      return result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
    } catch (err) {
      this.status = `权限检查失败: ${err}`
      return false
    }
  }


  // 开始录音
  private async startRecording(): Promise<void> {
    const hasPermission = await this.checkPermission()
    if (!hasPermission) {
      this.status = '❌ 麦克风权限未授权'
      promptAction.showToast({ message: '需要麦克风权限' })
      return
    }

    try {
      this.status = '初始化录音器...'
      this.audioData = []

      // 创建音频采集器
      const audioStreamInfo: audio.AudioStreamInfo = {
        samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000,
        channels: audio.AudioChannel.CHANNEL_1,
        sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
        encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
      }
      const audioCapturerInfo: audio.AudioCapturerInfo = {
        source: audio.SourceType.SOURCE_TYPE_MIC,
        capturerFlags: 0
      }
      const audioCapturerOptions: audio.AudioCapturerOptions = {
        streamInfo: audioStreamInfo,
        capturerInfo: audioCapturerInfo
      }

      this.audioCapturer = await audio.createAudioCapturer(audioCapturerOptions)
      this.status = '录音器创建成功，开始录音...'

      // 启动录音
      await this.audioCapturer.start()
      this.isRecording = true
      this.recordingTime = 0
      this.status = '🎙️ 正在录音...'

      // 计时器
      this.recordTimer = setInterval(() => {
        this.recordingTime++
      }, 1000)

      // 读取音频数据
      this.captureAudio()

    } catch (err) {
      const error = err as BusinessError
      this.status = `❌ 录音启动失败: ${error.message}`
      this.isRecording = false
    }
  }

  // 持续采集音频
  private async captureAudio(): Promise<void> {
    if (!this.audioCapturer || !this.isRecording) return

    const bufferSize = 3200 // 100ms of audio at 16kHz, 16bit, mono

    const readLoop = async () => {
      if (!this.isRecording || !this.audioCapturer) return

      try {
        const buffer = await this.audioCapturer.read(bufferSize, true)
        if (buffer && buffer.byteLength > 0) {
          this.audioData.push(buffer.slice(0)) // 复制数据
        }

        if (this.isRecording) {
          setTimeout(readLoop, 100)
        }
      } catch (err) {
        if (this.isRecording) {
          console.error('读取音频错误:', err)
        }
      }
    }

    readLoop()
  }

  // 停止录音
  private async stopRecording(): Promise<void> {
    if (!this.isRecording) return

    this.isRecording = false

    if (this.recordTimer !== -1) {
      clearInterval(this.recordTimer)
      this.recordTimer = -1
    }

    try {
      await this.audioCapturer?.stop()
      await this.audioCapturer?.release()
      this.audioCapturer = null

      const totalSize = this.audioData.reduce((sum, buf) => sum + buf.byteLength, 0)
      this.status = `✓ 录音完成，时长 ${this.recordingTime}秒，数据 ${(totalSize / 1024).toFixed(1)}KB`
      this.hasRecording = this.audioData.length > 0

    } catch (err) {
      const error = err as BusinessError
      this.status = `停止录音错误: ${error.message}`
    }
  }


  // 播放录音
  private async playRecording(): Promise<void> {
    if (this.audioData.length === 0) {
      this.status = '没有录音数据'
      return
    }

    try {
      this.status = '准备播放...'

      // 创建音频渲染器
      const audioStreamInfo: audio.AudioStreamInfo = {
        samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000,
        channels: audio.AudioChannel.CHANNEL_1,
        sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
        encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
      }
      const audioRendererInfo: audio.AudioRendererInfo = {
        usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
        rendererFlags: 0
      }
      const audioRendererOptions: audio.AudioRendererOptions = {
        streamInfo: audioStreamInfo,
        rendererInfo: audioRendererInfo
      }

      this.audioRenderer = await audio.createAudioRenderer(audioRendererOptions)
      await this.audioRenderer.start()

      this.isPlaying = true
      this.status = '🔊 正在播放...'

      // 写入音频数据
      for (const buffer of this.audioData) {
        if (!this.isPlaying) break
        await this.audioRenderer.write(buffer)
      }

      await this.audioRenderer.stop()
      await this.audioRenderer.release()
      this.audioRenderer = null

      this.isPlaying = false
      this.status = '✓ 播放完成'

    } catch (err) {
      const error = err as BusinessError
      this.status = `播放错误: ${error.message}`
      this.isPlaying = false
    }
  }

  // 停止播放
  private async stopPlaying(): Promise<void> {
    if (!this.isPlaying) return

    this.isPlaying = false
    try {
      await this.audioRenderer?.stop()
      await this.audioRenderer?.release()
      this.audioRenderer = null
      this.status = '播放已停止'
    } catch (err) {
      console.error('停止播放错误:', err)
    }
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Row() {
          Image($r('app.media.arrow_left'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => router.back())

        Text('录音测试')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()
        Row().width(40).height(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 56, bottom: 12 })

      // 状态显示
      Column() {
        Text(this.status)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)
          .padding(16)
      }
      .width('100%')
      .margin({ left: 16, right: 16, top: 24 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)

      // 录音时间
      if (this.isRecording) {
        Text(`${this.recordingTime}秒`)
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
          .margin({ top: 40 })
      }

      Blank()

      // 控制按钮
      Row() {
        // 录音按钮
        Column() {
          Image($r('app.media.signal'))
            .width(32)
            .height(32)
            .fillColor(Color.White)
        }
        .width(72)
        .height(72)
        .backgroundColor(this.isRecording ? '#ef4444' : $r('app.color.primary'))
        .borderRadius(36)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.isRecording) {
            this.stopRecording()
          } else {
            this.startRecording()
          }
        })

        // 播放按钮
        if (this.hasRecording && !this.isRecording) {
          Column() {
            Image($r('app.media.play'))
              .width(32)
              .height(32)
              .fillColor(Color.White)
          }
          .width(72)
          .height(72)
          .backgroundColor(this.isPlaying ? '#f97316' : '#3b82f6')
          .borderRadius(36)
          .justifyContent(FlexAlign.Center)
          .margin({ left: 32 })
          .onClick(() => {
            if (this.isPlaying) {
              this.stopPlaying()
            } else {
              this.playRecording()
            }
          })
        }
      }
      .margin({ bottom: 80 })

      // 提示文字
      Text(this.isRecording ? '点击停止录音' : '点击开始录音')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
