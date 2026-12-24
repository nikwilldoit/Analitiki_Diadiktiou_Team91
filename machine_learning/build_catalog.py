"""Rebuild the annotated ML catalogue from the ROAM V2 Dart sources."""
import argparse
import json
import re
import math
from pathlib import Path

ACTIVITIES = ['Hiking','Museums','Local food','Beach','Nightlife','Shopping','Nature','Wellness']
SEASONS = ['Spring','Summer','Autumn','Winter']
# Subjective synthetic priors (1..5); NOT survey measurements or live travel advice.
# Activity order is above. Seasons are calendar seasons (Mar-May, Jun-Aug, Sep-Nov, Dec-Feb).
# Every row is reviewed against the city's V2 description and activities.
PRIORS = {
'gr':             ('35524532','5543'),
'fr':             ('25515522','4543'),
'it':             ('25514532','5454'),
'es':             ('35555532','5544'),
'pt':             ('34544542','5544'),
'is':             ('52311355','3543'),
'jp':             ('45523443','5353'),
'th':             ('53513555','3225'),
'vn':             ('34513443','5435'),
'ca':             ('54534554','3552'),
'us':             ('25515532','4543'),
'ma':             ('44513543','5254'),
'no':             ('53411254','3542'),
'id':             ('53554555','3543'),
'ch':             ('53422455','4545'),
'gr-thessaloniki':('34534532','5543'),
'gr-chania':      ('44554554','5542'),
'fr-lyon':        ('34514432','4543'),
'fr-nice':        ('34544443','5543'),
'it-florence':    ('25513532','5454'),
'it-naples':      ('34544542','5544'),
'es-madrid':      ('25515532','5354'),
'es-seville':     ('34514432','5254'),
'pt-porto':       ('34534442','5543'),
'is-akureyri':    ('52311255','3543'),
'jp-tokyo':       ('25515533','5353'),
'jp-osaka':       ('24515532','5353'),
'th-bangkok':     ('25515534','3225'),
'th-phuket':      ('33554555','3225'),
'vn-hochiminh':   ('24514532','4345'),
'vn-danang':      ('44554554','5533'),
'ca-montreal':    ('34514543','3552'),
'ca-toronto':     ('24534532','3552'),
'us-chicago':     ('25534532','3552'),
'us-sanfrancisco':('44524543','4554'),
'ma-fes':         ('34513532','5254'),
'ma-essaouira':   ('33543554','5544'),
'no-oslo':        ('45523543','3552'),
'id-jakarta':     ('24514532','3443'),
'ch-zurich':      ('44514543','4545'),
'deu-berlin':     ('25515532','4543'),
'deu-munich':     ('44514443','4544'),
'gbr-london':     ('25515532','4543'),
'gbr-edinburgh':  ('45513443','4543'),
'aus-sydney':     ('44554554','5454'),
'aus-melbourne':  ('34534543','5454'),
'bra-rio':        ('53555554','5454'),
'bra-saopaulo':   ('25515532','5454'),
'zaf-capetown':   ('53544554','5454'),
'zaf-johannesburg':('34514543','5544'),
}

# Fixture—not a live timetable or routing engine. Non-flight travel is limited
# conservatively to mainland Europe; flight means a generic air-based itinerary.
LAND_EXCLUDED = {'is','gbr','gr-chania'}

def distance_km(lat,lon):
    a,b=map(math.radians,(37.98,lat))
    dlat=b-a; dlon=math.radians(lon-23.72)
    h=math.sin(dlat/2)**2+math.cos(a)*math.cos(b)*math.sin(dlon/2)**2
    return 6371*2*math.asin(math.sqrt(min(1,h)))

def enrich(p):
    act,sea=PRIORS[p['id']]
    p['activity_scores']={k:int(v)/5 for k,v in zip(ACTIVITIES,act)}
    p['season_scores']={k:int(v)/5 for k,v in zip(SEASONS,sea)}
    a=p['activity_scores']; d=distance_km(p['lat'],p['lon'])
    p['distance_from_athens_km']=round(d)
    p['min_days']={'Flight': 1 if d<650 else 2 if d<2500 else 3 if d<5500 else 5 if d<10000 else 6}
    if p['region']=='Europe' and p['country_id'] not in LAND_EXCLUDED and p['id'] not in LAND_EXCLUDED:
        p['min_days'].update({'Train / bus':max(1,math.ceil(d/700)*2+1 if d>300 else 1),'Road trip':max(1,math.ceil(d/600)*2+1 if d>300 else 1)})
    # Derived soft priors, intentionally simple and disclosed.
    p['companion_scores']={
      'Solo':round(.45+.25*a['Museums']+.20*a['Local food'],3),
      'Couple':round(.35+.25*a['Wellness']+.20*a['Local food']+.20*a['Beach'],3),
      'Friends':round(.30+.35*a['Nightlife']+.20*a['Local food']+.15*a['Hiking'],3),
      'Family':round(.40+.20*a['Nature']+.20*a['Museums']+.20*a['Beach'],3)}
    p['local_transport_scores']={
      'Public transit':round(.45+.4*a['Museums']+.10*a['Shopping'],3),
      'Walking':round(.40+.3*a['Museums']+.20*a['Local food'],3),
      'Rental car':round(.35+.35*a['Nature']+.25*a['Hiking'],3)}
    p['ideal_days']=3 if d<2500 else 5 if d<5500 else 8
    return p

def extract(lib):
    original=(lib/'core.dart').read_text(encoding='utf-8')
    extra=(lib/'v2_data.dart').read_text(encoding='utf-8')
    out=[]
    for line in original.splitlines():
      if not line.strip().startswith('Destination(id:'): continue
      def get(k):
        m=re.search(r"\b"+k+r":'([^']*)'",line)
        return m.group(1)
      def num(k):
        return float(re.search(r"\b"+k+r":([-\d.]+)",line).group(1))
      p={k:get(k) for k in ('id','city','country','region','description','highlight','tip')}
      p.update(flight_estimate=int(num('flightEstimate')),daily_estimate=int(num('dailyEstimate')),lon=num('lon'),lat=num('lat'),vibe=re.search(r"vibe:TravelVibe\.(\w+)",line)[1],activities=re.findall(r"'([^']*)'",re.search(r"activities:\[(.*?)\]",line)[1]))
      p['country_id']=p['id'].split('-')[0];out.append(enrich(p))
    pat=re.compile(r"^\s*_d\('([^']+)','([^']+)','([^']+)','([^']+)','[^']+',([-\d.]+),([-\d.]+),TravelVibe\.(\w+),(\d+),(\d+),'([^']*)','([^']*)',\[(.*?)\],'([^']*)'\),",re.M)
    for m in pat.finditer(extra):
      i,city,country,region,lon,lat,vibe,flight,daily,desc,highlight,acts,tip=m.groups()
      p=dict(id=i,country_id=i.split('-')[0],city=city,country=country,region=region,lon=float(lon),lat=float(lat),vibe=vibe,flight_estimate=int(flight),daily_estimate=int(daily),description=desc,highlight=highlight,activities=re.findall(r"'([^']*)'",acts),tip=tip)
      out.append(enrich(p))
    assert len(out)==50 and set(p['id'] for p in out)==set(PRIORS), 'Catalogue differs from ROAM V2; review priors.'
    assert len({p['country_id'] for p in out})==20
    return out

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('--lib',type=Path,required=True,help='Path to V2 lib directory')
    ap.add_argument('--output',type=Path,default=Path(__file__).with_name('destinations.json'))
    args=ap.parse_args()
    args.output.write_text(json.dumps(extract(args.lib),ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
