import {defineConfig,loadEnv} from 'vite'

export default defineConfig(({mode})=>{
  const port=loadEnv(mode,process.cwd(),'CODETYPE_').CODETYPE_API_PORT||'8080'
  return {server:{host:'127.0.0.1',proxy:{'/api':'http://127.0.0.1:'+Number(port)}}}
})
