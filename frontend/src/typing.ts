const closers:Record<string,string>={'(':')','[':']','{':'}','"':'"',"'":"'"}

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

export function advance(code:string,start:number,key:string,ends:Map<number,number>,indent:boolean){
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
    if(key!==code[target])return {pos:start,automatic,text:key,wrong:true}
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
