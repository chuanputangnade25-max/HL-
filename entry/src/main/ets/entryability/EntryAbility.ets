import { AbilityConstant, ConfigurationConstant, UIAbility, Want, abilityAccessCtrl, Permissions } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { aquariumStore } from '../model/AquariumModel';
import { reminderStore } from '../model/ReminderModel';
import { systemReminderService } from '../service/SystemReminderService';

const DOMAIN = 0x0000;
/** 提醒权限名称 */
const REMINDER_PERMISSION: Permissions = 'ohos.permission.PUBLISH_AGENT_REMINDER';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    // 初始化数据持久化存储（异步，但不阻塞启动）
    this.initStorages();
  }

  private async initStorages(): Promise<void> {
    try {
      await aquariumStore.initStorage(this.context);
      await reminderStore.initStorage(this.context);
      hilog.info(DOMAIN, 'testTag', 'All storages initialized');

      // 初始化系统提醒服务
      await systemReminderService.init(this.context);
      hilog.info(DOMAIN, 'testTag', 'SystemReminderService initialized');

      // 检查并请求提醒权限 (Requirements: 6.1)
      await this.checkAndRequestReminderPermission();
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to init storages: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 检查并请求提醒权限
   * Requirements: 6.1
   */
  private async checkAndRequestReminderPermission(): Promise<void> {
    try {
      // 检查权限状态
      const hasPermission = await this.checkReminderPermission();

      if (!hasPermission) {
        hilog.info(DOMAIN, 'testTag', 'Reminder permission not granted, requesting...');
        // 请求权限
        const granted = await this.requestReminderPermission();
        if (granted) {
          hilog.info(DOMAIN, 'testTag', 'Reminder permission granted');
        } else {
          hilog.warn(DOMAIN, 'testTag', 'Reminder permission denied by user');
          // 权限被拒绝，存储状态供后续 UI 提示使用
          AppStorage.setOrCreate('reminderPermissionDenied', true);
        }
      } else {
        hilog.info(DOMAIN, 'testTag', 'Reminder permission already granted');
        AppStorage.setOrCreate('reminderPermissionDenied', false);
      }
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to check/request reminder permission: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 检查是否有提醒权限
   * @returns true 如果有权限
   */
  private async checkReminderPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const tokenId = this.context.applicationInfo.accessTokenId;
      const grantStatus = atManager.checkAccessTokenSync(tokenId, REMINDER_PERMISSION);
      return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to check permission: %{public}s', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 请求提醒权限
   * @returns true 如果权限被授予
   */
  private async requestReminderPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(this.context, [REMINDER_PERMISSION]);

      // 检查授权结果
      if (result.authResults.length > 0 && result.authResults[0] === 0) {
        return true;
      }
      return false;
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to request permission: %{public}s', JSON.stringify(err));
      return false;
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 获取主窗口并设置沉浸式状态栏
    windowStage.getMainWindow((err, mainWindow) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to get main window. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      // 设置全屏布局，内容延伸到状态栏和导航栏区域
      mainWindow.setWindowLayoutFullScreen(true);

      // 根据系统颜色模式设置状态栏内容颜色
      const colorMode = this.context.config.colorMode;
      const isDarkMode = colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
      const contentColor = isDarkMode ? '#FFFFFF' : '#000000';

      // 设置状态栏和导航栏的背景透明
      const systemBarProperties: window.SystemBarProperties = {
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: contentColor,
        navigationBarContentColor: contentColor
      };
      mainWindow.setWindowSystemBarProperties(systemBarProperties);
    });

    windowStage.loadContent('pages/SplashPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}