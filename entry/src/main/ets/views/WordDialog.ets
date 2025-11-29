// import { media } from "@kit.MediaKit"
import media from "@ohos.multimedia.media"

@CustomDialog
@Preview
export struct WordDialog {
  @Prop
  en:string
  @Prop
  zh:string
  @State
  iconActionNumber:number =0
  timeFlag:number|undefined

  avPlayer?:media.AVPlayer
  controller: CustomDialogController

  async aboutToAppear(){
    this.timeFlag = setInterval(()=>{
      this.iconActionNumber=this.iconActionNumber%3
      this.iconActionNumber += 1
    },300)

    const avPlayer = await media.createAVPlayer()
    avPlayer.on('stateChange',(state:string,reason:number)=>{
      if (state=='initialized') {
        avPlayer.prepare()
      }else if(state=='prepared'){
        avPlayer.loop = true
        avPlayer.play()
      }
    })

    avPlayer.url=`https://dict.youdao.com/dictvoice?type=1&audio=${this.en}`
    // avPlayer.url=`https://wsaudio2bssdlbig.kugou.com/202511241518/cc601e2419411b1895950a8f991395d7/bss/extname/wsaudio/026da3b311e854305f64e56a9cc2bf77.mp3`


    this.avPlayer = avPlayer


  }

  aboutToDisappear(): void {
    clearInterval(this.timeFlag)
    this.avPlayer?.stop()
    this.avPlayer?.release()

  }
  build() {
    Row(){
      Column(){
        Row(){
          Text(this.en)
          Image($r(`app.media.sound${this.iconActionNumber}`))
            .width(24)
        }
        Text(this.zh)
          .fontSize(20)
          .fontColor($r('app.color.common_gray_03'))
      }
    }
    .padding({right:40,left:40,top:10,bottom:10})
    .backgroundColor($r('app.color.common_gray_bg'))
    .borderRadius('50%')
  }
}

