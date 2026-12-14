#include <bits/stdc++.h>
using namespace std;
typedef uint64_t U; int R,C,S,NC,NS; int G[2],D[4];
bool has(U m,int i){return m>>i&1;}
bool opn(U m,int a,int d){int r=a/C,c=a%C;bool h=d<2;int x=h?c:(d==3?c:c-1),y=h?(d?r:r-1):r;
 if(h?(y<0||y>R-2):(x<0||x>C-2))return 0;
 for(int k=0;k<2;k++){int i=h?x-k:x,j=h?y:y-k;if(i>=0&&i<C-1&&j>=0&&j<R-1&&has(m,(h?0:S)+j*(C-1)+i))return 0;}return 1;}
bool fits(U m,int w){int i=w%S,r=i/(C-1),c=i%(C-1);if(has(m,i)||has(m,S+i))return 0;
 if(w>=S)return !(r>0&&has(m,w-(C-1)))&&!(r<R-2&&has(m,w+C-1));return !(c>0&&has(m,w-1))&&!(c<C-2&&has(m,w+1));}

typedef array<uint64_t,20> B;
struct Lv{vector<U>m;vector<uint32_t>r0,r1;vector<B>w,l;int lo,cnt;};
static void reachm(U m,uint32_t&a,uint32_t&b){for(int p=0;p<2;p++){uint32_t seen=0;int q[64],h=0,t=0;for(int c=0;c<C;c++){q[t++]=G[p]*C+c;seen|=1u<<(G[p]*C+c);}
 while(h<t){int x=q[h++];for(int d=0;d<4;d++)if(opn(m,x,d)&&!(seen>>(x+D[d])&1)){seen|=1u<<(x+D[d]);q[t++]=x+D[d];}}(p?b:a)=seen;}}
int main(int argc,char**argv){int W=atoi(argv[1]);C=R=5;S=16;NC=25;NS=1250;G[0]=0;G[1]=4;D[0]=-5;D[1]=5;D[2]=-1;D[3]=1;
 vector<vector<U>>L{{0}};
 for(int n=0;n<2*W;n++){vector<U>v;v.reserve(L[n].size()*12);for(U m:L[n])for(int w=0;w<32;w++)if(fits(m,w)&&(m==0||(1ull<<w)>m))v.push_back(m|1ull<<w);
  sort(v.begin(),v.end());L.push_back(v);fprintf(stderr,"level %d: %zu\n",n+1,v.size());}
 Lv prev;time_t T=time(0);
 int from=2*W;{FILE*f=fopen("ck","rb");if(f){int h[4];size_t N;fread(h,4,4,f);if(h[0]==W){fread(&N,8,1,f);from=h[1]-1;prev.lo=h[2];prev.cnt=h[3];prev.m=L[h[1]];prev.r0.resize(N);prev.r1.resize(N);prev.w.resize(N*h[3]);prev.l.resize(N*h[3]);
  fread(prev.r0.data(),4,N,f);fread(prev.r1.data(),4,N,f);fread(prev.w.data(),sizeof(B),N*h[3],f);fread(prev.l.data(),sizeof(B),N*h[3],f);}fclose(f);}}
 for(int n=from;n>=0;n--){Lv cur;cur.m=L[n];size_t N=cur.m.size();cur.lo=max(0,n-W);cur.cnt=min(n,W)-cur.lo+1;
  cur.r0.resize(N);cur.r1.resize(N);cur.w.assign(N*cur.cnt,B{});cur.l.assign(N*cur.cnt,B{});
  #pragma omp parallel for schedule(dynamic,64)
  for(size_t k=0;k<N;k++){U m=cur.m[k];reachm(m,cur.r0[k],cur.r1[k]);
   int in[1250][8],ni[1250];bool win1[1250],valid[1250];
   for(int x=0;x<1250;x++){int s=x/2,t=x&1,P[2]={s/25,s%25};ni[x]=0;win1[x]=0;
    valid[x]=P[0]!=P[1]&&P[0]>=5&&P[1]<20&&(cur.r0[k]>>P[0]&1)&&(cur.r1[k]>>P[1]&1);if(!valid[x])continue;
    int a=P[t],o=P[1-t];auto add=[&](int to){if(to/5==G[t]){win1[x]=1;return;}int Q[2]={P[0],P[1]};Q[t]=to;in[x][ni[x]++]=(Q[0]*25+Q[1])*2+1-t;};
    for(int d=0;d<4;d++){if(!opn(m,a,d))continue;int q=a+D[d];if(q!=o)add(q);else if(opn(m,q,d))add(q+D[d]);
     else for(int j=0;j<2;j++){int e=(d<2?2:0)+j;if(opn(m,q,e))add(q+D[e]);}}}
   int ch[32],nc=0;if(n<2*W)for(int w=0;w<32;w++)if(fits(m,w))ch[nc++]=lower_bound(prev.m.begin(),prev.m.end(),m|1ull<<w)-prev.m.begin();
   for(int c=0;c<cur.cnt;c++){int u0=cur.lo+c,u1=n-u0;int8_t v[1250]={0};bool eW[1250],eK[1250];
    for(int x=0;x<1250;x++){if(!valid[x])continue;int s=x/2,t=x&1;eW[x]=win1[x];eK[x]=0;
     if((t?u1:u0)<W){int idx=u0+(t==0)-prev.lo,y=s*2+1-t,P0=s/25,P1=s%25;
      for(int i=0;i<nc&&!eW[x];i++){int j=ch[i];if(!(prev.r0[j]>>P0&1)||!(prev.r1[j]>>P1&1))continue;size_t z=(size_t)j*prev.cnt+idx;
       if(prev.l[z][y>>6]>>(y&63)&1)eW[x]=1;else if(!(prev.w[z][y>>6]>>(y&63)&1))eK[x]=1;else if(!eK[x])eK[x]=2&0;}
      }}
    /* has any legal move */
    bool any[1250];for(int x=0;x<1250;x++){if(!valid[x])continue;any[x]=ni[x]>0;int s=x/2,t=x&1;if(!any[x]&&(t?u1:u0)<W)for(int i=0;i<nc&&!any[x];i++){int j=ch[i];any[x]=(prev.r0[j]>>(s/25)&1)&&(prev.r1[j]>>(s%25)&1);}}
    for(bool more=1;more;){more=0;for(int x=0;x<1250;x++){if(!valid[x]||v[x])continue;bool w=eW[x],all=!eK[x]&&any[x];
       for(int i=0;i<ni[x]&&!w;i++){int q=v[in[x][i]];if(q<0)w=1;if(q<=0)all=0;}
       if(w){v[x]=1;more=1;}else if(all){v[x]=-1;more=1;}}}
    size_t z=k*cur.cnt+c;for(int x=0;x<1250;x++)if(valid[x]&&v[x])(v[x]>0?cur.w:cur.l)[z][x>>6]|=1ull<<(x&63);}}
  prev=move(cur);{FILE*f=fopen("ck.tmp","wb");int h[4]={W,n,prev.lo,prev.cnt};size_t M=prev.m.size();fwrite(h,4,4,f);fwrite(&M,8,1,f);fwrite(prev.r0.data(),4,M,f);fwrite(prev.r1.data(),4,M,f);fwrite(prev.w.data(),sizeof(B),prev.w.size(),f);fwrite(prev.l.data(),sizeof(B),prev.l.size(),f);fclose(f);rename("ck.tmp","ck");}fprintf(stderr,"solved %d at %lds\n",n,time(0)-T);}
 for(int a=0;a<5;a++){for(int b=0;b<5;b++){int x=((20+a)*25+b)*2;printf("%c",prev.w[0][x>>6]>>(x&63)&1?'1':prev.l[0][x>>6]>>(x&63)&1?'2':'=');}printf(" ");}printf("\n");}
