import test from 'node:test'
import assert from 'node:assert/strict'
import {Session} from './src/typing.ts'
import {PhoneSession} from './src/phone.ts'

const code="SELECT COUNT(id) FROM orders WHERE name = 'VIP';"
const typed="seLect count(id) fRom orders where name = 'VIP';"
for(const mode of ['strict','IDE','phone']){
  const Engine=mode==='phone'?PhoneSession:Session
  const create=(language='sql')=>new Engine([{id:'a',language,code}],{seconds:0,lines:0},mode!=='strict')
  function enter(s,text){
    let now=0
    for(const key of text){
      if(mode==='phone')s.edit(s.caret,s.caret,key,++now)
      else s.input(key,++now)
    }
  }
  test(mode+' accepts mixed-case SQL keywords and built-in calls',()=>{
    const s=create()
    enter(s,typed)
    assert.equal(s.done,true)
    assert.equal(s.errors.length,0)
    assert.equal(s.stats.accuracy,100)
    if(mode==='phone')assert.equal(s.text,typed)
  })
  test(mode+' keeps names and literal values exact',()=>{
    for(const word of ['id','orders','VIP']){
      const s=create()
      enter(s,typed.replace(word,word==='VIP'?'vip':word.toUpperCase()))
      assert.equal(s.done,false)
      assert.ok(s.errors.length>0)
    }
    const other=create('java')
    enter(other,'s')
    assert.equal(other.errors.length,1)
  })
}
