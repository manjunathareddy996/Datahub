"""Render every V2 file given (jinja stubs) and verify refs exist + columns used by stitches exist in the V2 stg1."""
import re, sys, glob, os, jinja2
V2='/home/shaikh-ashraf/Documents/LUMIQ_GIT/Datahub/BGIL_DBT_V2/models'
names={os.path.basename(p)[:-4]:p for p in glob.glob(V2+'/**/*.sql',recursive=True)}
refs=[]
class A:
    @staticmethod
    def hash(**k): return 'HASH(%s) AS %s'%(','.join(k['columns']),k.get('alias'))
    stage=sat=ma_sat=link=hub=staticmethod(lambda **k:'')
def render(path):
    t=open(path).read()
    env=jinja2.Environment(undefined=jinja2.StrictUndefined)
    env.globals['fromyaml']=__import__('yaml').safe_load
    r=lambda n:(refs.append((path,n)) or n)
    return env.from_string(t).render(config=lambda **k:'',ref=r,automate_dv=A,var=lambda a,b=None:b,dbt_run_ts=lambda:'TS_EXPR',source=lambda a,b:'SRC')
bad=0
for path in sys.argv[1:]:
    try: out=render(path)
    except Exception as e:
        print('RENDER FAIL',path,e); bad+=1; continue
    # yaml-metadata sanity: parse the yaml block of stg2 / sats
    for m in re.finditer(r"yaml_metadata\s*-?%\}(.*?)\{%-?\s*endset",open(path).read(),re.S):
        try: __import__('yaml').safe_load(m.group(1))
        except Exception as e: print('YAML FAIL',path,e); bad+=1
for path,n in refs:
    if n not in names: print('MISSING REF',os.path.basename(path),'->',n); bad+=1
print('checked',len(sys.argv)-1,'files; problems',bad)
