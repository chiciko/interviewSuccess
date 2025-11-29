import { QuestionContent } from "../../models"
import { QuestionType } from "../../views/Home/HomeCategory"
import { HmTag } from "./HmTag"

@Component
@Preview
export struct QuestionItem {
  @Require
  @Prop
  item:QuestionContent ={} as QuestionContent

  build() {
    Column({space:10}){
      Row(){
        HmTag({difficulty:this.item.difficulty})
        Text(this.item.stem)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({
            overflow:TextOverflow.Ellipsis
          })
          .fontSize(14)
      }
      RowSplit(){
        Text('点赞 '+this.item.likeCount)
          .grayText(true)
        Text('浏览 '+this.item.views)
          .grayText()
        if (this.item.readFlag==1){
          Text('已看过')
            .grayText()
        }

      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height(80)
    .justifyContent(FlexAlign.Center)
    .padding({
      left:10,
      right:10
    })


  }
}
@Extend(Text)
function grayText(isStart:boolean=false){
  .fontSize(12)
  .fontColor($r('app.color.common_gray_01'))
  .padding({right:12,left:isStart?0:12})

}