"""Generate reproducible synthetic city rankings for ROAM V3. Standard library only."""
import argparse
import csv
import json
import math
import random
from collections import Counter, defaultdict
from datetime import date, timedelta
from pathlib import Path

BASE=Path(__file__).resolve().parent
VIBES=['adventure','culture','food','relaxing']
REGIONS=['Anywhere','Europe','Asia','Americas','North America','South America','Africa','Oceania']
SEASONS=['Anytime','Spring','Summer','Autumn','Winter']
COMPANIONS=['Solo','Couple','Friends','Family']
ACCOMMODATIONS=['Hotel','Hostel','Apartment','Resort']
COMFORT=['Budget','Comfort','Luxury']
TRANSPORT=['Flight','Train / bus','Road trip']
LOCAL_TRANSPORT=['Public transit','Rental car','Walking']
ACTIVITIES=['Hiking','Museums','Local food','Beach','Nightlife','Shopping','Nature','Wellness']
CATEGORIES=['Solo Travelers','Adventure Travelers','Food Lovers','Backpackers','Nature Lovers','Culture Lovers','Luxury Travelers']
STAMPS=['none','visited','wishlist','planned']
CATEGORY_VIBE=dict(zip(CATEGORIES,['culture','adventure','food','adventure','adventure','culture','relaxing']))
ACTIVITY_VIBE=dict(zip(ACTIVITIES,['adventure','culture','food','relaxing','food','culture','adventure','relaxing']))
FLAGS=['region_ok','target_ok','transport_ok','duration_ok','budget_ok','feedback_ok']

def clip(x,lo=0.,hi=1.): return min(hi,max(lo,x))
def slug(x): return x.lower().replace(' / ','_').replace(' ','_')
def dart_round(x): return math.floor(x+0.5) # all cost terms nonnegative
def calendar_season(month): return ('Winter' if month in (12,1,2) else 'Spring' if month<=5 else 'Summer' if month<=8 else 'Autumn')
def effective_season(u): return calendar_season(date.fromisoformat(u['start_date']).month) if u['start_date'] else u['season']
def region_matches(region,p):
    return region=='Anywhere' or region==p['region'] or (region=='Americas' and p['region']=='South America') or (region=='North America' and p['region']=='Americas')

def trip_cost(u,p):
    # Same cost components and rounding order as V2 RoamStore.
    travel=dart_round(p['flight_estimate']*{'Flight':1.,'Train / bus':.85,'Road trip':.75}[u['transport']])
    stay=dart_round(p['daily_estimate']*.55*u['days']*{'Hostel':.50,'Apartment':.85,'Resort':1.5,'Hotel':1.}[u['accommodation']]*{'Budget':.75,'Luxury':1.65,'Comfort':1.}[u['hotel']])
    other=dart_round(p['daily_estimate']*.45*u['days']*{'Rental car':1.45,'Walking':.80,'Public transit':1.}[u['local_transport']])+len(u['activities'])*12*u['days']
    return travel,stay,other

def constraints(u,p):
    cost=sum(trip_cost(u,p))
    min_days=p['min_days'].get(u['transport'])
    flags=dict(region_ok=region_matches(u['region'],p),target_ok=not u['target_id'] or u['target_id']==p['id'],transport_ok=min_days is not None,duration_ok=min_days is not None and u['days']>=min_days,budget_ok=cost<=u['budget'],feedback_ok=u['feedback'].get(p['id'],0)!=-1)
    return {k:int(v) for k,v in flags.items()}

def history(u,catalogue):
    # Mirrors V2 inferredInterests, including first city per country.
    scores={v:0. for v in VIBES}; seen=set()
    for p in catalogue:
        v=p['vibe']; cid=p['country_id']
        if cid not in seen:
            scores[v]+={'visited':1.,'wishlist':1.5,'planned':.8,'none':0.}[u['stamps'].get(cid,'none')]
            seen.add(cid)
        scores[v]+={1:2.5,-1:-1.,0:0.}[u['feedback'].get(p['id'],0)]
    for cat in u['travel_categories']: scores[CATEGORY_VIBE[cat]]+=1.5
    scale=max(1., max(abs(s) for s in scores.values()))
    return {v:s/scale for v,s in scores.items()}

def category_fits(p):
    a=p['activity_scores']
    return {'Solo Travelers':p['companion_scores']['Solo'],'Adventure Travelers':(a['Hiking']+a['Nature'])/2,'Food Lovers':a['Local food'],'Backpackers':.5*a['Nature']+.5*clip(1-p['daily_estimate']/220),'Nature Lovers':a['Nature'],'Culture Lovers':a['Museums'],'Luxury Travelers':.6*a['Wellness']+.4*a['Shopping']}

def features(u,p,h):
    travel,stay,other=trip_cost(u,p); total=travel+stay+other
    season=effective_season(u); acts=u['activities']; cats=u['travel_categories']; a=p['activity_scores']; c=category_fits(p)
    f={
      'budget_scaled':u['budget']/6000,
      'days_scaled':u['days']/30,
      'estimated_cost_ratio':clip(total/u['budget'],0,5)/5,
      'budget_headroom':clip((u['budget']-total)/u['budget'],-1,1),
      'flight_estimate_scaled':p['flight_estimate']/1200,
      'daily_estimate_scaled':p['daily_estimate']/220,
      'travel_cost_scaled':travel/6000,
      'stay_cost_scaled':clip(stay/6000),
      'other_cost_scaled':clip(other/6000),
      'duration_fit':clip(1-abs(u['days']-p['ideal_days'])/max(u['days'],p['ideal_days'])),
      'vibe_match':int(u['vibe']==p['vibe']),
      'season_fit':.7 if season=='Anytime' else p['season_scores'][season],
      'companion_fit':p['companion_scores'][u['companions']],
      'local_transport_fit':p['local_transport_scores'][u['local_transport']],
      'activity_fit':sum(a[k] for k in acts)/len(acts) if acts else .7,
      'category_fit':sum(c[k] for k in cats)/len(cats) if cats else .7,
      'history_fit':h[p['vibe']],
      'positive_feedback':int(u['feedback'].get(p['id'],0)==1),
      'has_dates':int(bool(u['start_date'])),
    }
    for key,options,value in [
      ('user_vibe',VIBES,u['vibe']),('city_vibe',VIBES,p['vibe']),('season',SEASONS,season),
      ('companion',COMPANIONS,u['companions']),('accommodation',ACCOMMODATIONS,u['accommodation']),
      ('comfort',COMFORT,u['hotel']),('transport',TRANSPORT,u['transport']),('local_transport',LOCAL_TRANSPORT,u['local_transport']),
      ('stamp',STAMPS,u['stamps'].get(p['country_id'],'none'))]:
        for opt in options:f[key+'_'+slug(opt)]=int(opt==value)
    for k in ACTIVITIES:
        f['wants_'+slug(k)]=int(k in acts)
        f['city_'+slug(k)]=a[k]
    for k in CATEGORIES:f['category_'+slug(k)]=int(k in cats)
    for v in VIBES:f['history_'+v]=h[v]
    return f

def sample_profile(rng,idx,split,catalogue):
    pick=lambda seq,w:rng.choices(seq,weights=w,k=1)[0]
    vibe=pick(VIBES,[.27,.28,.24,.21])
    companions=pick(COMPANIONS,[.27,.30,.28,.15])
    region=pick(REGIONS,[.42,.25,.12,.04,.05,.04,.045,.035])
    transport='Flight' if region not in ('Anywhere','Europe') else pick(TRANSPORT,[.72,.17,.11])
    days=pick(list(range(1,31)),[2,3,7,10,12,10,11,6,5,6,4,3,3,4,2,2,1,1,1,2,1,1,1,1,1,1,1,1,1,1])
    accommodation=pick(ACCOMMODATIONS,[.49,.22,.21,.08])
    hotel=pick(COMFORT,[.61,.36,.03] if accommodation=='Hostel' else [.28,.58,.14] if accommodation!='Resort' else [.10,.43,.47])
    local=pick(LOCAL_TRANSPORT,[.58,.20,.22])
    season=pick(SEASONS,[.28,.19,.24,.17,.12])
    start=end=''
    if rng.random()<.36:
        if season=='Anytime': month=rng.randrange(1,13)
        else: month=rng.choice({'Spring':[3,4,5],'Summer':[6,7,8],'Autumn':[9,10,11],'Winter':[12,1,2]}[season])
        d=date(2027,month,rng.randint(1,25));start=d.isoformat();end=(d+timedelta(days=days-1)).isoformat()
    acts=[a for a in ACTIVITIES if rng.random()<(.51 if ACTIVITY_VIBE[a]==vibe else .18)]
    cats=[c for c in CATEGORIES if rng.random()<(.42 if CATEGORY_VIBE[c]==vibe else .09)]
    if companions=='Solo' and rng.random()<.55 and 'Solo Travelers' not in cats:cats.append('Solo Travelers')
    if hotel=='Luxury' and rng.random()<.50 and 'Luxury Travelers' not in cats:cats.append('Luxury Travelers')
    stamps={}; feedback={}
    if rng.random()>.19: # include true cold-start histories
        for p in catalogue:
            if p['country_id'] in stamps: continue
            # sample once per country, including none only transiently
            prob=[.68,.16,.12,.04] if p['vibe']==vibe else [.80,.10,.08,.02]
            stamps[p['country_id']]=pick(STAMPS,prob)
        stamps={k:v for k,v in stamps.items() if v!='none'}
        for p in catalogue:
            if rng.random()<.085:
                feedback[p['id']]=1 if rng.random()<(.78 if p['vibe']==vibe else .40) else -1
    u=dict(profile_id=f'U{idx:05}',split=split,budget=1100,days=days,companions=companions,region=region,vibe=vibe,season=season,start_date=start,end_date=end,accommodation=accommodation,hotel=hotel,transport=transport,local_transport=local,activities=acts,travel_categories=cats,stamps=stamps,feedback=feedback,target_id=None)
    options=[p for p in catalogue if region_matches(region,p) and transport in p['min_days']]
    if options and rng.random()<.06:
        target=rng.choice(options);u['target_id']=target['id'];u['region']=target['region']
        options=[target]
    # Sample budgets with broad overlap and intentionally infeasible requests.
    plausible=[p for p in options if days>=p['min_days'][transport]] or options or catalogue
    anchor=sum(trip_cost(u,rng.choice(plausible)))
    if rng.random()<.15: budget=rng.uniform(300,6000)
    else: budget=anchor*rng.uniform(.65,2.1)+rng.uniform(0,250)
    u['budget']=int(clip(dart_round(budget/100)*100,300,6000))
    return u

def latent_style(rng):
    # User-specific private weights. These are never exported as model inputs.
    return [rng.uniform(.7,1.3) for _ in range(10)]

def synthetic_label(f,latent,rng):
    # A simulated post-trip suitability rating, not a real user rating.
    # Preferences trade off nonlinearly. Random weights/noise model variation.
    terms=[
      (.66,2*f['vibe_match']-1),
      (.88,2*f['activity_fit']-1),
      (.43,2*f['category_fit']-1),
      (.39,f['history_fit']),
      (.52,2*f['season_fit']-1),
      (.35,2*f['companion_fit']-1),
      (.30,2*f['local_transport_fit']-1),
      (.45,2*f['duration_fit']-1),
      (.60,2*math.sqrt(max(0,f['budget_headroom']))-1),
      (.56, .9*f['stamp_wishlist']+.45*f['stamp_planned']-.65*f['stamp_visited']+.9*f['positive_feedback']),
    ]
    z=sum(weight*value*scale for (weight,value),scale in zip(terms,latent))
    z+=.30*f['vibe_match']*f['activity_fit']+.18*f['season_fit']*f['activity_fit']
    z+=rng.gauss(0,.27)-.40
    return round(1/(1+math.exp(-z)),6)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profiles',type=int,default=2000)
    parser.add_argument('--seed',type=int,default=42)
    parser.add_argument('--catalogue',type=Path,default=BASE/'destinations.json')
    parser.add_argument('--output',type=Path,default=BASE/'data')
    args=parser.parse_args()
    if args.profiles<20:parser.error('Use at least 20 profiles')
    catalogue=json.loads(args.catalogue.read_text(encoding='utf-8'));rng=random.Random(args.seed)
    args.output.mkdir(parents=True,exist_ok=True)
    order=list(range(args.profiles));rng.shuffle(order)
    ntrain=int(.70*args.profiles);nval=int(.15*args.profiles)
    splitmap={idx:('train' if i<ntrain else 'validation' if i<ntrain+nval else 'test') for i,idx in enumerate(order)}
    stats=Counter(); per_split=defaultdict(Counter);coverage=defaultdict(set); reasons=Counter(); rating_sum=0.; count=0
    profile_counts=Counter()
    writers={}; handles=[]
    with (args.output/'profiles.jsonl').open('w',encoding='utf-8',newline='\n') as profiles:
      try:
        for i in range(args.profiles):
          u=sample_profile(rng,i,splitmap[i],catalogue);h=history(u,catalogue);latent=latent_style(rng)
          profiles.write(json.dumps(u,ensure_ascii=False)+'\n');profile_counts[u['split']]+=1
          eligible=0
          for p in catalogue:
            f=features(u,p,h)
            if not writers:
                fields=list(f)
                meta=['profile_id','destination_id','split','estimated_cost_eur','travel_cost_eur','stay_cost_eur','other_cost_eur']
                audit_cols=meta+FLAGS+['is_feasible']+fields+['suitability_score']
                train_cols=meta+fields+['suitability_score']
                for name,cols in [('candidate_pairs',audit_cols),('train',train_cols),('validation',train_cols),('test',train_cols)]:
                    handle=(args.output/(name+'.csv')).open('w',encoding='utf-8',newline='');handles.append(handle)
                    writers[name]=csv.DictWriter(handle,fieldnames=cols);writers[name].writeheader()
                manifest={'version':'roam-v3-data-1','features':fields,'target':'suitability_score','id_columns':['profile_id','destination_id'],'metadata_columns':meta,'constraint_flags':FLAGS,'training_rows':'Only feasible candidates in train.csv, validation.csv, test.csv. Never use metadata, flags or target as X.','feature_count':len(fields),'catalogue_order':'Preserve destinations.json order for V2 history parity.','encoding':'Numeric features; no additional one-hot encoder required. Use only the listed features in this exact order. Fit any extra scaler on train only and export with model.'}
                (args.output.parent/'feature_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
            flags=constraints(u,p);ok=all(flags.values())
            travel,stay,other=trip_cost(u,p)
            row=dict(profile_id=u['profile_id'],destination_id=p['id'],split=u['split'],estimated_cost_eur=travel+stay+other,travel_cost_eur=travel,stay_cost_eur=stay,other_cost_eur=other,**{k:round(v,8) for k,v in f.items()},suitability_score=synthetic_label(f,latent,rng) if ok else '')
            writers['candidate_pairs'].writerow(dict(row,**flags,is_feasible=int(ok)))
            per_split[u['split']]['pairs']+=1;stats['pairs']+=1
            if ok:
                writers[u['split']].writerow(row);eligible+=1;coverage[u['split']].add(p['id']);per_split[u['split']]['feasible']+=1;stats['feasible']+=1
                rating_sum+=row['suitability_score'];count+=1
            else:
                reasons.update(k for k,v in flags.items() if not v)
          stats['profiles_with_matches']+=int(eligible>0)
          stats['profiles_with_5_or_more_matches']+=int(eligible>=5)
          stats['profiles_without_matches']+=int(eligible==0)
          per_split[u['split']]['profiles_with_matches']+=int(eligible>0)
      finally:
        for handle in handles:handle.close()
    report={'seed':args.seed,'profiles':args.profiles,'cities':len(catalogue),'countries':len({p['country_id'] for p in catalogue}),**stats,'infeasible':stats['pairs']-stats['feasible'],'mean_synthetic_score':round(rating_sum/count,4) if count else None,'split':{s:dict(profile_count=profile_counts[s],**per_split[s],cities_with_feasible_rows=len(coverage[s])) for s in ('train','validation','test')},'constraint_failures_overlapping':dict(reasons)}
    (args.output/'summary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(report,indent=2))

if __name__=='__main__':main()
