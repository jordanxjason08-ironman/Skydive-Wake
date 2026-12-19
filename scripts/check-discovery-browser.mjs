// Use the installed Chrome/CDP with Node built-ins. No browser/package downloads.
import fs from 'node:fs/promises';
import path from 'node:path';
import assert from 'node:assert/strict';
const root=process.cwd();
const portInfo=(await fs.readFile(path.join(root,'build/discovery/chrome-cdp/DevToolsActivePort'),'utf8')).trim().split('\n');
const origin='http://127.0.0.1:'+portInfo[0];
const target=await (await fetch(origin+'/json/new?about:blank',{method:'PUT'})).json();
const ws=new WebSocket(target.webSocketDebuggerUrl);await new Promise((r,j)=>{ws.addEventListener('open',r,{once:true});ws.addEventListener('error',j,{once:true});});
let id=0;const pending=new Map();const listeners=new Map();
ws.addEventListener('message',e=>{const m=JSON.parse(e.data);if(m.id){const p=pending.get(m.id);pending.delete(m.id);m.error?p.reject(new Error(m.error.message)):p.resolve(m.result);}else if(listeners.has(m.method)){listeners.get(m.method).resolve(m.params);listeners.delete(m.method);}});
function send(method,params={}){const key=++id;return new Promise((resolve,reject)=>{pending.set(key,{resolve,reject});ws.send(JSON.stringify({id:key,method,params}));});}
function event(method){return new Promise((resolve,reject)=>{const t=setTimeout(()=>{listeners.delete(method);reject(new Error('Timeout '+method));},10000);listeners.set(method,{resolve:x=>{clearTimeout(t);resolve(x);}});});}
async function evaluate(expression){const v=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(v.exceptionDetails)throw new Error(JSON.stringify(v.exceptionDetails));return v.result.value;}
async function navigate(url){const ready=event('Page.loadEventFired');await send('Page.navigate',{url});await ready;await evaluate('document.fonts.ready.then(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))))');}
async function click(selector){const point=await evaluate(`(()=>{const e=document.querySelector(${JSON.stringify(selector)});if(!e)throw Error('Missing control');const r=e.getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);await send('Input.dispatchMouseEvent',{type:'mousePressed',button:'left',clickCount:1,...point});await send('Input.dispatchMouseEvent',{type:'mouseReleased',button:'left',clickCount:1,...point});}
await send('Page.enable');await send('Runtime.enable');
const base=process.env.DISCOVERY_BASE_URL??'http://127.0.0.1:64721/Skydive-Wake/';
const result={base,viewports:[],interactions:{}};
try{
 for(const [lang,suffix] of [['zh',''],['en','en/']])for(const [label,width,height,mobile] of [['desktop',1440,1000,false],['mobile',390,844,true]]){
  await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile});await navigate(base+suffix);
  const metrics=await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,lang:document.documentElement.lang,background:getComputedStyle(document.body).backgroundColor,h1:document.querySelectorAll("h1").length,downloads:[...document.querySelectorAll("a.download")].map(x=>x.href)})');
  assert.equal(metrics.width,width);assert.equal(metrics.scrollWidth,width);assert.equal(metrics.h1,1);assert.equal(metrics.lang,lang==='zh'?'zh-CN':'en');assert.equal(metrics.background,'rgb(243, 245, 242)');assert.equal(metrics.downloads.length,2);
  const png=await send('Page.captureScreenshot',{format:'png'});await fs.writeFile(path.join(root,`build/discovery/${lang}-${label}.png`),Buffer.from(png.data,'base64'));result.viewports.push({lang,label,...metrics});
 }
 await send('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});await navigate(base);
 const ready=event('Page.loadEventFired');await click('nav a[hreflang="en"]');await ready;assert.equal(await evaluate('document.documentElement.lang'),'en');result.interactions.language_switch='passed';
 await click('nav a[href="#faq"]');await new Promise(r=>setTimeout(r,100));assert.equal(await evaluate('location.hash'),'#faq');assert.ok(await evaluate('document.getElementById("faq").getBoundingClientRect().top<100'));result.interactions.faq_anchor='passed';
 await navigate(base);await send('Page.bringToFront');await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});assert.equal(await evaluate('document.activeElement.className'),'skip');result.interactions.keyboard_skip_link='passed';
 await fs.writeFile(path.join(root,'build/discovery/browser-checks.json'),JSON.stringify(result,null,2)+'\n');console.log(JSON.stringify(result));
}finally{await send('Page.close');ws.close();}
