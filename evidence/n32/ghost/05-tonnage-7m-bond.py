import json,statistics as s
out={}
for tag,f in (('6.5','play-65'),('7 (head)','play-head')):
    d=json.load(open(f'build/n32/05/{f}.json'))
    ds=[x for r in d['rows'] for x in r['deploys']]
    h=[x['hits'] for x in ds];k=[x['kills'] for x in ds]
    nd=len(ds)
    mast={}
    for r in d['rows']:
        b=0;m=None
        for x in r['deploys']:
            b+=x['kills']*4
            if b>=70 and m is None: m=(x['wave'],x['tick'])
        mast[r['seed']]=m
    per_run=[len(r['deploys']) for r in d['rows']]
    print(tag,'deploys',nd,'per run',s.mean(per_run),'hits med/mean',s.median(h),round(s.mean(h),2),'kills',s.median(k),round(s.mean(k),2),'zero',h.count(0),'bond/deploy',round(4*sum(k)/nd,2),'near',round(s.mean(x['near'] for x in ds),2))
    print(' mastery',mast, 'reached',sum(1 for v in mast.values() if v), 'median wave',s.median([v[0] for v in mast.values() if v] or [0]))
    print(' radius',[r['radius_m'] for r in d['rows']][:1],[r['shipped'] for r in d['rows']][:1], 'per-run deploys',per_run)
