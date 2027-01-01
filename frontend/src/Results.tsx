import {PhoneSession} from './phone'
import {useEffect,useRef,useState} from 'react'
import {consistency,type Session} from './typing'

const fmt=(n:number)=>n>0&&n<0.01?n.toPrecision(2):Number(n.toFixed(2))
const pct=(n:number|null)=>n===null?'N/A':fmt(n)+'%'
function Chart({session}:{session:Session}){
  const {samples,elapsed}=session
  const [index,select]=useState<number>()
  if(!samples.length)return <p>No measurable interval.</p>
  const peak=samples.reduce((m,p)=>Math.max(m,p.wpm,p.speed),1)
  const top=Math.ceil(peak/4/5)*20
  const errors=samples.reduce((m,p)=>Math.max(m,p.errors),1)
  const divisions=elapsed>=2&&elapsed<=16&&Number.isInteger(elapsed)?elapsed:6
  const x=(t:number)=>1000*t/elapsed
  const y=(v:number)=>200-200*v/top
  const point=index===undefined?undefined:samples[index]
  return <section className="chart">
    <div className="plot" onPointerLeave={()=>select(undefined)}
      onPointerMove={e=>{
        const rect=e.currentTarget.getBoundingClientRect()
        select(Math.min(samples.length-1,Math.max(0,Math.ceil((e.clientX-rect.left)*elapsed/rect.width)-1)))
      }}>
      <span className="vertical">Words per minute</span><span className="vertical right">Errors</span>
      {[0,1,2,3,4].map(i=><div className="gridline" key={i} style={{bottom:i*25+'%'}}>
        <span>{i*top/4}</span></div>)}
      {Array.from({length:Math.min(4,errors)+1},(_,i)=>Math.round(i*errors/Math.min(4,errors))).map(n=>
        <span key={n} className="errorTick" style={{bottom:100*n/errors+'%'}}>{n}</span>)}
      {Array.from({length:divisions+1},(_,i)=><div className={i===0?"timeTick origin":"timeTick"} key={i} style={{left:i*100/divisions+'%'}}>
        <span>{fmt(elapsed*i/divisions)}</span></div>)}
      <svg aria-label="Session speed and errors by second" role="img" viewBox="0 0 1000 200" preserveAspectRatio="none">
        {point&&<path d={'M'+x(point.end)+' 0v200'} stroke="var(--muted)" strokeDasharray="3 4"/>}
        {(['speed','wpm'] as const).map(key=><polyline key={key} fill="none" stroke={key==='speed'?'#81878a':'var(--gold)'}
          points={samples.map(p=>x(p.end)+','+y(p[key])).join(' ')}/>)}
      </svg>
      {samples.map(p=><span key={p.end} className="sample" style={{left:x(p.end)/10+'%'}}>
        {(samples.length<=60||p===point||samples.at(-1)===p)&&<>
          <i style={{bottom:p.speed/top*100+'%'}}/><i style={{bottom:p.wpm/top*100+'%'}}/></>}
        {p.errors>0&&<b style={{bottom:p.errors/errors*100+'%'}}>&times;</b>}
      </span>)}
      {point&&<output style={{left:Math.min(85,Math.max(15,x(point.end)/10))+'%'}}>
        {fmt(point.end)}s / {fmt(point.wpm)} WPM<br/>{fmt(point.speed)} interval raw<br/>
        {point.errors} errors / {pct(point.intervalAccuracy)} accuracy</output>}
    </div>
    <div className="legend"><b>WPM</b><span>Interval raw WPM</span><span>&times; Errors</span></div>
  </section>
}

const icons={
  'Next session':'M9 5l7 7-7 7',
  Retry:'M20 10a8 8 0 0 0-14-4L3 9m0-5v5h5m-4 5a8 8 0 0 0 14 4l3-3m0 5v-5h-5',
  'Error review':'M12 3L2 21h20L12 3zm0 6v5m0 3v.1',
  'Interval data':'M4 5h10M4 10h16M4 15h8M4 20h14',
  'Back to practice':'M12 5L3 12l9 7zM21 5l-9 7 9 7z',
  'Copy summary':'M9 9h12v12H9zM15 5V3H3v12h2'
}
function Action({name,run}:{name:keyof typeof icons,run:()=>void}){
  return <button title={name} aria-label={name} onClick={run}>
    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinejoin="round" strokeLinecap="round"><path d={icons[name]}/></svg>
  </button>
}

export function Results({session:s,restart,next,user,save}:{session:Session,restart:()=>void,next?:()=>void,user:string,save:()=>Promise<unknown>}){
  const [status,setStatus]=useState(user?'Saving…':'Guest · sign in before a test to save history')
  const [copy,setCopy]=useState('Copy summary')
  const heading=useRef<HTMLHeadingElement>(null)
  const sent=useRef(false)
  function submit(){
    setStatus('Saving…')
    save().then(()=>setStatus('Saved to history')).catch(()=>setStatus('Save failed'))
  }
  useEffect(()=>{heading.current?.focus();if(user&&!sent.current){sent.current=true;submit()}},[])
  useEffect(()=>{
    function retry(event:KeyboardEvent){
      if(event.key!=='Enter'||!(event.ctrlKey||event.metaKey)||event.isComposing||document.querySelector('dialog[open]'))return
      event.preventDefault()
      if(!event.repeat)restart()
    }
    window.addEventListener('keydown',retry)
    return ()=>window.removeEventListener('keydown',retry)
  },[restart])
  const {seconds,lines}=s.settings
  const source=s.sources[0]
  const title=[source.title,source.language,source.contentType,s instanceof PhoneSession?'Phone Mode':s.ide?'IDE':'Strict',seconds?'Timed · '+seconds+'s':'Code · '+(lines?lines+' lines':'Full')].join(' / ')
  const {wpm,rawWpm,accuracy}=s.stats
  const steady=consistency(s.samples)
  const stats={'WPM':fmt(wpm),Accuracy:pct(accuracy),'Raw WPM':fmt(rawWpm),Consistency:pct(steady),
    Elapsed:fmt(s.elapsed)+'s','Lines completed':s.lines}
  const counts={Correct:s.correct,Incorrect:s instanceof PhoneSession?s.issues.incorrect:0,Extra:s instanceof PhoneSession?s.issues.extra:0,Missed:s instanceof PhoneSession?s.issues.missed:0,'Correct keys':s.correct,'Incorrect keys':s.errors.length,
    Assisted:s.assisted,Corrected:s.corrected,Deletes:s.deletes}
  const common=new Map<string,number>()
  for(const e of s.errors)common.set(e.expected,(common.get(e.expected)??0)+1)
  const display=(c:string)=>c===' '?'Space':c==='\n'?'Enter':c
  const list=(values:Record<string,string|number>)=><dl>{Object.entries(values).map(([k,v])=><div key={k}><dt>{k}</dt><dd>{v}</dd></div>)}</dl>
  async function share(){
    try{
      await navigator.clipboard.writeText(['CodeType',title,...Object.entries(stats).map(([k,v])=>k+' '+v)].join(' · '))
      setCopy('Copied')
    }catch{setCopy('Copy failed · retry')}
  }
  const samples=s.samples
  function reveal(id:string){
    const panel=document.getElementById(id) as HTMLDetailsElement
    panel.open=!panel.open
    if(panel.open)panel.querySelector('summary')?.focus()
  }
  return <div className="report">
    <section><h2 tabIndex={-1} ref={heading}>Session results</h2>
      <div className="overview">
        <dl className="scores">
          <div><dt>wpm</dt><dd title={String(fmt(wpm))}>{Math.round(wpm)}</dd></div>
          <div><dt>acc</dt><dd title={pct(accuracy)}>{Math.round(accuracy)}%</dd></div>
        </dl>
        <Chart session={s}/>
      </div>
      <dl className="summaryStats">
        <div><dt>test type</dt><dd>{seconds?'time '+seconds:'code '+(lines||'full')}<br/>{source.language}{s instanceof PhoneSession&&' / Phone Mode'}</dd></div>
        <div><dt>raw</dt><dd title={String(fmt(rawWpm))}>{Math.round(rawWpm)}</dd></div>
        <div><dt>characters</dt><dd>{[counts.Correct,counts.Incorrect,counts.Extra,counts.Missed].join('/')}</dd>
          <small>correct / incorrect / extra / missed</small></div>
        <div><dt>consistency</dt><dd>{steady===null?'N/A':Math.round(steady)+'%'}</dd></div>
        <div><dt>time</dt><dd>{stats.Elapsed}</dd><small className="lineCount">{s.lines} lines</small></div>
      </dl>
      <div className="save"><span role="status">{status}</span>{status==='Save failed'&&<button onClick={submit}>Retry save</button>}</div>
      <div className="actions">
        {next&&<Action name="Next session" run={next}/>}
        <Action name="Retry" run={restart}/>
        <Action name="Error review" run={()=>reveal('review')}/>
        <Action name="Interval data" run={()=>reveal('intervals')}/>
        <Action name="Back to practice" run={()=>{restart();requestAnimationFrame(()=>document.querySelector<HTMLButtonElement>('.modes button')?.focus())}}/>
        <Action name="Copy summary" run={share}/>
      </div>
      <div className="caption" role="status">{copy==='Copy summary'?title:copy}</div>
      <details id="review"><summary>Error review / {s.corrected} corrected / {s.errors.length-s.corrected} unresolved</summary>
        {list(counts)}
        {!(s instanceof PhoneSession)&&<small>Wrong keys are rejected immediately. Only matched manual characters remain in the editor.</small>}
        {common.size>0&&<p>Most missed: {[...common].sort((a,b)=>b[1]-a[1]).slice(0,5).map(([c,n])=>display(c)+' × '+n).join(', ')}</p>}
        {s.errors.map((e,i)=><p key={i}>#{e.round} · {e.line}:{e.column} · expected {display(e.expected)}, typed {display(e.typed)} · {i<s.corrected?'corrected':'unresolved'}</p>)}
      </details>
      <details id="intervals"><summary>Interval data</summary><table><thead><tr><th>Sec</th><th>WPM</th><th>Raw/interval</th><th>Errors</th><th>Acc.</th></tr></thead>
        <tbody>{samples.map(p=><tr key={p.end}><td>{fmt(p.end)}</td><td>{fmt(p.wpm)}</td><td>{fmt(p.speed)}</td><td>{p.errors}</td><td>{pct(p.intervalAccuracy)}</td></tr>)}</tbody></table></details>
    </section>
  </div>
}
