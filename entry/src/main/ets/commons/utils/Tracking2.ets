import { preferences } from "@kit.ArkData"
import { Context } from "@ohos.arkui.UIContext"
import { JSON } from "@kit.ArkTS"
import { TimeItem } from "../../models"
import { http } from "./Http"
import { promptAction } from "@kit.ArkUI"

// import { http } from "@kit.NetworkKit"

let store:preferences.Preferences|null = null

class Tracking2{

  store:preferences.Preferences|null = null
  context = AppStorage.get<Context>('Context')
  
  getStore(){
    if (!store) {
      store = preferences.getPreferencesSync(this.context,{name:'Tracking-store'})
    }
    return store
  }

  async record(questionId:string,startTime:number,endTime:number){
    let list = JSON.parse(this.getStore().getSync('tracking-list','[]') as string) as TimeItem[]
    list.push({questionId,startTime,endTime})
    this.getStore().putSync('tracking-list',JSON.stringify(list))
    await this.getStore().flush()
  }


  async report(){
    let list = JSON.parse(this.getStore().getSync('tracking-list','[]') as string) as TimeItem[]
    http.request<null>({
      url:'hm/time/tracking',
      method:'post',
      data:{timeList:list}
    })
    this.getStore().deleteSync('tracking-list')
    await this.getStore().flush()
  }






}

export const tracking2 = new Tracking2()