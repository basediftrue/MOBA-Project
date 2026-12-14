"""Build the portable preview from the Godot project. Python 3.10+."""
import os
from pathlib import Path
os.chdir(Path(__file__).resolve().parents[2])
import ast,re,json,pathlib
from pathlib import Path
def exp(e):
 f=exp
 if isinstance(e,ast.Name):return e.id
 if isinstance(e,ast.Constant):return json.dumps(e.value,ensure_ascii=False)
 if isinstance(e,ast.Attribute):return f(e.value)+'.'+e.attr
 if isinstance(e,ast.Subscript):return f(e.value)+'['+f(e.slice)+']'
 if isinstance(e,ast.IfExp):return '('+f(e.test)+' ? '+f(e.body)+' : '+f(e.orelse)+')'
 if isinstance(e,ast.BinOp):
  a,b=f(e.left),f(e.right)
  op={ast.Add:'plus',ast.Sub:'diff',ast.Mult:'mul',ast.Div:'divi',ast.Mod:'rem'}[type(e.op)]
  return op+'('+a+', '+b+')'
 if isinstance(e,ast.BoolOp):return '('+(' && ' if isinstance(e.op,ast.And) else ' || ').join(map(f,e.values))+')'
 if isinstance(e,ast.UnaryOp):return ('(!' if isinstance(e.op,ast.Not) else '(-')+f(e.operand)+')'
 if isinstance(e,ast.Compare):
  a,b=f(e.left),f(e.comparators[0]);op=type(e.ops[0])
  if op in [ast.In,ast.NotIn]:return ('!' if op==ast.NotIn else '')+b+'.includes('+a+')'
  if op in [ast.Eq,ast.NotEq]:return ('!' if op==ast.NotEq else '')+'equals('+a+', '+b+')'
  return '('+a+{ast.Gt:' > ',ast.Lt:' < ',ast.GtE:' >= ',ast.LtE:' <= '}[op]+b+')'
 if isinstance(e,ast.Call):
  a=f(e.func); args=list(map(f,e.args))
  if isinstance(e.func,ast.Attribute):
   base,attr=f(e.func.value),e.func.attr
   if attr=='size':return base+'.length'
   if attr=='get':return '('+base+'['+args[0]+'] ?? '+args[1]+')'
   if attr=='merge':return 'Object.assign('+base+', '+args[0]+')'
   if attr=='append':a=base+'.push'
   if attr=='duplicate':a=base+'.slice'
   if attr=='remove_at':a=base+'.splice';args.append('1')
   if attr=='length':return base+'.mag()'
  return a+'('+', '.join(args)+')'
 if isinstance(e,ast.List):return '['+', '.join(map(f,e.elts))+']'
 if isinstance(e,ast.Dict):return '{'+', '.join(f(k)+': '+f(v) for k,v in zip(e.keys,e.values))+'}'
 raise ValueError(ast.dump(e))
def stmt(s,n=0):
 ind='  '*n
 block=lambda l:' {\n'+''.join(stmt(x,n+1) for x in l)+ind+'}'
 if isinstance(s,ast.FunctionDef):
  args=[a.arg for a in s.args.args]
  for i,e in enumerate(s.args.defaults):args[i-len(s.args.defaults)]+=' = '+exp(e)
  txt='function '+s.name+'('+', '.join(args)+')'+block(s.body)
 elif isinstance(s,ast.Assign):
  name=exp(s.targets[0])
  txt=('let ' if name.startswith('declare_') else '')+name.removeprefix('declare_')+' = '+exp(s.value)+';'
 elif isinstance(s,ast.AugAssign):
  txt=exp(s.target)+' = '+exp(ast.BinOp(s.target,s.op,s.value))+';'
 elif isinstance(s,ast.Expr):txt=exp(s.value)+';'
 elif isinstance(s,ast.Return):txt='return'+(' '+exp(s.value) if s.value else '')+';'
 elif isinstance(s,ast.For):txt='for (let '+exp(s.target)+' of items('+exp(s.iter)+'))'+block(s.body)
 elif isinstance(s,ast.If):txt='if ('+exp(s.test)+')'+block(s.body)+(' else'+block(s.orelse) if s.orelse else '')
 elif isinstance(s,ast.Break):txt='break;'
 elif isinstance(s,ast.Continue):txt='continue;'
 elif isinstance(s,ast.Match):
  txt='switch ('+exp(s.subject)+') {\n'
  for case in s.cases:
   for p in case.pattern.patterns if isinstance(case.pattern,ast.MatchOr) else [case.pattern]:
    txt+=ind+'  case '+exp(p.value)+':\n'
   txt+=ind+'  '+block(case.body)+' break;\n'
  txt+=ind+'}'
 else:raise ValueError(ast.dump(s))
 return ind+txt+'\n'
def emit(which):
 raw=Path('scripts/'+which+'.gd').read_text(encoding='utf-8')
 raw=re.sub(r'(?m)^extends .*','',raw)
 raw=re.sub(r'(?m)^func ','def ',raw)
 raw=re.sub(r'(?m)^(\s*)(?:var|const) (\w+)\s*$',r'\1declare_\2 = null',raw)
 raw=re.sub(r'(?m)^(\s*)(?:var|const) (\w+)\s*=',r'\1declare_\2 =',raw)
 raw=raw.replace('def _init(options = {}):','def _init(options = {}):').replace('func _draw()', 'def _draw()')
 raw=re.sub(r'(?m)^(\t\t)("[a-z]+"(?:,"[a-z]+")?):$',lambda m:m[1]+"case "+m[2].replace(",","|")+":",raw)
 tree=ast.parse(raw)
 vars=[s.targets[0].id.removeprefix('declare_') for s in tree.body if isinstance(s,ast.Assign)]
 fns=[s.name for s in tree.body if isinstance(s,ast.FunctionDef)]
 text='function '+('Match(options = {})' if which=='rules' else 'Painter(controller)')+' {\n'+''.join(stmt(s,1) for s in tree.body)
 text+=('  _init(options);\n' if which=='rules' else '  a = controller;\n')
 text+='  return {'+', '.join(fns)+',\n'+',\n'.join('    get '+v+'(){return '+v+'}, set '+v+'(value){'+v+'=value}' for v in vars)+'\n  };\n}\n'
 return text.replace('preload("res://scripts/fog.gd")','Fog').replace('preload("res://scripts/nav.gd")','Grid').replace('"pos": pos, "hp":','"pos": Vector2(pos.x,pos.y), "hp":')
for which in ['rules','painter']:
 Path('tools/web/'+which+'.js').write_text(emit(which),encoding='utf-8')

from pathlib import Path as P
from base64 import b64encode
import gzip
def data(s):
 raw=(P('art')/s).read_bytes()
 return b64encode(gzip.compress(raw,compresslevel=5,mtime=0) if s=='arena.bin' else raw).decode()
def resource(s):
 return (P('art')/s).read_text(encoding='utf-8')
script='\n'.join((P('tools/web')/(s+'.js')).read_text(encoding='utf-8') for s in ['runtime','stage','nav','fog','rules','painter','input'])
html='''<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Project OPA | Over Powered Arena</title>
<style>
@font-face{font-family:GladeUI;font-style:normal;font-weight:700;src:url("data:font/ttf;base64,UI_FONT") format("truetype")}
@font-face{font-family:GladeTitle;font-style:normal;font-weight:700;src:url("data:font/ttf;base64,TITLE_FONT") format("truetype")}
*{box-sizing:border-box}
body,html{background:#030e12;margin:0;height:100%;width:100%;overflow:hidden;font-family:GladeUI,sans-serif;color:#e5d496;font-weight:700}
main{height:100%;width:100%;display:grid;place-items:center}
canvas{display:block;width:min(100vw,177.7777778vh);height:auto;outline:none;touch-action:none;user-select:none;cursor:crosshair}
#loading{position:fixed;inset:0;display:grid;place-items:center;pointer-events:none;font:700 26px GladeTitle,serif;letter-spacing:.05em}
</style></head>
<body><main><canvas id="field" width="1440" height="810" aria-label="Project OPA. Choose a hero and press Enter. Press T for solo practice. Right-click to move."></canvas></main>
<div id="loading" role="status">Entering the glade…</div>
<noscript>This game requires JavaScript. Download the file and open it locally in Chrome, Edge or Firefox.</noscript>
<script>
(()=>{
GAME_SCRIPT
async function ready(){
 const decoded=atob("ARENA_BYTES"),packed=new Uint8Array(decoded.length);
 for(let i=0;i<decoded.length;i++)packed[i]=decoded.charCodeAt(i);
 walkData=Uint8Array.from(atob("WALK_BYTES"),c=>c.charCodeAt(0));
 sightData=Uint8Array.from(atob("SIGHT_BYTES"),c=>c.charCodeAt(0));
 reset();
 const stream = new Blob([packed]).stream().pipeThrough(new DecompressionStream("gzip"));
 a.stage=stage3D(new Uint8Array(await new Response(stream).arrayBuffer()));
 const data={'goods.png':'data:image/png;base64,GOODS_PNG','runes.png':'data:image/png;base64,RUNE_PNG','chart.png':'data:image/png;base64,MAP_PNG','glade.png':'data:image/png;base64,FIELD_PNG','champions.png':'data:image/png;base64,UNITS_PNG'};
 await Promise.all(Object.entries(data).map(([key,url])=>new Promise((resolve,reject)=>{
   const img=new Image();images[key]=img;img.onload=resolve;img.onerror=reject;img.src=url
 })));
 await Promise.allSettled([document.fonts.load('bold 16px GladeUI'),document.fonts.load('bold 25px GladeTitle')]);
 document.getElementById('loading').remove();
 begin()
}
ready().catch(e=>{console.error(e);const message=document.getElementById('loading');if(message)message.innerText='Open the downloaded file in a desktop browser to play.'});
})();
</script>
<!-- Font acknowledgments
FONT_LICENSE
-->
</body></html>'''
for k,n in [('GOODS_PNG','goods.png'),('UI_FONT','NotoSans-Bold.ttf'),('TITLE_FONT','LiberationSerif-Bold.ttf'),('FIELD_PNG','glade.png'),('UNITS_PNG','champions.png'),('ARENA_BYTES','arena.bin'),('RUNE_PNG','runes.png'),('MAP_PNG','chart.png'),('WALK_BYTES','walk.bin'),('SIGHT_BYTES','sight.bin')]:
 html=html.replace(k,data(n))
html=html.replace('GAME_SCRIPT',script).replace('FONT_LICENSE',(resource('Sans-License.txt')+'\n'+resource('Serif-License.txt')).replace('--','—'))
P('../ProjectOPA-Phase4.html').write_text(html,encoding='utf-8')
