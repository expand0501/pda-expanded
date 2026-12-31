"""Lists delivery, stash and laboratory-document tasks with the item each one uses and whether that item has a picture.
Reads the winning task configs named by the index (run tools/gamma-index.ps1 first). Usage: python list_carry.py <profile>"""
import os,re,sys
sys.argv=sys.argv[:2]; HERE=os.path.dirname(os.path.abspath(__file__))
exec(open(HERE+'/list_fetch.py',encoding='utf-8').read().split('lists=collections')[0])
done={l for l in read(HERE+'/../../src/02 Quest item pictures/gamedata/configs/items/settings/qip_pictures.ltx') if l and l[0]!='['}
tasks=collections.defaultdict(dict)
for p in list(files.values())+dltx:
    cur=None
    for l in read(p):
        m=re.match(r'[!@]?\[([^\]]+)\]',l)
        if m: cur=m[1]
        elif cur and '=' in l: k,v=l.split('=',1); tasks[cur].setdefault(k.strip(),v.strip())
for t,d in sorted(tasks.items()):
    f=d.get('status_functor'); items=[]
    if f=='delivery_task': items=re.findall(r'on_init_delivery_task\(([^)]*)\)',d.get('on_job_descr',''))[0].split(':')[3:]
    elif f=='drx_sl_quest_item_task_status': items=['drx_sl_quest_item_'+x for x in re.findall(r'drx_sl_create_quest_stash\([^:)]*:(\d+)\)',d.get('on_job_descr',''))] or ['NOT FOUND']
    elif f=='drx_sl_retrieve_item_task_status': items=[d.get('status_functor_params','NOT FOUND')]
    if items: print(f"{f:32} {t:60} {' '.join(s+('' if s in done else ' (none)') for s in items)}")
