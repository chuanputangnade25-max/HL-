# 系统推送提醒功能需求文档

## Introduction

本文档定义系统推送提醒功能的需求规范。该功能允许用户设置的提醒在到达指定时间时，通过 HarmonyOS 系统通知推送提醒用户，即使 App 处于后台或关闭状态也能正常触发。

## Glossary

- **SystemReminder**：系统提醒，通过 HarmonyOS reminderAgentManager API 发布的后台代理提醒
- **UserReminder**：用户提醒，App 内用户配置的提醒设置
- **ReminderAgent**：提醒代理，HarmonyOS 提供的后台提醒服务
- **NotificationSlot**：通知槽，系统通知的分类通道
- **WantAgent**：意图代理，用于定义点击通知后的行为

## Requirements

### Requirement 1

**User Story:** As a fish keeper, I want to receive system notifications when reminder time arrives, so that I can be alerted even when the app is not running.

#### Acceptance Criteria

1. WHEN a user creates an enabled reminder with specific times THEN the system SHALL register corresponding system reminders with reminderAgentManager
2. WHEN the reminder time arrives THEN the system SHALL display a notification with reminder icon, title, and aquarium name
3. WHEN a user taps the notification THEN the system SHALL open the app and navigate to the reminder page
4. WHEN a user taps "Complete" button on notification THEN the system SHALL mark the task as completed
5. WHEN a user taps "Snooze" button on notification THEN the system SHALL reschedule the reminder for 5 minutes later

---

### Requirement 2

**User Story:** As a fish keeper, I want my reminders to repeat according to my configured frequency, so that I don't need to set them up repeatedly.

#### Acceptance Criteria

1. WHEN a reminder has daily frequency THEN the system SHALL trigger the notification every day at the specified times
2. WHEN a reminder has interval frequency (e.g., every 3 days) THEN the system SHALL trigger the notification on the correct days based on start date
3. WHEN a reminder has weekly frequency with specific weekdays THEN the system SHALL trigger the notification only on those weekdays
4. WHEN a reminder has monthly frequency THEN the system SHALL trigger the notification on the specified day each month

---

### Requirement 3

**User Story:** As a fish keeper, I want my system reminders to stay synchronized with my app settings, so that changes I make are reflected in notifications.

#### Acceptance Criteria

1. WHEN a user updates a reminder's time or frequency THEN the system SHALL cancel old system reminders and publish new ones
2. WHEN a user disables a reminder THEN the system SHALL cancel all associated system reminders
3. WHEN a user enables a previously disabled reminder THEN the system SHALL publish new system reminders
4. WHEN a user deletes a reminder THEN the system SHALL cancel all associated system reminders
5. WHEN the app starts THEN the system SHALL synchronize all enabled reminders with system reminder service

---

### Requirement 4

**User Story:** As a fish keeper, I want notifications to show relevant information, so that I know what action to take.

#### Acceptance Criteria

1. THE notification title SHALL include the reminder icon emoji and reminder name
2. THE notification content SHALL include the aquarium name associated with the reminder
3. THE notification SHALL provide action buttons for "Complete" and "Snooze"
4. WHEN the reminder is overdue THEN the notification content SHALL indicate it is overdue

---

### Requirement 5

**User Story:** As a developer, I want a centralized service for system reminders, so that all notification operations are handled consistently.

#### Acceptance Criteria

1. THE SystemReminderService SHALL provide methods for publishing, canceling, and synchronizing system reminders
2. THE SystemReminderService SHALL store mapping between UserReminder IDs and system reminder IDs
3. THE SystemReminderService SHALL handle errors gracefully and log meaningful error messages
4. THE SystemReminderService SHALL respect system limits on maximum number of reminders

---

### Requirement 6

**User Story:** As a fish keeper, I want the app to request notification permission, so that I can receive reminder notifications.

#### Acceptance Criteria

1. WHEN the app starts for the first time THEN the system SHALL request PUBLISH_AGENT_REMINDER permission
2. WHEN permission is denied THEN the system SHALL display a message explaining why notifications are needed
3. WHEN permission is granted THEN the system SHALL proceed to synchronize reminders
4. THE user SHALL be able to check notification permission status in app settings

---

*Document created: 2025-12-23*
*Status: Draft*
