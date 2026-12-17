#define UNICODE
#define _UNICODE
#include <windows.h>
#include <mmsystem.h>
#include <stdlib.h>
#include <string.h>
#include "build/data.h"

static HWND pet;
static const BYTE *data;
static POINT pos,down,initial;
static int mode,last,frame=-1,drag,moving,muted,shuffle,sounded;
static ULONGLONG start;
static const WCHAR *labels[]={
 L"盘腿待机",L"上炕拍脚",L"挥手打招呼",L"掐指一算",
 L"你急啥哩？",L"船到桥头自然直",L"别给自己太大压力",L"车灯和全程",L"不要焦虑，不要内耗",
 L"给红霞吹牛-1 · 人生的剧本",L"给红霞吹牛-2 · 吃想吃的饭，见想见的人",L"给红霞吹牛-3 · 人这一生",L"给红霞吹牛-4 · 坦然接受，顺其自然",L"给红霞吹牛-5 · 命里有时终须有",L"给红霞吹牛-6 · 这个世界只来一次",L"给红霞吹牛-7 · 一砖一瓦，爱恨情仇",L"给红霞吹牛-8 · 人生是一次减法",L"给红霞吹牛-9 · 平静地过，开心地笑"};
#define COUNT (sizeof(actions)/sizeof(actions[0]))
_Static_assert(COUNT==sizeof(labels)/sizeof(labels[0]),"menu mismatch");
static void draw(int n){
 if(frame==n)return;
 frame=n;
 SIZE size={images[n][1],224};
 POINT zero={0},at=pos;
 MONITORINFO mi={sizeof(mi)};
 if(GetMonitorInfo(MonitorFromPoint(pos,MONITOR_DEFAULTTONEAREST),&mi)){
  at.x=max(mi.rcWork.left,min(at.x,mi.rcWork.right-size.cx));
  at.y=max(mi.rcWork.top,min(at.y,mi.rcWork.bottom-size.cy));
 }
 BITMAPINFO bi={0};
 bi.bmiHeader=(BITMAPINFOHEADER){sizeof(BITMAPINFOHEADER),size.cx,-224,1,32,BI_RGB};
 HDC dc=CreateCompatibleDC(NULL);
 void *bits=NULL;
 HBITMAP bmp=CreateDIBSection(dc,&bi,DIB_RGB_COLORS,&bits,NULL,0);
 if(!bmp){DeleteDC(dc);return;}
 memcpy(bits,data+images[n][0],size.cx*224*4);
 HGDIOBJ old=SelectObject(dc,bmp);
 BLENDFUNCTION blend={AC_SRC_OVER,0,255,AC_SRC_ALPHA};
 UpdateLayeredWindow(pet,NULL,&at,&size,dc,&zero,0,&blend,ULW_ALPHA);
 SelectObject(dc,old);DeleteObject(bmp);DeleteDC(dc);
}
static void play(int n){
 PlaySoundW(NULL,NULL,0);
 mode=n;if(n)last=n;
 start=GetTickCount64();sounded=0;
 draw(frames[actions[n][0]][0]);
}
static void tick(void){
 ULONGLONG t=GetTickCount64()-start;
 if(!mode && shuffle){
  if(t>=2000){int next;do next=1+rand()%(COUNT-1);while(next==last);play(next);}
  return;
 }
 if(mode&&!sounded&&t>=audio[mode][1]){
  sounded=1;
  if(!muted)PlaySoundW((LPCWSTR)(data+audio[mode][0]),NULL,SND_MEMORY|SND_ASYNC|SND_NODEFAULT);
 }
 for(int j=0;j<actions[mode][1];j++){
  const int *f=frames[actions[mode][0]+j];
  if(t<f[1]){draw(f[0]);return;}
  t-=f[1];
 }
 play(0);
}
static void menu(void){
 HMENU m=CreatePopupMenu();POINT cursor;GetCursorPos(&cursor);
 for(int i=0;i<COUNT;i++){
  if(i==4||i==9){
   AppendMenu(m,MF_SEPARATOR,0,NULL);
   AppendMenu(m,MF_GRAYED,0,i==4?L"柳师语录":L"红霞登场");
  }
  AppendMenu(m,MF_STRING,100+i,labels[i]);
 }
 AppendMenu(m,MF_SEPARATOR,0,NULL);
 AppendMenu(m,MF_STRING,1,muted?L"打开原声":L"静音");
 AppendMenu(m,MF_STRING,2,shuffle?L"关闭随机动作":L"开启随机动作（间隔 2 秒）");
 AppendMenu(m,MF_STRING,3,L"退出桌宠");
 SetForegroundWindow(pet);
 int cmd=TrackPopupMenu(m,TPM_RETURNCMD|TPM_RIGHTBUTTON,cursor.x,cursor.y,0,pet,NULL);
 DestroyMenu(m);
 if(cmd>=100&&cmd<100+COUNT)play(cmd-100);
 if(cmd==1){muted=!muted;if(muted)PlaySoundW(NULL,NULL,0);}
 if(cmd==2){shuffle=!shuffle;if(!mode)play(0);}
 if(cmd==3)DestroyWindow(pet);
}
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp){
 POINT pt;
 switch(msg){
 case WM_TIMER:tick();return 0;
 case WM_LBUTTONDOWN:{
  RECT rect;GetWindowRect(w,&rect);initial=(POINT){rect.left,rect.top};
  SetCapture(w);GetCursorPos(&down);drag=1;moving=0;return 0;}
 case WM_MOUSEMOVE:
  if(drag){
   GetCursorPos(&pt);int x=pt.x-down.x,y=pt.y-down.y;
   if(abs(x)+abs(y)>4)moving=1;
   if(moving){pos=(POINT){initial.x+x,initial.y+y};int n=frame;frame=-1;draw(n);}
  }return 0;
 case WM_LBUTTONUP:drag=0;ReleaseCapture();if(!moving)play(1);return 0;
 case WM_CAPTURECHANGED:drag=0;return 0;
 case WM_RBUTTONUP:menu();return 0;
 case WM_DESTROY:PostQuitMessage(0);return 0;
 }
 return DefWindowProc(w,msg,wp,lp);
}
int WINAPI WinMain(HINSTANCE h,HINSTANCE prev,LPSTR args,int show){
 SetProcessDPIAware();srand(GetTickCount());
 data=LockResource(LoadResource(h,FindResource(h,MAKEINTRESOURCE(2),RT_RCDATA)));
 if(!data)return 1;
 WNDCLASS wc={0};wc.hInstance=h;wc.lpfnWndProc=proc;wc.lpszClassName=L"GansuPet";
 wc.hIcon=LoadIcon(h,MAKEINTRESOURCE(1));wc.hCursor=LoadCursor(NULL,IDC_HAND);
 if(!RegisterClass(&wc))return 2;
 RECT area;SystemParametersInfo(SPI_GETWORKAREA,0,&area,0);
 pos=(POINT){area.right-244,area.bottom-236};
 pet=CreateWindowEx(WS_EX_TOPMOST|WS_EX_LAYERED|WS_EX_TOOLWINDOW,wc.lpszClassName,L"甘肃攒劲阴阳",WS_POPUP,pos.x,pos.y,224,224,NULL,NULL,h,NULL);
 if(!pet)return 3;
 play(0);ShowWindow(pet,SW_SHOWNOACTIVATE);SetTimer(pet,1,15,NULL);
 MSG msg;while(GetMessage(&msg,NULL,0,0)>0){TranslateMessage(&msg);DispatchMessage(&msg);}
 return 0;
}
