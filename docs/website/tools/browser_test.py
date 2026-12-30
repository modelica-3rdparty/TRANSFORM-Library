import glob,json,os,re,sys
from playwright.sync_api import sync_playwright
from PIL import Image
E=os.environ.get('CHROMIUM'); O=os.path.abspath(sys.argv[1])+'/'  # the built site; CHROMIUM: a browser other than Playwright's own
P={'pipe':'Fluid/Pipes/GenericPipe_MultiTransferSurface.html','pump':'Fluid/Machines/Pump_FourQuadrant.html','bank':'HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_Grimison_FlowAcrossTubeBanks.html','guide':'guide.html','index':'index.html'}
R=json.load(open('run/ref.json')); err=[]; ext=set()
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=E)
    for n,u in P.items():
        g=b.new_page(viewport={'width':1280,'height':900},color_scheme='light'); g.on('pageerror',lambda e:err.append((n,str(e)))); g.on('console',lambda m:err.append((n,m.text)) if m.type=='error' else None); g.goto('file://'+O+u)
        bad=g.evaluate('''()=>{const o=[];const ids=new Set();document.querySelectorAll('[id]').forEach(e=>{if(ids.has(e.id))o.push('double id '+e.id);ids.add(e.id)});document.querySelectorAll('a[href^="#"]').forEach(a=>{if(!document.getElementById(a.hash.slice(1)))o.push('dead '+a.hash)});if(document.documentElement.scrollWidth>innerWidth)o.push('wide '+document.documentElement.scrollWidth);if(/HOLD\\d|\\$|\\{\\{|undefined|NaN/.test(document.querySelector('main').innerText.replace(/NaN?[A-Z]/g,'')))o.push('left over text');return o}''')
        for h in g.evaluate("()=>[...document.querySelectorAll('a')].map(a=>a.href)"):
            if h.startswith('file:'): 
                if not os.path.exists(h[7:].split('#')[0]): err.append((n,'missing '+h))
            else: ext.add(h)
        if n=='pump':
            v=[(1,.5),(1,-.7),(.6,1.5),(-.5,-1),(-.8,.6),(1.2,0)]; r=g.evaluate('v=>v.map(x=>pumpMap(...x))',v); print('pump largest difference head',max(abs(x['h']-y) for x,y in zip(r,R['h'])),'torque',max(abs(x['b']-y) for x,y in zip(r,R['b'])))
        if n=='bank':
            v=[(6300,.71,1.5,1.25,8,False),(6300,.71,1.5,1.25,8,True),(3000,.71,2.6,.85,3,False),(9000,.71,3,.6,12,False),(12000,.71,2.2,2.7,1,True)]; r=g.evaluate('v=>v.map(x=>tubeBank(...x).Nu)',v); print('bank largest relative difference',max(abs(x/y-1) for x,y in zip(r,R['nu'])))
        # exercise: controls to both ends, filter, animation
        for c in g.query_selector_all('main input[type=range]'):
            for z in ('min','max','value'): c.evaluate("(e,z)=>{e.value=z==='value'?e.defaultValue:e[z];e.dispatchEvent(new Event('input'))}",z); k=g.evaluate("()=>/NaN|undefined|Infinity/.test(document.querySelector('main').innerHTML)"); k and err.append((n,'NaN',c.get_attribute('id'),z))
        if n=='pump':
            g.fill('#pf','inertia'); g.wait_for_timeout(50); print('find:',g.inner_text('#pfn'),[x.inner_text() for x in g.query_selector_all('main details:not([hidden]) summary')]); g.fill('#pf',''); print('open after clearing:',g.evaluate("()=>document.querySelectorAll('main details[open]').length"))
        if n=='pipe':
            g.click('#mF'); g.click('#pp'); g.wait_for_timeout(700); g.click('#pp'); print('animation:',g.inner_text('#read')); g.locator('#fig-pipe-volumes').screenshot(path='shot/fig-anim.png'); g.click('#mW')
        g.screenshot(path=f'shot/{n}-1.png')
        for s,i in (('use',2),('verification-and-validation',3)):
            if g.query_selector('#'+s): g.evaluate("s=>{document.documentElement.style.scrollBehavior='auto';document.getElementById(s).scrollIntoView()}",s); g.wait_for_timeout(150); g.screenshot(path=f'shot/{n}-{i}.png')
        m=b.new_page(viewport={'width':390,'height':844},color_scheme='dark'); m.goto('file://'+O+u); w=m.evaluate('document.documentElement.scrollWidth'); m.screenshot(path=f'shot/{n}-m.png'); low=m.evaluate("()=>Math.min(...[...document.querySelectorAll('svg:not(.mk) text')].map(e=>e.getBoundingClientRect().height))") if m.query_selector('svg:not(.mk) text') else None; print('smallest text box in figures on the phone, px:',low); [m.locator('main figure').nth(q).screenshot(path=f'shot/{n}-mf{q}.png') for q in range(m.locator('main figure').count())]; m.query_selector('#code-verification') and (m.evaluate("()=>{document.documentElement.style.scrollBehavior='auto';document.querySelector('#validation').scrollIntoView()}"),m.wait_for_timeout(100),m.screenshot(path=f'shot/{n}-mv.png'),m.evaluate('scrollTo(0,0)'));
        if m.query_selector('figure'): m.evaluate("()=>{document.documentElement.style.scrollBehavior='auto';document.querySelector('figure').scrollIntoView()}"); m.wait_for_timeout(150); m.screenshot(path=f'shot/{n}-mf.png')
        k=g.evaluate("()=>[document.querySelectorAll('.eq math').length,document.querySelectorAll('main math').length,(document.querySelector('main').innerText.match(/QMATH|HOLD/g)||[]).length,document.querySelector('header').innerText.match(/Version (\\S+)/)[1]]"); print(n,bad,'phone',w,'equations, formulas, left over, version:',k)
    b.close()
print('errors',err); print(*sorted(ext),sep='\n')
def sheet(names,out,w):
    i=[Image.open(f'shot/{x}.png').convert('RGB') for x in names]; i=[k.resize((w,int(k.height*w/k.width)),Image.LANCZOS) for k in i]; c=Image.new('RGB',((w+10)*len(i),max(k.height for k in i)),'red'); [c.paste(k,(q*(w+10),0)) for q,k in enumerate(i)]; c.save(out,quality=72); print(out,os.path.getsize(out)//1024,'kB')
sheet(['pipe-1','pipe-3'],'shot/s1.jpg',900); sheet(['pump-1','pump-2'],'shot/s2.jpg',900); sheet(['bank-1','bank-2'],'shot/s3.jpg',900); sheet(['pipe-m','pipe-mv','pump-m','bank-m'],'shot/s4.jpg',390); sheet(['pipe-mf0','pipe-mf1','pump-mf0','bank-mf0'],'shot/s5.jpg',390)
