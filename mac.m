#import <Cocoa/Cocoa.h>
@interface Pet:NSImageView {
 NSDictionary *seq; NSMutableArray *images; NSSound *voice; NSString *mode; NSInteger idx,version; double startTime; BOOL mute,drag,random,isPair; NSPoint anchor; NSString *last; NSPoint start,origin;
}
-(void)play:(NSString*)key;
@end
@implementation Pet
-(BOOL)acceptsFirstMouse:(NSEvent*)e{return YES;}
-(void)mouseDown:(NSEvent*)e{start=NSEvent.mouseLocation;origin=self.window.frame.origin;drag=NO;}
-(void)mouseDragged:(NSEvent*)e{
 NSPoint pt=NSEvent.mouseLocation;
 CGFloat dx=pt.x-start.x,dy=pt.y-start.y;
 if(hypot(dx,dy)>3)drag=YES;
 if(drag)[self.window setFrameOrigin:NSMakePoint(origin.x+dx,origin.y+dy)];
}
-(void)mouseUp:(NSEvent*)e{if(!drag)[self play:@"kang"];else if(isPair)anchor=self.window.frame.origin;}
-(void)rightMouseDown:(NSEvent*)e{
 NSMenu *m=[NSMenu new];
 int i=0;
 for(NSString *s in @[@"上炕拍脚",@"挥手打招呼",@"掐指一算",@"盘腿待机",mute?@"打开原声":@"静音",random?@"关闭随机动作":@"开启随机动作（间隔 2 秒）",@"退出桌宠",@"你急啥哩？",@"船到桥头自然直",@"别给自己太大压力",@"车灯和全程",@"不要焦虑，不要内耗",@"给红霞吹牛-1 · 人生的剧本",@"给红霞吹牛-2 · 吃想吃的饭，见想见的人",@"给红霞吹牛-3 · 人这一生",@"给红霞吹牛-4 · 坦然接受，顺其自然",@"给红霞吹牛-5 · 命里有时终须有",@"给红霞吹牛-6 · 这个世界只来一次",@"给红霞吹牛-7 · 一砖一瓦，爱恨情仇",@"给红霞吹牛-8 · 人生是一次减法",@"给红霞吹牛-9 · 平静地过，开心地笑"]){

 if(i==12){[m addItem:NSMenuItem.separatorItem];[m addItem:[NSMenuItem sectionHeaderWithTitle:@"红霞登场"]];}
 if(i==7){[m addItem:NSMenuItem.separatorItem];[m addItem:[NSMenuItem sectionHeaderWithTitle:@"柳师语录 · 人声版"]];}
 NSMenuItem *item=[m addItemWithTitle:s action:@selector(choose:) keyEquivalent:@""];
 item.target=self;item.tag=i++;}
 [NSMenu popUpContextMenu:m withEvent:e forView:self];
}
-(void)choose:(NSMenuItem*)item{
 NSInteger n=item.tag;
 if(n>=7)[self play:[NSString stringWithFormat:@"q%ld",(long)n-7]];
 if(n<4)[self play:@[@"kang",@"wave",@"think",@"idle"][n]];
 if(n==4){mute=!mute;if(mute)[voice stop];}
 if(n==5){random=!random;if([mode isEqual:@"idle"])[self play:@"idle"];}
 if(n==6)[NSApp terminate:nil];
}
-(void)talk{
 double t=NSProcessInfo.processInfo.systemUptime-startTime;
 if(!mute && voice.playing)t=voice.currentTime;
 NSArray *a=seq[mode];double ms=0;
 for(NSArray *f in a){
 ms+=[f[1] doubleValue];
 if(ms>t*1000){
 self.image=images[[f[0] integerValue]];
 NSInteger v=version;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,12*NSEC_PER_MSEC),dispatch_get_main_queue(),^{if(v==self->version)[self talk];});
 return;
 }
 }
 [self play:@"idle"];
}
-(void)step{
 NSArray *a=seq[mode];
 if(idx>=a.count){
 if(![mode isEqual:@"idle"]){[self play:@"idle"];return;}
 idx=0;
 }
 NSArray *f=a[idx++];self.image=images[[f[0] integerValue]];
 NSInteger v=version;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,[f[1] integerValue]*NSEC_PER_MSEC),dispatch_get_main_queue(),^{if(v==self->version)[self step];});
}
-(void)play:(NSString*)key{
 NSBundle *b=NSBundle.mainBundle;
 if(!seq){
 seq=[NSJSONSerialization JSONObjectWithData:[NSData dataWithContentsOfFile:[b pathForResource:@"seq" ofType:@"json"]] options:0 error:nil];
 images=[NSMutableArray new];
 NSInteger count=28;for(NSArray *track in seq.allValues)for(NSArray *f in track)count=MAX(count,[f[0] integerValue]+1);
 for(int i=0;i<count;i++)[images addObject:[[NSImage alloc]initWithContentsOfFile:[b pathForResource:@(i).stringValue ofType:@"png"]]];
 }
 NSInteger v=++version;mode=key;idx=0;[voice stop];
 BOOL duo=[key hasPrefix:@"q"] && [[key substringFromIndex:1] integerValue]>=5;
 if(duo!=isPair){
 NSRect r=self.window.frame;NSRect bounds=self.window.screen.visibleFrame;
 if(duo){anchor=r.origin;r.size.width=403;r.origin.x=MIN(r.origin.x,NSMaxX(bounds)-403);}
 else{r.size.width=224;r.origin=anchor;}
 [self.window setFrame:r display:NO];isPair=duo;
 }
 if(![key isEqual:@"idle"])last=key;
 if(random && [key isEqual:@"idle"]){
 self.image=images[0];
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,2*NSEC_PER_SEC),dispatch_get_main_queue(),^{
 if(v!=self->version||!self->random)return;
 NSMutableArray *keys=[self->seq.allKeys mutableCopy]; [keys removeObject:@"idle"];
 if(self->last)[keys removeObject:self->last];
 [self play:keys[arc4random_uniform((uint32_t)keys.count)]];
 });
 return;
 }
 if([key hasPrefix:@"q"]){
 voice=[[NSSound alloc]initWithContentsOfFile:[b pathForResource:key ofType:@"wav"] byReference:NO];
 voice.volume=0.8;
 if(!mute)[voice play];
 startTime=NSProcessInfo.processInfo.systemUptime;
 [self talk];return;
 }
 [self step];
 if(!mute && ![key isEqual:@"idle"]){
 voice=[[NSSound alloc]initWithContentsOfFile:[b pathForResource:key ofType:@"wav"] byReference:NO];
 voice.volume=0.7;
 double t=[key isEqual:@"wave"]?.2:([key isEqual:@"think"]?1.35:0);
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,t*NSEC_PER_SEC),dispatch_get_main_queue(),^{if(v==self->version&&!self->mute)[self->voice play];});
 }
}
@end
int main(){@autoreleasepool{
 [NSApplication sharedApplication];[NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
 NSRect r=NSScreen.mainScreen.visibleFrame;
 NSWindow *w=[[NSWindow alloc]initWithContentRect:NSMakeRect(NSMaxX(r)-244,NSMinY(r)+12,224,224) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
 w.opaque=NO;w.backgroundColor=NSColor.clearColor;w.hasShadow=NO;w.level=NSFloatingWindowLevel;w.collectionBehavior=NSWindowCollectionBehaviorCanJoinAllSpaces|NSWindowCollectionBehaviorFullScreenAuxiliary;
 Pet *p=[[Pet alloc]initWithFrame:NSMakeRect(0,0,224,224)];p.imageScaling=NSImageScaleProportionallyUpOrDown;w.contentView=p;
 p.toolTip=@"单击拍脚 · 拖动换位置 · 右键听语录或退出";
 [w orderFrontRegardless];[p play:@"idle"];[NSApp run];
}return 0;}