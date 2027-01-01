import {useLayoutEffect,useRef} from 'react'

export type Language={slug:string,name:string,fileExtension:string}
const symbols:Record<string,string>={java:'JV',cpp:'C++',python:'PY',javascript:'JS',typescript:'TS',sql:'DB',c:'C'}
export function Badge({slug}:{slug:string}){
  return <b className="badge">{symbols[slug]||slug}</b>
}
const paths={
  folder:'M2 6V4h7l3 3h10v13H2Z',
  focus:'M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6',
  phone:'M6 2h12v20H6Z M11 19h2',
  menu:'M3 4h18v16H3Z M9 4v16',
  next:'M2 6h3c6 0 7 12 13 12h4l-3-3m3 3-3 3M2 18h3q2 0 4-3m5-6q2-3 4-3h4l-3-3m3 3-3 3',
  restart:'M3 4v6h6M3 10a9 9 0 1 1 1 7',
  user:'M16 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21a8 7 0 0 1 16 0'
}
export function Icon({name}:{name:keyof typeof paths}){
  return <svg aria-hidden width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.65" strokeLinejoin="round" strokeLinecap="round"><path d={paths[name]}/></svg>
}
export function Explorer({languages,current,pick}:{languages:Language[],current:string,pick:(slug:string)=>void}){
  return <aside><small>Explorer</small><div><Icon name="folder"/>practice</div>
    {languages.map(l=><button key={l.slug} aria-pressed={current===l.slug} onClick={()=>pick(l.slug)}><Badge slug={l.slug}/>{l.name}</button>)}
    <small>Frameworks</small>
    {['Spring Boot','React','Node.js'].map(name=><div key={name}><Icon name="folder"/>{name}<em>Coming soon</em></div>)}
  </aside>
}

const tokens=/"(?:\\.|[^"\\])*"|'[^']*'|\b(?:int|static|public|void|double|boolean|true|false|return|def|if|else|while|for|function|const|let|number|string|select|from|order|by|group|as|count|where|std|char|float)\b|\b\d+\b|\w+(?=\()/gi
export function CodeLines({code,position,wrong,ends,editing,errors}:{editing?:boolean,errors?:Set<number>,ends:Map<number,number>,code:string,position:number,wrong:boolean}){
  const cursor=useRef<HTMLElement>(null)
  useLayoutEffect(()=>{cursor.current?.scrollIntoView({block:'nearest',inline:'nearest'})},[position])
  let offset=0
  return <div className="lines">{code.split('\n').map((line,i)=>{
    const start=offset
    offset+=line.length+1
    const active=position>=start&&position<offset
    const colors:string[]=[]
    for(const match of line.matchAll(tokens)){
      const word=match[0], at=match.index!
      const color=/^["'\d]/.test(word)?'literal':line[at+word.length]==='('?'call':'keyword'
      for(let j=0;j<word.length;j++) colors[at+j]=color
    }
    return <div key={i} className={active?'active':''}><i aria-hidden>{i+1}</i>
      {(line+(!editing&&position===start+line.length&&position<code.length?'↵':'')).split('').map((ch,j)=>
        !editing&&start+j===position?<mark key={j} ref={cursor} className={wrong?'wrong':ends.has(position)?'paired':''}>{ch}</mark>:
          <span key={j} className={errors?.has(start+j)?'mistyped':!editing&&start+j<position?'typed':(ends.get(start+j)??Infinity)<position?'pending':colors[j]}>{ch}</span>)}
    </div>
  })}</div>
}
