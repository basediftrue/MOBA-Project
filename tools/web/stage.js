const atan2=Math.atan2,EYE=[1,0,0,0,1,0,0,0,1];
// Rotation matrix, row by row, for yaw about Y, then pitch about X, then roll about Z (as in Godot).
function euler3(y,p,r){const cy=Math.cos(y),sy=Math.sin(y),cp=Math.cos(p),sp=Math.sin(p),cr=Math.cos(r),sr=Math.sin(r);
 return [cy*cr+sy*sp*sr,-cy*sr+sy*sp*cr,sy*cp,cp*sr,cp*cr,-sp,-sy*cr+cy*sp*sr,sy*sr+cy*sp*cr,cy*cp]}
function stage3D(bytes){
 const source = new DataView(bytes.buffer), solids={}, terrain=[];
 let offset=4;
 for(let i=0;i<source.getUint32(0,true);i++){
  const name=String.fromCharCode(...bytes.subarray(offset,offset+24)).split('\x00')[0];
  const count=source.getUint32(offset+24,true);
  offset+=28;
  const mesh={name,count,offset};
  if(name.startsWith('land_')){let [,x,y]=name.split('_');mesh.x=+x*1024+512;mesh.z=+y*1024+512;terrain.push(mesh)}
  solids[name]=mesh;offset+=count*40
 }
 let center,zoom;
 const layer=document.createElement('canvas');layer.width=1440;layer.height=810;
 let gl=null,draw,clear,finish;
 try{
  gl=layer.getContext("webgl",{alpha:false,antialias:true,preserveDrawingBuffer:true});
  if(!gl||!gl.createBuffer)throw new Error('Using the software 3D renderer');
  const prog=gl.createProgram();
  function compile(type,src){
   const sh=gl.createShader(type);gl.shaderSource(sh,src);gl.compileShader(sh);
   if(!gl.getShaderParameter(sh,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(sh));gl.attachShader(prog,sh)
  }
  compile(gl.VERTEX_SHADER,`attribute vec3 xyz;attribute vec3 rgb;uniform vec4 cam;uniform vec4 obj;uniform mat3 rot;varying vec3 shade;
  void main(){
   vec3 p=rot*xyz*obj.w;
   float x=p.x+obj.x-cam.x;
   float z=p.z+obj.z-cam.y;
   float y=p.y+obj.y;
   gl_Position=vec4(x*cam.z/720.,(90.0+(.6*y-.8*z)*cam.z)/405.,-(.8*y+.6*z)/4000.,1.);
   shade=rgb*cam.w;
  }`);
  compile(gl.FRAGMENT_SHADER,`precision mediump float;varying vec3 shade;void main(){gl_FragColor=vec4(shade,1.);}`);
  gl.linkProgram(prog);
  if(!gl.getProgramParameter(prog,gl.LINK_STATUS))throw new Error('shader link');
  gl.useProgram(prog);
  const position=gl.getAttribLocation(prog,'xyz'),color=gl.getAttribLocation(prog,'rgb'),
    cam=gl.getUniformLocation(prog,'cam'),obj=gl.getUniformLocation(prog,'obj'),rot=gl.getUniformLocation(prog,'rot');
  gl.enableVertexAttribArray(position);gl.enableVertexAttribArray(color);
  gl.enable(gl.DEPTH_TEST);gl.depthFunc(gl.LEQUAL);gl.clearColor(.08,.19,.23,1);
  for(let mesh of Object.values(solids)){
   let a=new Float32Array(mesh.count*18);
   for(let i=0;i<mesh.count;i++){
    let off=mesh.offset+i*40;
    for(let v=0;v<3;v++){
     let j=i*18+v*6;
     for(let k=0;k<3;k++){a[j+k]=source.getFloat32(off+12*v+4*k,true);a[j+3+k]=bytes[off+36+k]/255}
    }
   }
   mesh.buffer=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,mesh.buffer);gl.bufferData(gl.ARRAY_BUFFER,a,gl.STATIC_DRAW)
  }
  clear=()=>gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
  draw=(mesh,x,z,m,size,lift,flash)=>{
   gl.uniformMatrix3fv(rot,false,[m[0],m[3],m[6],m[1],m[4],m[7],m[2],m[5],m[8]]);
   gl.bindBuffer(gl.ARRAY_BUFFER,mesh.buffer);gl.vertexAttribPointer(position,3,gl.FLOAT,false,24,0);gl.vertexAttribPointer(color,3,gl.FLOAT,false,24,12);
   gl.uniform4f(cam,center.x,center.y,zoom,flash?1.45:1);gl.uniform4f(obj,x,lift,z,size);
   gl.drawArrays(gl.TRIANGLES,0,mesh.count*3)
  };
  finish=()=>ctx.drawImage(layer,0,0)
 }catch(e){
  // CPU fallback. Orthographic projection and a depth buffer for the same meshes.
  const img=ctx.createImageData(1440,810),pixels=new Uint32Array(img.data.buffer),depth=new Float32Array(1440*810);
  const px=new Float64Array(3),py=new Float64Array(3),pz=new Float64Array(3);
  clear=()=>{pixels.fill(0xff443221);depth.fill(-9999)};
  draw=(mesh,x,z,m,size,lift,flash)=>{
   const dx=x-center.x,dz=z-center.y;
   let end=mesh.offset+40*mesh.count;
   for(let off=mesh.offset;off<end;off+=40){
    for(let i=0;i<3;i++){
     let o=off+i*12,ox=source.getFloat32(o,true),oy=source.getFloat32(o+4,true),oz=source.getFloat32(o+8,true),yy=(m[3]*ox+m[4]*oy+m[5]*oz)*size+lift,rz=(m[6]*ox+m[7]*oy+m[8]*oz)*size+dz;
     px[i]=720+zoom*((m[0]*ox+m[1]*oy+m[2]*oz)*size+dx);py[i]=315+zoom*(.8*rz-.6*yy);pz[i]=.8*yy+.6*rz
    }
    let x0=max(0,Math.ceil(min(px[0],px[1],px[2]))), x1=min(1439,floori(max(px[0],px[1],px[2])));
    if(x0>x1)continue;
    let y0=max(0,Math.ceil(min(py[0],py[1],py[2]))),y1=min(809,floori(max(py[0],py[1],py[2])));
    if(y0>y1)continue;
    let A=px[1]-px[0],B=px[2]-px[0],C=py[1]-py[0],D=py[2]-py[0],det=A*D-B*C;
    if(abs(det)<.001)continue;
    let inv=1/det,du=D*inv,dv=-C*inv, sx=x0-px[0],vz=pz[2]-pz[0],uz=pz[1]-pz[0];
    let bright=flash?1.45:1;
    let color=0xff000000|(min(255,bytes[off+38]*bright)<<16)|(min(255,bytes[off+37]*bright)<<8)|min(255,bytes[off+36]*bright);
    for(let j=y0;j<=y1;j++){
     let sy=j-py[0],u=(sx*D-sy*B)*inv,v=(sy*A-sx*C)*inv,index=j*1440+x0;
     for(let k=x0;k<=x1;k++,u+=du,v+=dv,index++){
      if(u>=-1e-6&&v>=-1e-6&&u+v<=1.000001){
       let d=pz[0]+u*uz+v*vz;if(d>=depth[index]){depth[index]=d;pixels[index]=color}
      }
     }
    }
   }
  };
  finish=()=>ctx.putImageData(img,0,0)
 }
 // Tight orthographic portrait. Keep a small depth target independent of the scene camera.
 const pw=324,ph=264,portraitLayer=document.createElement('canvas');
 portraitLayer.width=pw;portraitLayer.height=ph;
 const pc=portraitLayer.getContext('2d')||ctx,buf=pc.createImageData(pw,ph);
 const rgba=new Uint32Array(buf.data.buffer),zbuf=new Float32Array(pw*ph);
 const X=[0,0,0],Y=[0,0,0],Z=[0,0,0];let previous='';
 function portrait(name,yaw,aim,width){
  const key=name+'/'+Math.round(yaw*160)+'/'+Math.round(aim*5);
  if(key===previous)return pc.canvas;
  previous=key;rgba.fill(0);zbuf.fill(-9999);
  const scale=pw/width,cs=Math.cos(yaw),sn=Math.sin(yaw);
  function render(n,lift){
   const mesh=solids[n];
   for(let off=mesh.offset;off<mesh.offset+mesh.count*40;off+=40){
    for(let v=0;v<3;v++){
     let o=off+12*v,x=source.getFloat32(o,true),y=source.getFloat32(o+4,true),z=source.getFloat32(o+8,true);
     X[v]=pw/2+(x*cs+z*sn)*scale;Y[v]=ph/2+(aim-y-lift)*scale;Z[v]=z*cs-x*sn;
    }
    let x0=Math.max(0,Math.ceil(Math.min(...X))),x1=Math.min(pw-1,Math.floor(Math.max(...X)));
    let y0=Math.max(0,Math.ceil(Math.min(...Y))),y1=Math.min(ph-1,Math.floor(Math.max(...Y)));
    if(x0>x1||y0>y1)continue;
    const A=X[1]-X[0],B=X[2]-X[0],C=Y[1]-Y[0],D=Y[2]-Y[0],det=A*D-B*C;
    if(Math.abs(det)<0.00001)continue;
    const col=0xff000000|bytes[off+36]|bytes[off+37]<<8|bytes[off+38]<<16;
    for(let py=y0;py<=y1;py++){
     let j=py*pw+x0,u=((x0-X[0])*D-(py-Y[0])*B)/det,v=((py-Y[0])*A-(x0-X[0])*C)/det;
     for(let px=x0;px<=x1;px++,j++,u+=D/det,v-=C/det){
      if(u<-.000001||v<-.000001||u+v>1.000001)continue;
      const d=Z[0]+(Z[1]-Z[0])*u+(Z[2]-Z[0])*v;
      if(d>=zbuf[j]){rgba[j]=col;zbuf[j]=d}
     }
    }
   }
  }
  if(name.startsWith('hero')&&solids['pose'+name.slice(-1)]){render('pose'+name.slice(-1),0);pc.putImageData(buf,0,0);return pc.canvas}
  render(name,0);
  if(name.startsWith('hero')){render('arm'+name.slice(-1)+'-1',46);render('arm'+name.slice(-1)+'1',46)}
  pc.putImageData(buf,0,0);
  return pc.canvas
 }
 return {
  portrait,
  begin_frame(c,s){center=c;zoom=s;if(a.drafting)return;clear();for(let mesh of terrain)if(abs(mesh.x-c.x)<720/s+785&&abs(mesh.z-c.y)<640/s+910)draw(mesh,0,0,EYE,1,0,false)},
  place(name,p,angle,size,lift,flash,pitch=0,roll=0){if(!a.drafting)draw(solids[name],p.x,p.y,euler3(angle,pitch,roll),size,lift+1.7,flash)},
  has_model(choice){return false},
  place_basis(name,p,m,size,lift,flash){if(!a.drafting)draw(solids[name],p.x,p.y,m,size,lift+1.7,flash)},
  finish_frame(){if(!a.drafting)finish()}
 }
}
