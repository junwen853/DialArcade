import { LengthMetricsUnit } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Arcade, Cabinet, LIBRARY, Screen } from '../game/Arcade';
import { paintBase, paintFront } from '../graphics/Face';
import { stampMaterial } from '../platform/Materials';
import { WatchServices } from '../platform/WatchServices';

@Entry
@Component
struct Index {
  private backgroundCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true), LengthMetricsUnit.PX);
  private playingCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true), LengthMetricsUnit.PX);
  private harborBuffer?: OffscreenCanvasRenderingContext2D;
  private harborSize: number = 0;
  private arcade: Arcade = new Arcade();
  private services?: WatchServices;
  private baseReady: boolean=false;private frontReady: boolean=false;private pageVisible: boolean=true;
  private backgroundKey: string='';private timer: number=-1;private previous: number=0;private activeFinger: number=-1;
  @StorageLink('dialForeground') @Watch('visibilityChanged') foreground: boolean=true;
  private covers: Resource[] = [$r('app.media.cover_pool'), $r('app.media.cover_space'),
    $r('app.media.cover_hockey'), $r('app.media.cover_pin'), $r('app.media.cover_golf'),
    $r('app.media.cover_tiles'), $r('app.media.cover_harbor'), $r('app.media.cover_gomoku'),
    $r('app.media.cover_reversi'), $r('app.media.cover_breakout')];
  @State private choice: number = 0;
  @State private mode: number=Screen.Home;
  @State private spoken: string='寸游，绒面台球';
  aboutToAppear(): void {
    const host=this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.services=new WatchServices(host);
    this.services.open(this.arcade);
    this.choice = this.arcade.selected;
  }
  aboutToDisappear(): void {
    this.pageVisible=false;this.stop();this.arcade.background();this.activeFinger=-1;
    this.harborBuffer=undefined;this.baseReady=false;this.frontReady=false;this.services?.close();
  }
  onPageShow(): void {this.pageVisible=true;this.refresh();}
  onPageHide(): void {this.pageVisible=false;this.suspend();}
  onBackPress(): boolean {const used=this.arcade.back();this.activeFinger=-1;this.refresh();return used;}
  private visibilityChanged(): void {if(this.foreground){this.refresh();} else {this.suspend();}}
  private stop(): void {if(this.timer>=0){clearInterval(this.timer);this.timer=-1;}this.previous=0;}
  private suspend(): void {this.services?.silence();this.stop();this.arcade.background();this.activeFinger=-1;this.backgroundKey='';}
  private frame(): void {
    const now=Date.now();const dt=(now-this.previous)/1000;this.previous=now;
    this.arcade.tick(dt);this.refresh();
  }
  private prepare(c: CanvasRenderingContext2D): void {
    const w=c.width;const h=c.height;const scale=Math.min(w,h)/360;
    c.save();c.clearRect(0,0,w,h);c.translate((w-scale*360)/2,(h-scale*360)/2);c.scale(scale,scale);
    c.beginPath();c.arc(180,180,180,0,Math.PI*2);c.clip();c.lineCap='round';c.lineJoin='round';
  }
  private refresh(): void {
    if(!this.pageVisible || !this.foreground || !this.baseReady || !this.frontReady){return;}
    const c=this.playingCtx;const bg=this.backgroundCtx;if(c.width<=0 || bg.width<=0){return;}
    const key=this.arcade.baseKey+'-'+bg.width+'-'+bg.height;
    if(this.backgroundKey!==key){
      this.prepare(bg);paintBase(bg,this.arcade,stampMaterial);bg.restore();this.backgroundKey=key;
    }
    if (this.arcade.screen === Screen.Play && this.arcade.selected === 6) {
      const size = Math.round(Math.min(c.width, c.height));
      if (!this.harborBuffer || this.harborSize !== size) {
        this.harborSize = size;
        this.harborBuffer = new OffscreenCanvasRenderingContext2D(size, size, new RenderingContextSettings(true), LengthMetricsUnit.PX);
      }
      // Present all ray-cast wall strips, sprites and HUD as one finished frame.
      const buffer = this.harborBuffer;
      buffer.setTransform(size/360, 0, 0, size/360, 0, 0);
      buffer.clearRect(0, 0, 360, 360);
      buffer.lineCap = 'round';
      buffer.lineJoin = 'round';
      paintFront(buffer, this.arcade, stampMaterial);
      const bitmap = buffer.transferToImageBitmap();
      c.transferFromImageBitmap(bitmap);
      bitmap.close();
    } else {
      this.harborBuffer=undefined;
      this.prepare(c);paintFront(c,this.arcade,stampMaterial);c.restore();
    }
    const mode=this.arcade.screen;const description=this.arcade.card.title+'，'+
      (mode===Screen.Play?this.arcade.scene.status():mode===Screen.Guide?this.arcade.card.guide.join('。'):mode===Screen.Finish?this.arcade.scene.summary:mode===Screen.Library?'游戏库':'寸游');
    if(this.choice!==this.arcade.selected){this.choice=this.arcade.selected;}
    if(this.mode!==mode){this.mode=mode;}if(this.spoken!==description){this.spoken=description;}
    this.services?.emit(this.arcade.takePulse(),this.arcade.takeCue(),this.arcade.data);
    if(this.arcade.live && this.timer<0){this.previous=Date.now();this.timer=setInterval(()=>{this.frame();},33);}
    else if(!this.arcade.live && this.timer>=0){this.stop();}
  }
  private input(e: TouchEvent): void {
    if(e.type===TouchType.Cancel){this.arcade.cancel();this.activeFinger=-1;this.refresh();return;}
    if(!this.frontReady){return;}
    const touches=e.changedTouches.length>0?e.changedTouches:e.touches;
    for(let i=0;i<touches.length;i++){
      const p=touches[i];const c=this.playingCtx;const scale=Math.min(c.width,c.height)/360;
      if(scale<=0){return;}
      const x=(this.getUIContext().vp2px(p.x)-(c.width-scale*360)/2)/scale;const y=(this.getUIContext().vp2px(p.y)-(c.height-scale*360)/2)/scale;
      if(e.type===TouchType.Down && this.activeFinger===-1){this.activeFinger=p.id;this.arcade.down(x,y);}
      else if(p.id===this.activeFinger){
        if(e.type===TouchType.Move){this.arcade.move(x,y);}
        else if(e.type===TouchType.Up){this.arcade.up(x,y);this.activeFinger=-1;}
      }
    }
    this.refresh();
  }
  private tap(x: number,y: number): void {this.arcade.down(x,y);this.arcade.up(x,y);this.refresh();}
  private isHome(): boolean { return this.mode === Screen.Home; }
  private isLibrary(): boolean { return this.mode === Screen.Library; }
  private isGuide(): boolean { return this.mode === Screen.Guide; }
  private isPlaying(): boolean { return this.mode === Screen.Play; }
  private isPaused(): boolean { return this.mode === Screen.Pause; }
  @Builder
  accessibleControls() {
    Column() {
      Text(this.spoken)
      if (this.isHome()) {
        Button('游戏库').onClick(()=>this.tap(180,42))
        Button('上一个游戏').onClick(()=>this.tap(48,184))
        Button('下一个游戏').onClick(()=>this.tap(312,184))
        Button('开玩').onClick(()=>this.tap(180,284))
      } else if (this.isLibrary()) {
        ForEach(LIBRARY, (item: Cabinet, index: number) => {
          Button(item.title).onClick(()=>{this.arcade.openCabinet(index);this.refresh();})
        }, (item: Cabinet): string => item.title)
        Button('上一页').onClick(()=>this.tap(124,309))
        Button('下一页').onClick(()=>this.tap(236,309))
        Button('返回封面').onClick(()=>this.tap(180,42))
      } else if (this.isGuide()) {
        Button('确认玩法').onClick(()=>this.tap(180,281))
      } else if (this.isPlaying()) {
        Button('暂停').onClick(()=>this.tap(247,41))
      } else if (this.isPaused()) {
        Button('继续游戏').onClick(()=>this.tap(180,151))
        Button('查看玩法').onClick(()=>this.tap(124,203))
        Button('选游戏').onClick(()=>this.tap(236,203))
        Button('切换声音').onClick(()=>this.tap(127,264))
        Button('切换振动').onClick(()=>this.tap(233,264))
        Button('调节触感强度').onClick(()=>this.tap(180,307))
      } else {
        Button('再玩一局').onClick(()=>this.tap(180,239))
        Button('选游戏').onClick(()=>this.tap(180,290))
      }
    }
  }
  build(){
    Stack(){
      Image(this.covers[this.choice]).width('100%').height('100%')
        .objectFit(ImageFit.Cover).translate({ y: '-10.3%' })
        .visibility(this.isPlaying() || this.isLibrary() ? Visibility.Hidden : Visibility.Visible)
        .interpolation(ImageInterpolation.Medium).draggable(false).hitTestBehavior(HitTestMode.None)
      Canvas(this.backgroundCtx).width('100%').height('100%')
        .onReady(()=>{this.baseReady=true;this.backgroundKey='';this.refresh();})
        .hitTestBehavior(HitTestMode.None)
      Canvas(this.playingCtx).width('100%').height('100%')
        .onReady(()=>{this.frontReady=true;this.backgroundKey='';this.refresh();})
    }
    .id('arcadeDial').width('100%').height('100%').backgroundColor('#0c0d10').borderRadius('50%').clip(true)
    .focusable(true).defaultFocus(true)
    .onAppear(()=>{this.getUIContext().getFocusController().requestFocus('arcadeDial');})
    .onAreaChange(()=>{this.backgroundKey='';this.refresh();})
    .onDigitalCrown((e: CrownEvent)=>{
      if(e.action===CrownAction.BEGIN){this.arcade.resetCrown();}
      if(e.degree!==0){this.arcade.crown(e.degree);this.refresh();}
      e.stopPropagation();
    })
    .onTouch((e: TouchEvent)=>this.input(e))
    .accessibilityVirtualNode(this.accessibleControls)
  }
}
