// 任务分类服务
import { TaskInstance, ClassifiedTasks, TaskStatus } from '../model/ReminderTypes'

export class TaskClassifier {
  // 将任务分类为：逾期、即将待办、今日待办、已完成
  classifyTasks(tasks: TaskInstance[], now: Date): ClassifiedTasks {
    const currentTime = this.formatTime(now)
    const oneHourLater = this.formatTime(new Date(now.getTime() + 60 * 60 * 1000))

    const result = new ClassifiedTasks()

    for (let i = 0; i < tasks.length; i++) {
      const task = tasks[i]

      if (task.status === 'completed') {
        result.completed.push(task)
      } else if (task.status === 'skipped') {
        // 跳过的任务不显示
        continue
      } else if (task.time < currentTime) {
        task.status = 'overdue'
        result.overdue.push(task)
      } else if (task.time <= oneHourLater) {
        result.upcoming.push(task)
      } else {
        result.later.push(task)
      }
    }

    return result
  }

  // 格式化时间为 HH:mm
  private formatTime(date: Date): string {
    const hours = date.getHours().toString().padStart(2, '0')
    const minutes = date.getMinutes().toString().padStart(2, '0')
    return `${hours}:${minutes}`
  }

  // 计算逾期描述
  getOverdueDescription(taskTime: string, aquariumName: string, now: Date): string {
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const taskTimeParts = taskTime.split(':')
    const taskHour = parseInt(taskTimeParts[0])
    const taskMinute = parseInt(taskTimeParts[1])
    const overdueMinutes = (currentHour - taskHour) * 60 + (currentMinute - taskMinute)

    if (overdueMinutes >= 60) {
      const hours = Math.floor(overdueMinutes / 60)
      return `逾期${hours}小时 · ${aquariumName}`
    } else {
      return `逾期${overdueMinutes}分钟 · ${aquariumName}`
    }
  }

  // 计算即将待办描述
  getUpcomingDescription(taskTime: string, aquariumName: string, now: Date): string {
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const taskTimeParts = taskTime.split(':')
    const taskHour = parseInt(taskTimeParts[0])
    const taskMinute = parseInt(taskTimeParts[1])
    const remainMinutes = (taskHour - currentHour) * 60 + (taskMinute - currentMinute)

    if (remainMinutes <= 0) {
      return `即将开始 · ${aquariumName}`
    } else {
      return `${remainMinutes}分钟后 · ${aquariumName}`
    }
  }
}

export const taskClassifier = new TaskClassifier()
