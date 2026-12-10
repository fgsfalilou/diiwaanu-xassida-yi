"""Fabrique /en/, /ar/, /it/ d'une page FR à partir des dictionnaires tr_<lang>.json (clé = texte FR)."""
import json,re,sys,html,os
from html.parser import HTMLParser
LANGS=['en','ar','it']
NAMES={'fr':'FR','en':'EN','ar':'AR','it':'IT'}
LABEL={'fr':'Français','en':'English','ar':'العربية','it':'Italiano'}
BASE='https://www.diiwaanu-xassida-yi.com'
ATTRS={'title','alt','aria-label','placeholder','content'}

def translate(src, tr, translated_pages, lang, page):
    out=[]; pos=0
    # texte hors balises
    class P(HTMLParser):
        def __init__(s): super().__init__(convert_charrefs=False); s.skip=0; s.edits=[]
        def handle_starttag(s,t,a):
            if t in('script','style'): s.skip+=1
        def handle_endtag(s,t):
            if t in('script','style'): s.skip-=1
        def handle_data(s,dd):
            if s.skip: return
            x=dd.strip(); key=html.unescape(x)
            if x and key in tr:
                line,col=s.getpos(); s.edits.append((line,col,dd,dd.replace(x,html.escape(tr[key],quote=False),1)))
    p=P(); p.feed(src)
    lines=src.split('\n'); offs=[0]
    for l in lines: offs.append(offs[-1]+len(l)+1)
    res=src
    for line,col,old,new in sorted(p.edits,key=lambda e:(e[0],e[1]),reverse=True):
        i=offs[line-1]+col
        assert res[i:i+len(old)]==old
        res=res[:i]+new+res[i+len(old):]
    # attributs
    def attr(m):
        k,q,v=m.group(1),m.group(2),m.group(3); key=html.unescape(v)
        return f'{k}={q}{html.escape(tr[key],quote=True)}{q}' if key in tr else m.group(0)
    res=re.sub(r'\b(title|alt|aria-label|placeholder|content)=(["\'])(.*?)\2',attr,res)
    # liens relatifs
    def link(m):
        k,q,u=m.group(1),m.group(2),m.group(3)
        if re.match(r'(https?:|mailto:|tel:|#|/|data:|javascript:)',u) or u=='': return m.group(0)
        path=u.split('#')[0].split('?')[0]
        if path in translated_pages: return m.group(0)
        return f'{k}={q}../{u}{q}'
    res=re.sub(r'\b(href|src|srcset|poster|action)=(["\'])(.*?)\2',link,res)
    res=re.sub(r"url\((['\"]?)(?!https?:|data:|/|\.\./)([^)'\"]+)\1\)",lambda m:f"url({m.group(1)}../{m.group(2)}{m.group(1)})" if not m.group(2).startswith('../') else m.group(0),res)
    # langue
    res=re.sub(r'<html lang="fr"',f'<html lang="{lang}"'+(' dir="rtl"' if lang=='ar' else ''),res,1)
    res=res.replace(f'href="{BASE}/{page}"',f'href="{BASE}/{lang}/{page}"').replace(f'content="{BASE}/{page}"',f'content="{BASE}/{lang}/{page}"')
    return res

SW_CSS='''<style id="lang-sw">.lang-sw{display:flex;gap:4px;align-items:center;margin-inline-start:auto;margin-inline-end:8px}.lang-sw a{font:700 .78rem/1 system-ui,sans-serif;color:#f1d98a;border:1px solid rgba(201,162,39,.55);border-radius:14px;padding:5px 7px;text-decoration:none}.lang-sw a[aria-current]{background:#C9A227;color:#0B3D2E}[dir=rtl] body{text-align:right}[dir=rtl] .ticker{direction:ltr;overflow:hidden}[dir=rtl] .skip-link:not(:focus){left:auto;right:-9999px}@media(max-width:520px){.lang-sw a{padding:4px 5px;font-size:.7rem}}</style>'''

def switcher(cur,page,depth):
    pre='../' if depth else ''
    links=[]
    for l in ['fr']+LANGS:
        href=pre+(page if l=='fr' else f'{l}/{page}')
        if cur!='fr' and l==cur: href=page
        elif cur!='fr' and l!='fr': href=f'../{l}/{page}'
        links.append(f'<a href="{href}" hreflang="{l}" lang="{l}" title="{LABEL[l]}"'+(' aria-current="true"' if l==cur else '')+f'>{NAMES[l]}</a>')
    return '<nav class="lang-sw" aria-label="Langue / Language">'+''.join(links)+'</nav>'

def hreflang(page):
    tags=[f'<link rel="alternate" hreflang="fr" href="{BASE}/{page}">']
    tags+= [f'<link rel="alternate" hreflang="{l}" href="{BASE}/{l}/{page}">' for l in LANGS]
    tags.append(f'<link rel="alternate" hreflang="x-default" href="{BASE}/{page}">')
    return '\n  '.join(tags)

def decorate(res,cur,page):
    res=res.replace('site.js?v=biblio115','site.js?v=i18n2')
    res=re.sub(r'\s*<style id="lang-sw">.*?</style>','',res,flags=re.S)
    res=re.sub(r'\s*<link rel="alternate" hreflang="[^"]*" href="[^"]*">','',res)
    res=re.sub(r'<nav class="lang-sw".*?</nav>','',res,flags=re.S)
    res=res.replace('</head>','  '+hreflang(page)+'\n  '+SW_CSS+'\n</head>',1)
    # après le bouton XAM de l'en-tête
    m=re.search(r'(<a class="header-xam"[^>]*>.*?</a>)',res,re.S)
    sw=switcher(cur,page,cur!='fr')
    res=res[:m.end()]+sw+res[m.end():] if m else res.replace('<button class="menu-toggle"',sw+'<button class="menu-toggle"',1)
    return res

if __name__=='__main__':
    src_dir,out_dir,pages=sys.argv[1],sys.argv[2],sys.argv[3:]
    for page in pages:
        src=open(os.path.join(src_dir,page),encoding='utf-8-sig').read()
        os.makedirs(out_dir,exist_ok=True)
        open(os.path.join(out_dir,page),'w',encoding='utf-8').write('﻿'+decorate(src,'fr',page))
        for l in LANGS:
            tr=json.load(open(f'tr_{l}.json'))
            r=decorate(translate(src,tr,set(pages),l,page),l,page)
            os.makedirs(os.path.join(out_dir,l),exist_ok=True)
            open(os.path.join(out_dir,l,page),'w',encoding='utf-8').write('﻿'+r)
        print('ok',page)
