def solve(n):
    def inside(r,c): return 0<=r<n and 0<=c<n
    goal=(0,n-1); D=((1,0),(-1,0),(0,1),(0,-1))
    cells=[(r,c) for r in range(n) for c in range(n)]
    succ={}; val={}
    for a in cells:
        for b in cells:
            if a==b or a[0]==goal[0] or b[0]==goal[1]: continue
            for t in (0,1):
                p=(a,b); me,op=p[t],p[1-t]; out=[]
                for dr,dc in D:
                    q=(me[0]+dr,me[1]+dc)
                    if not inside(*q): continue
                    if q!=op: tos=[q]
                    elif inside(q[0]+dr,q[1]+dc): tos=[(q[0]+dr,q[1]+dc)]
                    else: tos=[(q[0]+x,q[1]+y) for x,y in ((dc,dr),(-dc,-dr)) if inside(q[0]+x,q[1]+y)]
                    for x in tos:
                        if x[0]==goal[t]: val[(a,b,t)]=1
                        else: out.append((x,b,1) if t==0 else (a,x,0))
                succ[(a,b,t)]=out
    pred={}; left={}
    for s,o in succ.items():
        left[s]=len(o)
        for x in o: pred.setdefault(x,[]).append(s)
    Q=list(val)
    for s in Q:
        for p in pred.get(s,[]):
            if p in val: continue
            if val[s]==-1: val[p]=1; Q.append(p)
            else:
                left[p]-=1
                if not left[p]: val[p]=-1; Q.append(p)
    return [[{1:'1',-1:'2'}.get(val.get(((n-1,i),(0,j),0)),'=') for j in range(n)] for i in range(n)]
for n in range(3,16):
    g=solve(n)
    w2=[(i+1,j+1) for i in range(n) for j in range(n) if g[i][j]=='2']
    d=sum(g[i][j]=='=' for i in range(n) for j in range(n))
    print(n,"P2 wins:",len(w2),"same-col-only:",w2==[(i,i) for i in range(1,n+1)],"draws:",d, "" if len(w2)==0 or w2[0][0]==w2[0][1] else w2[:6])
