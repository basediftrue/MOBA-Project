"use strict";
// Lightweight desktop-browser playback for the Godot demo.
const {sin,cos,asin,round,sign,abs,sqrt,min,max,PI}=Math,
      minf=min,maxf=max,floori=Math.floor,ceili=Math.ceil,roundi=round,int=Math.trunc,
      str=String,float=Number,TAU=PI*2,INF=Infinity,HORIZONTAL_ALIGNMENT_LEFT=0,KEY_SHIFT='Shift',
      clampf=(a,b,c)=>max(b,min(a,c)),fmod=(a,b)=>a%b;
const keys=new Set(),Input={is_key_pressed:k=>keys.has(k)};
function range(a,b,s=1){if(b==null){b=a;a=0}let list=[];for(let i=a;s<0?i>b:i<b;i+=s)list.push(i);return list}
function items(n){return typeof n==='number'?range(n):n}
const RandomNumberGenerator={new(){return {seed:0,randomize(){this.seed=Math.random()*4294967296>>>0},randi_range(a,b){this.seed=(1664525*this.seed+1013904223)>>>0;return a+floori((b-a+1)*this.seed/4294967296)}}}};
class V{
  constructor(x,y){this.x=x;this.y=y}
  distance_to(v){return Math.hypot(this.x-v.x,this.y-v.y)}
  mag(){return Math.hypot(this.x,this.y)}
  normalized(){return mul(this,1/(this.mag()||1))}
  lerp(v,f){return Vector2(this.x+(v.x-this.x)*f,this.y+(v.y-this.y)*f)}
  move_toward(v,r){let d=this.distance_to(v);return this.lerp(v,d<=r?1:r/d)}
  clamp(a,b){return Vector2(clampf(this.x,a.x,b.x),clampf(this.y,a.y,b.y))}
  rotated(a){return Vector2(this.x*cos(a)-this.y*sin(a),this.x*sin(a)+this.y*cos(a))}
}
function Vector2(x,y){return new V(x,y)}
Vector2.ZERO=Vector2(0,0);Vector2.from_angle=a=>Vector2(cos(a),sin(a));
const PackedVector2Array=x=>x;
function Rect2(x,y,w,h){return {x,y,w,h,has_point:p=>p.x>=x&&p.x<x+w&&p.y>=y&&p.y<y+h}}
function plus(a,b){return a instanceof V?Vector2(a.x+b.x,a.y+b.y):Array.isArray(a)?a.concat(b):a+b}
function diff(a,b){return a instanceof V?Vector2(a.x-b.x,a.y-b.y):a-b}
function mul(a,b){return a instanceof V?Vector2(a.x*b,a.y*b):a*b}
function divi(a,b){return a instanceof V?mul(a,1/b):a/b}
function equals(a,b){return a===b || (a instanceof V && b instanceof V && a.x===b.x && a.y===b.y) || (a instanceof Tint && b instanceof Tint && a.css===b.css)}
function rem(a,b){
 if(typeof a!=='string')return a%b;
 const args=Array.isArray(b)?b:[b];let i=0;
 return a.replace(/%%|%02d|%s|%d|%\.1f/g,m=>{if(m==='%%')return '%';let n=args[i++];return m==='%s'?String(n):m==='%.1f'?Number(n).toFixed(1):String(int(n)).padStart(m==='%02d'?2:1,'0')})
}
class Tint{
 constructor(r,g,b,a=1){this.r=r;this.g=g;this.b=b;this.a=a;this.css='rgba('+[r,g,b].map(v=>clampf(round(255*v),0,255)).join(',')+','+clampf(a,0,1)+')'}
 lightened(t){return Color(this.r+(1-this.r)*t,this.g+(1-this.g)*t,this.b+(1-this.b)*t,this.a)}
 darkened(t){return Color(this.r*(1-t),this.g*(1-t),this.b*(1-t),this.a)}
}
function Color(r,g,b,a=1){
 if(r instanceof Tint)return new Tint(r.r,r.g,r.b,g??r.a);
 if(typeof r==='string')return new Tint(...r.match(/../g).map(s=>parseInt(s,16)/255));
 return new Tint(r,g,b,a)
}
Color.WHITE=Color("ffffff");
const canvas=document.getElementById('field'),ctx=canvas.getContext('2d',{alpha:false});
const images={},fontStyle=(family,size)=>'bold '+size+'px '+family;
function preload(file){
 const key=file.split('/').pop();
 if(key.endsWith('png'))return images[key];
 const family=key.startsWith('Noto')?'GladeUI, sans-serif':'GladeTitle, serif';
 return {family,get_string_size(s,align,w,size){ctx.font=fontStyle(family,size);return {x:ctx.measureText(s).width}}};
}
function draw_string(font,p,s,align,w,size,c){ctx.font=fontStyle(font.family,size);ctx.fillStyle=c.css;ctx.fillText(s,p.x,p.y)}
const len=s=>s.length;
function draw_rect(r,c,filled=true,width=1){if(filled){ctx.fillStyle=c.css;ctx.fillRect(r.x,r.y,r.w,r.h)}else{ctx.strokeStyle=c.css;ctx.lineWidth=width;ctx.strokeRect(r.x,r.y,r.w,r.h)}}
function draw_line(p,q,c,w){ctx.beginPath();ctx.moveTo(p.x,p.y);ctx.lineTo(q.x,q.y);ctx.strokeStyle=c.css;ctx.lineWidth=w;ctx.stroke()}
function draw_circle(p,r,c){ctx.beginPath();ctx.arc(p.x,p.y,max(0,r),0,TAU);ctx.fillStyle=c.css;ctx.fill()}
function draw_arc(p,r,a,b,n,c,w){ctx.beginPath();ctx.arc(p.x,p.y,max(0,r),a,b);ctx.strokeStyle=c.css;ctx.lineWidth=w;ctx.stroke()}
function polygon(pts){ctx.beginPath();for(const p of pts)ctx.lineTo(p.x,p.y)}
function draw_colored_polygon(pts,c){polygon(pts);ctx.fillStyle=c.css;ctx.fill()}
function draw_polyline(pts,c,w){polygon(pts);ctx.strokeStyle=c.css;ctx.lineWidth=w;ctx.stroke()}
function draw_texture_rect(img,r){ctx.drawImage(img,r.x,r.y,r.w,r.h)}
function draw_texture_rect_region(img,r,s,tint){
 ctx.save();
 let {x,y,w,h}=r;
 if(w<0){ctx.translate(x-w,y);ctx.scale(-1,1);x=0;y=0;w=-w}
 if(tint.r>1.2)ctx.filter='brightness(145%)';
 ctx.drawImage(img,s.x,s.y,s.w,s.h,x,y,w,h);
 ctx.restore()
}
