import {memo,useLayoutEffect,useRef,useState} from 'react'
import {CodeLines} from './Workspace'
import type {PhoneSession} from './phone'


const empty=new Map<number,number>()
export const Reference=memo(function Reference({code,file}:{code:string,file:string}){
  return <div className="handset">
    <strong title={file}>{file}</strong>
    <div className="reference" role="region" aria-label="Reference code" tabIndex={0}
      onMouseDown={e=>e.preventDefault()} onCopy={e=>e.preventDefault()}>
      <CodeLines code={code} position={-1} wrong={false} ends={empty}/>
    </div>
  </div>
})

export function Transcription({session:s,update,restart}:{session:PhoneSession,update:()=>void,restart:()=>void}){
  const field=useRef<HTMLTextAreaElement>(null)
  const mirror=useRef<HTMLDivElement>(null)
  const [cursor,setCursor]=useState(0)
  const [revision,refresh]=useState(0)
  useLayoutEffect(()=>{field.current?.focus()},[])
  useLayoutEffect(()=>{
    const node=field.current!
    node.setSelectionRange(s.caret,s.caret)
    setCursor(s.caret)
    const rows=s.text.slice(0,s.caret).split('\n')
    const height=parseFloat(getComputedStyle(node).lineHeight)
    const y=(rows.length-1)*height
    const x=rows.at(-1)!.length*parseFloat(getComputedStyle(node).fontSize)*.6
    if(y<node.scrollTop)node.scrollTop=y
    if(y+height>node.scrollTop+node.clientHeight)node.scrollTop=y+height-node.clientHeight
    if(x<node.scrollLeft)node.scrollLeft=x
    if(x+16>node.scrollLeft+node.clientWidth)node.scrollLeft=x+16-node.clientWidth
  },[revision])
  function edit(key:string,indent=true){
    const node=field.current!
    s.edit(node.selectionStart,node.selectionEnd,key,performance.now(),indent)
    node.value=s.text
    node.setSelectionRange(s.caret,s.caret)
    refresh(n=>n+1)
    update()
  }
  return <div className="transcription">
    <div ref={mirror} aria-hidden="true" className="mirror">
      <CodeLines code={s.text} position={cursor} wrong={false} ends={empty} editing errors={s.issues.bad}/>
    </div>
    <textarea ref={field} aria-label="Typing practice" wrap="off" value={s.text}
      autoCapitalize="off" autoComplete="off" autoCorrect="off" spellCheck={false}
      onSelect={e=>{
        const at=e.currentTarget.selectionStart
        setCursor(at)
        if(at!==s.caret){s.caret=at;update()}
      }}
      onScroll={e=>{mirror.current!.scrollTo(e.currentTarget.scrollLeft,e.currentTarget.scrollTop)}}
      onPaste={e=>e.preventDefault()} onDrop={e=>e.preventDefault()} onCut={e=>e.preventDefault()}
      onChange={e=>{
        const event=e.nativeEvent as InputEvent
        const node=e.currentTarget
        const start=node.selectionStart
        const added=event.inputType==='insertLineBreak'?'\n':event.inputType==='insertText'?event.data:null
        if(added?.length===1||event.inputType?.startsWith('deleteContent')){
          const from=start-(added?.length??0)
          const to=s.text.length-(node.value.length-start)
          node.value=s.text
          node.setSelectionRange(from,to)
          edit(added??'Delete')
        }
      }}
      onKeyDown={e=>{
        if(e.key==='Escape')e.currentTarget.blur()
        if((e.metaKey||e.ctrlKey)&&e.key==='Enter'){e.preventDefault();if(!e.repeat)restart();return}
        if(e.metaKey||e.ctrlKey||e.altKey||e.nativeEvent.isComposing)return
        if(e.key==='Tab'&&(e.shiftKey||(!s.generated.has(e.currentTarget.selectionStart)&&s.item.code[e.currentTarget.selectionStart]!==' ')))return
        if(e.key.length===1||['Tab','Enter','Backspace','Delete'].includes(e.key)){
          e.preventDefault()
          edit(e.key==='Tab'?'\t':e.key==='Enter'?'\n':e.key,!e.shiftKey)
        }
      }}/>
  </div>
}
