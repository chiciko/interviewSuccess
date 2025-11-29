import { User } from "../../models"
import { RouterOptions } from "@system.router"
import router from "@ohos.router"
import { Context } from "@ohos.abilityAccessCtrl"
import { promptAction } from "@kit.ArkUI"
import { JSON } from "@kit.ArkTS"
import { logger } from "./Logger"

export const UserStoreKey = 'UserStoreKey'
class Auth{
  //声明
  initUser(){
    PersistentStorage.persistProp(UserStoreKey,{} as User)
  }
  //设置，本质还是写入appstorage，封装一个方法改变这个代码的定义
  setUser(user:User){
    AppStorage.setOrCreate(UserStoreKey,user)
  }
  //访问
  getUser(){
    return AppStorage.get(UserStoreKey) || {} as User
  }

  //鉴权
  checkAuth(opt:router.RouterOptions | Function,con:UIContext){
    //判断有无权限
    const user = auth.getUser() as User
    if (user.token) {
      //更多判断点，权限点
      // if (user.permissionList.include(opt.url)) {
      //
      // }

      logger.info(user.token)



      if (typeof opt == 'function') {
        //2-1.有token --执行方法
        opt()
      }else{

        //2-2.有token --跳转页面
        con.getRouter().pushUrl(opt)
      }
    }else{
      //opt才是用户要去的页面，但是我们给他跳转了login
      //跳login是为了鉴权，登陆之后应该继续返回opt
      //1 登录完了要去opt
      //2 还要携带去opt的参数

      if (typeof opt == 'function') {
        //2-3.没token --执行方法，没有登陆，直接到登陆页面
        con.getRouter().pushUrl({url:'pages/LoginPage'})
      }else{
        //2-3 没token --跳转页面
        const params = opt.params as Record<string,string> || {}
        params.return_url = opt.url
        // promptAction.showToast({message:JSON.stringify(params)})
        con.getRouter().pushUrl({url:'pages/LoginPage', params})
      }

    }

  }

}

export const auth = new Auth()