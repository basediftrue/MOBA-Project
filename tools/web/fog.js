// Same grid, feathered sight radius and memory as scripts/fog.gd.
const Fog={new(){
 const n=384, memory=new Uint8Array(n*n).fill(221),mask=memory.slice(),brushes=new Map();
 let staticCount=-1,base=null,dirty=true,layer,paint,pixels;
 return {
  begin(count){
   dirty=true;
   if(count===staticCount){mask.set(base);return false}
   staticCount=count;base=null;mask.set(memory);return true
  },
  freeze(){base=mask.slice()},
  reveal(p,radius){
   const x=floori((p.x+14336)/64),y=floori((p.y+12288)/64);
   if(!brushes.has(radius)){
    const extent=ceili((radius+210)/64),b=[];
    for(let dy=-extent;dy<=extent;dy++)for(let dx=-extent;dx<=extent;dx++){
     const t=clampf((Math.hypot(dx,dy)*64-radius+210)/420,0,1);
     if(t<1)b.push(dx,dy,round(221*t*t*(3-2*t)))
    }
    brushes.set(radius,b)
   }
   const brush=brushes.get(radius);
   for(let k=0;k<brush.length;k+=3){
    const xx=x+brush[k],yy=y+brush[k+1],v=brush[k+2];
    if(xx<0||xx>=n||yy<0||yy>=n)continue;
    const i=yy*n+xx;
    if(v<mask[i])mask[i]=v;
    if(v<100&&memory[i]>139){memory[i]=139;if(base&&base[i]>139)base[i]=139}
   }
  },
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
