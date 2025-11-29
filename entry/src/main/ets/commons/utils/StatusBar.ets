import { UIContext, window } from "@kit.ArkUI"
import { logger } from "./Logger"
import { JSON } from "@kit.ArkTS"
import { Context } from "@kit.AbilityKit"
import json from "@ohos.util.json"

class StatusBar{
  async setDarkBar(uiContext:UIContext,systemBar:window.SystemBarProperties){
    try {
      const context = uiContext.getHostContext()
      logger.info('dark',JSON.stringify(context))
      if (context) {
        const win = await window.getLastWindow(context)
        await win.setWindowSystemBarProperties(systemBar)
      }
    }catch (e){
      logger.info('error','设置黑色时报错')
    }
  }

  async setLightBar(uiContext:UIContext,systemBar:window.SystemBarProperties){
    try {
      const context = uiContext.getHostContext()
      logger.info('context',JSON.stringify(context))
      if (context) {
        const win = await window.getLastWindow(context)
        await win.setWindowSystemBarProperties(systemBar)
      }
    } catch (e){
      logger.info('error','设置白色时报错')
    }
  }


  async setBar(uiContext:UIContext,systemBar:window.SystemBarProperties){
    try {
      const context = uiContext.getHostContext()
      logger.info('context',JSON.stringify(context))
      if (context) {
        const win =await window.getLastWindow(context)
        await win.setWindowSystemBarProperties(systemBar)
        logger.info('颜色','自定义')
      }
    } catch (e){
      logger.info('error',JSON.stringify(e))
    }

  }
}


export const statusBar = new StatusBar()