process.chdir(require('path').resolve(__dirname,'../../..'));
const {createCanvas,Image,GlobalFonts}=require('@napi-rs/canvas'),fs=require('fs'),vm=require('vm'),assert=require('assert');
const html=fs.readFileSync('Briarwake-Phase4.html','utf8');
const code=html.split('<script>')[1].split('</script>')[0];
const canvas=createCanvas(1440,810);
canvas.getBoundingClientRect=()=>({left:0,top:0,width:1440,height:810});
const events={};const win={addEventListener:(k,f)=>events[k]=f};canvas.addEventListener=win.addEventListener;
let step;
const fonts=[...html.matchAll(/data:font\/ttf;base64,([^"]+)/g)];
fonts.forEach(([_,base],i)=>GlobalFonts.register(Buffer.from(base,"base64"),i===0?'GladeUI':'GladeTitle'));
let bootResolve;
const started=new Promise(res=>{bootResolve=res});
const doc={createElement:()=>{const c=createCanvas(16,16);const get=c.getContext.bind(c);c.getContext=t=>t==='2d'?get('2d'):null;return c},getElementById:id=>id==='field'?canvas:{remove(){}},fonts:{load:()=>Promise.resolve()}};
const ctx={Response,Blob,DecompressionStream,atob,console,window:win,document:doc,Image,requestAnimationFrame:fn=>{step=fn;bootResolve()}};
const inspect=code.replace('async function ready(){','window.inspect={a,advance,viewNow:()=>{if(a.locked)a.camera_center=a.game.heroes[0].pos;view.prepare();view._draw()}};async function ready(){');
vm.runInNewContext(inspect.replace('function draw_string(font,p,s,align,w,size,c){','function draw_string(font,p,s,align,w,size,c){if(/NaN|%[sd]|undefined/.test(s))throw Error("Invalid text "+s);'),ctx);
const fail=setTimeout(()=>{console.error('boot timeout');process.exit(2)},65000);
started.then(()=>{
 clearTimeout(fail); step(10);
 let {a,advance,viewNow}=win.inspect;
 const key=k=>{events.keydown({key:k,preventDefault(){}});events.keyup({key:k})};
 function click(x,y){events.pointerdown({clientX:x,clientY:y,button:2,preventDefault(){}})}

 function shot(n){viewNow();if(process.env.BRIAR_FRAMES)fs.writeFileSync(n.replace('rev/','Briarwake-Phase4-')+'.png',canvas.toBuffer('image/png'))}
 shot('rev/draft');
 key('t');key('Enter');assert(a.practice&&!a.drafting);shot('rev/start');
 const left=(x,y)=>events.pointerdown({button:0,clientX:x,clientY:y,preventDefault(){}});
 let g=a.game,h=g.heroes[0];
 function tick(n){for(let i=0;i<n;i++){advance(.04);if(a.locked)a.camera_center=h.pos}}

 const move=(x,y)=>events.pointermove({clientX:x,clientY:y});
 const point=(u,dy=0)=>[720+(u.pos.x-a.camera_center.x)*a.zoom,315+(u.pos.y-a.camera_center.y)*.8*a.zoom+dy];
 const slot=i=>[1144+(i%4)*75,640+Math.floor(i/4)*62];
 const pan=pos=>{left(16+(pos.x+12288)*.3/32,612+(pos.y+9856)*.3/32);events.pointerup({});move(729,372)};
 const saw=e=>assert(e,'Interaction did not match the expected game state');
 key('b');key('f');key('v');key('Tab');saw(!a.started&&g.mode===0&&g.pending===-1);
 key('o');saw(g.mode===2);move(...slot(1));shot('rev/skills');key('x');saw(h.ranks[0]===1&&g.mode===0);
 key('x');saw(g.pending===0);left(735,458);saw(g.pending===0&&h.burst===0);
 click(540,420);saw(g.pending===-1);
 left(...point(g.stores[0],-23));saw(g.mode===1);move(...slot(1));shot('rev/shop');
 left(...slot(1));saw(h.slots[0]===g.ID.stel&&h.gold===2850);key('f1');tick(10);
 key('l');key('o');key('z');saw(h.ranks[1]===1);
 key('l');key('o');key('c');saw(h.ranks[2]===1);
 left(...slot(10));saw(g.pending===2);left(960,304);saw(h.blink>0);
 tick(44);move(1437,350);let orig=a.camera_center.x;tick(12);saw(!a.locked&&a.camera_center.x>orig);
 move(725,320);let x=a.camera_center.x;tick(4);saw(a.camera_center.x===x);
 key('f1');tick(1);saw(a.locked);key('g');
 for(let i=0;i<7;i++)key('l');key('o');key('v');saw(h.ranks[3]===1);
 left(950,649);saw(g.pending===4);
 let troop=g.minions[0];pan(troop.pos);move(...point(troop,-15));shot('rev/aim');left(...point(troop,-15));saw(h.port===troop&&h.channel===4);
 tick(38);pan(troop.pos);shot('rev/staff');tick(64);saw(h.tele_cd>0&&g.distance(h,troop)<260&&a.locked);
 key('o');key('b');saw(h.ranks[4]===1&&h.channel===0);key('f1');
 let creep=g.camps.find(x=>x.code==='nogr'&&!g.visible_unit(x))||g.camps.find(x=>!g.visible_unit(x)&&x.accessible);
 pan(creep.pos);left(720,301);saw(!g.inspected);let shade=g.fog.sample(creep.pos);saw(shade>100);
 // Walk to the jungle without clicking an unseen unit.
 click(720,315);for(let i=0;i<1700&&!g.visible_unit(creep);i++)tick(1);
 saw(g.visible_unit(creep));key('f1');tick(1);
 for(let i=0;i<250&&g.distance(h,creep)>720;i++)tick(1);
 saw(g.distance(h,creep)<=750);key('s');move(459,351);tick(4);
 for(let i=0;i<4;i++)events.wheel({deltaY:100,preventDefault(){}});
 pan({x:h.pos.x+780,y:h.pos.y-175});shot('rev/fog');key('f1');tick(1);
 let hp=creep.hp;let mana=h.mana;
 left(...point(creep,-18));saw(g.inspected===creep);shot('rev/inspect');key('f1');key('x');saw(g.pending===0&&h.burst===0);move(...point(creep,-18));shot('rev/target');
 left(...point(creep,-18));saw(g.pending===-1&&h.burst>0&&creep.hp<hp&&h.mana<mana);
 let old=h.pos;key('b');tick(18);saw(!h.channel);
 h.mana=20;move(715,420);shot('rev/mana');left(...slot(11));saw(!h.gift&&g.pending===-1&&h.spell===0);
 h.mana=1500;left(...slot(11));saw(h.gift&&h.spell>0);
 let loot=g.drops[g.drops.length-1];click(...point(loot,-10));tick(32);saw(h.slots.includes(loot.item)||g.ITEMS[loot.item][15]===1);
 key('escape');if(!a.paused)key('escape');key('t');saw(!a.practice&&!a.started);
 for(let i=0;i<6;i++){
  key('F10');key('c');left(180+i*205,258);left(860,654);
  saw(!a.drafting&&a.game.heroes[0].choice===i);
  g=a.game;h=g.heroes[0];key('o');key('1');click(985,384);tick(6);viewNow();saw(h.pos.x>g.SPAWN[0].x);
  key('escape');key('r')
 }
 a.game.elapsed=2699.99;click(882,300);tick(3);saw(a.game.winner>=0);shot('rev/end');
 console.log('Offline controls, fog, teleport, casting and all six draft choices passed');
});
