import axios,{InternalAxiosRequestConfig,AxiosResponse,AxiosError,AxiosInstance,AxiosRequestConfig} from '@ohos/axios'
import { promptAction, router } from '@kit.ArkUI'
import { QuestionType } from '../../views/Home/HomeCategory'
import { QuestionItem } from '../components/QuestionItem'
import { QuestionContent,User } from '../../models'
import { auth } from './Auth'


//Axios二次封装
//1.后台给的数据结构定死了
// success boolean 成功标识
// code number 1000正常，其他为失败 可选
// message string 消息 可选
// data object 响应结果
interface Res<T>{
  success:boolean
  code:number
  message:string
  data:T
}


export const baseURL = 'https://api-harmony-teach.itheima.net/'
export const timeout =10*1000

const instance = axios.create({
  baseURL,
  timeout
})

//拦截器
//请求发送到服务器之前的一次拦截 --设置请求配置信息
//收到服务器响应结果之前的一次拦截  --数据处理，异常处理


//config请求配置（请求头，地址，参数等）
//请求的
instance.interceptors.request.use(
  //成功后的操作
  (config:InternalAxiosRequestConfig)=>{

    //TODO 业务内容：携带登录信息
    // config.headers.Authorization
    const user = auth.getUser() as User
    if (user.token) {
      config.headers.Authorization=`Bearer ${user.token}`
    }


    return config
  },
  //失败后的操作
  (err:Error)=>{
    promptAction.showToast({
      message:'请求参数错误'
    })
    return Promise.reject(err)
  })
//响应的
instance.interceptors.response.use(
  //成功后的操作
  (res:AxiosResponse)=>{
    //数据加工处理
    //1 接口调通了
      //返回成功结果/返回失败结果
    //2 接口没调通
      //错误信息

    if (res.data.code ==10000) {
      return res.data.data
    }
    return Promise.reject(new Error(JSON.stringify(res.data)))
  },
  //失败后的操作
  (err:AxiosError)=>{

    if (err.response?.status == 401) {
      promptAction.showToast({message:'登陆失效，请重新登陆'})
      //1.重新登陆 --删除无效的token
      auth.setUser({} as User)
      //2.无感刷新 -refrenshToken获取新的token写入，重发请求err.config （还没写这个功能）
      router.pushUrl({url:'pages/LoginPage'},router.RouterMode.Single)
      return
    }
    promptAction.showToast({
      message:'响应错误：'+err.message
    })
    return Promise.reject(err)
  })
// ------------------------------------------------------------------
class Http{
  request<T,R=object>(config:AxiosRequestConfig<R>){
    return instance<null,T,R>(config)

  }
}



export const http=new Http()

// const res =http.request<string,QuestionContent>({
//   url:'',
//   data:{
//     id:1,
//     stem:'dr',
//     difficulty:1,
//     likeCount:2,
//     views:3,
//     readFlag:1
//   }
// })