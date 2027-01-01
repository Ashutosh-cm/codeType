import {PhoneSession} from './phone'
import {Reference,Transcription} from './PhoneWorkspace'
﻿import {Session,lineCount,type Settings,type Source as Content} from "./typing"
import {useReducer,useEffect,useRef,useState} from 'react'
import {createRoot} from 'react-dom/client'
import '@fontsource-variable/jetbrains-mono'
import {Badge,CodeLines,Explorer,Icon,type Language} from './Workspace'
import './style.css'
import './phone.css'

import {Results} from './Results'
import {Dashboard,type Profile} from "./Dashboard"
let access = ''
async function api(path:string, body?:object, guest?:string, retry=true,token=access):Promise<any> {
  const headers:Record<string,string>={'X-CodeType':'1','Content-Type':'application/json'}
  if(token) headers.Authorization='Bearer '+token
  if(guest) headers['X-Guest-Token']=guest
  const response=await fetch('/api/v1/'+path,{method:body?'POST':'GET',headers,body:JSON.stringify(body)})
  if(response.status===404&&path==='users/me/dashboard'){
    return {results:await api('users/me/assessments'),participants:0}
  }
  if(response.status===401&&access&&retry&&!path.startsWith('auth/')){
    const refreshed=await api('auth/refresh',{})
    access=refreshed.accessToken
    return api(path,body,guest,false)
  }
  if(!response.ok) throw Error(response.status===401?'Please sign in again.':response.status===409?'Already registered or session closed.':'Request failed. Check your input and try again.')
  const text=await response.text()
  return text?JSON.parse(text):null
}

function Practice({round,sources,phone,restart,lang,busy,ide,settings,configure,next,user}:{
  round:React.MutableRefObject<number>,ide:boolean,lang:Language,busy:React.MutableRefObject<boolean>,sources:Content[],phone:boolean,
  restart:()=>void,settings:Settings,configure:(s:Settings)=>void,next?:()=>void,user:string
}) {
  const [session]=useState(()=>phone?new PhoneSession(sources,settings,true):new Session(sources,settings,ide))
  const [,render]=useReducer(n=>n+1,0)
  const editor=useRef<HTMLTextAreaElement>(null)
  const composing=useRef(false)
  const {item,position,wrong,ends,done,elapsed,started,stats}=session
  const running=started!==undefined&&!done
  const total=lineCount(sources[0].code)
  const timed=!!settings.seconds
  function update(){
    round.current=timed?session.completed.length:0
    busy.current=session.started!==undefined&&!session.done
    render()
  }
  useEffect(()=>{round.current=0;if(!document.querySelector('dialog[open]'))editor.current?.focus()},[])
  useEffect(()=>{
    if(!running)return
    const tick=()=>{session.tick(performance.now());update()}
    const timer=setInterval(tick,100)
    document.addEventListener('visibilitychange',tick)
    return ()=>{clearInterval(timer);document.removeEventListener('visibilitychange',tick)}
  },[running])
  function recordStart(first:boolean){
    if(user&&first&&session.started!==undefined)api("users/me/starts/"+session.id,{}).catch(()=>console.warn("Practice start could not be recorded"))
  }
  function input(value:string,indent=true){
    const first=session.started===undefined
    const handled=session.input(value,performance.now(),indent)
    update()
    recordStart(first)
    return handled
  }
  function key(e:React.KeyboardEvent){
    if(e.nativeEvent.isComposing)return
    if(e.key==='Escape')editor.current?.blur()
    if((e.ctrlKey||e.metaKey)&&e.key==='Enter'){
      e.preventDefault()
      if(!e.repeat)restart()
    }else if(e.key==='Backspace'||e.key==='Delete'){
      e.preventDefault();session.erase(performance.now());update()
    }else if(e.key==='Enter'){
      e.preventDefault();input('\n',!e.shiftKey)
    }else if(ide&&e.key==='Tab'&&!e.shiftKey&&input('\t'))e.preventDefault()
  }
  if(done)return <Results session={session} restart={restart} next={next} user={user}
    save={()=>api('users/me/assessments',session.payload(phone))}/>
  const clock=timed?Math.ceil(settings.seconds-elapsed):Math.floor(elapsed)
  const prefix=session instanceof PhoneSession?session.text.slice(0,session.caret):item.code.slice(0,position)
  const lines=prefix.split('\n')
  const percent=Math.floor(position*100/item.code.length)
  const title=item.title.replace(lang.name,'').trim()||item.title
  return <>
    <section className="metrics">
      <span><b>{Math.round(stats.wpm)}</b> WPM</span>
      <span><b>{session.attempts?Math.round(stats.accuracy)+'%':'—'}</b> accuracy</span>
      <span><b>{session.errors.length}</b> errors</span>
      <span><b>{Math.floor(clock/60)}:{String(clock%60).padStart(2,'0')}</b> {timed?'left':'elapsed'}</span>
    </section>
    <div className="modes">
      <button aria-pressed={timed} onClick={()=>!timed&&configure({seconds:30,lines:0})}>Timed</button>
      <button aria-pressed={!timed} onClick={()=>timed&&configure({seconds:0,lines:0})}>Code</button>
      {(timed?[15,30,60,120]:[10,25,50,0]).filter(n=>!phone||timed||n<=total).map(n=><button key={n}
        disabled={!timed&&n>total} aria-pressed={n===(timed?settings.seconds:settings.lines)}
        onClick={()=>configure(timed?{seconds:n,lines:0}:{seconds:0,lines:n})}>{timed?n+'s':n||'Full'}</button>)}
      <small>{timed?(sources.length===1?'Single exercise · repeats':'Cycles through '+sources.length+' exercises'):(settings.lines||total)+' lines · '+total+' available'}</small>
    </div>

    {session instanceof PhoneSession&&<div className="device"><small>Reference</small><Reference key={session.completed.length} code={item.code} file={title+"."+lang.fileExtension}/></div>}
    <div className="tabs"><div><Badge slug={lang.slug}/>{title}.{lang.fileExtension}</div>{percent}% complete</div>
    <div className="progress"><div style={{width:percent+'%'}}/></div>
    <div className="editor" onClick={()=>editor.current?.focus()}>
      <div className="crumb">practice › {lang.slug} › {item.title}</div>
      {session instanceof PhoneSession?<Transcription session={session} restart={restart} update={()=>{recordStart(started===undefined);update()}}/>:<>
      <div className="scroll"><CodeLines code={item.code} position={position} wrong={wrong} ends={ends}/></div>
      <textarea aria-label="Typing practice" ref={editor} autoComplete="off" autoCapitalize="off" spellCheck={false}
        onKeyDown={key} onPaste={e=>e.preventDefault()} autoCorrect="off" onDrop={e=>e.preventDefault()}
        onCompositionStart={()=>composing.current=true}
        onCompositionEnd={e=>{
          input(e.data)
          const field=e.currentTarget
          queueMicrotask(()=>{composing.current=false;field.value=''})
        }}
        onChange={e=>{
          if(composing.current||(e.nativeEvent as InputEvent).isComposing)return
          const field=e.currentTarget
          if(!['insertFromPaste','insertFromDrop','insertFromComposition'].includes((e.nativeEvent as InputEvent).inputType))input(field.value)
          field.value=''
        }}/></>}
    </div>
    <footer><span role="status">{phone?(wrong?'Check your transcription':'Enter auto-indents | Shift+Enter for manual indent | Tab skips a pair'):wrong?'Retry the highlighted character.':ide?'Enter auto-indents · Shift+Enter for manual indent · Tab skips a pair':'Type the highlighted code. Enter for a new line.'}</span>
      <button aria-keyshortcuts="Control+Enter Meta+Enter" onClick={restart}><Icon name="restart"/>restart <kbd>Ctrl+Enter</kbd></button></footer>
    <div className="status"><span>{running?'Typing':'Ready to type'}</span>
      Ln {lines.length}, Col {lines.at(-1)!.length+1}<em>Spaces: {item.code.match(/\n( +)/)?.[1].length||4}　 UTF-8</em>{lang.name}</div>
  </>
}

function PasswordField({register}:{register:boolean}){
  const [visible,setVisible]=useState(false)
  const action=visible?'Hide password':'Show password'
  return <div className="password">
    <label htmlFor="password">Password</label>
    <input id="password" required type={visible?'text':'password'} name="password" minLength={8}
      autoComplete={register?'new-password':'current-password'} placeholder={register?'At least 8 characters':'Enter your password'}
      spellCheck={false} autoCapitalize="none" autoCorrect="off"/>
    <button type="button" aria-label={action} title={action} onClick={()=>setVisible(!visible)}>
      <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round">
        <path d="M2 12Q12 -3 22 12Q12 27 2 12Z"/>
        <circle cx="12" cy="12" r="3"/>
        {visible&&<path d="M3 3L21 21"/>}
      </svg>
    </button>
  </div>
}

function App(){
  const [items,load]=useState<Content[]>([])
  const [languages,setLanguages]=useState<Language[]>([])
  const [selected,select]=useState('')
  const [ide,setIde]=useState(true)
  const [focus,setFocus]=useState(false)
  const [expanded,expand]=useState(false)
  const round=useRef(0)
  const busy=useRef(false)
  function permit(){
    if(busy.current&&!confirm('Discard your current typing progress?'))return false
    busy.current=false
    return true
  }
  const [settings,setSettings]=useState({seconds:30,lines:0})
  function configure(next:Settings){
    if((next.seconds!==settings.seconds||next.lines!==settings.lines)&&permit()){
      setSettings(next)
    }
    refocus()
  }
  function pick(next?:Content){
    if(next&&next!==item){
      const short=settings.lines>lineCount(next.code)
      if(short&&!confirm('This exercise has only '+lineCount(next.code)+' lines. Switch to Full?'))return
      if(!permit())return
      if(short)setSettings({seconds:0,lines:0})
      select(next.id)
    }
    expand(false); refocus()
  }
  function refocus(){document.querySelector('textarea')?.focus()}
  const [phone,toggle]=useState(false)
  const [run,reset]=useState(0)
  const [user,login]=useState('')
  const [panel,open]=useState('')
  const dialog=useRef<HTMLDialogElement>(null)
  const [sending,setSending]=useState(false)
  const [authError,setAuthError]=useState('')
  const register=panel==='register'
  function closeAuth(){
    if(sending)return
    dialog.current?.close()
    open('')
    setAuthError('')
    refocus()
  }
  useEffect(()=>{
    if(panel==='login'||panel==='register'){
      dialog.current?.showModal()
      dialog.current?.querySelector('input')?.focus()
    }
  },[panel])
  const [history,show]=useState<Profile>()
  const [error,fail]=useState('')
  const item=items.find(i=>i.id===selected)
  const lang=languages.find(l=>l.slug===item?.language)
  function exercises(slug?:string){
    return items.filter(i=>i.active!==false&&i.language===slug)
  }
  const pool=exercises(lang?.slug)
  const matches=pool.filter(i=>i.contentType===item?.contentType&&lineCount(i.code)>=settings.lines)
  const start=matches.findIndex(i=>i===item)
  const rotation=matches.slice(start).concat(matches.slice(0,start))
  function advanceExercise(){
    const next=rotation[(round.current+1)%rotation.length]
    if(next&&next!==item)pick(next)
    else if(permit())reset(run+1)
  }
  useEffect(()=>{
    const order=['java','cpp','python','javascript','typescript','c','sql']
    Promise.all([api('contents?includeArchived=true'),api('languages')]).then(([contents,langs]:[Content[],Language[]])=>{
      setLanguages(langs.sort((a,b)=>order.indexOf(a.slug)-order.indexOf(b.slug)))
      contents.forEach(i=>i.code=i.code.replace(/\r\n?/g,'\n'));load(contents)
      select((contents.find(i=>i.active!==false&&i.language==='java'&&i.longFunction)||contents.find(i=>i.language==='java'&&i.contentType==='FUNCTION')||contents[0])?.id)
    }).catch(()=>fail('Cannot reach CodeType. Check the backend and reload.'))
  },[])
  async function account(body:object){
    if(sending)return
    const wasBusy=busy.current
    if(!permit())return
    setSending(true)
    setAuthError('')
    try{
      const data=await api('auth/'+panel,body)
      access=data?.accessToken??''
      login(access?(await api('users/me')).username:'')
      open('')
      fail('')
    }catch(e){busy.current=wasBusy;setAuthError(e instanceof Error?e.message:'Please try again.')}
    finally{setSending(false)}
  }
  return <main onKeyDown={e=>{if(e.key==="Escape"&&expanded){expand(false);refocus()}}} className={focus?'focus':''}>
    <header>
      {!focus&&<button title="Toggle explorer" aria-label="Toggle explorer" aria-expanded={expanded} onClick={()=>{expand(!expanded);if(expanded)refocus()}}><Icon name="menu"/></button>}
      <h1><strong>&lt;/&gt;</strong>code<b>type</b></h1>
      <button aria-label="IDE mode" title="Switch between IDE and strict typing" aria-pressed={ide&&!phone} onClick={()=>{if(permit()){if(phone){toggle(false);setIde(true)}else setIde(!ide)}}}>{phone||ide?'IDE':'Strict'}</button>
      <button aria-label="Focus mode" aria-pressed={focus} onClick={()=>{if(phone){if(!permit())return;toggle(false)}expand(false);setFocus(!focus);refocus()}}><Icon name="focus"/><span>focus</span></button>
      <button aria-label="Phone mode" aria-pressed={phone} onClick={()=>{if(permit()){setFocus(false);expand(false);toggle(!phone)}}}><Icon name="phone"/><span>phone</span></button>
      {user?<><button onClick={()=>api('users/me/dashboard').then(r=>{show(r);open('history')}).catch(e=>fail(e.message))}><span>{user} · </span>History</button>
      <button onClick={()=>{if(!permit())return;open('logout');api('auth/logout',{}).finally(()=>{access='';login('');open('')})}}>Sign out</button></>:
      <><button aria-haspopup="dialog" onClick={()=>{expand(false);open('login')}}><Icon name="user"/>Sign in</button></>}
    </header>
    {error&&<p role="alert">{error}</p>}
    {(panel==='login'||register)&&<dialog ref={dialog} aria-labelledby="auth-title"
      onCancel={e=>{e.preventDefault();closeAuth()}}
      onClick={e=>{if(e.target===e.currentTarget)closeAuth()}}>
      <div className="auth">
        <button className="dismiss" aria-label="Close dialog" disabled={sending} onClick={closeAuth}>×</button>
        <h2 id="auth-title"><strong>&lt;/&gt;</strong>{register?'Create account':'Sign in'}</h2>
        <form onSubmit={e=>{e.preventDefault();account(Object.fromEntries(new FormData(e.currentTarget)))}}>
          {register&&<label>Username<input required name="username" autoComplete="username" pattern="[a-zA-Z0-9_]{3,32}" placeholder="3–32 letters, numbers or _"/></label>}
          <label>Email<input required type="email" name="email" autoComplete="email" placeholder="you@example.com"/></label>
          <PasswordField key={panel} register={register}/>
          {authError&&<p role="alert">{authError}</p>}
          <button disabled={sending}>{sending?'Please wait…':register?'Create account':'Sign in'}</button>
        </form>
        <div className="switch">{register?'Already registered?':'New to CodeType?'}
          <button disabled={sending} onClick={()=>{setAuthError('');open(register?'login':'register')}}>{register?'Sign in':'Register'}</button>
        </div>
      </div>
    </dialog>}
    {panel==='history'&&history&&user&&<Dashboard profile={history} user={user} items={items}
      current={{language:item?.language||'',kind:item?.contentType||'',mode:phone?'PHONE':'NORMAL',
        scope:settings.seconds?settings.seconds+'s':settings.lines?settings.lines+' lines':'Full'}}
      close={()=>{open('');show(undefined);fail('');refocus()}}/>}
    <article>
      <div className="drawer" inert={!expanded}><Explorer languages={languages} current={lang?.slug||''} pick={slug=>{
        const options=exercises(slug)
        pick(slug===lang?.slug?item:options.find(i=>i.contentType===item?.contentType)||options[0])
      }}/></div><section className={phone?"work mobilePractice":"work"} onPointerDown={()=>expanded&&expand(false)} onFocus={()=>expanded&&expand(false)}>
        {item&&lang?<><nav>
          {phone&&<select aria-label="Programming language" value={lang.slug} onChange={e=>{const options=exercises(e.target.value);pick(options.find(i=>i.contentType===item.contentType)||options[0])}}>{languages.map(l=><option key={l.slug} value={l.slug}>{l.name}</option>)}</select>}
          <div>{[...new Set(pool.map(i=>i.contentType))].map(k=><button key={k} aria-pressed={item.contentType===k} onClick={()=>pick(item.contentType===k?item:pool.find(i=>i.contentType===k))}>{k.toLowerCase()}</button>)}</div>
          <button aria-label="Next exercise" disabled={rotation.length<2} onClick={advanceExercise}><Icon name="next"/><span>next</span></button>
        </nav>
        <Practice round={round} ide={ide} key={[item.id,ide,phone,user,run,settings.seconds,settings.lines].join()} busy={busy} lang={lang} sources={rotation} user={user} settings={settings}
          configure={configure} next={rotation.length>1?advanceExercise:undefined} phone={phone} restart={advanceExercise}/></>:!error&&'Loading exercises…'}
      </section>
    </article>
  </main>
}
createRoot(document.getElementById('root')!).render(<App/>)





