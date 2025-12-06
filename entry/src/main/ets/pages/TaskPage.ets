import { promptAction } from '@kit.ArkUI';
import { taskpool } from '@kit.ArkTS';

@Concurrent
export async function getData(param1:string){
  await new Promise<void>((resolve)=>{
    setTimeout(()=>{
      resolve()
    },3000)
  })
  return Math.random().toFixed(2)+param1
}

function getColor(char:string){
  if (char=='M') {
    return Color.Brown
  }else if(char=='H'){
    return Color.Red
  }else if (char=='L') {
    return Color.Green
  }else{
    return Color.Pink
  }
}


@Entry
@Component
struct TaskPage {
  @State message: string = 'Hello World';



  @State
  addTaskResult:string = ''
  async addTask(){
    //将函数添加到TaskPool里面
    const result = await taskpool.execute(getData,'addTask')
    this.addTaskResult = result.toString()
  }

  @State
  createTaskResult:string = ''

  async createTask(){
    const task = new taskpool.Task(getData,'createTask')
    const result  = await taskpool.execute(task,taskpool.Priority.HIGH)
    this.createTaskResult = result.toString()
  }


  @State
  taskResultGroup:string[] =[]

  async createTaskGroup(){
    const taskGroup = new taskpool.TaskGroup()

    taskGroup.addTask(getData,'group1')
    taskGroup.addTask(getData,'group2')
    taskGroup.addTask(getData,'group3')
    taskGroup.addTask(getData,'group4')
    const result = await taskpool.execute(taskGroup)
    this.taskResultGroup = result.map(item=>{ return item.toString()})

  }


  @State
  priorityResult:string[] =[]
  taskArray:taskpool.Task[] =[]
  checkPriority(){
    for (let i = 0; i < 100; i++) {
      this.taskArray.push(new taskpool.Task(getData,'task'+i))
    }
    for (let index = 0; index < this.taskArray.length; index+=4) {
      taskpool.execute(this.taskArray[index],taskpool.Priority.HIGH)
      .then((result)=>{this.priorityResult.push(result.toString()+'H')})
      taskpool.execute(this.taskArray[index+1],taskpool.Priority.MEDIUM)
      .then((result)=>{this.priorityResult.push(result.toString()+'M')})
      taskpool.execute(this.taskArray[index+2],taskpool.Priority.LOW)
      .then((result)=>{this.priorityResult.push(result.toString()+'L')})
      taskpool.execute(this.taskArray[index+3],taskpool.Priority.IDLE)
      .then((result)=>{this.priorityResult.push(result.toString()+'I')})
    }
  }

  build() {
    Column({space:10}) {
      Text(`添加任务的结果:${this.addTaskResult}`)
      Button('添加task函数').onClick(async (event: ClickEvent) => {
        // this.taskresult = await getData()
        this.addTask()
        this.getUIContext().getPromptAction().showToast({message:'await后面的任务'})
      })

      Text('创建任务结果:'+this.createTaskResult)
      Button('创建task任务').onClick((event: ClickEvent) => {
        this.createTask()
        this.getUIContext().getPromptAction().showToast({message:'111'})

      })

      Text('创建任务组结果：')
      ForEach(this.taskResultGroup,(item:string)=>{
        Text(item)
      })
      Button('创建task任务组').onClick((event: ClickEvent) => {
        this.createTaskGroup()
      })

      Button('测试priority').onClick((event: ClickEvent) => {
        this.checkPriority()
      })

      Button('取消执行队列').onClick((event: ClickEvent) => {
        taskpool.cancel(this.taskArray[30])
      })
      List(){
        ForEach(this.priorityResult,(item:string)=>{
          ListItem(){
            Text(item)
              .fontColor(getColor(item.charAt(item.length-1)))

          }
        })
      }

    }
    .height('100%')
    .width('100%')
    .margin({top:30})
  }
}