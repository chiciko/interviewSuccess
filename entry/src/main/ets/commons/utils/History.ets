import { preferences } from "@kit.ArkData"
import { Context } from "@kit.AbilityKit"
import { logger } from "."

class History{

  store:preferences.Preferences|null = null

  private getPreferences(){
    if (!this.store) {
      const context= AppStorage.get<Context>('Context')
      this.store = preferences.getPreferencesSync(context,{name:'History-Store'})
    }
    return this.store
  }

  async setItem(keyWord:string){
    this.getPreferences().putSync(keyWord,keyWord)
    await this.getPreferences().flush()
  }

  async delItem(keyWord:string){
    this.getPreferences().deleteSync(keyWord)
    await this.getPreferences().flush()
  }

  async clear(){
    this.getPreferences().clearSync()
    await this.getPreferences().flush()
  }

  getAll(){
    const obj = this.getPreferences().getAllSync()
    return Object.keys(obj)
  }


}

export const history = new History()