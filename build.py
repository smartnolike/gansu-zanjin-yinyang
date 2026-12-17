"""Run python build.py windows or python build.py mac."""
from pathlib import Path
import json,sys,os,struct,subprocess,shutil,plistlib
from PIL import Image
os.chdir(Path(__file__).resolve().parent)
name='甘肃攒劲阴阳'
a=Path('assets')
d=Path('build');d.mkdir(exist_ok=True)
seq=json.loads((a/'seq.json').read_text())
icon=Image.open('avatar.png').resize((256,256),Image.Resampling.LANCZOS)
def run(*args): subprocess.run(args,check=True)
if sys.argv[1]=='mac':
    p=d/(name+'.app')/'Contents'
    (p/'MacOS').mkdir(parents=True,exist_ok=True)
    shutil.copytree(a,p/'Resources',dirs_exist_ok=True)
    icon.save(p/'Resources'/'avatar.icns')
    (p/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleName=name,CFBundleExecutable='Pet',CFBundleIconFile='avatar',CFBundleIdentifier='local.gansu.zanjin.yinyang',CFBundleShortVersionString='0.7',CFBundleVersion='7',CFBundlePackageType='APPL',LSUIElement=True,NSHighResolutionCapable=True)))
    run('clang','-fobjc-arc','-framework','Cocoa','mac.m','-o',p/'MacOS'/'Pet')
    run('codesign','--force','--sign','-',p.parent)
    sys.exit()
assert sys.argv[1]=='windows'
icon.save(d/'avatar.ico',sizes=[(i,i) for i in (16,24,32,48,64,128,256)])
keys=['idle','kang','wave','think']+['q'+str(n) for n in range(14)]
with (d/'data.h').open('w') as h,(d/'data.bin').open('wb') as b:
    def array(n,lines):
        print('static const int '+n+'[][2]={'+','.join('{%d,%d}'%tuple(x) for x in lines)+'};',file=h)
    # Top-down premultiplied BGRA for UpdateLayeredWindow.
    images=[]
    for i in range(max(f for track in seq.values() for f,t in track)+1):
        im=Image.open(a/f'{i}.png')
        w=403 if im.width>460 else 224
        images.append((b.tell(),w))
        r,g,blue,alpha=im.resize((w,224),Image.Resampling.LANCZOS).convert('RGBa').split()
        b.write(Image.merge('RGBA',(blue,g,r,alpha)).tobytes())
    array('images',images)
    frames=[];actions=[];audio=[]
    for k in keys:
        actions.append((len(frames),len(seq[k])))
        frames.extend(seq[k])
        audio.append((b.tell(),{'wave':200,'think':1350}.get(k,0)))
        if k!='idle':b.write((a/(k+'.wav')).read_bytes())
    array('actions',actions);array('audio',audio);array('frames',frames)
(d/'pet.rc').write_text('1 ICON "avatar.ico"\n2 RCDATA "data.bin"\n')
os.environ['ZIG_GLOBAL_CACHE_DIR']=str(d.resolve()/'zig-cache')
zig=[sys.executable,'-m','ziglang']
os.chdir(d)
run(*zig,'rc','pet.rc','pet.res')
run(*zig,'cc','-target','x86_64-windows-gnu','-Os','-s','-Wl,--subsystem,windows','../windows.c','pet.res','-luser32','-lgdi32','-lwinmm','-o',name+'.exe')
