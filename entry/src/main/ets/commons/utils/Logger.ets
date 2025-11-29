import { hilog } from '@kit.PerformanceAnalysisKit'

class Logger{
  private domain:number
  private prefix:string
  private format:string = '%{public}s , %{public}s'

  constructor( prefix: string='MyTag',domain: number=0x0000) {
    this.domain = domain
    this.prefix = prefix
  }

  debug(...args:string[]){
    hilog.debug(this.domain,this.prefix,this.format,args)
  }

  info(...args:string[]){
    hilog.info(this.domain,this.prefix,this.format,args)
  }

  warn(...args:string[]){
    hilog.warn(this.domain,this.prefix,this.format,args)
  }

  error(...args:string[]){
    hilog.error(this.domain,this.prefix,this.format,args)
  }

}

export const logger = new Logger()