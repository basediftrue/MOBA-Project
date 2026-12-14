"""Render a terrain-only tactical chart from source grid data. No screen captures."""
from pathlib import Path
import zlib,struct
base=Path(__file__).resolve().parents[1]
cells=(base/'art/walk.bin').read_bytes()
source=(base/'tools/surface.dat').read_bytes()
def chunk(k,b):
 return struct.pack('>I',len(b))+k+b+struct.pack('>I',zlib.crc32(k+b))
data=bytearray()
for j in range(76,692):
 data.append(0)
 for i in range(64,744):
  h=source[j*768+i];open_=cells[j//2*384+i//2]
  col=(25,58,87) if not h else (36,69,36) if not open_ else (87,132,55) if i<448 else (137,130,56)
  if h and not open_ and i<185:col=(76,90,59)
  if open_ and (abs(abs(i-448)-abs(j-384))<10 and abs(i-448)<158 or abs(j-384)<10 and 95<abs(i-448)<251):col=(187,158,100)
  if not h and source[j*768+i+1]:col=(92,149,150)
  f=((i*176+j*311+i*j*13)%17)-8
  data.extend(max(0,c+f) for c in col)
img=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',680,616,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data,9))+chunk(b'IEND',b'')
(base/'art/chart.png').write_bytes(img)
