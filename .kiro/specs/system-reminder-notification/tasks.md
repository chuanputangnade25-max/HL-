# Implementation Plan

## 系统推送提醒功能实现任务

- [x] 1. 配置权限和基础设置






  - [x] 1.1 更新 module.json5 添加权限

    - 添加 ohos.permission.PUBLISH_AGENT_REMINDER 权限
    - 添加权限说明字符串资源
    - _Requirements: 6.1_
  - [x] 1.2 添加权限说明字符串


    - 在 string.json 添加 reminder_permission_reason
    - _Requirements: 6.2_

- [x] 2. 创建 ReminderRequestBuilder 工具类




  - [x] 2.1 创建基础结构和常量定义


    - 定义通知配置常量（响铃时长、贪睡次数等）
    - 定义动作按钮配置
    - _Requirements: 4.3_
  - [x] 2.2 实现通知内容格式化方法


    - 实现 formatNotificationTitle(icon, name)
    - 实现 formatNotificationContent(aquariumName, reminderName)
    - _Requirements: 4.1, 4.2_
  - [x] 2.3 编写属性测试：通知内容格式化


    - **Property 1: Notification content formatting**
    - **Validates: Requirements 4.1, 4.2**
  - [x] 2.4 实现每日提醒构建方法


    - 实现 buildDailyReminder() 使用 ALARM 类型
    - 设置 daysOfWeek 为 [1,2,3,4,5,6,7]
    - _Requirements: 2.1_
  - [x] 2.5 编写属性测试：每日频率请求构建


    - **Property 2: Daily frequency request building**
    - **Validates: Requirements 2.1**
  - [x] 2.6 实现每周提醒构建方法


    - 实现 buildWeeklyReminder() 使用 ALARM 类型
    - 正确映射星期几（0-6 转换为 1-7）
    - _Requirements: 2.3_
  - [x] 2.7 编写属性测试：每周频率星期映射


    - **Property 3: Weekly frequency weekday mapping**
    - **Validates: Requirements 2.3**
  - [x] 2.8 实现间隔提醒构建方法


    - 实现 calculateNextTriggerDate() 计算下次触发日期
    - 实现 buildIntervalReminder() 使用 CALENDAR 类型
    - _Requirements: 2.2_
  - [x] 2.9 编写属性测试：间隔频率日期计算


    - **Property 4: Interval frequency next date calculation**
    - **Validates: Requirements 2.2**
  - [x] 2.10 实现每月提醒构建方法


    - 实现 buildMonthlyReminder() 使用 CALENDAR 类型
    - _Requirements: 2.4_
  - [x] 2.11 编写属性测试：每月频率日期设置


    - **Property 5: Monthly frequency day setting**
    - **Validates: Requirements 2.4**
  - [x] 2.12 实现逾期检测方法


    - 实现 isOverdue(reminderTime, currentTime)
    - _Requirements: 4.4_
  - [x] 2.13 编写属性测试：逾期检测正确性



    - **Property 7: Overdue detection correctness**
    - **Validates: Requirements 4.4**

- [x] 3. Checkpoint - 确保 ReminderRequestBuilder 测试通过





  - Ensure all tests pass, ask the user if questions arise.


- [x] 4. 创建 SystemReminderService 服务




  - [x] 4.1 创建服务基础结构


    - 实现单例模式
    - 定义 ReminderIdMapping 接口
    - 初始化 ID 映射 Map
    - _Requirements: 5.1_
  - [x] 4.2 实现 ID 映射存储

    - 实现 saveIdMappings() 保存到 preferences
    - 实现 loadIdMappings() 从 preferences 加载
    - 实现 getIdMapping() 获取映射
    - _Requirements: 5.2_
  - [x] 4.3 编写属性测试：ID 映射往返一致性


    - **Property 6: ID mapping round-trip consistency**
    - **Validates: Requirements 5.2**
  - [x] 4.4 实现 WantAgent 构建

    - 实现 buildWantAgent() 点击通知打开 App
    - 配置跳转到提醒页面
    - _Requirements: 1.3_
  - [x] 4.5 实现发布提醒方法

    - 实现 publishReminder(reminder, aquariumName)
    - 根据频率类型调用对应的 Builder 方法
    - 保存 ID 映射
    - _Requirements: 1.1, 1.2_
  - [x] 4.6 实现取消提醒方法

    - 实现 cancelReminder(userReminderId)
    - 取消所有关联的系统提醒
    - 清除 ID 映射
    - _Requirements: 3.2, 3.4_
  - [x] 4.7 实现同步所有提醒方法

    - 实现 syncAllReminders(reminders)
    - 取消所有现有系统提醒
    - 重新发布所有启用的提醒
    - _Requirements: 3.5_
  - [x] 4.8 实现权限检查和请求

    - 实现 checkPermission()
    - 实现 requestPermission()
    - _Requirements: 6.1, 6.3_

- [x] 5. Checkpoint - 确保 SystemReminderService 测试通过





  - Ensure all tests pass, ask the user if questions arise.



- [x] 6. 集成到 ReminderStore



  - [x] 6.1 扩展 UserReminder 数据模型


    - 添加 systemReminderIds 字段
    - 添加 lastSyncTime 字段
    - 更新存储/加载逻辑
    - _Requirements: 5.2_
  - [x] 6.2 修改 addUserReminder 方法


    - 添加提醒后调用 SystemReminderService.publishReminder()
    - 保存返回的系统提醒 ID
    - _Requirements: 1.1, 3.3_
  - [x] 6.3 修改 updateUserReminder 方法


    - 更新前取消旧的系统提醒
    - 更新后发布新的系统提醒
    - _Requirements: 3.1_
  - [x] 6.4 修改 deleteUserReminder 方法


    - 删除前取消关联的系统提醒
    - _Requirements: 3.4_
  - [x] 6.5 修改 toggleReminderEnabled 方法


    - 禁用时取消系统提醒
    - 启用时发布系统提醒
    - _Requirements: 3.2, 3.3_
  - [x] 6.6 添加初始化同步逻辑


    - 在 initStorage 中调用 syncAllReminders
    - _Requirements: 3.5_

- [x] 7. Checkpoint - 确保集成测试通过





  - Ensure all tests pass, ask the user if questions arise.


- [x] 8. 添加权限 UI 和错误处理




  - [x] 8.1 在 App 启动时检查权限


    - 在 EntryAbility 中检查权限
    - 未授权时请求权限
    - _Requirements: 6.1_

  - [x] 8.2 添加权限被拒绝的提示

    - 显示提示对话框说明通知权限用途
    - 提供跳转系统设置的按钮
    - _Requirements: 6.2_

  - [x] 8.3 添加错误处理和日志

    - 发布失败时记录日志
    - 超出限制时提示用户
    - _Requirements: 5.3, 5.4_


- [x] 9. Final Checkpoint - 确保所有功能正常




  - Ensure all tests pass, ask the user if questions arise.
