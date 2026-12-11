param([string]$src, [string]$outDir, [double]$scale = 1.12, [int]$margin = 30)
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class Logo3 {
  public static int W, H, PH; public static byte[] G; public static float[] T1, T2; public static int cx;
  public static string Log = "";
  // Oryginalne litery przenoszone na symetryczny łuk (warp biegunowy), grafika bez zmian.
  public static void Run(string src, double scale, int margin, string outWhite, string outBlack) {
    Bitmap b0 = new Bitmap(src); W=b0.Width; H=b0.Height; PH=H+300;
    Bitmap s = new Bitmap(W, H, PixelFormat.Format32bppArgb);
    using (Graphics g = Graphics.FromImage(s)) g.DrawImage(b0,0,0,W,H);
    BitmapData d = s.LockBits(new Rectangle(0,0,W,H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    byte[] px = new byte[d.Stride*H]; Marshal.Copy(d.Scan0,px,0,px.Length); s.UnlockBits(d);
    byte[] A = new byte[W*H];
    for (int y=0;y<H;y++) for (int x=0;x<W;x++){ int i=y*d.Stride+x*4; double L=0.114*px[i]+0.587*px[i+1]+0.299*px[i+2]; double a=(190-L)/110.0; if(a<0)a=0; if(a>1)a=1; A[y*W+x]=(byte)(a*255); }
    int[] lab=new int[W*H]; int[] q=new int[W*H]; byte[] cls=new byte[W*H]; // 0 grafika, 1 linia1, 2 linia2
    int id=0, gMinX=W, gMaxX=0;
    for (int p0=0;p0<W*H;p0++){
      if(lab[p0]!=0||A[p0]<40) continue;
      id++; int hd=0,tl=0; q[tl++]=p0; lab[p0]=id; int top=H,bot=0,l=W,r=0;
      while(hd<tl){ int p=q[hd++]; int y=p/W,x=p%W; if(y<top)top=y; if(y>bot)bot=y; if(x<l)l=x; if(x>r)r=x;
        int[] nb={p+1,p-1,p+W,p-W}; bool[] ok={x+1<W,x>0,y+1<H,y>0};
        for(int k=0;k<4;k++) if(ok[k]&&lab[nb[k]]==0&&A[nb[k]]>=40){lab[nb[k]]=id;q[tl++]=nb[k];} }
      byte c = 0; if (top>=885 && bot-top<200) c = (byte)(top>=1070 ? 2 : 1);
      for(int t=0;t<tl;t++) cls[q[t]]=c;
      if (c==0 && tl>50){ if(l<gMinX)gMinX=l; if(r>gMaxX)gMaxX=r; }
    }
    cx=(gMinX+gMaxX)/2;
    // warstwy: grafika i dwie linie tekstu (z antyaliasingiem: piksele <40 przypisane do najbliższej klasy w promieniu 2)
    G=new byte[W*PH]; float[] O1=new float[W*H], O2=new float[W*H];
    for (int y=0;y<H;y++) for (int x=0;x<W;x++){ int p=y*W+x; byte a=A[p]; if(a==0) continue;
      int c=-1;
      if (a>=40) c=cls[p]; else { for(int dy=-2;dy<=2&&c<0;dy++) for(int dx=-2;dx<=2;dx++){ int xx=x+dx,yy=y+dy; if(xx<0||yy<0||xx>=W||yy>=H)continue; int pp=yy*W+xx; if(A[pp]>=40){c=cls[pp];break;} } if(c<0) c = y>=885?1:0; }
      if(c==0) G[p]=a; else if(c==1) O1[p]=a; else O2[p]=a; }
    // dopasowanie okręgu do każdej linii (ważone, metoda Kasa)
    double[] f1=Fit(O1), f2=Fit(O2);
    Log += String.Format("linia1: c=({0:F0},{1:F0}) r={2:F0} thMid={3:F3} | linia2: c=({4:F0},{5:F0}) r={6:F0} thMid={7:F3}\n", f1[0],f1[1],f1[2],f1[3],f2[0],f2[1],f2[2],f2[3]);
    // punkty środkowe linii w oryginale -> odstęp między liniami
    double y1m=f1[1]+f1[2]*Math.Cos(f1[3]), y2m=f2[1]+f2[2]*Math.Cos(f2[3]);
    double R1=f1[2]*scale, R2=R1+(y2m-y1m)*scale;
    // pionowa dylatacja grafiki o margines (mapa odległości chamfer)
    int[] dist=new int[W*PH]; for(int p=0;p<W*PH;p++) dist[p]= G[p]>=60?0:100000;
    for(int y=0;y<PH;y++) for(int x=0;x<W;x++){ int p=y*W+x; if(x>0)dist[p]=Math.Min(dist[p],dist[p-1]+3); if(y>0){dist[p]=Math.Min(dist[p],dist[p-W]+3); if(x>0)dist[p]=Math.Min(dist[p],dist[p-W-1]+4); if(x<W-1)dist[p]=Math.Min(dist[p],dist[p-W+1]+4);} }
    for(int y=PH-1;y>=0;y--) for(int x=W-1;x>=0;x--){ int p=y*W+x; if(x<W-1)dist[p]=Math.Min(dist[p],dist[p+1]+3); if(y<PH-1){dist[p]=Math.Min(dist[p],dist[p+W]+3); if(x<W-1)dist[p]=Math.Min(dist[p],dist[p+W+1]+4); if(x>0)dist[p]=Math.Min(dist[p],dist[p+W-1]+4);} }
    // start: środek linii 1 tam gdzie w oryginale, potem przesuwamy w dół aż brak kolizji
    double cy1 = y1m - R1; int shift=0;
    for (shift=0; shift<400; shift+=3) {
      T1=Warp(O1,f1,scale,cx,cy1+shift,R1);
      if (!Collide(T1,dist,margin)) break; }
    T2=Warp(O2,f2,scale,cx,cy1+shift,R2);
    Log += String.Format("R1={0:F0} R2={1:F0} przesuniecie={2}\n", R1, R2, shift);
    Save(outWhite, Color.White, Color.FromArgb(225,6,0));
    Save(outBlack, Color.FromArgb(13,13,13), Color.FromArgb(225,6,0));
  }
  static double[] Fit(float[] O){
    double sw=0,sx=0,sy=0,sxx=0,syy=0,sxy=0,sxz=0,syz=0,sz=0;
    for(int y=0;y<H;y++) for(int x=0;x<W;x++){ double w=O[y*W+x]; if(w<128) continue; double z=x*(double)x+y*(double)y;
      sw+=w; sx+=w*x; sy+=w*y; sxx+=w*x*x; syy+=w*y*y; sxy+=w*x*y; sxz+=w*x*z; syz+=w*y*z; sz+=w*z; }
    // rozwiąż [sxx sxy sx; sxy syy sy; sx sy sw] [a b c] = [sxz syz sz], x^2+y^2 = a x + b y + c
    double[,] M={{sxx,sxy,sx,sxz},{sxy,syy,sy,syz},{sx,sy,sw,sz}};
    for(int i=0;i<3;i++){ for(int k=i+1;k<3;k++){ double f=M[k,i]/M[i,i]; for(int j=i;j<4;j++) M[k,j]-=f*M[i,j]; } }
    double[] v=new double[3]; for(int i=2;i>=0;i--){ double t=M[i,3]; for(int j=i+1;j<3;j++) t-=M[i,j]*v[j]; v[i]=t/M[i,i]; }
    double ccx=v[0]/2, ccy=v[1]/2, rr=Math.Sqrt(v[2]+ccx*ccx+ccy*ccy);
    double tmin=9,tmax=-9;
    for(int y=0;y<H;y++) for(int x=0;x<W;x++){ if(O[y*W+x]<128) continue; double th=Math.Atan2(x-ccx,y-ccy); if(th<tmin)tmin=th; if(th>tmax)tmax=th; }
    return new double[]{ccx,ccy,rr,(tmin+tmax)/2};
  }
  static float[] Warp(float[] O,double[] f,double scale,double ncx,double ncy,double R){
    float[] T=new float[W*PH];
    for(int y=0;y<PH;y++) for(int x=0;x<W;x++){
      double dx=x-ncx, dy=y-ncy; double rp=Math.Sqrt(dx*dx+dy*dy); if (Math.Abs(rp-R)>140*scale) continue;
      double thp=Math.Atan2(dx,dy); double sArc=R*thp/scale; double th=f[3]+sArc/f[2]; double r=f[2]+(rp-R)/scale;
      double ox=f[0]+r*Math.Sin(th), oy=f[1]+r*Math.Cos(th);
      int x0=(int)Math.Floor(ox), y0=(int)Math.Floor(oy); if(x0<0||y0<0||x0+1>=W||y0+1>=H) continue;
      double ax=ox-x0, ay=oy-y0;
      double v=O[y0*W+x0]*(1-ax)*(1-ay)+O[y0*W+x0+1]*ax*(1-ay)+O[(y0+1)*W+x0]*(1-ax)*ay+O[(y0+1)*W+x0+1]*ax*ay;
      T[y*W+x]=(float)v; }
    return T;
  }
  static bool Collide(float[] T,int[] dist,int margin){ for(int p=0;p<W*PH;p++) if(T[p]>60 && dist[p]<margin*3) return true; return false; }
  static void Save(string dst, Color ink, Color acc){
    Bitmap o=new Bitmap(W,PH,PixelFormat.Format32bppArgb);
    BitmapData d=o.LockBits(new Rectangle(0,0,W,PH),ImageLockMode.WriteOnly,PixelFormat.Format32bppArgb);
    byte[] px=new byte[d.Stride*PH]; int minX=W,minY=PH,maxX=0,maxY=0;
    for(int y=0;y<PH;y++) for(int x=0;x<W;x++){ int p=y*W+x, i=y*d.Stride+x*4;
      double a1=Math.Max(G[p],T1[p]), a2=T2[p]; Color c=ink; double a=a1; if(a2>a1){c=acc;a=a2;} if(a>255)a=255;
      px[i]=c.B; px[i+1]=c.G; px[i+2]=c.R; px[i+3]=(byte)a;
      if(a>128){ if(x<minX)minX=x; if(x>maxX)maxX=x; if(y<minY)minY=y; if(y>maxY)maxY=y; } }
    Marshal.Copy(px,0,d.Scan0,px.Length); o.UnlockBits(d);
    int half=Math.Max(cx-minX,maxX-cx)+20;
    Rectangle crop=Rectangle.FromLTRB(Math.Max(0,cx-half),Math.Max(0,minY-20),Math.Min(W,cx+half),Math.Min(PH,maxY+20));
    o.Clone(crop,PixelFormat.Format32bppArgb).Save(dst,ImageFormat.Png);
  }
}
"@
[Logo3]::Run($src, $scale, $margin, "$outDir\logo-white.png", "$outDir\logo-black.png")
[Logo3]::Log
