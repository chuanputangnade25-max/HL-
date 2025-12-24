# Implementation Plan

- [x] 1. Add style constants and state variables





  - Add capsule style constants (TASK_ITEM_BORDER_RADIUS, ICON_CONTAINER_SIZE, etc.)
  - Add animation constants (PRESS_SCALE, SPRING_RESPONSE, SPRING_DAMPING, etc.)
  - Add pressedTaskId state variable for bounce animation
  - Import curves from '@kit.ArkUI' if not already imported
  - _Requirements: 1.1, 1.2, 1.3, 1.5, 2.1, 2.2_


- [x] 2. Refactor TaskItem component to capsule style





  - [x] 2.1 Update TaskItem layout structure

    - Change to Row layout with circular icon (48x48, borderRadius 24)
    - Add middle info Column with layoutWeight(1)
    - Keep Checkbox on right side
    - Apply capsule borderRadius (28px) and padding (12, 12, 10, 10)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 4.1_
  - [x] 2.2 Add press bounce animation to TaskItem

    - Add scale property based on pressedTaskId
    - Add onTouch handler for Down/Up/Cancel events
    - Use springMotion(0.4, 0.8) animation curve
    - _Requirements: 2.1, 2.2, 2.3, 2.4_
  - [ ]* 2.3 Write property test for press scale state
    - **Property 2: Press scale state**
    - **Validates: Requirements 2.1, 2.2**

- [x] 3. Refactor TempTaskItem component to capsule style





  - [x] 3.1 Update TempTaskItem layout structure


    - Apply same capsule style as TaskItem
    - Keep "临时" badge next to title
    - Apply circular icon container
    - _Requirements: 1.1, 1.2, 7.1, 7.2_

  - [x] 3.2 Add press bounce animation to TempTaskItem


    - Same animation logic as TaskItem
    - _Requirements: 2.1, 2.2, 2.4_
  - [ ]* 3.3 Write property test for temporary task badge
    - **Property 8: Temporary task badge**
    - **Validates: Requirements 7.1**


- [x] 4. Refactor OverdueTempTaskItem and UpcomingTempTaskItem




  - [x] 4.1 Update OverdueTempTaskItem to capsule style


    - Apply capsule style with red border for overdue
    - Add press bounce animation
    - _Requirements: 1.1, 5.1, 5.2_

  - [x] 4.2 Update UpcomingTempTaskItem to capsule style

    - Apply capsule style
    - Add press bounce animation
    - _Requirements: 1.1, 6.1_
  - [ ]* 4.3 Write property test for overdue task border
    - **Property 5: Overdue task border**
    - **Validates: Requirements 5.1**



- [x] 5. Implement task completion state animations












  - [x] 5.1 Add completion opacity animation


    - Animate opacity from 1.0 to 0.6 on completion
    - Animate opacity from 0.6 to 1.0 on uncomplete
    - Use EaseInOut curve with 200ms duration
    - _Requirements: 3.3, 8.2, 8.4_
  - [x] 5.2 Add strikethrough text animation


    - Apply TextDecorationType.LineThrough on completion
    - Remove strikethrough on uncomplete
    - _Requirements: 8.3, 8.5_

  - [x] 5.3 Add checkbox bounce animation

    - Scale checkbox to 1.2 then back to 1.0 on state change
    - _Requirements: 8.1_
  - [ ]* 5.4 Write property test for completed task opacity
    - **Property 4: Completed task opacity**
    - **Validates: Requirements 3.3, 8.2, 9.3**
  - [ ]* 5.5 Write property test for strikethrough decoration
    - **Property 9: Completed task strikethrough**
    - **Property 10: Uncompleted task no strikethrough**
    - **Validates: Requirements 8.3, 8.5**



- [x] 6. Checkpoint - Ensure all tests pass






  - Ensure all tests pass, ask the user if questions arise.


- [x] 7. Update section expand/collapse animations









  - [ ] 7.1 Add fade animation to TodaySection expand/collapse
    - Fade in with 200ms EaseIn on expand
    - Fade out with 150ms EaseOut on collapse
    - _Requirements: 3.1, 3.2_


- [x] 8. Verify countdown format and task categorization







  - [x] 8.1 Verify getTaskTimeRemaining format

    - Ensure format "X小时Y分钟后" for >= 1 hour
    - Ensure format "X分Y秒后" for < 1 hour
    - _Requirements: 6.1_
  - [ ]* 8.2 Write property test for countdown format
    - **Property 6: Countdown format**
    - **Validates: Requirements 6.1**
  - [ ]* 8.3 Write property test for overdue categorization
    - **Property 7: Overdue task categorization**
    - **Validates: Requirements 6.3**



- [x] 9. Final Checkpoint - Ensure all tests pass






  - Ensure all tests pass, ask the user if questions arise.
