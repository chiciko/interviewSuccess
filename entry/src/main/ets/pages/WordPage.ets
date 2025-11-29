import { HmNavBar } from '../commons/components';
import { JsonType, WordItem } from '../models';
import { resourceManager } from '@kit.LocalizationKit';
import { JSON, util } from '@kit.ArkTS';
import { logger } from '../commons/utils';
import { promptAction } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { WordDialog } from '../views/WordDialog';
import { media } from '@kit.MediaKit';

@Entry
@Component
@Preview
struct WordPage {
  @State message: string = 'Hello World';
  @State
  wordsCount:number = 0
  @State
  currentWord:string = 'Harmony'
  @State
  wordsArray:WordItem[]=[{en:'en',zh:'zh',code:'codetest'},{en:'en',zh:'zh',code:'codetest'},{en:'en',zh:'zh',code:'codetest'}]
  @State
  jsonResult:JsonType = {}
  @State
  allWords:string[]=[]
  @State
  isShow:boolean = false
  @State
  isShowCodeSheet:boolean = false
  @State
  currentCode:string = ''
  @State
  currentEN:string =''
  @State
  currentZH:string = ''

  @State
  duration:number =0
  @State
  time:number = 0

  avPlayer?:media.AVPlayer



  scroller = new Scroller()

  webController:WebviewController = new webview.WebviewController()

  dialog = new CustomDialogController({
    builder:WordDialog({en:this.currentEN,zh:this.currentZH}),
    customStyle:true,
    // alignment:DialogAlignment.
  })

  MMToMS(milliseconds: number): string {
    if (milliseconds < 0) {
      return "00:00";
    }

    // 将毫秒转换为秒
    const totalSeconds = Math.floor(milliseconds / 1000);

    // 计算分钟和秒数
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;

    // 格式化为两位数
    const formattedMinutes = minutes.toString().padStart(2, '0');
    const formattedSeconds = seconds.toString().padStart(2, '0');

    return `${formattedMinutes}:${formattedSeconds}`;
  }



  //单词item样式
  @Builder
  WordBuilder(en:string,zh:string,code?:string){
    Row(){
      Image($r('sys.media.ohos_ic_public_sound'))
        .width(20)
        .margin({right:10})
        .onClick(()=>{
          this.currentEN = en
          this.currentZH = zh
          this.dialog.open()
        })
      Column({space:10}){
        Text(en)
        Row(){
          Text(zh)
            .fontColor($r('app.color.common_gray_02'))
          if (code){
            Row(){
              Text('详细代码')
                .fontSize(12)
                .fontColor($r('app.color.common_gray_01'))
              Image($r('app.media.ic_public_arrow_right'))
                .width(16)
                .fillColor($r('app.color.common_gray_01'))
            }
            .onClick(()=>{
              this.isShowCodeSheet = true
              this.currentCode = code
              // this.getUIContext().getPromptAction().showToast({message:this.currentCode})
            })


          }
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .width('100%')
        // .bindSheet($$this.isShowCodeSheet,this.CodeSheetBuilder(this.currentCode),{detents:[SheetSize.FIT_CONTENT]})



      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding(10)
    .border({width:{bottom:2},color:$r('app.color.common_gray_bg')})
    // .justifyContent(FlexAlign.SpaceBetween)


  }

  //常用词汇分类选择样式
  @Builder
  WordTypeBuilder(){
    Column(){
      Text('请选择词汇分类')
        .fontSize(20)
      Flex({direction:FlexDirection.Row,wrap:FlexWrap.Wrap}){
        ForEach(this.allWords,(item:string)=>{
          Row(){
            Text(item)
              .fontColor(this.currentWord==item?$r('app.color.common_main_color'):Color.Black)
          }
          .onClick(()=>{
            this.currentWord = item
            this.wordsArray = this.jsonResult[this.currentWord]
            this.wordsCount = this.wordsArray.length
            this.isShow = false
            this.scroller.scrollTo({yOffset:0,xOffset:0})
          })
          .padding(10)
          .margin(5)
          .backgroundColor($r('app.color.home_gray'))
        })
      }
    }
    .padding({top:20})
  }


  @Builder
  CodeSheetBuilder(code:string){
    Column(){
      Web({src:$rawfile('word.html'),controller:this.webController})
        .width('100%')
        .height(200)
        .onPageEnd(()=>{
          this.webController.runJavaScript(`writeHtml(\`${code}\`)`)
          logger.info('111')
        })
    }
  }

  async aboutToAppear() {
    const json = this.getUIContext().getHostContext()?.resourceManager.getRawFileContentSync('word.json')
    const decoder = new util.TextDecoder()
    const jsonStr = decoder.decodeToString(json)
    this.jsonResult = JSON.parse(jsonStr) as JsonType
    this.allWords = Object.keys(this.jsonResult)
    this.currentWord = this.allWords[0]
    this.wordsArray = this.jsonResult[this.currentWord]
    this.wordsCount = this.wordsArray.length

    const avPlayer = await media.createAVPlayer()
    avPlayer.on('stateChange',(state:string)=>{
      if (state=='prepared') {
        avPlayer.play()
        logger.info('prepared已完成，正在play')
      }else if(state=='initialized'){
        avPlayer.prepare()
        logger.info('initialized已完成，正在prepare')
      }
    })

    avPlayer.on('durationUpdate',(duration)=>{
      this.duration = duration
    })

    avPlayer.on('timeUpdate',(time)=>{
      this.time = time
    })


    this.avPlayer = avPlayer
  }

  build() {
    Column() {
      HmNavBar({showRightIcon:false,title:'常用单词'})
      Divider()
        .height(1)
        // .color(Color.Pink)

      //开发常用词汇
      Row(){
        Column(){
          Text('开发常用词汇')
            .fontSize(16)
          Text(`共${this.wordsCount}个单词`)
            .fontSize(14)
        }
        .alignItems(HorizontalAlign.Start)
        Row(){
          Text(this.currentWord)
          // Text('Harmony')
            .fontColor($r('app.color.common_gray_03'))
          Image($r('sys.media.ohos_ic_public_arrow_down'))
            .width(14)
            .aspectRatio(1)
            .fillColor($r('app.color.common_gray_03'))
        }
        .bindSheet($$this.isShow,this.WordTypeBuilder(),{height:'40%'})
        .onClick(()=>{
          this.isShow = true
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({top:16,bottom:16})
      .padding({left:10,right:10})

      Column(){
        Row(){
          Button('第一首歌').onClick(async () => {
            logger.info(JSON.stringify(this.avPlayer?.state))

            await this.avPlayer!.reset()
            logger.info(JSON.stringify(this.avPlayer?.state))
            this.avPlayer!.url = 'https://wsaudio2bssdlbig.kugou.com/202511241518/cc601e2419411b1895950a8f991395d7/bss/extname/wsaudio/026da3b311e854305f64e56a9cc2bf77.mp3'

          })
          Button('第二首歌').onClick(async () => {
            logger.info(JSON.stringify(this.avPlayer?.state))

            await this.avPlayer!.reset()
            logger.info(JSON.stringify(this.avPlayer?.state))
            this.avPlayer!.url  = 'https://wsaudio2bssdlbig.kugou.com/202511241537/98b181d936b32357cf56b27d06d8c89a/bss/extname/wsaudio/69d63ae6b040bdbc7919b66c7a1199fa.mp3'
          })
        }
        Row(){
          Button('暂停')
            .onClick(()=>{
              this.avPlayer?.pause()
            })
          Button('播放')
            .onClick(()=>{
              this.avPlayer?.play()
            })
          Button('停止')
            .onClick(()=>{
              this.avPlayer?.stop()
            })
        }
        Row(){
          Text(this.MMToMS(this.time))
          Slider({value:this.time,min:0,max:this.duration})
            .layoutWeight(1)
            .onChange((value)=>{
              this.avPlayer?.seek(value)
              // promptAction.showToast({message:value.toString()})
            })
          Text(this.MMToMS(this.duration))

        }
        .width('100%')
      }


      //分割线
      Divider()
        .strokeWidth(5)
        .color($r('app.color.common_gray_bg'))

      List({scroller:this.scroller}){
        ForEach(this.wordsArray,(item:WordItem)=>{
          ListItem(){
            this.WordBuilder(item.en,item.zh,item.code)
          }
          // .bindSheet($$this.isShowCodeSheet,this.CodeSheetBuilder(this.currentCode),{detents:[SheetSize.FIT_CONTENT]})
        })
      }
      .bindSheet($$this.isShowCodeSheet,this.CodeSheetBuilder(this.currentCode),{detents:[SheetSize.FIT_CONTENT]})

    }
    .height('100%')
    .width('100%')
    .padding({top:20})



  }
}