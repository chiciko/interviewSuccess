import axios, { AxiosResponse } from '@ohos/axios'
import { JSON } from '@kit.ArkTS'
import { promptAction } from '@kit.ArkUI'

let date = new Date()
date.setDate(1)//设置为当月一号
console.log((date.getDay()==0?7:date.getDay()).toString())

@Entry
@Component
struct TestPage {

  build() {
    Column() {

    }
  }
}