import { QuestionList } from '../commons/components/QuestionList';
import { SearchButton } from '../commons/components/SearchButton';
import { SearchHistory } from '../views/SearchHistory';
import { SearchHistory2 } from '../views/SearchHistory2';

@Entry
@Component
@Preview
struct SearchPage2 {
  @State keyword: string = ''
  @State isSubmit: boolean = false
  @State isDeleting: boolean = false

  build() {
    Column({ space: 10 }) {
      //搜索框
      Row({ space: 20 }) {
        Search({ placeholder: '请输入试题关键字', value: this.keyword })
          .height(30)
          .defaultFocus(true)
          .layoutWeight(1)
        Text('取消')
          .fontSize(16)
        // .layoutWeight(1)
      }


      //分割线
      Divider()
        .strokeWidth(0.5)
        .color($r('app.color.common_gray_border'))


      if (this.isSubmit) {
        //如果提交内容进行搜索后
        QuestionList({keyword:this.keyword})
      } else {
        //如果未搜索，显示搜索记录
        Column() {
          Row() {
            Text('搜索记录')
              .fontColor($r('app.color.common_gray_01'))

            if (this.isDeleting) {
              RowSplit(){
                Text('全部删除')
                  .fontColor($r('app.color.common_gray_01'))
                  .width(70)
                Text('完成')
                  .fontColor($r('app.color.common_gray_01'))
                  .width(40)
                  .textAlign(TextAlign.End)
                  .onClick(()=>{
                    this.isDeleting = false
                  })
              }
            }else{
              Image($r('app.media.ic_public_delete'))
                .size({ width: 18, height: 18 })
                .fillColor($r('app.color.common_gray_01'))
                .onClick(()=>{
                  this.isDeleting = true
                })
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          SearchHistory2({isDeleting:this.isDeleting})





        }

      }

    }
    .height('100%')
    .width('100%')
    .padding({ right: 10, left: 10 })
  }
}