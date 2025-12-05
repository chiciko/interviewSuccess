import { User } from '../../models'
import { auth } from './Auth'
import { http } from './Http'
import { promptAction, router } from '@kit.ArkUI'
import { relationalStore } from '@kit.ArkData'

export * from './Logger'
export * from './FullScreen'
export * from './StatusBar'
export * from './Http'
export * from './Auth'
export * from './Tracking'
export * from './History'

const min =60
const hour =60*60
const day =60*60*24

export function formatTime(second:number=0){
  if (second>day) {
    return (second/day).toFixed(1)+'天'
  }else if(second>hour){
    return (second/hour).toFixed(1)+'小时'
  }else if(second>min){
    return (second/min).toFixed(1)+'分钟'
  }else{
    return '暂无数据'
  }
}

interface ClockInRes{
  clockinNumbers:number
}


export const requestClockIn = async ()=>{
  const user = auth.getUser() as User
  if (user.token) {
    if (user.clockinNumbers == 0) {
      const res = await http.request<ClockInRes>({url:'/hm/clockin',method:'post'})
      user.clockinNumbers = res.clockinNumbers
      auth.setUser(user)
      promptAction.showToast({message:'打卡成功'})
    }
    router.pushUrl({url:'pages/ClockInPage'})
  }else{
    router.pushUrl({url:'pages/LoginPage'})
  }
}

export interface AudioItem extends relationalStore.ValuesBucket{
  id:number,
  user_id:string,
  name:string,
  path:string,
  duration:number,
  size:number
}