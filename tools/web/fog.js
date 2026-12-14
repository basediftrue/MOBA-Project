// Same grid, feathered sight radius, tree line of sight and memory as scripts/fog.gd.
let sightData,forestsKnown=false;
const Fog={new(){
 const n=384, memory=new Uint8Array(n*n).fill(221),mask=memory.slice(),brushes=new Map();
 let staticCount=-1,base=null,dirty=true,layer,paint,pixels,seen=new Uint8Array(0);
 return {
  begin(count){
   dirty=true;
   if(count===staticCount){mask.set(base);return false}
   if(!forestsKnown&&sightData){forestsKnown=true;for(let i=0;i<n*n;i++)if(sightData[i]===1&&memory[i]>139)memory[i]=139}
   staticCount=count;base=null;mask.set(memory);return true
  },
  freeze(){base=mask.slice()},
  // Nearest cells first, each with the parent cell one step back toward the
  // viewer. Trees in sightData stop sight past them. Mirrors scripts/fog.gd.
  reveal(p,radius){
   const x=floori((p.x+14336)/64),y=floori((p.y+12288)/64);
   if(!brushes.has(radius)){
    const extent=ceili((radius+210)/64),cells=[],index=new Map(),near=v=>v<0?-Math.round(-v):Math.round(v);
    for(let dy=-extent;dy<=extent;dy++)for(let dx=-extent;dx<=extent;dx++){
     const t=clampf((Math.hypot(dx,dy)*64-radius+210)/420,0,1);
     if(t<1)cells.push([Math.max(Math.abs(dx),Math.abs(dy)),dx*dx+dy*dy,dx,dy,near(221*t*t*(3-2*t))])
    }
    cells.sort((a,b)=>a[0]-b[0]||a[1]-b[1]||a[3]-b[3]||a[2]-b[2]);
    cells.forEach((c,k)=>index.set(c[2]+','+c[3],k));
    const b=new Int32Array(cells.length*4);
    cells.forEach((c,k)=>{
     const d=c[0];
     b.set([c[2],c[3],c[4],d>0?index.get(near(c[2]*(d-1)/d)+','+near(c[3]*(d-1)/d)):-1],k*4)
    });
    brushes.set(radius,b)
   }
   const brush=brushes.get(radius),count=brush.length/4;
   if(seen.length<count)seen=new Uint8Array(count);
   for(let k=0;k<count;k++){
    const o=k*4,par=brush[o+3];
    const ps=par>=0?seen[par]:1;
    if(ps===0||ps===3){seen[k]=0;continue}
    const xx=x+brush[o],yy=y+brush[o+1];
    if(xx<0||xx>=n||yy<0||yy>=n){seen[k]=0;continue}
    const i=yy*n+xx,v=brush[o+2];
    // A diagonal step between two trees that touch at the corners is sealed.
    if(par>=0&&sightData){const px=brush[par*4],py=brush[par*4+1];if(px!==brush[o]&&py!==brush[o+1]&&sightData[(y+py)*n+xx]===1&&sightData[yy*n+x+px]===1){seen[k]=0;continue}}
    if(par>=0&&sightData&&sightData[i]===1)seen[k]=ps===2?3:2;
    else if(ps===2){seen[k]=0;continue}
    else seen[k]=1;
    if(v<mask[i])mask[i]=v;
    if(v<100&&memory[i]>139){memory[i]=139;if(base&&base[i]>139)base[i]=139}
   }
  },
  blocks_sight(p){const x=floori((p.x+14336)/64),y=floori((p.y+12288)/64);return x>=0&&y>=0&&x<n&&y<n&&!!sightData&&sightData[y*n+x]===1},
  sample(p){const x=floori((p.x+14336)/64),y=floori((p.y+12288)/64);return x<0||y<0||x>=n||y>=n?221:mask[y*n+x]},
  texture(){
   if(!layer){
    layer=document.createElement('canvas');layer.width=layer.height=n;paint=layer.getContext('2d');pixels=paint.createImageData(n,n);
    const d=pixels.data;for(let i=0;i<d.length;i+=4){d[i]=4;d[i+1]=10;d[i+2]=25}
   }
   if(dirty){for(let i=0;i<mask.length;i++)pixels.data[4*i+3]=mask[i];paint.putImageData(pixels,0,0);dirty=false}
   return layer
  }
 }
}};
