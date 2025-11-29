
import { ArcSliderValueOptions, router } from '@kit.ArkUI'
import { QuestionList } from '../commons/components'
import { logger } from '../commons/utils'
import { history } from '../commons/utils/History'
import { SearchHistory } from '../views/SearchHistory'

@Entry
@Component
struct SearchPage {
  @StorageProp('topHeight') topHeight: number = 40
  @State keyword: string = ''
  @State isSearch: boolean = false

  build() {
    Column() {
      Row({ space: 16 }) {
        Search({ placeholder: '输入试题关键字', value: this.keyword })
          .placeholderFont({ size: 14 })
          .height(32)
          .layoutWeight(1)
          .defaultFocus(true)
          .onSubmit(value=>{
            this.keyword = value
            if (this.keyword) {
              //提交后，将搜索内容添加到首选项
              history.setItem(this.keyword)
              logger.info('已添加到首选项'+this.keyword)
              this.isSearch = true
            }else{
              this.isSearch = false


            }


          })
          .onChange((value)=>{
            if (!value) {
              this.isSearch = false
            }else{
              this.isSearch = true
            }
          })
        Text('取消')
          .fontColor($r('app.color.black'))
          .fontSize(15)
          .fontWeight(500)
          .onClick(() => router.back())
      }
      .height(64)
      .padding({ left: 16, right: 16 })
      .border({ width: { bottom: 0.5 }, color: $r('app.color.common_gray_border') })

      Column() {
        if (this.isSearch) {
          // TODO 试题列表
          QuestionList({
            keyword:this.keyword
          })
        } else {
          SearchHistory({
            onSearch: keyword => {
              this.keyword = keyword

            }
          })
        }
      }
      .layoutWeight(1)
    }
    .padding({ top: this.topHeight })
    .width('100%')
    .height('100%')
  }
}