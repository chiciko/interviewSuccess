import axios, { AxiosRequestConfig, AxiosResponse } from '@ohos/axios'
import { JSON } from '@kit.ArkTS'
import { promptAction } from '@kit.ArkUI'

class TestArkTs2{
  request<T,R=null>(config:AxiosRequestConfig<R>){
    return instance<null,T,R>(config)
  }
}

export const testArkTs2 = new TestArkTs2()

const baseURL='https://api-harmony-teach.itheima.net/'
const timeout = 10000

const instance = axios.create({
  baseURL,
  timeout
})

instance.interceptors.response.use(
  (res:AxiosResponse)=>{
    if (res.data.code ==10000) {
      return res.data.data
    }
    return Promise.reject(new Error(JSON.stringify(res.data)))
  },
  (err:Error)=>{
    promptAction.showDialog({
      message:'响应错误'+err.message
    })
    return Promise.reject(err)
  }
)