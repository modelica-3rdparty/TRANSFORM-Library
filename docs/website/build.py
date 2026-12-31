"""build.py [output folder] [page ...]: makes the documentation website, one page per file in pages/. With page names, only
those are built and checked, for a quick look. plan.txt says which classes are on which page.

A page file holds the content only. This script holds the format: the headings and their order, the top of the page,
the tables of evidence (from evidence.json, written from recorded test runs) and the table of ports and parameters
(from the library itself, data/interface.json). It stops if a page leaves the format."""
import sys,os,re,json,html,csv,glob,shutil
import yaml,markdown
from latex2mathml.converter import convert
H=os.path.dirname(os.path.abspath(__file__)); OUT=sys.argv[1] if len(sys.argv)>1 else H+'/out'; ONLY=sys.argv[2:]
sys.path.insert(0,H+'/tools'); import plan
UT=os.environ.get('TRANSFORM_UNITTESTS') or os.path.abspath(H+'/../../../TRANSFORM-UnitTests'); PLAN,_=plan.pages(); CURVES=json.load(open(H+'/data/curves.json')) if os.path.exists(H+'/data/curves.json') else {}; IO=json.load(open(H+'/data/interface.json'))
PAGE_OF={c:f for f,p in PLAN.items() for c in p['classes']}; url_of=lambda c:c.replace('.','/')+'.html'
esc=lambda s:html.escape(str(s),quote=True)
# ---- the format -----------------------------------------------------------------------------------------------
SECTIONS=['Choosing','Equations','Assumptions and limits','Use','Example','Ports and parameters','Implementation','Verification and validation','References']
AUTO={'Ports and parameters','Verification and validation','References'}       # made by this script
NEED={'component':{'Equations','Assumptions and limits','Use','Example'},'correlation':{'Equations','Assumptions and limits','Use','Example'},
      'material':{'Equations','Assumptions and limits','Use'},'function':{'Assumptions and limits','Use','Example'},'package':{'Choosing'}}
KINDS=[('code','Code verification','Compares the implemented equations with exact solutions, hand calculations or independent calculations.'),
       ('calculation','Calculation verification','Estimates the numerical error of a calculation by refining its mesh or its time step. It holds for the case shown; your own case needs its own check.'),
       ('validation','Validation','Compares predictions with measurements. Judge whether the conditions are close enough to your intended use.')]
BAD=[r'\bwe\b',r'\bour\b',r'\bsimply\b',r'\beasily\b',r'\bobviously\b',r'\bvery\b',r'\baccurate(ly)?\b',r'\brobust\b',r'\bNQA',r'\bqualified\b',r'\butilize',r'\bcolour',r'\bmetre',r'\bfibre\b',r'\bbehaviour',r'—',r'\bpreviously\b',r'\bused to\b',r'\bno longer\b',r'\bnow\b']
def stop(p,m): sys.exit(f'{p}: {m}')
# ---- text ------------------------------------------------------------------------------------------------------
def tex(s,block=False):
    m=convert(s,display='block' if block else 'inline'); return m.replace('<math xmlns="http://www.w3.org/1998/Math/MathML"','<math')
def md(s):
    keep=[]
    def k(x): keep.append(x); return f'QMATH{len(keep)-1}Q'
    s=re.sub(r'\$\$(.+?)\$\$',lambda m:'\n\n'+k(tex(m[1].strip(),True))+'\n\n',s,flags=re.S)
    s=re.sub(r'(?<!\\)\$([^$\n]+?)\$',lambda m:k(tex(m[1])),s)
    h=markdown.markdown(s,extensions=['tables','sane_lists','fenced_code'])
    h=h.replace('<table>','<div class="t"><table>').replace('</table>','</table></div>').replace('<th>','<th scope="col">')
    h=re.sub(r'<p>QMATH(\d+)Q</p>',lambda m:f'<div class="eq">{keep[int(m[1])]}</div>',h)
    return re.sub(r'QMATH(\d+)Q',lambda m:keep[int(m[1])],h)
def mdi(s): return re.sub(r'^<p>|</p>$','',md(s).strip())
def cite(h,refs):                                   # [Key] -> number with link
    for i,r in enumerate(refs): h=h.replace(f"[{r['key']}]",f'<a class="cite" href="#ref-{i+1}">[{i+1}]</a>')
    return h
slug=lambda s:re.sub(r'[^a-z0-9]+','-',re.sub(r'<[^>]+>','',s).lower()).strip('-')
num=lambda x,n=2:(f'{x:.{n}g}' if (x==0 or 1e-3<=abs(x)<1e4) else (lambda a,b:f'{a}·10<sup>{int(b)}</sup>'.replace('1·','') if a=='1' else f'{a}·10<sup>{int(b)}</sup>')(*f'{x:.{n-1}e}'.split('e'))).replace('-','−')
# ---- evidence ---------------------------------------------------------------------------------------------------
EV=json.load(open(H+'/data/evidence.json'))
def check(p,c):
    """one row: limit, result and state from the recorded runs; a result written by hand has no limit"""
    c['tests']=c.get('tests') or [c.get('test') or stop(p,f"check without a test: {c['what']}")]
    T={(n,k):r for n in c['tests'] for k,r in (EV['tests'].get(n) or stop(p,f'no recorded run of {n}')).items()}
    want=[k for k,r in enumerate(EV['runs']) if r['tool'].startswith(c.get('only',''))]       # only: a test that is marked for one tool; the row says so
    if c.get('only') and c['only'] not in c['what']: stop(p,f"the row does not name the only tool: {c['tests']}")
    if not want or set(T)!={(n,str(k)) for n in c['tests'] for k in want}: stop(p,f"not run in every tool: {c['tests']}")
    for r in T.values():
        if r['status']!='PASS': c['failed']=True
    if 'result' in c: c.update(state='none',limit_h='',result_h=mdi(c['result']));  return c
    worst=None
    for r in T.values():
        for v in c['vars']:
            for q in r['quantities'].get(v) or stop(p,f"{c['tests']} has no limit for {v}"):
                if q['kind']=='points': e,l,rel=q['error'],q['limit'],q['relative']
                else:
                    mid=(q['min']+q['max'])/2; mid=0 if abs(mid)<1e-9*(q['max']-q['min']) else mid; l=(q['max']-q['min'])/2; e=max(abs(q['lo']-mid),abs(q['hi']-mid)); rel=mid!=0 and not c.get('show')
                    if q['min']==0 and not c.get('show'): e,l,rel=q['hi'],q['max'],None      # a size with an upper limit, such as an error
                    if rel: e/=abs(mid); l/=abs(mid)
                    if c.get('show')=='value': c.setdefault('value',[]).append((q['lo']+q['hi'])/2); c['lohi']=(q['min'],q['max'])
                if worst is None or e/l>worst[0]: worst=(e/l,e,l,rel)
                if not q['passed']: c['failed']=True
    _,e,l,rel=worst; u='%' if rel else c.get('unit') or ('' if rel is None else None); u=u if u is not None else stop(p,f"unit missing: {c['what']}"); f=100 if rel else c.get('scale',1)
    if c.get('relative_to'): u='%'; f=100/c['relative_to']
    if 'value' in c: c['limit_h']=f"{num(c['lohi'][0],3)} to {num(c['lohi'][1],3)}"; c['result_h']=' to '.join(dict.fromkeys(num(x,3) for x in (min(c['value']),max(c['value']))))
    else:
        c['limit_h']=f"{num(l*f)}{' ' if u else ''}{u}"; c['result_h']=(f"{num(e*f)} {u}" if e>=l/20 else f"below {num(l*f/20)} {u}").strip()
    c['state']='missed' if c.get('failed') else 'met'; return c
def status(cs,na):
    if na: return 'na','Not applicable'
    if not cs: return 'no','No direct check'
    w=[c for c in cs if c['state']!='none']; k=len(cs)-len(w); m=sum(c['state']=='met' for c in w); s=[]; pl=lambda n,x:f"{n} {x}{'s' if n!=1 else ''}"
    allsys=bool(w) and all(c.get('level')=='system' for c in w)
    if w: s.append(f"{pl(len(w),'system check' if allsys else 'check')} within {'its limit' if len(w)==1 else 'limits'}" if m==len(w) else f"{len(w)-m} of {pl(len(w),'check')} outside its limit")
    if k: s.append(pl(k,'reported comparison'))
    return ('miss' if m<len(w) else 'part' if k or allsys else 'ok'),', '.join(s)
ic=lambda d:f'<svg class="mk" viewBox="0 0 16 16" aria-hidden="true">{d}</svg>'
C='<circle cx="8" cy="8" r="6" fill="none" stroke="currentColor" stroke-width="2"/>'
MARK={'ok':ic('<circle cx="8" cy="8" r="7" fill="currentColor"/>'),'part':ic(C+'<path d="M8 2a6 6 0 0 0 0 12z" fill="currentColor"/>'),'no':ic(C),'miss':ic('<path d="M3 3l10 10M13 3L3 13" stroke="currentColor" stroke-width="3"/>'),'na':ic('<path d="M2 8h12" stroke="currentColor" stroke-width="2"/>')}
# ---- ports and parameters ----------------------------------------------------------------------------------------
def tables(d,main):
    u=lambda x:esc(x).replace('.','·') if x and x!='1' else ''
    row=lambda r,dflt:f"<tr role=row><td role=cell><code>{esc(r['name'])}</code></td><td role=cell>{esc(r['comment'])}</td><td role=cell data-l=Unit>{u(r['unit'])}</td>"+(f"<td role=cell data-l=Default>{'<code>'+esc(r['default'])+'</code>' if r['default'] else 'calculated' if r.get('calculated') else 'must be set'}</td>" if dflt else '')+'</tr>'
    head=lambda dflt:'<thead><tr role=row><th role=columnheader>Name</th><th role=columnheader>Meaning</th><th role=columnheader>Unit</th>'+('<th role=columnheader>Default</th>' if dflt else '')+'</tr></thead>'
    tab=lambda g,dflt:f'<div class="t"><table class="io" role=table>{head(dflt)}<tbody>{"".join(row(r,dflt) for r in g["rows"])}</tbody></table></div>'
    G=sorted(d['groups'],key=lambda g:(g['title'].startswith('Visual'))*3 or (g['title'].startswith('Advanced'))*2 or (g['title'].startswith('Init'))*1); o=''
    if main:
        for g in d['ports']: o+=f"<h3 id=\"{slug(g['title'])}\">{esc(g['title'])}</h3>{tab(g,g['default'])}"
        if G:
            o+='<h3 id="parameters">Parameters</h3>'+('<label class="find" for="pf">Find a parameter <input id="pf" type="search" autocomplete="off"></label><p class="small" id="pfn" aria-live="polite"></p>' if sum(len(g['rows']) for g in G)>15 else '')
            o+=''.join(f"<details class=\"pg\"><summary>{esc(g['title'])} <span class=\"small\">{len(g['rows'])}</span></summary>{tab(g,True)}</details>" for g in G)
    else: o=''.join(f"<p class=\"small\"><b>{esc(g['title'])}</b></p>{tab(g,g.get('default',True))}" for g in d['ports']+G) or '<p>No ports or parameters.</p>'
    return o
def interface(f):
    """the main class in full; the other classes of the page folded, each under its own name"""
    C=PLAN[f]['classes']; o='<p class="small">Taken from the library. Values are in the unit shown, also where the tool displays another one.</p>'; m=IO[C[0]]
    if m['ports'] or m['groups']: o+=(f'<p>For <code>{C[0].split(".")[-1]}</code>:</p>' if len(C)>1 else '')+tables(m,True)
    if len(C)>1:
        o+='<h3 id="other-classes">Other classes on this page</h3>'+('<label class="find" for="cf">Find a class <input id="cf" type="search" autocomplete="off"></label><p class="small" id="cfn" aria-live="polite"></p>' if len(C)>12 else '')
        for c in C[1:]: o+=f'<details class="cl" id="{slug(c)}"><summary>{wb(short(c,C))} <span class="small">{esc(IO[c]["comment"])}</span></summary><p class="cls"><code>{wb("TRANSFORM."+c)}</code></p>{tables(IO[c],False)}</details>'
    return o
wb=lambda c:re.sub(r'([._])',r'\1<wbr>',esc(c))
def short(c,C):
    """last name of a class, with as much of its package as needed to tell it from the others of the page"""
    p=c.split('.')
    for k in range(1,len(p)+1):
        n='.'.join(p[-k:])
        if sum(x.endswith('.'+n) or x==n for x in C)==1: return n
    return c
# ---- one page ----------------------------------------------------------------------------------------------------
TRACE=[]; INDEX=[]
VERSION=re.search(r'^\s*version="([^"]+)"',open(plan.LIB+'/package.mo').read(),re.M)[1]
R=EV['runs']; TOOLS=' and '.join(re.sub(r' Version|,.*','',r['tool']) for r in R)
import subprocess
public=subprocess.run(['git','-C',UT,'merge-base','--is-ancestor',R[0]['tests'],'origin/main']).returncode==0
REV=R[0]['tests'] if public else 'origin/main'; GH='https://github.com/WyrdLab/TRANSFORM-UnitTests/blob/'+REV.replace('origin/','')+'/'   # the recorded state, as soon as it is public
FILES=set(subprocess.run(['git','-C',UT,'ls-tree','-r','--name-only',REV],capture_output=True,text=True,check=True).stdout.split('\n'))
def link(path,text,tip=''): return f'<a href="{GH}{path}" title="{esc(tip)}">{text}</a>' if path in FILES else f'<span title="{esc(tip)}">{text}</span> (not public yet)'
def sec_text(b,n): m=re.search(r'^## '+n+r'\n(.*?)(?=^## |\Z)',b,flags=re.M|re.S); return m[1] if m else ''
def front(p,fm):
    try: return yaml.safe_load(fm)
    except yaml.YAMLError as e: stop(p,'front matter: '+str(e).split('\n')[0]+f' (line {e.problem_mark.line+2}); a text with a colon needs quotes')
def page(f):
    raw=open(f).read(); _,fm,body=raw.split('---\n',2); p=os.path.basename(f); P=front(p,fm); key=p[:-3]; kind=P['kind']
    if key not in PLAN and kind!='package': stop(p,'not in plan.txt')
    C=PLAN[key]['classes'] if key in PLAN else []; cls=P['class']; group=PLAN[key]['group'] if key in PLAN else P['group']
    if C and cls!='TRANSFORM.'+C[0]: stop(p,f'class is not the main one of plan.txt, TRANSFORM.{C[0]}')
    if kind not in NEED: stop(p,f'unknown kind {kind}')
    # the text: headings, words, sentences
    parts=re.split(r'^## (.+)$',body,flags=re.M); names=[x.strip() for x in parts[1::2]]
    if parts[0].strip(): stop(p,'text before the first heading')
    for n in names:
        if n not in SECTIONS or n in AUTO: stop(p,f'heading not in the format: {n}')
    if names!=[s for s in SECTIONS if s in names]: stop(p,f'headings out of order: {names}')
    need=NEED[kind]|({'Choosing'} if len(C)>1 else set())
    if need-set(names): stop(p,f'missing: {need-set(names)}')
    if len(C)>1 and len(C)<=12:
        for c in C:
            if not re.search(r'\b'+re.escape(c.split('.')[-1])+r'\b',sec_text(body,'Choosing')): stop(p,f'Choosing does not name {c}')
    plain=re.sub(r'\$\$.*?\$\$|`[^`]*`|\$[^$\n]*\$|\{\{.*?\}\}|\]\([^)]*\)','',re.sub(r'^references:.*?^---$','',raw,flags=re.S|re.M),flags=re.S)
    for b in BAD:
        for m in re.finditer(b,plain,flags=re.I): stop(p,f'word not wanted: "{m[0]}" in "...{plain[max(0,m.start()-40):m.end()+30]!r}"')
    if re.search(r'^#+ .*\?',body,flags=re.M): stop(p,'a heading is a question')
    if len(re.findall(r'[.!?](\s|$)',P['summary'].strip()))>3: stop(p,'summary longer than three sentences')
    refs=P.get('references',[]); sec=dict(zip(names,parts[2::2])); figs=[]
    def fill(t):
        def fig(m):
            n=m[1].strip(); s=open(f'{H}/figures/{n}.html').read(); mk,_,js=s.partition('<script>'); figs.append(js.replace('</script>','')); return f'\n\n<figure class="fig" id="fig-{n}">{mk}<figcaption>{cite(mdi(m[2].strip()),refs)}</figcaption></figure>\n\n'
        def cur(m):                                     # {{curves | caption}}: properties of all materials of the page
            A=[CURVES[c] for c in C if c in CURVES] or stop(p,'no curves for this page'); mk,_,js=open(H+'/figures/_curves.html').read().partition('<script>'); figs.append(js.replace('</script>','').replace('@@DATA@@',json.dumps(A,ensure_ascii=False,separators=(',',':'))))
            return f'\x04<figure class="fig" id="fig-curves">{mk}<figcaption>{cite(mdi(m[1].strip()),refs)}</figcaption></figure>\x05'
        t=re.sub(r'\{\{curves \| (.+?)\}\}',cur,t,flags=re.S)
        t=re.sub(r'\{\{figure ([\w-]+) \| (.+?)\}\}',lambda m:'\x04'+fig(m).strip()+'\x05',t,flags=re.S)
        t=re.sub(r'\{\{code ([\w.-]+)\}\}',lambda m:'\x04<div class="copy"><button type="button">Copy</button><pre><code>'+esc(open(f'{H}/examples/{m[1]}').read().strip())+'</code></pre></div>\x05',t)
        hold=[]
        t=re.sub('\x04(.*?)\x05',lambda m:(hold.append(m[1]),f'\n\nHOLD{len(hold)-1}X\n\n')[1],t,flags=re.S)
        h=md(t); h=re.sub(r'<p>HOLD(\d+)X</p>',lambda m:hold[int(m[1])],h)
        h=re.sub(r'<h3>(.*?)</h3>',lambda m:f'<h3 id="{slug(m[1])}">{m[1]}</h3>',h); return cite(h,refs)
    out={n:fill(t) for n,t in sec.items()}
    used=set()                                                # the same heading in two sections: the later one gets the section's name in front
    for n in out:
        def one(m):
            i=m[1] if m[1] not in used else slug(n)+'-'+m[1]; used.add(i); return f'<h3 id="{i}">'
        out[n]=re.sub(r'<h3 id="([^"]*)">',one,out[n])
    # evidence
    cs=[check(p,dict(c)) for c in P.get('checks',[])]; na=P.get('not_applicable',{}); glance=''; rep=any(c['state']=='none' for c in cs)
    ev=(f'<p>For a check, the result is the deviation that comes closest to its limit, over all conditions listed and in both {TOOLS}; for a convergence study it is the observed order. The limit is the one the automatic test applies. Whether it is small enough for your use is for you to judge.'+(' A <b>reported comparison</b> comes from the linked analysis; its automatic test sets no limit on the agreement.' if rep else '')+'</p>' if cs else '')+'<p><a href="{ROOT}guide.html#evidence">How to read this section</a></p>'
    if kind!='package':
        for k,title,q in KINDS:
            mine=[c for c in cs if c['kind']==k]; st,tx=status(mine,na.get(k)); sc=P['scope'].get(k) or na.get(k) or ''
            glance+=f'<a class="g {st}" href="#{slug(title)}"><span class="gl">{title}</span><span class="gs">{MARK[st]} {tx}</span>'+(f'<span class="gw">{mdi(P["adverse"][k])}</span>' if P.get('adverse',{}).get(k) else '')+f'<span class="gt">{mdi(sc)}</span></a>'
            ev+=f'<h3 id="{slug(title)}">{title}</h3><p class="small">{q}</p>'
            if na.get(k): ev+=f'<p>Not applicable. {cite(mdi(na[k]),refs)}</p>'
            elif not mine: ev+=f"<p>No direct check. {cite(mdi(P.get('none',{}).get(k,'')),refs)}</p>"
            else:
                rows=''
                for c in mine:
                    s={'met':'<span class="s ok">'+MARK['ok']+' within limit</span>','missed':'<span class="s miss">'+MARK['miss']+' limit missed</span>','none':'<span class="s part">'+MARK['part']+' reported comparison</span>'}[c['state']]
                    pg=f"docs/validation/{c['page']}/README.md"; text=open(f'{UT}/{pg}').read()
                    for x in c['tests']:
                        if x.split('.')[-1] not in text: stop(p,f"{pg} does not name the test {x}")
                    tn=', '.join(link(x.replace('.','/')+'.mo',esc(x.split('.')[-1]).replace('_','_<wbr>'),x) for x in c['tests'])+' · '+link(pg,'Analysis')
                    sysn='Whole system, not this model alone. ' if c.get('level')=='system' else ''
                    note=f"<span class=\"note\">{cite(mdi(c['note']),refs)}</span>" if c.get('note') else ''
                    rows+=f"<tr role=row><td role=cell>{cite(mdi(c['what']),refs)}<span class=\"src\">{sysn}Test{'s' if len(c['tests'])>1 else ''}: {tn}</span></td><td role=cell data-l=\"Compared with\"><div>{cite(mdi(c['reference']),refs)}</div></td><td role=cell class=\"n\" data-l=\"Limit\">{c['limit_h'] or 'none set'}</td><td role=cell class=\"n\" data-l=\"Result\"><span>{c['result_h']}</span>{s}{note}</td></tr>"
                    TRACE.append([cls,title,re.sub(r'[`$]','',c['what']),re.sub(r'[`$]','',c['reference']),re.sub('<[^>]+>','',c['limit_h']),re.sub('<[^>]+>','',c['result_h']),{'met':'within limit','missed':'limit missed','none':'reported comparison'}[c['state']],';'.join(c['tests']),';'.join(c.get('vars',[]))]+['; '.join(r['tool'] for r in R),R[0]['library'],R[0]['tests'],R[0]['date']])
                ev+=f'<div class="t"><table class="ev" role=table><thead><tr role=row><th role=columnheader>Quantity and conditions</th><th role=columnheader>Compared with</th><th role=columnheader>Limit</th><th role=columnheader>Result</th></tr></thead><tbody>{rows}</tbody></table></div>'
        ev+=f"<h3 id=\"not-covered\">Not covered</h3>{cite(md(P['not_covered']),refs)}" if P.get('not_covered') else stop(p,'not_covered is missing')
        ev+='<h3 id="run-record">Run record</h3><div class="t"><table class="io"><tr><th scope="col">Tool</th><th scope="col">System</th><th scope="col">Date</th><th scope="col">TRANSFORM</th><th scope="col">Tests</th></tr>'+''.join(f"<tr><td>{esc(r['tool'].split(',')[0].replace(' Version',''))}</td><td>{esc(r['os'].capitalize())}</td><td class=n>{r['date']}</td><td class=n>{VERSION}, <code>{r['library']}</code></td><td class=n><code>{r['tests']}</code></td></tr>" for r in R)+'</table></div>'
        out['Verification and validation']=ev
        io=interface(key) if C else ''
        if io: out['Ports and parameters' ]=io
    if refs: out['References']='<ol class="refs">'+''.join(f'<li id="ref-{i+1}">{mdi(r["text"])}</li>' for i,r in enumerate(refs))+'</ol>'
    for r in refs:
        if f"[{r['key']}]" not in raw.split('references:')[0]+body: stop(p,f"reference never cited: {r['key']}")
    fn=bool(C) and all(IO[c]['kind']=='function' for c in C); title=lambda s:('Inputs and outputs' if fn else 'Ports and parameters') if s=='Ports and parameters' else s
    order=[s for s in SECTIONS if s in out]; nav=''.join(f'<a href="#{slug(title(s))}">{title(s)}</a>' for s in order)
    path=cls.split('.'); url='/'.join(path[1:])+'.html' if kind!='package' else 'overview/'+key+'.html'; root='../'*url.count('/')
    main=''.join(f'<section><h2 id="{slug(title(s))}">{title(s)}</h2>{out[s]}</section>' for s in order)
    top=f'''<p class="crumb">{esc(group) if kind=='package' else f'<a href="{root}index.html#{slug(group)}">{esc(group)}</a>'}</p><h1>{esc(P['title'])}</h1>''' + (f'<p class="cls"><code>{wb(cls)}</code>'+(f' <a href="#other-classes">and {len(C)-1} more</a>' if len(C)>1 else '')+'</p>' if kind!='package' else '') + f'''
<p class="lead">{mdi(P['summary'])}</p>'''+(f'<p class="lim"><b>Main limit</b> {mdi(P["limit"])}</p>' if P.get('limit') else '')+(f'<div class="glance" role="group" aria-label="Evidence at a glance">{glance}</div>' if glance else '')
    write(url,P['title'],root,nav,top+main,'\n'.join(figs)); INDEX.append((group,P['title'],url,C,kind,re.split(r'(?<=\.)\s',P['summary'].strip())[0],key))
    for c in C[1:]: redirect(c,url)
    for c in C:                                     # the help of release 1.4.0 links to the old name of the package; drop in 2.0.0
        if '.DiscretizedModels.' in c: redirect(c,url,c.replace('.DiscretizedModels.','.DiscritizedModels.'))
def nb(h):                                          # numbers stay with their digits and units, formulas with the punctuation behind them
    out=[]
    for k,x in enumerate(re.split(r'(<pre.*?</pre>|<code>.*?</code>|<svg.*?</svg>|<math.*?</math>|<[^>]*>)',h,flags=re.S)):
        out.append(x if k%2 else re.sub(r'(?<=\d) (?=(%|K|Pa|MPa|kPa|bar|m|mm|s|rpm|°C|kg/|W/|J/|rad/)(?![A-Za-z]))','\u00a0',re.sub(r'(?<=\d) (?=\d{3}(?!\d))','\u00a0',x)))
    return re.sub(r'(<math(?:(?!</math>).)*</math>|<code>[^<]*</code>)([.,;:)]+)',r'<span class="nb">\1\2</span>',''.join(out),flags=re.S)
def redirect(c,url,old=None):
    """an address of its own for each class, so that its help page can link to it"""
    to='../'*c.count('.')+url+'#'+slug(c); f=f'{OUT}/{url_of(old or c)}'; os.makedirs(os.path.dirname(f),exist_ok=True)
    open(f,'w').write(f'<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>{esc(c)}</title><meta http-equiv="refresh" content="0; url={to}"><p><a href="{to}">{esc(c)}</a></p></html>')
def write(url,title,root,nav,main,js=''):
    main=nb(main)
    base=open(H+'/base.html').read(); css=open(H+'/style.css').read()
    s=base.replace('@@TITLE@@',esc(title)).replace('@@CSS@@',css).replace('@@NAV@@',nav).replace('@@MAIN@@',main).replace('@@JS@@',js).replace('@@VERSION@@',VERSION).replace('{ROOT}',root)
    os.makedirs(os.path.dirname(f'{OUT}/{url}') or OUT,exist_ok=True); open(f'{OUT}/{url}','w').write(s); print(url,len(s)//1024,'kB')
for f in sorted(glob.glob(H+'/pages/*.md')):
    if not ONLY or os.path.basename(f)[:-3] in ONLY: page(f)
g=open(H+'/guide.md').read(); gh=md(g)
for ch,k in {'●':'ok','◐':'part','✕':'miss','○':'no','–':'na'}.items(): gh=gh.replace('<td>'+ch+' ',f'<td class="{k}">{MARK[k]} ')
gh=re.sub(r'<h2>(.*?)</h2>',lambda m:f'<h2 id="{slug(m[1])}">{m[1]}</h2>',gh)
write('guide.html','How to read these pages','',''.join(f'<a href="#{slug(x)}">{x}</a>' for x in re.findall(r'^## (.+)$',g,flags=re.M)),'<h1 class="first">How to read these pages</h1>'+gh)
GROUPS=list(dict.fromkeys(p['group'] for p in PLAN.values())); ORDER={f:k for k,f in enumerate(PLAN)}; rows=''; find=[]
for g in GROUPS:
    L=sorted((x for x in INDEX if x[0]==g),key=lambda x:(x[4]!='package',ORDER.get(x[6],0)))
    if not L: continue
    rows+=f'<h2 id="{slug(g)}">{esc(g)}</h2><ul class="idx">'+''.join(f'<li><a href="{u}">{esc(t)}</a><p>{mdi(d)}</p>'+(f"<p class=\"small\">{', '.join(esc(short(c,C)) for c in C[:6])}{f' and {len(C)-6} more' if len(C)>6 else ''}</p>" if C else '')+'</li>' for _,t,u,C,k,d,_k in L)+'</ul>'
    for _,t,u,C,k,d,_k in L: find+=[[c,url_of(c),IO[c]['comment'],t] for c in C]
box='<label class="find" for="af">Find a class <input id="af" type="search" autocomplete="off" placeholder="for example Pressurizer"></label><p class="small" id="afn" aria-live="polite"></p><ul class="idx" id="afl"></ul>'
js='{const A='+json.dumps(find,ensure_ascii=False).replace('</','<\\/')+""",q=document.getElementById('af'),n=document.getElementById('afn'),l=document.getElementById('afl');q.oninput=()=>{const w=q.value.trim().toLowerCase().split(/\\s+/).filter(Boolean);l.textContent='';n.textContent='';if(!w.length)return;const last=x=>x[0].split('.').pop().toLowerCase(),r=A.filter(x=>w.every(k=>(x[0]+' '+x[2]+' '+x[3]).toLowerCase().includes(k))).sort((a,b)=>w.some(k=>last(b).includes(k))-w.some(k=>last(a).includes(k)));n.textContent=r.length+(r.length===1?' class':' classes')+' found'+(r.length>30?', the first 30 shown':'');for(const x of r.slice(0,30)){const i=document.createElement('li'),a=document.createElement('a'),c=document.createElement('code'),p=document.createElement('p');a.href=x[1];a.textContent=x[0].split('.').pop();c.textContent=x[0];p.textContent=x[2];i.append(a,c,p);l.append(i)}}}"""
write('index.html','TRANSFORM documentation','',''.join(f'<a href="#{slug(g)}">{esc(g)}</a>' for g in GROUPS if any(x[0]==g for x in INDEX)),'<h1 class="first">TRANSFORM documentation</h1><p class="lead">TRANSFORM is a Modelica library for thermal-hydraulic and nuclear systems. A page describes one class or a family of related ones, and all pages have the same sections in the same order.</p><p><a href="guide.html">How to read these pages</a></p>'+box+rows,js)
plain_text=lambda x:re.sub(r'(?:\b1|([\d.]+))?·?10[-−](\d+)',lambda m:f"{m[1] or 1}e-{m[2]}",x) if isinstance(x,str) and re.fullmatch(r'(below )?([\d.]+·)?10[-−]\d+( \S+)?',x) else x
with open(OUT+'/evidence.csv','w',newline='') as o:
    w=csv.writer(o); w.writerow('class,category,quantity and conditions,compared with,limit,result,state,test,variables,tools,library commit,tests commit,date'.split(',')); w.writerows([[plain_text(x) for x in r] for r in TRACE])
print(len(TRACE),'rows of evidence')
