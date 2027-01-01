import {matches,sqlCaseMask} from './sql.ts'
﻿const closers:Record<string,string>={'(':')','[':']','{':'}','"':'"',"'":"'"}

// Match the reference once. Ignore brackets inside quoted strings.
export function pairedEnds(code:string){
  const stack:number[]=[]
  const ends=new Map<number,number>()
  let quote='', opening=-1
  for(let i=0;i<code.length;i++){
    const c=code[i]
    if(quote){
      if(c==='\\')i++
      else if(c===quote){ends.set(i,opening);quote=''}
    }else if(c==='"'||c==="'"){quote=c;opening=i}
    else if(closers[c])stack.push(i)
    else if(stack.length&&c===closers[code[stack.at(-1)!]])ends.set(i,stack.pop()!)
  }
  return ends
}

export function advance(code:string,start:number,key:string,ends:Map<number,number>,indent:boolean,mask?:Uint8Array){
  let pos=start
  const automatic:number[]=[]
  function skip(){automatic.push(pos++)}
  function spaces(){
    while(code[pos]===' ')skip()
  }
  if(key==='\t'){
    if(ends.has(pos))skip()
    else if(!code.slice(code.lastIndexOf('\n',pos-1)+1,pos).trim())spaces()
    if(pos===start)return
  }else{
    // A closing key steps over the inserted character. The next expected
    // key can also advance past a run of pending nested closers.
    let target=pos
    while(ends.has(target)&&key!==code[target])target++
    if(!matches(code,target,key,mask))return {pos:start,automatic,text:key,wrong:true}
    while(pos<target)skip()
    if(ends.has(pos))skip()
    else pos++
    if(key==='\n'&&indent)spaces()
  }
  // At the end there is no following keystroke to advance over paired closers.
  let tail=pos
  while(ends.has(tail))tail++
  if(tail===code.length){
    while(pos<tail)skip()
  }
  return {pos,automatic,text:code.slice(start,pos),wrong:false}
}

export type Source={active?:boolean,id:string,language:string,title:string,longFunction:boolean,contentType:string,code:string}
export type Settings={seconds:number,lines:number}
export function lineCount(code:string){return code.replace(/\n$/,'').split('\n').length}
export function rates(attempts:number,correct:number,credit:number,time:number){
  return {wpm:time>0?credit*12/time:0,rawWpm:time>0?attempts*12/time:0,
    accuracy:attempts?100*correct/attempts:0}
}
type Sample=ReturnType<typeof rates>&{end:number,duration:number,delta:number,hits:number,errors:number,
  attempts:number,credit:number,lines:number,speed:number,intervalAccuracy:number|null}
export function consistency(samples:Sample[]){
  const time=samples.at(-1)?.end??0
  const mean=samples.reduce((n,s)=>n+s.delta*12,0)/time
  if(samples.length<2||!mean)return null
  const variance=samples.reduce((n,s)=>n+s.duration*(s.speed-mean)**2,0)/time
  return Math.max(0,100*(1-Math.sqrt(variance)/mean))
}

export class Session {
  id=crypto.randomUUID()
  sources:Source[]
  settings:Settings
  ide:boolean
  mask?:Uint8Array
  ends=new Map<number,number>()
  completed:string[]=[]
  samples:Sample[]=[]
  errors:{round:number,line:number,column:number,expected:string,typed:string}[]=[]
  started?:number
  done=false
  wrong=false
  elapsed=0
  position=0
  attempts=0
  correct=0
  assisted=0
  lines=0
  corrected=0
  deletes=0
  constructor(sources:Source[],settings:Settings,ide:boolean){
    this.settings=settings
    this.ide=ide
    this.sources=sources.map(s=>({...s,code:settings.lines?s.code.split('\n').slice(0,settings.lines).join('\n'):s.code}))
    this.prepare()
  }
  get item(){return this.sources[this.completed.length%this.sources.length]}
  prepare(){
    this.mask=this.item.language==='sql'?sqlCaseMask(this.item.code):undefined
    if(this.ide)this.ends=pairedEnds(this.item.code)
  }
  get stats(){return rates(this.attempts,this.correct,this.correct,this.elapsed)}
  sample(end:number){
    const last=this.samples.at(-1)
    const duration=end-(last?.end??0)
    if(duration<=0)return
    const {attempts,correct:credit,lines}=this
    const delta=attempts-(last?.attempts??0), hits=credit-(last?.credit??0)
    this.samples.push({end,duration,attempts,credit,lines,delta,hits,errors:delta-hits,
      speed:delta*12/duration,intervalAccuracy:delta?100*hits/delta:null,...rates(attempts,credit,credit,end)})
  }
  tick(now:number){
    if(this.done||this.started===undefined)return
    const limit=this.settings.seconds||Infinity
    this.elapsed=Math.min(limit,Math.max(this.elapsed,(now-this.started)/1000))
    // Right-closed buckets include an edit exactly at a completion boundary.
    while(this.samples.length+1<this.elapsed)this.sample(this.samples.length+1)
    if(this.elapsed>=limit)this.finish()
  }
  finish(){
    if(this.done)return
    this.done=true
    this.sample(this.elapsed)
  }
  erase(now:number){
    this.tick(now)
    if(!this.done&&this.started!==undefined){this.deletes++;this.wrong=false}
  }
  input(value:string,now:number,indent=true){
    this.tick(now)
    let handled=false
    for(const char of value.replace(/\r\n?/g,'\n')){
      if(this.done)break
      const {code,id}=this.item
      const step=advance(code,this.position,char,this.ends,this.ide&&indent,this.mask)
      if(!step)continue
      handled=true
      this.started??=now
      const manual=step.wrong||step.automatic.length<step.pos-this.position
      if(manual)this.attempts++
      this.wrong=step.wrong
      if(step.wrong){
        const rows=code.slice(0,this.position).split('\n')
        this.errors.push({round:this.completed.length+1,line:rows.length,column:rows.at(-1)!.length+1,
          expected:code[this.position],typed:char})
        continue
      }
      if(manual)this.correct++
      this.corrected=this.errors.length
      this.assisted+=step.automatic.length
      this.lines+=step.text.split('\n').length-1
      this.position=step.pos
      if(step.pos===code.length){
        if(!code.endsWith('\n'))this.lines++
        this.completed.push(id)
        if(!this.settings.seconds)this.finish()
        else {this.position=0;this.prepare()}
      }
    }
    return handled
  }
  payload(phone:boolean){
    const {id,settings,ide,elapsed,attempts,correct,assisted,lines,corrected,deletes,completed,samples}=this
    return {id,contentId:this.sources[0].id,mode:phone?'PHONE':'NORMAL',...settings,ide,elapsed,attempts,
      correct,assisted,linesCompleted:lines,corrected,deletes,completed,
      intervals:samples.map(({end,delta,hits,lines})=>({end,delta,hits,lines}))}
  }
}
