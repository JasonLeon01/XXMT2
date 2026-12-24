"""Read sprite placement, frame labels and sound IDs from the supplied SWF."""
from pathlib import Path
import struct,zlib
def tags(data,i):
    while i+2<=len(data):
        a=struct.unpack_from('<H',data,i)[0];i+=2
        size=a&63
        if size==63:
            size=struct.unpack_from('<I',data,i)[0];i+=4
        yield a>>6,data[i:i+size];i+=size
        if not a>>6: break
def u(data,i=0):return int.from_bytes(data[i:i+2],'little')
data=Path('Reference/xxmt2/mting.swf').read_bytes()
body=zlib.decompress(data[8:])
main=list(tags(body,(5+4*(body[0]>>3)+7)//8+4))
sprites={u(d):list(tags(d,4)) for k,d in main if k==39}
def frames(items):
    n=1
    for k,d in items:
        yield n,k,d
        if k==1:n+=1
if __name__=='__main__':
    for num,stream in [(0,main),*sprites.items()]:
        evt=[(n,d.rstrip(b'\0').decode('utf8','ignore') if k==43 else u(d)) for n,k,d in frames(stream) if k in [43,15]]
        if len(evt)>5 or num in [0,4140,467,3685]: print(num,str(evt)[:490])
