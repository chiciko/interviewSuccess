import { TimeItem } from "../../models"
import { http } from "./Http"
import { promptAction } from "@kit.ArkUI"
import { JSON } from "@kit.ArkTS"
import { preferences } from "@kit.ArkData"


class Tracking{
  //用来存储内容
  list:TimeItem[]=[]
  store:preferences.Preferences|null=null

  constructor() {
    promptAction.showToast({
      message:'Tracking创建了'
    })
  }

  getPreferences(){
    if(!this.store){
      const context = AppStorage.get<Context>('Context')
      const dataPreferences = preferences.getPreferencesSync(context,{name:'Tracking-store'})
      this.store = dataPreferences
      promptAction.showDialog({message:'Preferences创建了'})
    }
    return this.store
  }


  async record(questionId:string,startTime:number,endTime:number){
    const data = this.getPreferences().getSync('ItemList','[]')
    const list = JSON.parse(data as string) as TimeItem[]
    list.push({questionId,startTime,endTime}) //添加内容。push到数组里面
    // promptAction.showDialog({message:JSON.stringify(list)})
    this.getPreferences().putSync('ItemList',JSON.stringify(list))
    await this.getPreferences().flush()
  }

  async report(isForce:boolean=false){
    const data = this.getPreferences().getSync('ItemList','[]')
    const list = JSON.parse(data as string) as TimeItem[]
    if(isForce && list.length || list.length>=5){
      await http.request<null>({
        url:'hm/time/tracking',
        method:'post',
        data:{timeList:list}
      })
      this.getPreferences().deleteSync('ItemList')
      promptAction.showToast({message:JSON.stringify(list)})
      await this.getPreferences().flush()
    }

    // promptAction.showDialog({message:JSON.stringify(list)})


  }

  show(){
    promptAction.showToast({
      message:JSON.stringify(this.list)
    })

  }


}


export const tracking = new Tracking()