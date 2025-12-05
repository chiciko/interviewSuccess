import { abilityAccessCtrl, PermissionRequestResult } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { logger } from '../commons/utils';
import { media } from '@kit.MediaKit';
import { fileIo } from '@kit.CoreFileKit';
import { audio } from '@kit.AudioKit';
import uiEffect from '@ohos.graphics.uiEffect';
import { AudioItemComp } from '../views/AudioItemComp';
import { audioDB } from '../commons/utils/AudioDB';
import taskpool from '@ohos.taskpool';


@Component
struct VoiceProgress {




  @Prop
  @Watch('onChange')
  voiceNumber:number
  @State
  per:number = 0
  

  onChange(){
    this.getUIContext().animateTo({duration:200},()=>{
      if (this.voiceNumber>30000) {
        this.per = 1
      }else if(this.voiceNumber <1000){
        this.per = 0
      }else{
        this.per = this.voiceNumber / 30000
      }
    })
  }


  build() {
    Column(){
      Row({space:5}){
        ForEach(Array.from({length:30}),()=>{
          Column()
            .layoutWeight(1)
            .height(this.per*Math.random()*200)
            .backgroundColor($r('app.color.common_blue'))
            .constraintSize({
              minHeight:10
            })
        })
      }
      .padding(20)
      .height(100)
    }


  }
}

@Entry
@Component
struct AudioPage {
  @State message: string = 'Hello World';
  avRecord?:media.AVRecorder
  fd?:number
  filePath?:string
  @State
  voiceNumber :number = 0

  aboutToAppear(): void {
    this.checkPermission()
  }




  checkPermission(){
    //判断有没有权限
    const manager = abilityAccessCtrl.createAtManager()
    manager.requestPermissionsFromUser(this.getUIContext().getHostContext(),['ohos.permission.MICROPHONE']).then((data)=>{
      const isPass = data.authResults.every((aa)=>{
        logger.info('authResults.aa='+aa)
        return aa==abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
      })
      if (isPass) {
         promptAction.showToast({message:'第一次就允许了'})
      }else{
        promptAction.showToast({message:'第一次不允许，正在请求第二次'})
        //等于在系统设置页设置了
        manager.requestPermissionOnSetting(this.getUIContext().getHostContext(),['ohos.permission.MICROPHONE']).then((data)=>{
          const finalIsPass = data.every((result)=>{
            return result==abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
          })
          if (finalIsPass) {
            promptAction.showToast({message:'第二次允许了'})
          }else{
            promptAction.showToast({message:'第二次拒绝了'})
          }
        })
      }
    })


    //有的话，直接用
    //没有的话，二次弹层打开设置

  }
  //开始录音
  async startRecord(){
    const avRecord = await media.createAVRecorder()
    const filePath = this.getUIContext().getHostContext()!.cacheDir+'/'+Date.now()+'.m4a'
    this.filePath = filePath
    // this.getUIContext().getPromptAction().showToast({message:filePath})
    const file = fileIo.openSync(filePath,fileIo.OpenMode.CREATE|fileIo.OpenMode.READ_WRITE)
    this.fd = file.fd
    // this.getUIContext().getPromptAction().showToast({message:file.path + '\n' +file.name + '\n' + file.fd})

    await avRecord.prepare(
      { url:`fd://${this.fd}`,
        audioSourceType:media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
        profile:{audioBitrate:100000,audioChannels:1,audioCodec:media.CodecMimeType.AUDIO_AAC,audioSampleRate:48000,fileFormat:media.ContainerFormatType.CFT_MPEG_4A}
      })

    await avRecord.start()
    this.avRecord = avRecord
    setInterval(async ()=>{
      this.voiceNumber = await avRecord.getAudioCapturerMaxAmplitude()
    },10)

  }
  //停止录音
  async stopRecord(){
    if (this.avRecord) {
      await this.avRecord.stop()
      await this.avRecord.release()
      //文件的写入buffer是录音机实现的
      await fileIo.close(this.fd)
    }

  }

  //播放录音
  avPlayer?:media.AVPlayer

  async playRecord(){
    const file = fileIo.openSync(this.filePath,fileIo.AccessModeType.READ)
    const avPlayer = await media.createAVPlayer()
    avPlayer.url = `fd://${file.fd}`
    // avPlayer.url = file.path
    promptAction.showToast({message:file.fd.toString()+this.filePath})
    avPlayer.on("stateChange", (result)=>{
      if (result=='initialized') {
        avPlayer.prepare()
      }else if(result=='prepared'){
        avPlayer.loop = true
        avPlayer.play()
        this.avPlayer = avPlayer
      }
    })

  }

  build() {
    Column() {
      VoiceProgress({voiceNumber:this.voiceNumber})

      AudioItemComp({name:'123',duration:23,size1:1})
      List(){
        // ForEach(audioDB.queryDB(),()=>{
        //
        // })

      }

      Button('打开动画').onClick((event: ClickEvent) => {
        this.getUIContext().getRouter().pushUrl({url:'pages/AnimateToExample'})
      })

      Button('开始录音').onClick((event: ClickEvent) => {
        this.startRecord()
      })
      Button('停止录音').onClick((event: ClickEvent) => {
        this.stopRecord()

      })
      Button('播放录音').onClick((event: ClickEvent) => {
        this.playRecord()

      })
      Button('数据库页面').onClick((event: ClickEvent) => {
        this.getUIContext().getRouter().pushUrl({
          url:'pages/RDBPage'
        })

      })
      Button().onClick((event: ClickEvent) => {

      })
      Button().onClick((event: ClickEvent) => {

      })

    }
    .height('100%')
    .width('100%')
    .padding({top:50})
  }
}