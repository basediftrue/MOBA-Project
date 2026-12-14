let walkData;
const Grid={new(){
 const cell=p=>[Math.floor((p.x+14336)/64),Math.floor((p.y+12288)/64)];
 const valid=(x,y)=>x>=0&&y>=0&&x<384&&y<384&&walkData[y*384+x];
 const open_at=p=>!!valid(...cell(p));
 const pos=(x,y)=>Vector2(x*64-14304,y*64-12256);
 function snap(p){
  if(open_at(p))return p;
  let [x,y]=cell(p.clamp(Vector2(-12288,-9856),Vector2(9472,9856)));
  for(let r=0;r<220;r++)for(let i=-r;i<=r;i++)for(let [u,v] of [[x+i,y-r],[x+i,y+r],[x+r,y+i],[x-r,y+i]])if(valid(u,v))return pos(u,v);
  return Vector2.ZERO
 }
 const count=384*384,cost=new Float32Array(count),prev=new Int32Array(count),done=new Uint8Array(count);
 function route(p,q){
  const end=snap(q),[x1,y1]=cell(snap(p)),[x2,y2]=cell(end),start=x1+y1*384,goal=x2+y2*384;
  if(start===goal)return [end];
  const heap=[],scores=[];
  function put(id,value){
   let j=heap.length;
   while(j){let k=(j-1)>>1;if(scores[k]<=value)break;heap[j]=heap[k];scores[j]=scores[k];j=k}
   heap[j]=id;scores[j]=value
  }
  function pop(){
   let id=heap[0],last=heap.pop(),value=scores.pop(),j=0;
   if(heap.length){while(j*2+1<heap.length){let k=j*2+1;if(k+1<heap.length&&scores[k+1]<scores[k])k++;if(scores[k]>=value)break;heap[j]=heap[k];scores[j]=scores[k];j=k}
    heap[j]=last;scores[j]=value}
   return id
  }
  cost.fill(Infinity);cost[start]=0;done.fill(0);put(start,0);
  while(heap.length){
   let id=pop();if(done[id])continue;done[id]=1;
   if(id===goal)break;
   let x=id%384,y=(id/384)|0;
   for(let u=-1;u<=1;u++)for(let v=-1;v<=1;v++){
    let n=id+u+384*v;
    if(done[n]||!walkData[n]||u&&v&&(!walkData[id+u]||!walkData[id+384*v]))continue;
    let c=cost[id]+(u&&v?1.414214:1);
    if(cost[n]<=c)continue;
    cost[n]=c;prev[n]=id;
    let dx=abs(x+u-x2),dy=abs(y+v-y2);
    put(n,c+max(dx,dy)+.41421356*min(dx,dy))
   }
  }
  if(!done[goal])return [p];
  const out=[end];
  for(let a=goal,b=prev[a];b!==start;a=b,b=prev[a])if(a-b!==b-prev[b])out.push(pos(b%384,(b/384)|0));
  return out.reverse()
 }
 return {snap,route,open_at}
}};
