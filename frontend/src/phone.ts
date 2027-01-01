import {matches} from './sql.ts'
import {Session,lineCount} from './typing.ts'

const pairs:Record<string,string>={'(':')','[':']','{':'}','"':'"',"'":"'"}

// Resynchronize after a dropped or extra key instead of marking the whole suffix wrong.
export function compare(text:string,code:string,mask?:Uint8Array){
  let j=0,extra=0,missed=0,incorrect=0
  const bad=new Set<number>()
  for(let i=0;i<text.length;i++){
    if(matches(code,j,text[i],mask)){j++;continue}
    if(matches(code,j+1,text[i],mask) && (i+1===text.length||matches(code,j+2,text[i+1],mask))){
      missed++;j+=2;continue
    }
    bad.add(i)
    if(j>=code.length||matches(code,j,text[i+1],mask))extra++
    else {incorrect++;j++}
  }
  return {extra,missed,incorrect,bad}
}

export class PhoneSession extends Session {
  text=''
  caret=0
  generated=new Set<number>()
  finishedChars=0
  finishedLines=0
  issues=compare('','')
  override payload(phone:boolean){
    return {...super.payload(phone),progress:this.finishedChars+this.position}
  }
  edit(start:number,end:number,key:string,now:number,indent=true){
    this.tick(now)
    if(this.done)return
    const {code,id}=this.item
    const remove=key==='Backspace'||key==='Delete'
    if(remove&&start===end){
      if(key==='Backspace')start=Math.max(0,start-1)
      else end=Math.min(this.text.length,end+1)
      if(start===end)return
    }
    const skip=start===end&&this.generated.has(start)&&(key==='\t'||this.text[start]===key)
    const before=this.text.slice(0,start)
    const after=this.text.slice(end)
    let insert=remove?'':key,tail=''
    if(skip){
      this.generated.delete(start)
      this.caret=start+1
      return
    }
    if(key==='\t'){
      if(!/^ *$/.test(before.split('\n').at(-1)!))return
      insert=code.slice(start).match(/^ +/)?.[0]??''
      if(!insert)return
    }
    this.started??=now
    if(end>start)this.deletes+=end-start
    if(!remove&&key!=='\t'){
      this.attempts++
      const assessment=compare(before+key,code,this.mask)
      if(assessment.bad.has(start)){
        const rows=before.split('\n')
        this.errors.push({round:this.completed.length+1,line:rows.length,column:rows.at(-1)!.length+1,
          expected:code[start]??'∅',typed:key})
      }else this.correct++
      if(key==='\n'&&indent){
        const targetLine=code.split('\n')[before.split('\n').length]
        insert+=targetLine?.match(/^ +/)?.[0]??''
      }
      // Closing an existing pair is handled by skip before inserting new text.
      tail=pairs[key]??''
    }
    const shift=insert.length+tail.length-(end-start)
    this.generated=new Set([...this.generated].filter(i=>i<start||i>=end).map(i=>i<start?i:i+shift))
    this.caret=start+insert.length
    if(tail)this.generated.add(this.caret)
    this.assisted+=tail.length+insert.length-Number(!remove&&key!=='\t')
    this.text=before+insert+tail+after
    this.position=0
    while(this.position<code.length&&matches(code,this.position,this.text[this.position],this.mask))this.position++
    // A line-limited target can end inside a block. Ignore only untouched auto-closers beyond it.
    if(this.position===code.length&&this.text.length>code.length){
      const surplus=this.text.length-code.length
      if(this.settings.lines&&surplus<=this.pendingTail()){
        this.assisted-=surplus
        this.text=this.text.slice(0,code.length)
        this.generated.clear()
      }else this.position--
    }
    this.lines=this.finishedLines+code.slice(0,this.position).split('\n').length-1
    // Pending closers are not transcription errors.
    this.issues=compare(this.text.slice(0,Math.max(this.position,this.text.length-this.pendingTail())),code,this.mask)
    const {incorrect,extra,missed}=this.issues
    this.wrong=!!(incorrect+extra+missed)
    this.corrected=Math.max(0,this.errors.length-incorrect-extra-missed)
    if(this.position===code.length){
      this.completed.push(id)
      this.lines=this.finishedLines+lineCount(code)
      this.corrected=this.errors.length
      if(!this.settings.seconds)this.finish()
      else {
        this.finishedChars+=code.length
        this.finishedLines=this.lines
        this.position=this.caret=0
        this.text=''
        this.generated.clear()
        this.prepare()
      }
    }
  }
  pendingTail(){
    let n=0
    while(this.generated.has(this.text.length-1-n))n++
    return n
  }
}
