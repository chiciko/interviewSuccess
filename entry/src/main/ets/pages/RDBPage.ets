import { relationalStore } from '@kit.ArkData';
import { promptAction, PromptAction } from '@kit.ArkUI';
import { logger } from '../commons/utils';
import json from '@ohos.util.json';

@Entry
@Component
struct RDBPage {
  @State message: string = 'Hello World';
  @State
  list?:article[] = []
  store?:relationalStore.RdbStore

  flag:number =0

  config:relationalStore.StoreConfig = {
    name:'interviewSuccess.db',
    securityLevel:relationalStore.SecurityLevel.S1
  }

  async createStore(){
    // await relationalStore.deleteRdbStore(this.getUIContext().getHostContext()!,this.config)
    const store = await relationalStore.getRdbStore(this.getUIContext().getHostContext()!,this.config)
    await store.executeSql(`
        CREATE TABLE IF NOT EXISTS article (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          create_time INTEGER NOT NULL
        )
      `)
    this.store = store
  }


  aboutToAppear(): void {
    this.createStore()
  }

  build() {
    Column() {
      Button('存储一条数据').onClick((event: ClickEvent) => {
        if (this.store) {
          const rowId = this.store?.insertSync('article',{
            id:null,
            title:'毛选',
            content:'为人民服务',
            create_time:Date.now()
          } as relationalStore.ValuesBucket)

          this.getUIContext().getPromptAction().showToast({message:rowId?.toString()})
          logger.info(rowId!.toString())
        }else{
          this.getUIContext().getPromptAction().showToast({message:'请创建数据库'})
        }

      })

      Button('查询所有数据').onClick(async (event: ClickEvent) => {
        if (this.store) {
          this.list = []
          const predicates = new relationalStore.RdbPredicates('article')
          const result = await this.store?.query(predicates)
          if (result) {
            if (result.rowCount>=1) {
              while (result.goToNextRow()) {
                this.list?.push({id:result.getLong(result.getColumnIndex('id')),
                  title:result.getString(result.getColumnIndex('title')),
                  content:result.getString(result.getColumnIndex('content')),
                  create_time:result.getLong(result.getColumnIndex('create_time'))})
              }
            }
          }
        }else{
          this.getUIContext().getPromptAction().showToast({message:'请先创建数据库'})
        }
      })

      Button('刪除第一条数据').onClick(async (event: ClickEvent) => {
        const predicates = new relationalStore.RdbPredicates('article')
        if (this.list?.length) {
          predicates.equalTo('id',this.list[0].id)
          await this.store?.delete(predicates)
        }else{
          this.getUIContext().getPromptAction().showToast({message:'请先查询数据'})
        }
        
      })

      Button('删库').onClick((event: ClickEvent) => {
       relationalStore.deleteRdbStore(this.getUIContext().getHostContext(),this.config)
        this.store = undefined

      })



      ForEach(this.list,(item:article)=>{
        Text(`${item.id} ${item.title} ${item.content} ${item.create_time}`)
      })


    }
    .height('100%')
    .width('100%')
    .padding({top:30})
  }



}

interface article{
  id:number,
  title:string,
  content:string,
  create_time:number
}