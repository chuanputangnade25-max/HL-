import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

export class OnboardingStore {
  private static readonly STORE_NAME: string = 'app_settings'
  private static readonly KEY_SEEN: string = 'onboarding_seen'

  static async getSeen(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const pref = await preferences.getPreferences(context, OnboardingStore.STORE_NAME)
      return await pref.get(OnboardingStore.KEY_SEEN, false) as boolean
    } catch (err) {
      console.error('[OnboardingStore] getSeen failed:', err)
      return false
    }
  }

  static async markSeen(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref = await preferences.getPreferences(context, OnboardingStore.STORE_NAME)
      await pref.put(OnboardingStore.KEY_SEEN, true)
      await pref.flush()
    } catch (err) {
      console.error('[OnboardingStore] markSeen failed:', err)
    }
  }
}











