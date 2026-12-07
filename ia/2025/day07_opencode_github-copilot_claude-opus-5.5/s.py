from collections import Counter
g=open('input.txt').read().split()
b=Counter({g[0].index('S'):1});s=0
for r in g[1:]:
    n=Counter()
    for c,k in b.items():
        if r[c]=='^': s+=1; n[c-1]+=k; n[c+1]+=k
        else: n[c]+=k
    b=n
print(s,sum(b.values()))
