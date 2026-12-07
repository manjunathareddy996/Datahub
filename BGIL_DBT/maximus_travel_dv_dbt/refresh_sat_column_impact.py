"""Refresh STATUS in SAT_COLUMN_DROP_IMPACT.xlsx from the live sat files. Run from maximus_travel_dv_dbt/."""
import openpyxl,os,re,yaml,collections
from openpyxl.styles import Font,PatternFill
from openpyxl.utils import get_column_letter
wb=openpyxl.load_workbook('SAT_COLUMN_DROP_IMPACT.xlsx'); d=wb['SAT_COLUMN_IMPACT']
sf={}
for dp,_,fn in os.walk('models'):
    for f in fn:
        if f.endswith('.sql') and 'satellites' in dp: sf[f[:-4]]=os.path.join(dp,f)
def payload(sat):
    m=re.search(r"yaml_metadata -%\}(.*?)\{%-? endset",open(sf[sat]).read(),re.S)
    return set(yaml.safe_load(m.group(1)).get('src_payload') or [])
rows=[r for r in d.iter_rows(min_row=2,values_only=True)]
d.delete_rows(1,d.max_row)
red=PatternFill('solid',fgColor='F8CBAD'); yel=PatternFill('solid',fgColor='FFF2CC'); grn=PatternFill('solid',fgColor='C6EFCE'); blue=PatternFill('solid',fgColor='305496')
cache={}; recs=[]
for _,sat,col,act,whole,src,tot in rows:
    if sat not in sf: st='DONE - sat deleted'
    elif act.startswith('REMOVE'):
        cache.setdefault(sat,payload(sat)); st='TO DO - remove column' if col in cache[sat] else 'DONE - column removed'
    else: st='TO DO - review'
    recs.append((st,sat,col,act,whole,src,tot))
recs.sort(key=lambda r:(not r[0].startswith('TO DO - remove'),not r[0].startswith('TO DO'),r[1],r[2]))
d.append(['STATUS','SATELLITE','COLUMN','ACTION','WHOLE SAT DEAD','SOURCE MODELS THAT NO LONGER FILL IT','TOTAL COLUMNS IN SAT'])
for r in recs:
    d.append(list(r)); d.cell(d.max_row,1).fill=grn if r[0].startswith('DONE') else (red if 'remove' in r[0] else yel)
for c in d[1]: c.font=Font(bold=True,color='FFFFFF'); c.fill=blue
for i,w in enumerate([26,38,48,24,20,100,12],1): d.column_dimensions[get_column_letter(i)].width=w
d.freeze_panes='A2'; d.auto_filter.ref=d.dimensions
per=collections.OrderedDict()
for st,sat,col,act,whole,src,tot in recs:
    p=per.setdefault(sat,{'tot':tot,'rp':0,'rd':0,'chk':0,'del':sat not in sf,'layer':'augmented' if 'sat_aug' in sat else 'standard','todo_cols':[]})
    if st=='TO DO - remove column': p['rp']+=1; p['todo_cols'].append(col)
    elif st=='DONE - column removed': p['rd']+=1
    elif st=='TO DO - review': p['chk']+=1; p['todo_cols'].append(col)
def status(p):
    if p['del']: return 'DONE - sat deleted'
    if p['rp']: return 'TO DO - remove columns'
    if p['chk']: return 'TO DO - review only'
    return 'DONE - columns removed'
todo=sorted([(k,p) for k,p in per.items() if status(p).startswith('TO DO')],key=lambda kv:(not kv[1]['rp'],kv[0]))
done=sorted([(k,p) for k,p in per.items() if status(p).startswith('DONE')],key=lambda kv:(status(kv[1]),kv[0]))
del wb['SUMMARY']; s=wb.create_sheet('SUMMARY',0)
def hdr(row):
    for c in s[row]: c.font=Font(bold=True,color='FFFFFF'); c.fill=blue
s.append(['maximus_travel: sat columns impacted by the dropped source columns']); s['A1'].font=Font(bold=True,size=13)
s.append([])
s.append(['OVERVIEW','SATELLITES']); hdr(s.max_row)
s.append(['TO DO',len(todo)]); s.append(['DONE',len(done)]); s.append(['TOTAL IMPACTED',len(per)])
s.append([])
s.append([f'TABLE 1 - TO DO ({len(todo)} satellites)']); s.cell(s.max_row,1).font=Font(bold=True,size=12,color='C00000')
s.append(['SATELLITE','LAYER','STATUS','COLUMNS TO REMOVE','COLUMNS TO REVIEW','TOTAL COLUMNS IN SAT','COLUMNS TO REVIEW (NAMES)']); hdr(s.max_row)
for sat,p in todo:
    st=status(p); s.append([sat,p['layer'],st,p['rp'],p['chk'],p['tot'],', '.join(p['todo_cols'])])
    s.cell(s.max_row,3).fill=red if p['rp'] else yel
s.append([]); s.append(['Review = the column keeps at least one live source but loses another; usually no change needed.'])
s.append([])
s.append([f'TABLE 2 - DONE ({len(done)} satellites)']); s.cell(s.max_row,1).font=Font(bold=True,size=12,color='548235')
s.append(['SATELLITE','LAYER','STATUS','COLUMNS REMOVED','COLUMNS TO REVIEW','TOTAL COLUMNS IN SAT','']); hdr(s.max_row)
for sat,p in done:
    s.append([sat,p['layer'],status(p),p['tot'] if p['del'] else p['rd'],0,p['tot'],''])
    s.cell(s.max_row,3).fill=grn
s.append([]); s.append(['Notes: tables are shared with opus_travel, so removing a column from the maximus_travel sat does not drop it in Snowflake. File-based trace, not a compile. Statuses are read from the live sat files; re-run refresh_sat_column_impact.py to update.'])
for i,w in enumerate([46,14,28,20,20,22,90],1): s.column_dimensions[get_column_letter(i)].width=w
wb.save('SAT_COLUMN_DROP_IMPACT.xlsx'); print(len(todo),len(done))
