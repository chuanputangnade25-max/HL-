import { AbilityConstant, ConfigurationConstant, UIAbility, Want, abilityAccessCtrl, Permissions, Configuration } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { aquariumStore, AquariumData } from '../model/AquariumModel';
import { reminderStore } from '../model/ReminderModel';
import { systemReminderService } from '../service/SystemReminderService';
import { rpc } from '@kit.IPCKit';
import { formBindingData, formProvider } from '@kit.FormKit';
import { preferences } from '@kit.ArkData';

const DOMAIN = 0x0000;
/** 提醒权限名称 */
const REMINDER_PERMISSION: Permissions = 'ohos.permission.PUBLISH_AGENT_REMINDER';

// 鱼缸简要信息接口
interface AquariumBrief {
  id: number
  name: string
  type: string
  volume: string
  fishCount: number
  temperature: string
  status: string
}

export default class EntryAbility extends UIAbility {
  // 标记是否是卡片操作
  private isWidgetAction: boolean = false
  // 卡片索引存储名称
  private static readonly CARD_INDEX_STORE = 'card_index_store'

  /**
   * call action 处理器：切换鱼缸
   * 通过 callee.on 注册，卡片使用 postCardAction call 调用
   * data.readString() 返回的是 params 对象的 JSON 字符串
   */
  switchAquariumCall = (data: rpc.MessageSequence): rpc.Parcelable | null => {
    hilog.info(DOMAIN, 'testTag', '========== switchAquariumCall triggered ==========');
    try {
      const paramsStr = data.readString();
      hilog.info(DOMAIN, 'testTag', `switchAquariumCall raw params: ${paramsStr}`);

      // params 包含 method 和 formId
      const params = JSON.parse(paramsStr) as Record<string, string>;
      const formId = params['formId'];
      hilog.info(DOMAIN, 'testTag', `Parsed formId: ${formId}`);

      if (formId && formId.length > 0) {
        // 异步执行切换
        this.doSwitchSingleCard(formId);
      } else {
        hilog.warn(DOMAIN, 'testTag', 'No valid formId in params');
      }
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `switchAquariumCall error: ${JSON.stringify(err)}`);
    }
    return null;
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    // 注册 call action 处理器
    try {
      this.callee.on('switchAquarium', this.switchAquariumCall);
      hilog.info(DOMAIN, 'testTag', 'callee.on switchAquarium registered');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `callee.on register failed: ${JSON.stringify(err)}`);
    }

    // 检查是否是卡片操作 - 优先处理
    const params = want.parameters;
    if (params) {
      const targetPage = params['targetPage'] as string;
      const widgetAction = params['widgetAction'] as string;
      this.isWidgetAction = (targetPage === 'widgetAction' && widgetAction === 'switchAquarium');

      // 如果是卡片操作，立即处理并返回，不初始化其他内容
      if (this.isWidgetAction) {
        hilog.info(DOMAIN, 'testTag', 'Widget action detected, handling immediately');
        this.handleWidgetSwitchAquarium();
        return;
      }
    }

    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    // 初始化数据持久化存储（异步，但不阻塞启动）
    this.initStorages();
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onNewWant');
    // 处理卡片切换请求
    this.handleFormAction(want);
  }

  /**
   * 处理 call action 请求（后台调用，不显示界面）
   */
  onCall(want: Want, callerToken: rpc.RemoteObject): rpc.RemoteObject | Promise<rpc.RemoteObject> {
    hilog.info(DOMAIN, 'testTag', 'Ability onCall');

    const method = want.parameters?.['method'] as string;
    hilog.info(DOMAIN, 'testTag', `onCall method: ${method}`);

    if (method === 'switchAquarium') {
      const formId = want.parameters?.['formId'] as string;
      if (formId) {
        this.doSwitchSingleCard(formId);
      } else {
        this.doSwitchAllCards();
      }
    }

    // 返回空的 RemoteObject
    return new rpc.RemoteObject('EntryAbility');
  }

  /**
   * 切换单个卡片显示的鱼缸
   */
  private async doSwitchSingleCard(formId: string): Promise<void> {
    hilog.info(DOMAIN, 'testTag', `doSwitchSingleCard: formId=${formId}`);

    try {
      // 确保存储已初始化
      await aquariumStore.initStorage(this.context);

      const aquariums = aquariumStore.getAquariums();
      hilog.info(DOMAIN, 'testTag', `Found ${aquariums.length} aquariums`);

      if (aquariums.length <= 1) {
        hilog.info(DOMAIN, 'testTag', 'Only one or no aquarium, skip switch');
        return;
      }

      // 获取当前索引
      const pref = await preferences.getPreferences(this.context, EntryAbility.CARD_INDEX_STORE);
      const currentIndex = await pref.get(`index_${formId}`, 0) as number;
      const nextIndex = (currentIndex + 1) % aquariums.length;

      hilog.info(DOMAIN, 'testTag', `Switching card ${formId}: index ${currentIndex} -> ${nextIndex}`);

      // 保存新索引
      await pref.put(`index_${formId}`, nextIndex);
      await pref.flush();

      // 更新卡片
      const aquarium = aquariums[nextIndex];
      await this.updateAquariumCard(formId, aquarium, aquariums.length, nextIndex + 1);

      hilog.info(DOMAIN, 'testTag', `doSwitchSingleCard completed: ${aquarium.name}`);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `doSwitchSingleCard failed: ${JSON.stringify(err)}`);
    }
  }

  /**
   * 切换所有卡片（备用方法）
   */
  private async doSwitchAllCards(): Promise<void> {
    hilog.info(DOMAIN, 'testTag', 'doSwitchAllCards start');

    try {
      await aquariumStore.initStorage(this.context);
      const aquariums = aquariumStore.getAquariums();

      if (aquariums.length <= 1) {
        hilog.info(DOMAIN, 'testTag', 'Only one or no aquarium, skip switch');
        return;
      }

      // 这里无法获取所有 formId，所以这个方法主要作为备用
      hilog.warn(DOMAIN, 'testTag', 'doSwitchAllCards: No formIds available');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `doSwitchAllCards failed: ${JSON.stringify(err)}`);
    }
  }

  /**
   * 更新鱼缸卡片数据
   */
  private async updateAquariumCard(formId: string, aquarium: AquariumData, totalCount: number, currentIdx: number): Promise<void> {
    try {
      const temp = aquarium.temperature.replace('°C', '');
      // 处理封面图片
      let coverImageName = 'OIP';
      if (aquarium.coverImage) {
        if (aquarium.coverImage.startsWith('resource://app.media.')) {
          coverImageName = aquarium.coverImage.replace('resource://app.media.', '');
        } else if (!aquarium.coverImage.includes('/') && !aquarium.coverImage.includes(':')) {
          coverImageName = aquarium.coverImage;
        }
      }

      const jsonData = `{"formId":"${formId}","aquariumId":${aquarium.id},"aquariumName":"${aquarium.name}","aquariumType":"${aquarium.type}","volume":"${aquarium.volume}","fishCount":${aquarium.fishCount},"temperature":"${temp}","status":"${aquarium.status}","currentIndex":${currentIdx},"totalAquariums":${totalCount},"coverImage":"${coverImageName}"}`;

      hilog.info(DOMAIN, 'testTag', `Updating card with data: ${jsonData}`);

      const formData = formBindingData.createFormBindingData(jsonData);
      await formProvider.updateForm(formId, formData);

      hilog.info(DOMAIN, 'testTag', `Updated card ${formId}: ${aquarium.name}, index ${currentIdx}/${totalCount}`);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `Failed to update card ${formId}: ${JSON.stringify(err)}`);
    }
  }

  /**
   * 执行鱼缸切换（供 onCall 使用 - 已废弃，保留兼容）
   */
  private async doSwitchAquarium(): Promise<void> {
    hilog.info(DOMAIN, 'testTag', 'doSwitchAquarium (deprecated) - use doSwitchSingleCard instead');
    await this.doSwitchAllCards();
  }

  /**
   * 处理来自卡片的操作请求
   */
  private handleFormAction(want: Want): void {
    const params = want.parameters;
    if (!params) return;

    // router action 传递的参数
    const targetPage = params['targetPage'] as string;
    const widgetAction = params['widgetAction'] as string;

    hilog.info(DOMAIN, 'testTag', `handleFormAction: targetPage=${targetPage}, widgetAction=${widgetAction}`);

    // 如果是卡片操作请求
    if (targetPage === 'widgetAction' && widgetAction === 'switchAquarium') {
      hilog.info(DOMAIN, 'testTag', 'Handling widget switch aquarium action');
      this.handleWidgetSwitchAquarium();
    }
  }

  /**
   * 处理卡片切换鱼缸请求（router action 备用方案）
   */
  private async handleWidgetSwitchAquarium(): Promise<void> {
    hilog.info(DOMAIN, 'testTag', 'handleWidgetSwitchAquarium start (router action fallback)');

    try {
      // 确保存储已初始化
      await aquariumStore.initStorage(this.context);

      const aquariums = aquariumStore.getAquariums();
      hilog.info(DOMAIN, 'testTag', `Found ${aquariums.length} aquariums`);

      if (aquariums.length <= 1) {
        hilog.info(DOMAIN, 'testTag', 'Only one or no aquarium, skip switch');
        this.context.terminateSelf();
        return;
      }

      // router action 无法获取 formId，所以这里只能记录日志
      hilog.warn(DOMAIN, 'testTag', 'Router action cannot get formId, please use call action instead');

      // 关闭应用返回桌面
      this.context.terminateSelf();
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `handleWidgetSwitchAquarium failed: ${JSON.stringify(err)}`);
      this.context.terminateSelf();
    }
  }

  private async initStorages(): Promise<void> {
    try {
      await aquariumStore.initStorage(this.context);
      await reminderStore.initStorage(this.context);

      // 初始化成绩存储
      const achievementModule = await import('../model/AchievementModel');
      await achievementModule.achievementStore.init(this.context);

      // 初始化成绩服务并执行每日检测
      const achievementServiceModule = await import('../services/AchievementService');
      await achievementServiceModule.achievementService.dailyCheck();

      // 初始化活动日志存储并注册成绩检测回调
      const activityLogModule = await import('../model/ActivityLogModel');
      await activityLogModule.activityLogStore.initStorage(this.context);
      activityLogModule.activityLogStore.setOnLogAddedCallback((log) => {
        achievementServiceModule.achievementService.onActivityLogged(log);
      });

      hilog.info(DOMAIN, 'testTag', 'All storages initialized');

      // 初始化系统提醒服务
      await systemReminderService.init(this.context);
      hilog.info(DOMAIN, 'testTag', 'SystemReminderService initialized');

      // 同步所有鱼缸卡片数据
      await this.syncAllAquariumCards();

      // 检查并请求提醒权限 (Requirements: 6.1)
      await this.checkAndRequestReminderPermission();
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to init storages: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 同步所有鱼缸卡片数据
   * 在应用启动时调用，确保卡片显示最新数据
   */
  private async syncAllAquariumCards(): Promise<void> {
    try {
      const aquariums = aquariumStore.getAquariums();
      hilog.info(DOMAIN, 'testTag', `syncAllAquariumCards: ${aquariums.length} aquariums`);

      if (aquariums.length === 0) {
        return;
      }

      // 获取所有已注册的卡片 formId
      const pref = await preferences.getPreferences(this.context, 'aquarium_card_store');
      const formIdsStr = await pref.get('aquarium_card_form_ids', '') as string;
      const formIds = formIdsStr.split(',').filter((id: string) => id.length > 0);

      hilog.info(DOMAIN, 'testTag', `Found ${formIds.length} registered cards`);

      if (formIds.length === 0) {
        return;
      }

      // 获取每个卡片的当前索引并更新
      const indexPref = await preferences.getPreferences(this.context, EntryAbility.CARD_INDEX_STORE);

      for (let i = 0; i < formIds.length; i++) {
        const formId = formIds[i];
        let currentIndex = await indexPref.get(`index_${formId}`, 0) as number;

        // 确保索引有效
        if (currentIndex >= aquariums.length) {
          currentIndex = 0;
          await indexPref.put(`index_${formId}`, currentIndex);
        }

        const aquarium = aquariums[currentIndex];
        await this.updateSingleAquariumCard(formId, aquarium, aquariums.length, currentIndex + 1);
      }

      await indexPref.flush();
      hilog.info(DOMAIN, 'testTag', 'All aquarium cards synced');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `syncAllAquariumCards failed: ${JSON.stringify(err)}`);
    }
  }

  /**
   * 更新单个鱼缸卡片
   */
  private async updateSingleAquariumCard(formId: string, aquarium: AquariumData, totalCount: number, currentIdx: number): Promise<void> {
    try {
      const temp = aquarium.temperature.replace('°C', '');
      let coverImageName = 'OIP';
      if (aquarium.coverImage) {
        if (aquarium.coverImage.startsWith('resource://app.media.')) {
          coverImageName = aquarium.coverImage.replace('resource://app.media.', '');
        } else if (!aquarium.coverImage.includes('/') && !aquarium.coverImage.includes(':')) {
          coverImageName = aquarium.coverImage;
        }
      }

      const jsonData = `{"formId":"${formId}","aquariumId":${aquarium.id},"aquariumName":"${aquarium.name}","aquariumType":"${aquarium.type}","volume":"${aquarium.volume}","fishCount":${aquarium.fishCount},"temperature":"${temp}","status":"${aquarium.status}","currentIndex":${currentIdx},"totalAquariums":${totalCount},"coverImage":"${coverImageName}"}`;

      const formData = formBindingData.createFormBindingData(jsonData);
      await formProvider.updateForm(formId, formData);

      hilog.info(DOMAIN, 'testTag', `Updated card ${formId}: ${aquarium.name}`);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `Failed to update card ${formId}: ${JSON.stringify(err)}`);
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

    // 注销 call action 处理器
    try {
      this.callee.off('switchAquarium');
      hilog.info(DOMAIN, 'testTag', 'callee.off switchAquarium unregistered');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `callee.off failed: ${JSON.stringify(err)}`);
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 如果是卡片操作，不加载页面内容，直接返回
    if (this.isWidgetAction) {
      hilog.info(DOMAIN, 'testTag', 'Widget action detected, skip loading content');
      return;
    }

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

  /**
   * 监听系统配置变化（包括深色模式切换）
   * 解决深色模式切换时卡顿/崩溃的问题
   */
  onConfigurationUpdate(newConfig: Configuration): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onConfigurationUpdate');

    // 检查颜色模式是否变化
    if (newConfig.colorMode !== undefined) {
      const isDarkMode = newConfig.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
      hilog.info(DOMAIN, 'testTag', `Color mode changed to: ${isDarkMode ? 'dark' : 'light'}`);

      // 异步更新状态栏颜色，避免阻塞主线程
      this.updateSystemBarColors(isDarkMode);
    }
  }

  /**
   * 更新系统状态栏颜色
   * @param isDarkMode 是否为深色模式
   */
  private updateSystemBarColors(isDarkMode: boolean): void {
    try {
      window.getLastWindow(this.context).then((mainWindow) => {
        const contentColor = isDarkMode ? '#FFFFFF' : '#000000';
        const systemBarProperties: window.SystemBarProperties = {
          statusBarColor: '#00000000',
          navigationBarColor: '#00000000',
          statusBarContentColor: contentColor,
          navigationBarContentColor: contentColor
        };
        mainWindow.setWindowSystemBarProperties(systemBarProperties);
        hilog.info(DOMAIN, 'testTag', `System bar colors updated for ${isDarkMode ? 'dark' : 'light'} mode`);
      }).catch((err: Error) => {
        hilog.error(DOMAIN, 'testTag', `Failed to update system bar colors: ${err.message}`);
      });
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', `updateSystemBarColors error: ${JSON.stringify(err)}`);
    }
  }
}