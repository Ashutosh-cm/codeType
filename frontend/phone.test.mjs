import test from 'node:test'
import assert from 'node:assert/strict'
import {PhoneSession,compare} from './src/phone.ts'

const build=(code,seconds=0)=>new PhoneSession([{code,id:'a'}],{seconds,lines:0},true)
function type(s,keys){
  for(const key of keys)s.edit(s.caret,s.caret,key,(s.attempts+1)*100)
}

test('paired delimiters and indentation do not add manual credit',()=>{
  const s=build('f(){\n  "ok"\n}')
  type(s,'f(\t{\n"ok\t\n')
  assert.equal(s.done,true)
  assert.equal(s.assisted,5)
  assert.equal(s.attempts,8)
  assert.equal(s.stats.accuracy,100)
  assert.equal(s.lines,3)
})

test('manual indent and cursor edits preserve keystroke history',()=>{
  const s=build('x\n  y')
  type(s,'x')
  s.edit(1,1,'\n',200,false)
  assert.equal(s.text,'x\n')
  type(s,'  z')
  s.edit(5,5,'Backspace',700)
  type(s,'y')
  assert.equal(s.corrected,1)
  assert.equal(s.deletes,1)
  assert.equal(s.correct,5)
  assert.equal(s.payload(true).progress,5)
})

test('a single omission or insertion does not penalize the rest of the line',()=>{
  assert.equal(compare('abdef','abcdef').missed,1)
  assert.equal(compare('abdef','abcdef').bad.size,0)
  assert.equal(compare('abx cdef','ab cdef').extra,1)
  const s=build('abcdef')
  type(s,'abdef')
  s.edit(2,2,'c',700)
  assert.equal(s.done,true)
  assert.equal(s.correct,6)
})

test('timed rounds share a timer and reset the editor',()=>{
  const s=build('abc',15)
  type(s,'abcab')
  assert.equal(s.text,'ab')
  s.tick(15100)
  assert.equal(s.payload(true).progress,5)
  assert.equal(s.samples.length,15)
  assert.equal(s.lines,1)
  assert.equal(s.stats.wpm,4)
})

test('braces pair and indent despite a missing space before the opening brace',()=>{
  const s=build('f() {\n    x\n}')
  type(s,'f(){\n')
  assert.equal(s.text,'f(){\n    }')
  assert.equal(s.caret,s.text.indexOf('}'))
  type(s,'x\n}')
  assert.equal(s.text,'f(){\n    x\n}')
  assert.equal(s.done,false)
  s.edit(3,3,' ',1000)
  assert.equal(s.done,true)
})

test('nested brackets pair after extra whitespace and Tab skips each closer',()=>{
  const s=build('a([]);')
  type(s,'a ([\t\t')
  assert.equal(s.text,'a ([])')
  assert.equal(s.caret,s.text.length)
  assert.equal(s.assisted,2)
})

for(const quote of ["'",'"']){
  test('pair '+quote+' after a spacing error and skip the closing quote',()=>{
    for(const close of [quote,'\t']){
      const s=build('x = '+quote+'ok'+quote+';')
      type(s,'x='+quote)
      assert.equal(s.text,'x='+quote+quote)
      assert.equal(s.caret,3)
      type(s,'ok'+close+';')
      assert.equal(s.text,'x='+quote+'ok'+quote+';')
      assert.equal(s.assisted,1)
      assert.equal(s.attempts,6)
    }
  })
}
