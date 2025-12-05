import { relationalStore } from "@kit.ArkData"
import { Context } from "@kit.AbilityKit"
import { AudioItem } from "."
import { promptAction } from "@kit.ArkUI"

class AudioDB{

  resultList:AudioItem[] = []

  tableName:string = 'interview_audio'

  dbName:string = 'interviewSuccess'

  store?:relationalStore.RdbStore

  uiContext?:UIContext

  async init(){
    const context = AppStorage.get<Context>('context')
    const store = await relationalStore.getRdbStore(context!,{name:this.dbName,securityLevel:relationalStore.SecurityLevel.S1})
    await store.executeSql(`
    create table if not exists ${this.tableName}(
      id int primary key autoincrement,
      user_id text not null,
      name text not null,
      path text not null,
      duration int not null,
      size int not null
    )`)
    this.store = store
  }

  async queryDB(){
    const predicates = new relationalStore.RdbPredicates(this.tableName)
    const result = await this.store?.query(predicates)
    if (result) {
      if (result.rowCount>=1&&result.isStarted) { //有数据
        while (result.goToNextRow()){
          this.resultList?.push({
            id:result.getLong(result.getColumnIndex('id')),
            user_id:result.getString(result.getColumnIndex('user_id')),
            name:result.getString(result.getColumnIndex('name')),
            path:result.getString(result.getColumnIndex('path')),
            duration:result.getLong(result.getColumnIndex('duration')),
            size:result.getLong(result.getColumnIndex('size'))
          })
        }
        // return this.resultList
      }
    }
  }

  async deleteAudio(name:string){//删除指定名字的录音文件
    const predicates = new relationalStore.RdbPredicates(this.tableName)
    predicates.equalTo('name',name)
    await this.store?.delete(predicates)
    this.uiContext?.getPromptAction().showToast({message:'录音删除成功'})
  }

  async insertAudio(item:AudioItem){
    await this.store?.insert(this.tableName,item)
    this.uiContext?.getPromptAction().showToast({message:'录音保存成功'})
  }



}



export const audioDB = new AudioDB()