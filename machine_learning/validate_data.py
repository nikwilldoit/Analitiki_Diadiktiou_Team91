"""Validate all generated rows, user-disjoint splits and constraint/inference fixtures."""
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path
from generate_data import (BASE, FLAGS, REGIONS, VIBES, SEASONS, COMPANIONS,
  ACCOMMODATIONS, COMFORT, TRANSPORT, LOCAL_TRANSPORT, ACTIVITIES,CATEGORIES,
  constraints, features, history, trip_cost, region_matches, effective_season)

def main():
    data=BASE/'data'
    catalogue=json.loads((BASE/'destinations.json').read_text(encoding='utf-8'))
    manifest=json.loads((BASE/'feature_manifest.json').read_text(encoding='utf-8'))
    fields=manifest['features']; cities={p['id']:p for p in catalogue}
    assert len(cities)==50 and len({p['country_id'] for p in catalogue})==20
    profiles={u['profile_id']:u for u in map(json.loads,(data/'profiles.jsonl').read_text(encoding='utf-8').splitlines())}
    assert len(profiles)==2000 or len(profiles)>=20
    for u in profiles.values():
        assert 300<=u['budget']<=6000 and u['budget']%100==0 and 1<=u['days']<=30
        for key,options in [('region',REGIONS),('vibe',VIBES),('season',SEASONS),('companions',COMPANIONS),('accommodation',ACCOMMODATIONS),('hotel',COMFORT),('transport',TRANSPORT),('local_transport',LOCAL_TRANSPORT)]:
            assert u[key] in options
        assert set(u['activities'])<=set(ACTIVITIES) and set(u['travel_categories'])<=set(CATEGORIES)
        assert not u['target_id'] or u['target_id'] in cities
        if u['start_date']:
            from datetime import date
            assert (date.fromisoformat(u['end_date'])-date.fromisoformat(u['start_date'])).days+1==u['days']
    covered=defaultdict(set); split_ids=defaultdict(set); targets=[]; audit={}
    for split in ('train','validation','test'):
        with (data/(split+'.csv')).open(encoding='utf-8',newline='') as handle:
            for row in csv.DictReader(handle):
                key=(row['profile_id'],row['destination_id'])
                assert key not in audit and profiles[key[0]]['split']==split==row['split']
                targets.append(float(row['suitability_score']));assert 0<=targets[-1]<=1
                audit[key]=row
                split_ids[split].add(key[0]);covered[split].add(key[1])
    assert not (split_ids['train']&split_ids['validation'] or split_ids['validation']&split_ids['test'] or split_ids['train']&split_ids['test'])
    count=0; seen=set(); feasible=0; history_cache={i:history(u,catalogue) for i,u in profiles.items()}
    counters=Counter()
    with (data/'candidate_pairs.csv').open(encoding='utf-8',newline='') as handle:
        for row in csv.DictReader(handle):
            key=(row['profile_id'],row['destination_id']);assert key not in seen;seen.add(key);count+=1
            u,p=profiles[key[0]],cities[key[1]]
            assert row['split']==u['split']
            flags=constraints(u,p)
            assert all(int(row[k])==flags[k] for k in FLAGS)
            ok=all(flags.values());assert int(row['is_feasible'])==int(ok)
            assert int(row['estimated_cost_eur'])==sum(trip_cost(u,p))
            for k,v in zip(('travel_cost_eur','stay_cost_eur','other_cost_eur'),trip_cost(u,p)): assert int(row[k])==v
            expected=features(u,p,history_cache[key[0]])
            assert list(expected)==fields
            assert all(abs(float(row[k])-expected[k])<1e-7 for k in fields)
            if ok:
                feasible+=1;match=audit.pop(key);assert all(row[k]==v for k,v in match.items())
            else: assert row['suitability_score']==''
            counters[key[0]]+=1
    assert not audit and count==len(profiles)*len(cities) and all(v==len(cities) for v in counters.values())
    assert len(counters)==len(profiles)
    assert all(len(covered[s])==50 for s in ('train','validation','test')) if len(profiles)>=2000 else True
    # Fixed edge cases that will later be used to verify Dart against Python.
    u=dict(profile_id='fixture',budget=800,days=4,companions='Friends',region='Europe',vibe='food',season='Spring',start_date='',end_date='',accommodation='Hotel',hotel='Comfort',transport='Flight',local_transport='Public transit',activities=['Museums','Local food'],travel_categories=['Food Lovers'],stamps={'gr':'visited','it':'wishlist'},feedback={'it':1},target_id=None)
    def fixture(name,user,id):
        p=cities[id]
        return dict(name=name,profile=user,destination_id=id,expected_cost_components=list(trip_cost(user,p)),expected_flags=constraints(user,p),expected_feature_vector=[round(v,8) for v in features(user,p,history(user,catalogue)).values()])
    fixtures=[
      fixture('affordable_athens',u,'gr'),
      fixture('budget_excluded',dict(u,budget=300),'gr'),
      fixture('different_region',u,'jp'),
      fixture('target_mismatch',dict(u,target_id='it'),'gr'),
      fixture('feedback_excluded',dict(u,feedback={'gr':-1}),'gr'),
      fixture('unavailable_road_trip',dict(u,transport='Road trip'),'is'),
      fixture('short_trip_excluded',dict(u,days=1,region='Anywhere',budget=6000),'aus-sydney'),
      fixture('exact_budget',dict(u,budget=408),'gr'),
      fixture('dates_override_season',dict(u,start_date='2027-07-12',end_date='2027-07-15'),'gr'),
      fixture('north_america',dict(u,region='North America',budget=6000,days=10),'ca'),
      fixture('americas_south',dict(u,region='Americas',budget=6000,days=10),'bra-rio'),
    ]
    assert fixtures[0]['expected_cost_components']==[40,150,218]
    assert all(fixtures[0]['expected_flags'].values())
    assert not fixtures[1]['expected_flags']['budget_ok']
    assert fixtures[7]['expected_flags']['budget_ok']
    assert effective_season(fixtures[8]['profile'])=='Summer'
    assert fixtures[9]['expected_flags']['region_ok'] and fixtures[10]['expected_flags']['region_ok']
    (BASE/'inference_fixtures.json').write_text(json.dumps(fixtures,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    targets.sort()
    result={'status':'PASS','profiles_checked':len(profiles),'all_pairs_checked':count,'feasible_training_validation_test_rows_checked':feasible,'feature_count':len(fields),'disjoint_profiles_by_split':True,'all_candidates_per_profile':True,'city_coverage_by_split':{s:len(v) for s,v in covered.items()},'validated_fixed_edge_cases':len(fixtures),'score_quantiles':{str(q):round(targets[round(q*(len(targets)-1))],4) for q in (0,.1,.25,.5,.75,.9,1)}}
    (BASE/'validation_report.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(result,indent=2))
if __name__=='__main__':main()
