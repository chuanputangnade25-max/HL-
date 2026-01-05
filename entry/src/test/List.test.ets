import localUnitTest from './LocalUnit.test';
import reminderRequestBuilderTest from './ReminderRequestBuilder.test';
import fishTipsUtilsTest from './FishTipsUtils.test';
import unitPreferenceTest from './UnitPreference.test';
import aquariumDataSyncTest from './AquariumDataSync.test';
import taskCompletionLogTest from './TaskCompletionLog.test';

export default function testsuite() {
  localUnitTest();
  reminderRequestBuilderTest();
  fishTipsUtilsTest();
  unitPreferenceTest();
  aquariumDataSyncTest();
  taskCompletionLogTest();
}