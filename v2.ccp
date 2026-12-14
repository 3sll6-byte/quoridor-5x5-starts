// Independent n x n Quoridor solver: all start-column pairs. Usage: v2 n W
#include <bits/stdc++.h>
using namespace std;
struct M{ uint64_t h[4]; M(int x=0){h[0]=x;h[1]=h[2]=h[3]=0;}
 bool operator<(const M&o)const{for(int i=3;i>=0;i--)if(h[i]!=o.h[i])return h[i]<o.h[i];return false;}
 M with(int i)const{M r=*this;r.h[i>>6]|=1ull<<(i&63);return r;} }; // walls: bits 0..S-1 horizontal, S..2S-1 vertical
int n,W,K,S,C,NS; const int DR[4]={-1,1,0,0},DC[4]={0,0,-1,1};
static inline bool bit(const M&m,int i){return (m.h[i>>6]>>(i&63))&1;}
bool fits(M m,int w){int o=w%S,r=o/K,c=o%K; if(bit(m,o)||bit(m,S+o))return false;
 if(w<S) return !(c>0&&bit(m,w-1)) && !(c<K-1&&bit(m,w+1));
 return !(r>0&&bit(m,w-K)) && !(r<K-1&&bit(m,w+K));}
int step(M m,int a,int d){int r=a/n,c=a%n,y=r+DR[d],x=c+DC[d]; if(y<0||y>=n||x<0||x>=n)return -1;
 if(d<2){int rr=min(r,y); for(int cc=c-1;cc<=c;cc++) if(cc>=0&&cc<K&&bit(m,rr*K+cc))return -1;}
 else {int cc=min(c,x); for(int rr=r-1;rr<=r;rr++) if(rr>=0&&rr<K&&bit(m,S+rr*K+cc))return -1;}
 return y*n+x;}
struct Layer{vector<M>cfg; vector<uint8_t>d; size_t bytes; int splits,lo;
 size_t find(M m)const{return lower_bound(cfg.begin(),cfg.end(),m)-cfg.begin();}
 uint8_t*at(size_t j,int u0){return &d[(j*splits+(u0-lo))*bytes];}};
int main(int argc,char**argv){
 n=atoi(argv[1]);W=atoi(argv[2]);K=n-1;S=K*K;C=n*n;NS=2*C*C; if(2*S>256){puts("board too large");return 1;}
 vector<vector<M>>L{{M(0)}};
 for(int k=1;k<=2*W;k++){vector<M>v; for(M m:L.back()){int top=-1; for(int w=2*S-1;w>=0;w--)if(bit(m,w)){top=w;break;}
     for(int w=top+1;w<2*S;w++)if(fits(m,w))v.push_back(m.with(w));}
   sort(v.begin(),v.end()); if(v.size()*(C*C/2)>1500000000ull){puts("too big");return 0;} L.push_back(move(v));}
 Layer next;
 int start=2*W; if(FILE*f=fopen("v2.ck","rb")){int h[5];size_t z; if(fread(h,4,5,f)==5&&h[0]==n&&h[1]==W&&fread(&z,8,1,f)==1){start=h[2]-1;next.cfg=L[h[2]];next.lo=h[3];next.splits=h[4];next.bytes=(NS+3)/4;next.d.resize(z);if(fread(next.d.data(),1,z,f)!=z)return 2;}fclose(f);}
 for(int k=start;k>=0;k--){
  Layer cur; cur.cfg=L[k]; cur.lo=max(0,W-k); int hi=min(W,2*W-k); cur.splits=hi-cur.lo+1; cur.bytes=(NS+3)/4;
  cur.d.assign(cur.cfg.size()*cur.splits*cur.bytes,0);
  vector<int>succ(NS*8),ns(NS),pred(NS*8),ph(NS+1),left(NS),Q; vector<char>ok(NS),win1(NS),any(NS); vector<int8_t>val(NS);
  for(size_t i=0;i<cur.cfg.size();i++){M m=cur.cfg[i];
   vector<int>nb(C*4); for(int a=0;a<C;a++)for(int d=0;d<4;d++)nb[a*4+d]=step(m,a,d);
   vector<char>reach[2];
   for(int p=0;p<2;p++){reach[p].assign(C,0); vector<int>q; int g=p?n-1:0; for(int c=0;c<n;c++){reach[p][g*n+c]=1;q.push_back(g*n+c);}
     for(size_t h=0;h<q.size();h++)for(int d=0;d<4;d++){int y=nb[q[h]*4+d]; if(y>=0&&!reach[p][y]){reach[p][y]=1;q.push_back(y);}}}
   fill(ph.begin(),ph.end(),0);
   for(int s=0;s<NS;s++){int t=s&1,a=(s>>1)/C,b=(s>>1)%C; ns[s]=0;win1[s]=0;
     ok[s]= a!=b && a/n!=0 && b/n!=n-1 && reach[0][a] && reach[1][b]; if(!ok[s])continue;
     int me=t?b:a,op=t?a:b,goal=t?n-1:0;
     auto add=[&](int to){ if(to/n==goal){win1[s]=1;return;} int na=t?a:to,nbb=t?to:b; int z=(na*C+nbb)*2+(1-t); succ[s*8+ns[s]++]=z; ph[z+1]++;};
     for(int d=0;d<4;d++){int q=nb[me*4+d]; if(q<0)continue; if(q!=op){add(q);continue;}
       int j=nb[q*4+d]; if(j>=0){add(j);continue;}
       for(int e=(d<2?2:0),x=0;x<2;x++,e++){int y=nb[q*4+e]; if(y>=0)add(y);}}}
   for(int s=0;s<NS;s++)ph[s+1]+=ph[s];
   {vector<int>pos(ph.begin(),ph.end()); for(int s=0;s<NS;s++)for(int e=0;e<ns[s];e++)pred[pos[succ[s*8+e]]++]=s;}
   vector<pair<int,size_t>>kids; if(k<2*W)for(int w=0;w<2*S;w++)if(fits(m,w))kids.push_back({w,next.find(m.with(w))});
   for(int u0=cur.lo;u0<=hi;u0++){int u1=2*W-k-u0;
     vector<char>hasWin(win1.begin(),win1.end()),drawKid(NS,0); for(int s=0;s<NS;s++)any[s]=ns[s]>0||win1[s];
     for(int t=0;t<2;t++){if((t?u1:u0)==0)continue; int c0=u0-(t==0);
       for(auto&kd:kids){uint8_t*cv=next.at(kd.second,c0);
         for(int s=t;s<NS;s+=2){if(!ok[s])continue; int z=s^1; int v=(cv[z>>2]>>((z&3)*2))&3; // 1 win,2 loss,3 draw,0 invalid
           if(!v)continue; any[s]=1; if(v==2)hasWin[s]=1; else if(v==3)drawKid[s]=1;}}}
     Q.clear(); for(int s=0;s<NS;s++){val[s]=0; if(!ok[s])continue; left[s]=ns[s];
       if(hasWin[s]){val[s]=1;Q.push_back(s);} else if(!ns[s]&&any[s]&&!drawKid[s]){val[s]=-1;Q.push_back(s);}}
     for(size_t h=0;h<Q.size();h++){int s=Q[h]; for(int e=ph[s];e<ph[s+1];e++){int p=pred[e]; if(val[p])continue;
         if(val[s]<0){val[p]=1;Q.push_back(p);} else if(--left[p]==0&&!drawKid[p]){val[p]=-1;Q.push_back(p);}}}
     uint8_t*o=cur.at(i,u0); for(int s=0;s<NS;s++)if(ok[s]){int v=val[s]>0?1:val[s]<0?2:3; o[s>>2]|=v<<((s&3)*2);}
   }
  }
  next=move(cur);
  if(k){FILE*f=fopen("v2.tmp","wb");int h[5]={n,W,k,next.lo,next.splits};size_t z=next.d.size();fwrite(h,4,5,f);fwrite(&z,8,1,f);fwrite(next.d.data(),1,z,f);fclose(f);rename("v2.tmp","v2.ck");fprintf(stderr,"layer %d done\n",k);}
 }
 printf("n=%d W=%d: ",n,W); uint8_t*r=next.at(0,W);
 for(int a=0;a<n;a++){for(int b=0;b<n;b++){int s=(((n-1)*n+a)*C+b)*2; int v=(r[s>>2]>>((s&3)*2))&3; putchar(v==1?'1':v==2?'2':'=');} putchar(' ');} puts("");
}
