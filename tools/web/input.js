const a={drafting:true,chosen:0,zoom:0.54,drag_map:false,camera_center:Vector2(-7360,16),
world(p){return plus(this.camera_center,Vector2((p.x-720)/this.zoom,(p.y-315)/(.8*this.zoom)))},practice:false,pointer:Vector2(-1,-1),animation_time:0,paused:false,started:false,muted:false};
function reset(){Object.assign(a,{drag_map:false,locked:true,order:0,camera_center:Vector2(-7360,16),game:Match({selected:a.chosen,...(a.practice?{rival_enabled:false}:{})}),paused:false,started:false,animation_time:0});keys.clear()}
Object.assign(a,{choose(i){a.chosen=i;reset()},reset});
let view,audio;
function soundReady(){try{if(!audio)audio=new AudioContext();if(audio.state==='suspended')audio.resume()}catch{}}
const cues={attack:[[650,380],.055,.045],burst:[[277,196,131],.09,.09],blink:[[550,830],.08,.055],warn:[[311,311],.14,.1],loot:[[659,988],.115,.085],prize:[[392,494,587,784,988,1175],.125,.1],down:[[330,277,220,165],.15,.085]};
function play(key){
 if(!audio||a.muted||!cues[key])return;
 const [notes,dur,vol]=cues[key];
 notes.forEach((pitch,i)=>{const t=audio.currentTime+i*dur,src=audio.createOscillator(),amp=audio.createGain();
 src.frequency.value=pitch;src.connect(amp);amp.connect(audio.destination);amp.gain.setValueAtTime(0,t);amp.gain.linearRampToValueAtTime(vol,t+dur*.26);amp.gain.linearRampToValueAtTime(0,t+dur);src.start(t);src.stop(t+dur+.02)})
}
const direction=()=>keys.has('Shift')?Vector2(Number(keys.has('d'))-Number(keys.has('a')),Number(keys.has('s'))-Number(keys.has('w'))).normalized():Vector2.ZERO;
function position(e){
 const bounds=canvas.getBoundingClientRect();
 a.pointer=Vector2((e.clientX-bounds.left)*1440/bounds.width,(e.clientY-bounds.top)*810/bounds.height);
}
canvas.addEventListener('wheel',e=>{e.preventDefault();a.zoom=clampf(a.zoom+(e.deltaY>0?-.06:.06),.32,.94)},{passive:false});
canvas.addEventListener('contextmenu',e=>e.preventDefault());
canvas.addEventListener('pointermove',position);
canvas.addEventListener('pointerleave',()=>{a.pointer=Vector2(-1,-1);a.drag_map=false});
window.addEventListener('pointerup',()=>a.drag_map=false);
window.addEventListener('pointercancel',()=>a.drag_map=false);
canvas.addEventListener('pointerdown',e=>{
 if(!view||![0,2].includes(e.button))return;
 e.preventDefault();soundReady();position(e);
 view.click(a.pointer,e.button===2)
});
window.addEventListener('keydown',e=>{
 if(!view||e.ctrlKey||e.altKey||e.metaKey)return;
 const k=e.key.toLowerCase();
 if([' ','tab','arrowup','arrowdown','f1','f10','arrowright','arrowleft'].includes(k))e.preventDefault();
 if(e.repeat)return;
 soundReady();keys.add(k==='shift'?'Shift':k);
 
 if(a.drafting){
  if(/^[1-6]$/.test(k)){a.chosen=Number(k)-1;reset()}
  if(k==='enter')a.drafting=false;
  if(k==='t'){a.practice=!a.practice;reset()}
  return
 }
 if(a.paused||a.game.winner>=0){
  if(k==='c'){a.drafting=true;reset()}
  else if(k==='t'){a.practice=!a.practice;reset()}
  else if(k==='r')reset();
  else if(['escape','f10'].includes(k))a.paused=false;
  return
 }
 if(k==='escape'){if(!view.hotkey(k))a.paused=true;return}
 if(k==='f10'){a.paused=true;return}
 if(e.shiftKey&&'wasd'.includes(k))return;
 if(a.game.mode===2&&/^[1-5]$/.test(k)&&!e.code?.startsWith("Numpad")){view.action(Number(k)-1);return}
 const slot=['Numpad7','Numpad8','Numpad4','Numpad5','Numpad1','Numpad2'].indexOf(e.code);
 if(slot!==-1){view.bag_action(slot,false);return}
 view.hotkey(k);
});
window.addEventListener('keyup',e=>keys.delete(e.key==='Shift'?'Shift':e.key.toLowerCase()));
window.addEventListener('blur',()=>{keys.clear();a.drag_map=false;a.pointer=Vector2(-1,-1);if(a.started&&a.game.winner<0)a.paused=true});
function advance(dt){
 if(a.drafting||a.paused||a.game.winner>=0)return;
 a.animation_time+=dt;
 const g=a.game;
 const pan=Vector2(Number(keys.has("arrowright"))-Number(keys.has("arrowleft")),Number(keys.has("arrowdown"))-Number(keys.has("arrowup"))).normalized();
 view.pan_camera(dt,pan);
 g.move_vector=direction();
 if(g.move_vector.mag()>0)a.started=true;
 if(!a.started){g.notice_time-=dt;return}
 g.step(dt);
 if(g.camera_jump){g.camera_jump=false;a.locked=true;a.camera_center=g.player_hero().pos;}
 for(let key of g.sounds)play(key);g.sounds.length=0;
}
let lastTime=0,tick=0;
function loop(now){
 tick+=min(.1,(now-lastTime)/1000);lastTime=now;
 while(tick>=1/60){advance(1/60);tick-=1/60}
 if(a.locked)a.camera_center=a.game.player_hero().pos;view.prepare();view._draw();
 requestAnimationFrame(loop)
}
function begin(){
 view=Painter(a);
 ctx.imageSmoothingEnabled=true;ctx.imageSmoothingQuality="medium";ctx.lineJoin="round";
 requestAnimationFrame(loop)
}
