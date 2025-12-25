# HarmonyOS ArkWeb网页组件如何与JS交互？Web组件开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在应用中嵌入网页，并实现原生与JS的双向通信
- 不清楚如何调用网页中的JS方法
- 希望网页能调用原生的功能

## 期望获取的帮助

希望了解HarmonyOS ArkWeb组件的使用方法，包括网页加载、JS注入和双向通信

---

## 解决方案

### 1. 基础Web组件使用

```typescript
import { webview } from '@kit.ArkWeb'

@Entry
@Component
struct WebPage {
  @State url: string = 'https://example.com'
  @State progress: number = 0
  @State isLoading: boolean = true
  
  controller: webview.WebviewController = new webview.WebviewController()
  
  build() {
    Column() {
      // 加载进度条
      if (this.isLoading) {
        Progress({ value: this.progress, total: 100 })
          .width('100%')
          .height(2)
          .color('#36e27b')
      }
      
      // Web组件
      Web({ src: this.url, controller: this.controller })
        .width('100%')
        .layoutWeight(1)
        .onProgressChange((event) => {
          if (event) {
            this.progress = event.newProgress
            this.isLoading = event.newProgress < 100
          }
        })
        .onPageBegin(() => {
          this.isLoading = true
        })
        .onPageEnd(() => {
          this.isLoading = false
        })
        .onErrorReceive((event) => {
          console.error('网页加载错误:', event?.error?.getErrorInfo())
        })
    }
  }
}
```

### 2. 原生调用JS方法

```typescript
@Entry
@Component
struct WebJSPage {
  controller: webview.WebviewController = new webview.WebviewController()
  
  // 调用网页中的JS方法
  callJSFunction(): void {
    // 执行JS代码
    this.controller.runJavaScript('showAlert("来自原生的消息")')
    
    // 带返回值的调用
    this.controller.runJavaScript('getData()')
      .then((result) => {
        console.info('JS返回值:', result)
      })
      .catch((err: Error) => {
        console.error('JS执行失败:', err)
      })
  }
  
  // 调用带参数的JS方法
  callJSWithParams(name: string, age: number): void {
    const script = `updateUserInfo("${name}", ${age})`
    this.controller.runJavaScript(script)
  }
  
  build() {
    Column() {
      Row({ space: 12 }) {
        Button('调用JS')
          .onClick(() => this.callJSFunction())
        
        Button('传递参数')
          .onClick(() => this.callJSWithParams('张三', 25))
      }
      .padding(12)
      
      Web({ src: $rawfile('test.html'), controller: this.controller })
        .layoutWeight(1)
    }
  }
}
```

### 3. JS调用原生方法

```typescript
import { webview } from '@kit.ArkWeb'

@Entry
@Component
struct WebNativePage {
  @State message: string = ''
  controller: webview.WebviewController = new webview.WebviewController()
  
  aboutToAppear(): void {
    // 注册JS可调用的原生方法
    webview.WebviewController.setWebDebuggingAccess(true)
  }
  
  build() {
    Column() {
      // 显示来自JS的消息
      if (this.message) {
        Text(this.message)
          .padding(12)
          .backgroundColor('#36e27b20')
          .borderRadius(8)
          .margin(12)
      }
      
      Web({ src: $rawfile('callback.html'), controller: this.controller })
        .layoutWeight(1)
        .javaScriptAccess(true)
        .javaScriptProxy({
          object: {
            // 定义JS可调用的方法
            showToast: (msg: string) => {
              this.message = msg
              console.info('JS调用了showToast:', msg)
            },
            getUserInfo: () => {
              return JSON.stringify({
                name: '养鱼达人',
                level: 5
              })
            },
            openNativePage: (pageName: string) => {
              console.info('打开原生页面:', pageName)
              // router.pushUrl({ url: `pages/${pageName}` })
            }
          },
          name: 'NativeBridge',  // JS中通过此名称调用
          methodList: ['showToast', 'getUserInfo', 'openNativePage'],
          controller: this.controller
        })
    }
  }
}
```

### 4. HTML文件示例

```html
<!-- resources/rawfile/callback.html -->
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>JS交互测试</title>
  <style>
    body { padding: 20px; font-family: sans-serif; }
    button { padding: 10px 20px; margin: 5px; }
  </style>
</head>
<body>
  <h2>JS与原生交互测试</h2>
  
  <button onclick="callNativeToast()">调用原生Toast</button>
  <button onclick="getNativeUserInfo()">获取用户信息</button>
  <button onclick="openPage()">打开原生页面</button>
  
  <div id="result"></div>
  
  <script>
    // 调用原生方法显示Toast
    function callNativeToast() {
      NativeBridge.showToast('Hello from JavaScript!');
    }
    
    // 获取原生返回的数据
    function getNativeUserInfo() {
      const userInfo = NativeBridge.getUserInfo();
      document.getElementById('result').innerText = '用户信息: ' + userInfo;
    }
    
    // 打开原生页面
    function openPage() {
      NativeBridge.openNativePage('FishDetail');
    }
    
    // 供原生调用的方法
    function showAlert(msg) {
      alert(msg);
    }
    
    function getData() {
      return JSON.stringify({ status: 'ok', data: [1, 2, 3] });
    }
    
    function updateUserInfo(name, age) {
      document.getElementById('result').innerText = `姓名: ${name}, 年龄: ${age}`;
    }
  </script>
</body>
</html>
```

### 5. Web组件常用配置

```typescript
Web({ src: this.url, controller: this.controller })
  .javaScriptAccess(true)           // 允许执行JS
  .domStorageAccess(true)           // 允许DOM存储
  .fileAccess(true)                 // 允许文件访问
  .imageAccess(true)                // 允许加载图片
  .mixedMode(MixedMode.All)         // 允许混合内容
  .cacheMode(CacheMode.Default)     // 缓存模式
  .userAgent('CustomUA/1.0')        // 自定义UA
  .zoomAccess(false)                // 禁止缩放
  .verticalScrollBarAccess(false)   // 隐藏滚动条
```

### 6. 常用控制方法

```typescript
// 刷新页面
this.controller.refresh()

// 后退
if (this.controller.accessBackward()) {
  this.controller.backward()
}

// 前进
if (this.controller.accessForward()) {
  this.controller.forward()
}

// 停止加载
this.controller.stop()

// 清除缓存
this.controller.removeCache(true)

// 获取当前URL
const currentUrl = this.controller.getUrl()

// 获取标题
const title = this.controller.getTitle()
```

---

**关键点：** javaScriptProxy中的methodList必须包含所有要暴露给JS的方法名
