import localUnitTest from './LocalUnit.test';
import reminderRequestBuilderTest from './ReminderRequestBuilder.test';

export default function testsuite() {
  localUnitTest();
  reminderRequestBuilderTest();
}