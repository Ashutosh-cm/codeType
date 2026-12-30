import {useEffect,useRef,useState} from 'react'
import type {Source} from './typing'
import './dashboard.css'

type Result={scope:string|null,correct:number,wpm:number,accuracy:number,rawWpm:number,consistency:number|null,
  session:{id:string,contentId:string,mode:string,startedAt:string,durationMs:number,mistakes:number}}
export type Profile={joined?:string,started?:number,rank?:number,participants:number,results:Result[]}
type Filters={language:string,kind:string,mode:string,scope:string}
const empty:Filters={language:'',kind:'',mode:'',scope:''}
const scopes=['15s','30s','60s','120s','10 lines','25 lines','50 lines','Full']
const day=(date:Date)=>Date.UTC(date.getFullYear(),date.getMonth(),date.getDate())/86400000
const dateLabel=(d:number)=>new Date(d*86400000).toLocaleDateString(undefined,{timeZone:'UTC',month:'short',day:'numeric',year:'numeric'})
const duration=(ms:number)=>[ms/3600000,ms/60000%60,ms/1000%60].map(n=>String(Math.floor(n)).padStart(2,'0')).join(':')
const sumTime=(rows:Result[])=>rows.reduce((n,r)=>n+r.session.durationMs,0)
const round=Math.round
const testDay=(r:Result)=>day(new Date(r.session.startedAt))

function Activity({days,today}:{days:Map<number,number>,today:number}){
  const [weeks,setWeeks]=useState(53)
  const end=today+6-new Date().getDay()
  const start=end-weeks*7+1
  const counts=Array.from({length:weeks*7},(_,i)=>days.get(start+i)||0)
  const peak=Math.max(...counts,4)
  const grid=useRef<HTMLDivElement>(null)
  useEffect(()=>{
    const node=grid.current!
    const observer=new ResizeObserver(()=>{node.scrollLeft=node.scrollWidth})
    observer.observe(node)
    return ()=>observer.disconnect()
  },[weeks])
  return <section className="activity">
    <div className="dashRow">
      <select aria-label="Activity period" value={weeks} onChange={e=>setWeeks(+e.target.value)}>
        <option value={53}>Last 12 months</option><option value={26}>Last 26 weeks</option><option value={13}>Last 13 weeks</option>
      </select>
      <span>{counts.reduce((a,b)=>a+b,0)} tests</span>
      <div className="key">Less {[0,1,2,3,4].map(n=><i key={n} data-level={n}/>)} More</div>
    </div>
    <div className="calendarScroll" ref={grid}><div className="calendar" style={{gridTemplateColumns:'38px repeat('+weeks+',1fr)',minWidth:weeks*12+38}}>
      {['','Mon','','Wed','','Fri',''].map((d,i)=><span key={i}>{d}</span>)}
      {counts.map((n,i)=><i key={i} style={{visibility:start+i>today?'hidden':undefined}}
        data-level={Math.ceil(n*4/peak)} title={dateLabel(start+i)+' · '+n+' tests'}/>)}
    </div></div>
  </section>
}

function Charts({rows}:{rows:Result[]}){
  const [hidden,toggle]=useState<string[]>([])
  const [hover,point]=useState<number>()
  const max=rows.reduce((a,r)=>Math.max(a,r.wpm),10)
  const ceiling=Math.ceil(max/10)*10
  const x=(i:number)=>rows.length===1?500:10+980*i/(rows.length-1)
  const y=(v:number)=>190-180*v/ceiling
  const totals=[0]
  const bins=new Map<number,number>()
  const daily=new Map<number,{ms:number,total:number,count:number}>()
  let best=0
  const records:string[]=[]
  rows.forEach((r,i)=>{
    totals.push(totals[i]+r.wpm)
    best=Math.max(best,r.wpm)
    records.push((i?'H'+x(i)+'V':'M'+x(i)+' ')+y(best))
    const bin=Math.floor(r.wpm/10)*10
    bins.set(bin,(bins.get(bin)||0)+1)
    const d=testDay(r),v=daily.get(d)||{ms:0,total:0,count:0}
    daily.set(d,{ms:v.ms+r.session.durationMs,total:v.total+r.wpm,count:v.count+1})
  })
  const active=(s:string)=>!hidden.includes(s)
  const selected=hover===undefined?undefined:rows[hover]
  const buckets=Array.from(bins).sort((a,b)=>a[0]-b[0])
  const peak=Math.max(...bins.values())
  const dates=Array.from(daily)
  const longest=dates.reduce((n,[,d])=>Math.max(n,d.ms),1)
  const change=sumTime(rows)>0&&rows.length>1?(rows.at(-1)!.wpm-rows[0].wpm)*3600000/sumTime(rows):null
  return <>
    <section>
      <div className="dashRow"><h3>Performance</h3><span>{rows.length} tests</span>
        <small>{selected?dateLabel(testDay(selected))+' · '+round(selected.wpm)+' WPM · '+round(selected.accuracy)+'%':round(totals.at(-1)!/rows.length)+' WPM average'}</small>
      </div>
      <div className="axes"><span>{ceiling} WPM</span><span>100% accuracy</span></div>
      <svg className="trend" viewBox="0 0 1000 200" preserveAspectRatio="none" role="img" aria-label="Speed and accuracy by test, oldest first"
        onPointerLeave={()=>point(undefined)} onPointerMove={e=>{
          const rect=e.currentTarget.getBoundingClientRect()
          point(round(Math.min(1,Math.max(0,((e.clientX-rect.left)*1000/rect.width-10)/980))*(rows.length-1)))
        }}>
        {active('Speed')&&<path d={records.join(' ')} stroke="var(--gold)" strokeDasharray="4 5" opacity=".45"/>}
        {rows.map((r,i)=><g key={r.session.id}>
          {active('Speed')&&<circle cx={x(i)} cy={y(r.wpm)} r="3" fill="var(--gold)"/>}
          {active('Accuracy')&&<circle cx={x(i)} cy={190-r.accuracy*1.8} r="3" fill="var(--green)"/>}
        </g>)}
        {[10,100].map(n=>active('Avg of '+n)&&<polyline key={n} stroke={n===10?'var(--purple)':'var(--text)'}
          points={rows.map((_,i)=>x(i)+','+y((totals[i+1]-totals[Math.max(0,i+1-n)])/Math.min(i+1,n))).join(' ')}/>)}
        {selected&&<path d={'M'+x(hover!)+' 0v200'} stroke="var(--muted)"/>}
      </svg>
      <div className="axes"><span>{dateLabel(testDay(rows[0]))}</span><span>{dateLabel(testDay(rows.at(-1)!))}</span></div>
      <div className="dashRow series">
        <span>{change===null?'—':(change>0?'+':'')+change.toFixed(2)} WPM per hour typed</span>
        {['Speed','Accuracy','Avg of 10','Avg of 100'].map(s=><button key={s} aria-pressed={active(s)}
          onClick={()=>toggle(active(s)?[...hidden,s]:hidden.filter(k=>k!==s))}>{s}</button>)}
      </div>
    </section>
    <section><h3>Speed distribution · WPM</h3>
      <div className="bars">{buckets.map(([bin,n])=><div key={bin}><span>{n}</span>
        <div style={{height:100*n/peak+'px'}}/>{bin}–{bin+9}</div>)}</div>
    </section>
    <section><div className="dashRow"><h3>Daily practice</h3><span>Minutes typed</span><small>Average WPM</small></div>
      <svg className="trend daily" viewBox="0 0 1000 200" preserveAspectRatio="none" role="img" aria-label="Time and average speed per active day">
        {dates.map(([d,v],i)=><rect key={d} x={(i+.15)*1000/dates.length} width={700/dates.length} y={200-180*v.ms/longest} height={180*v.ms/longest} fill="var(--gold)">
          <title>{dateLabel(d)} · {(v.ms/60000).toFixed(2)} min · {round(v.total/v.count)} WPM</title></rect>)}
        <polyline stroke="var(--green)" points={dates.map(([,v],i)=>(i+.5)*1000/dates.length+','+y(v.total/v.count)).join(' ')}/>
        {dates.map(([d,v],i)=><circle key={d} cx={(i+.5)*1000/dates.length} cy={y(v.total/v.count)} r="4" fill="var(--green)"/>)}
      </svg>
      <div className="axes"><span>{dateLabel(dates[0][0])}</span><span>{(longest/60000).toFixed(2)} min peak</span><span>{dateLabel(dates.at(-1)![0])}</span></div>
    </section>
    <div className="words">Estimated words typed <b>{round(rows.reduce((n,r)=>n+r.correct,0)/5).toLocaleString()}</b></div>
  </>
}

export function Dashboard({profile,user,items,current,close}:{profile:Profile,user:string,items:Source[],current:Filters,close:()=>void}){
  const modal=useRef<HTMLDialogElement>(null)
  useEffect(()=>{modal.current?.showModal()},[])
  const {results,joined,rank,participants,started}=profile
  const characters=results.reduce((n,r)=>n+r.correct,0)
  const [filters,set]=useState(empty)
  const [period,range]=useState(0)
  const [advanced,expand]=useState(false)
  const [limit,more]=useState(10)
  const key='codetype.filters.'+user
  const [preset,save]=useState(()=>localStorage.getItem(key))
  const [notice,status]=useState('')
  const today=day(new Date())
  const days=new Map<number,number>()
  const catalog=new Map(items.map(i=>[i.id,i]))
  const best=new Map<string,Result>()
  for(const r of results){
    const d=testDay(r)
    days.set(d,(days.get(d)||0)+1)
    const k=r.scope||'Full'
    if((best.get(k)?.wpm??-1)<r.wpm)best.set(k,r)
  }
  let streak=0
  const latest=days.has(today)?today:today-1
  while(days.has(latest-streak))streak++
  const rows=results.filter(r=>{
    const item=catalog.get(r.session.contentId)
    return (!period||testDay(r)>today-period)&&(!filters.language||item?.language===filters.language)
      &&(!filters.kind||item?.contentType===filters.kind)&&(!filters.mode||r.session.mode===filters.mode)
      &&(!filters.scope||(r.scope||'Full')===filters.scope)
  })
  function apply(f:Filters,p=period){set(f);range(p);more(10);status('')}
  function select(field:keyof Filters,label:string,values:string[]){
    return <select aria-label={label} value={filters[field]} onChange={e=>apply({...filters,[field]:e.target.value})}>
      <option value="">All {label}</option>{values.map(v=><option key={v}>{v}</option>)}
    </select>
  }
  return <dialog className="dashboard panel" ref={modal} onCancel={close} aria-labelledby="dashboard-title">
    <div className="dashBody">
      <div className="dashRow dashTitle"><h2 id="dashboard-title">Dashboard</h2><button onClick={close}>Close</button></div>
      <section className="profile">
        <div className="identity"><div>{user[0].toUpperCase()}</div><div>
          <h3>{user}</h3>{joined&&<>Joined {dateLabel(day(new Date(joined)))}<br/></>}Current streak · {streak} {streak===1?'day':'days'}
          {joined&&<div title="One level per 1,000 correct manual characters">
            Level {1+Math.floor(characters/1000)} · {characters%1000}/1,000
            <progress aria-label="Characters toward next level" max={1000} value={characters%1000}/>
          </div>}
        </div></div>
        <div>Tests started<b>{started??'—'}</b></div><div>Tests completed<b>{results.length}</b></div>
        <div>Time typing<b>{duration(sumTime(results))}</b></div>
      </section>
      {joined?<section className="ranking">All-time leaderboard · 15s
        {rank?<><b>#{rank} of {participants}</b><span>Top {Math.ceil(100*rank/participants)}%</span></>:
          <span>Complete a 15s test to earn a rank</span>}
      </section>:<div>Showing up to 100 recent tests from the older server. Lifetime stats require the updated backend.</div>}
      <div className="dashRow"><h3>Personal bests</h3><small>WPM / accuracy</small></div>
      <div className="bests">{[0,4].map(start=><section key={start}>{scopes.slice(start,start+4).map(k=>{
        const r=best.get(k)
        return <div key={k}>{k}<b>{r?round(r.wpm):'—'}</b>{r?round(r.accuracy)+'%':'—'}</div>
      })}</section>)}</div>
      <Activity days={days} today={today}/>
      <div className="dashRow"><h3>Filters</h3><small>{Object.values(filters).filter(Boolean).join(' · ')||'All settings'}</small></div>
      <div className="choices">
        <button onClick={()=>apply(empty,0)}>All</button>
        <button onClick={()=>apply(current)}>Current settings</button>
        <button aria-expanded={advanced} onClick={()=>expand(!advanced)}>Advanced</button>
        <button onClick={()=>{
          const value=JSON.stringify({filters,period})
          try{localStorage.setItem(key,value);save(value);status('Preset saved on this device')}
          catch{status('Unable to save preset')}
        }}>Save as preset</button>
        {preset&&<button onClick={()=>{const v=JSON.parse(preset);apply(v.filters,v.period)}}>Load preset</button>}
      </div>
      {notice&&<span role="status">{notice}</span>}
      {advanced&&<div className="choices">
        {select('language','languages',[...new Set(items.map(i=>i.language))])}
        {select('kind','exercises',['SNIPPET','FUNCTION'])}
        {select('mode','layouts',['NORMAL','PHONE'])}
        {select('scope','targets',scopes)}
      </div>}
      <div className="choices">{[1,7,30,90,0].map((n,i)=><button key={n} aria-pressed={period===n} onClick={()=>apply(filters,n)}>
        {['Today','Last week','Last 30 days','Last 90 days','All time'][i]}</button>)}</div>
      {rows.length?<><Charts rows={[...rows].reverse()}/>
        <section><h3>Test history</h3><div className="historyScroll"><table>
          <thead><tr>{['Date','Exercise','Target','WPM','Raw','Accuracy','Consistency','Time'].map(l=><th key={l}>{l}</th>)}</tr></thead>
          <tbody>{rows.slice(0,limit).map(r=><tr key={r.session.id}>
            <td>{new Date(r.session.startedAt).toLocaleString()}</td>
            <td>{catalog.get(r.session.contentId)?.title} {r.session.mode==='PHONE'?'· Phone':''}</td>
            <td>{r.scope||'Full'}</td><td>{round(r.wpm)}</td><td>{round(r.rawWpm)}</td>
            <td>{round(r.accuracy)}%</td><td>{r.consistency==null?'—':round(r.consistency)+'%'}</td>
            <td>{duration(r.session.durationMs)}</td>
          </tr>)}</tbody>
        </table></div>
        {rows.length>limit&&<button onClick={()=>more(limit+20)}>Show more</button>}</section>
      </>:<section className="words">{results.length?'No tests match these filters.':'Complete your first test to see performance charts and history.'}
        <button onClick={()=>results.length?apply(empty,0):close()}>{results.length?'Clear filters':'Start practicing'}</button></section>}
    </div>
  </dialog>
}
