import {advance,pairedEnds} from "./typing"
import {useMemo,useEffect,useRef,useState} from 'react'
import {createRoot} from 'react-dom/client'
import '@fontsource-variable/jetbrains-mono'
import {Badge,CodeLines,Explorer,Icon,type Language} from './Workspace'
import './style.css'

type Content = {id:string,language:string,title:string,difficulty:string,contentType:string,code:string}
type Result = {wpm:number,rawWpm:number,accuracy:number,session:{id:string,contentId:string,mistakes:number}}
let access = ''
async function api(path:string, body?:object, guest?:string, retry=true,token=access):Promise<any> {
  const headers:Record<string,string>={'X-CodeType':'1','Content-Type':'application/json'}
  if(token) headers.Authorization='Bearer '+token
  if(guest) headers['X-Guest-Token']=guest
  const response=await fetch('/api/v1/'+path,{method:body?'POST':'GET',headers,body:JSON.stringify(body)})
  if(response.status===401&&access&&retry&&!path.startsWith('auth/')){
    const refreshed=await api('auth/refresh',{})
    access=refreshed.accessToken
    return api(path,body,guest,false)
  }
  if(!response.ok) throw Error(response.status===401?'Please sign in again.':response.status===409?'Already registered or session closed.':'Request failed. Check your input and try again.')
  const text=await response.text()
  return text?JSON.parse(text):null
}

function Practice({item,phone,restart,lang,busy,ide}:{ide:boolean,lang:Language,busy:React.MutableRefObject<boolean>,item:Content,phone:boolean,restart:()=>void}) {
  const ends=useMemo(()=>ide?pairedEnds(item.code):new Map<number,number>(),[ide,item.code])
  const automatic=useRef<number[]>([])
  const [position,move]=useState(0)
  const [attempts,type]=useState('')
  const [seconds,time]=useState(0)
  const [result,finish]=useState<Result>()
  const [error,fail]=useState('')
  const [ready,setReady]=useState(false)
  const [wrong,setWrong]=useState(false)
  const submitted=useRef(false)
  const editor=useRef<HTMLTextAreaElement>(null)
  const session=useRef({id:'',guestToken:''})
  const start=useRef<Promise<unknown>|undefined>(undefined)
  const began=useRef(0)
  const done=position===item.code.length
  useEffect(()=>{
    let active=true
    const ownerToken=access
    const create=api('assessments',{contentId:item.id,mode:phone?'PHONE':'NORMAL'})
    create.then(s=>{
      if(!active)return
      session.current=s
      setReady(true)
      if(!document.activeElement?.closest('.panel')) editor.current?.focus()
    }).catch(e=>fail(e.message))
    return ()=>{
      active=false
      if(!submitted.current) create.then(s=>api('assessments/'+s.id+'/abandon',{},s.guestToken,!!access,access||ownerToken)).catch(()=>{})
    }
  },[])
  useEffect(()=>{
    if(done||!attempts.length)return
    const timer=setInterval(()=>time((performance.now()-began.current)/1000),100)
    return ()=>clearInterval(timer)
  },[done,!!attempts])
  function key(e:React.KeyboardEvent){
    if(e.key==='Escape'){editor.current?.blur();return}
    if(e.nativeEvent.isComposing||e.key==='Unidentified')return
    if((e.ctrlKey||e.metaKey)&&e.key==='Enter'){
      e.preventDefault()
      if(!e.repeat)restart()
      return
    }
    if(!ready||done||error||e.ctrlKey||e.metaKey||e.altKey)return
    if(ide&&e.key==='Tab'&&!e.shiftKey){
      if(input('\t')||/\n +$/.test(item.code.slice(0,position)))e.preventDefault()
      return
    }
    const char=e.key==='Enter'?'\n':e.key
    if(char.length!==1)return
    e.preventDefault()
    input(char,!e.shiftKey)
  }
  function input(char:string,indent=true){
    if(!ready||done||error||char.length!==1||(!ide&&char==='\t'))return
    const step=advance(item.code,position,char,ends,ide&&indent)
    if(!step)return false
    automatic.current.push(...step.automatic)
    busy.current=true
    const {id,guestToken}=session.current
    const path='assessments/'+id
    if(!attempts){
      began.current=performance.now()
      start.current=api(path+'/start',{},guestToken).catch(e=>fail(e.message))
    }
    const next=attempts+step.text
    type(next)
    setWrong(step.wrong)
    move(step.pos)
    if(step.pos===item.code.length){
      submitted.current=true
      time((performance.now()-began.current)/1000)
      start.current?.then(()=>api(path+'/complete',{attempts:next,automatic:automatic.current},guestToken))
        .then(r=>{busy.current=false;finish(r)}).catch(e=>fail(e.message))
    }
    return true
  }
  const manual=position-automatic.current.length
  const pending=[...ends].filter(([end,open])=>open<position&&end>=position).map(([end])=>item.code[end])
  const prefix=item.code.slice(0,position)
  const lines=prefix.split('\n')
  const percent=Math.floor(position*100/item.code.length)
  const title=item.title.replace(lang.name,'').trim()||item.title
  return <>
    <section className="metrics">
      <span><b>{Math.round(result?.wpm??(seconds?manual*12/seconds:0))}</b> WPM</span>
      <span><b>{attempts?Math.round(manual*100/(attempts.length-automatic.current.length)):100}%</b> accuracy</span>
      <span><b>{attempts.length-position}</b> errors</span>
      <span><b>{Math.floor(seconds/60)}:{String(Math.floor(seconds%60)).padStart(2,'0')}</b> elapsed</span>
    </section>
    <div className="tabs"><div><Badge slug={lang.slug}/>{title}.{lang.fileExtension}</div>{percent}% complete</div>
    <div className="progress"><div style={{width:percent+'%'}}/></div>
    <div className="editor" onClick={()=>editor.current?.focus()}>
      <div className="crumb">practice › {lang.slug} › {item.title}</div>
      {phone&&<div className="label">Reference</div>}
      <div className="scroll"><CodeLines code={item.code} position={position} wrong={wrong} ends={ends}/></div>
      {phone&&<><div className="label">Your input</div><pre ref={node=>{if(node)node.scrollTop=node.scrollHeight}}>{prefix}<mark>{done?'':item.code[position]==='\n'?'↵':item.code[position]}</mark><span className='pending'>{pending.slice(ends.has(position)?1:0)}</span></pre></>}
      <textarea aria-label="Typing practice" ref={editor} readOnly={!ready||done} autoComplete="off" autoCapitalize="off" spellCheck={false}
        onKeyDown={key} value="" onChange={e=>input(e.target.value)} onPaste={e=>e.preventDefault()}/>
    </div>
    <footer><span role="status">{error||(result?'Completed · '+Math.round(result.rawWpm)+' raw WPM':done?'Saving…':wrong?'Retry the highlighted character.':ready&&ide?'Enter auto-indents · Shift+Enter then Tab for manual indent · Tab skips a pair':ready?'Type the highlighted code. Enter for a new line.':'Connecting…')}</span>
      <button aria-keyshortcuts="Control+Enter Meta+Enter" onClick={restart}><Icon name="restart"/>restart <kbd>Ctrl+Enter</kbd></button></footer>
    <div className="status"><span>{error?'Error':result?'Completed':done?'Saving':!ready?'Connecting':attempts?'Typing':'Ready to type'}</span>
      Ln {lines.length}, Col {lines.at(-1)!.length+1}<em>Spaces: {item.code.match(/\n( +)/)?.[1].length||4}　 UTF-8</em>{lang.name}</div>
  </>
}

function App(){
  const [items,load]=useState<Content[]>([])
  const [languages,setLanguages]=useState<Language[]>([])
  const [selected,select]=useState('')
  const [ide,setIde]=useState(true)
  const [focus,setFocus]=useState(false)
  const [expanded,expand]=useState(false)
  const busy=useRef(false)
  function permit(){
    if(busy.current&&!confirm('Discard your current typing progress?'))return false
    busy.current=false
    return true
  }
  function pick(next?:Content){
    if(next&&next!==item&&permit())select(next.id)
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
  const [history,show]=useState<Result[]>([])
  const [error,fail]=useState('')
  const item=items.find(i=>i.id===selected)
  const lang=languages.find(l=>l.slug===item?.language)
  const pool=items.filter(i=>i.language===lang?.slug)
  useEffect(()=>{
    const order=['java','cpp','python','javascript','typescript','c','sql']
    Promise.all([api('contents'),api('languages')]).then(([contents,langs]:[Content[],Language[]])=>{
      setLanguages(langs.sort((a,b)=>order.indexOf(a.slug)-order.indexOf(b.slug)))
      load(contents)
      select((contents.find(i=>i.language==='java'&&i.contentType==='FUNCTION')||contents[0])?.id)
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
      <button aria-label="IDE mode" title="Switch between IDE and strict typing" aria-pressed={ide} onClick={()=>{if(permit())setIde(!ide)}}>{ide?'IDE':'Strict'}</button>
      <button aria-label="Focus mode" aria-pressed={focus} onClick={()=>{expand(false);setFocus(!focus);refocus()}}><Icon name="focus"/><span>focus</span></button>
      <button aria-label="Phone mode" aria-pressed={phone} onClick={()=>{if(permit())toggle(!phone)}}><Icon name="phone"/><span>phone</span></button>
      {user?<><button onClick={()=>api('users/me/assessments').then(r=>{show(r);open('history')}).catch(e=>fail(e.message))}><span>{user} · </span>History</button>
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
          <label>Password<input required type="password" name="password" minLength={8} autoComplete={register?'new-password':'current-password'} placeholder={register?'At least 8 characters':'Enter your password'}/></label>
          {authError&&<p role="alert">{authError}</p>}
          <button disabled={sending}>{sending?'Please wait…':register?'Create account':'Sign in'}</button>
        </form>
        <div className="switch">{register?'Already registered?':'New to CodeType?'}
          <button disabled={sending} onClick={()=>{setAuthError('');open(register?'login':'register')}}>{register?'Sign in':'Register'}</button>
        </div>
      </div>
    </dialog>}
    {panel==='history'&&<section className="panel"><button style={{float:'right'}} onClick={()=>{open('');fail('')}}>Close</button>
      <h2>{history.length} recent tests · Best {Math.round(Math.max(0,...history.map(h=>h.wpm)))} WPM</h2>
        {history.map(h=><p key={h.session.id}>{items.find(i=>i.id===h.session.contentId)?.title} · {Math.round(h.wpm)} WPM · {Math.round(h.accuracy)}%</p>)}
    </section>}
    <article>
      <div className="drawer" inert={!expanded}><Explorer languages={languages} current={lang?.slug||''} pick={slug=>{
        const options=items.filter(i=>i.language===slug)
        pick(slug===lang?.slug?item:options.find(i=>i.contentType===item?.contentType)||options[0])
      }}/></div><section className="work" onPointerDown={()=>expanded&&expand(false)} onFocus={()=>expanded&&expand(false)}>
        {item&&lang?<><nav>
          <div>{[...new Set(pool.map(i=>i.contentType))].map(k=><button key={k} aria-pressed={item.contentType===k} onClick={()=>pick(item.contentType===k?item:pool.find(i=>i.contentType===k))}>{k.toLowerCase()}</button>)}</div>
          <select aria-label="Difficulty" value={item.difficulty} onChange={e=>pick(pool.find(i=>i.difficulty===e.target.value))}>
            {[...new Set(pool.map(i=>i.difficulty))].map(d=><option key={d} value={d}>{d.toLowerCase()}</option>)}
          </select>
          <button aria-label="Next exercise" disabled={pool.length<2} onClick={()=>pick(pool[(pool.indexOf(item)+1)%pool.length])}><Icon name="next"/><span>next</span></button>
        </nav>
        <Practice ide={ide} key={[item.id,ide,phone,user,run].join()} busy={busy} lang={lang} item={item} phone={phone} restart={()=>{if(permit())reset(run+1)}}/></>:!error&&'Loading exercises…'}
      </section>
    </article>
  </main>
}
createRoot(document.getElementById('root')!).render(<App/>)





