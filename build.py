"""生成玉兰手帐。

    python3 build.py               生成中文网页版：build/玉兰手帐.html（双击用浏览器打开，内容不保存）
    python3 build.py --mac         生成中文 Mac 桌面版：build/玉兰手帐.app（需要 Xcode 命令行工具）
    加上 --en 就是英文版（Magnolia Planner）。Add --en for the English version.

手写字体：默认用 fonts/ 里的霞鹜文楷；想换就把你有权使用的 .ttf 放到 fonts/hand.ttf。
"""
import base64, glob, os, subprocess, sys, urllib.parse

ROOT = os.path.dirname(os.path.abspath(__file__))
P = lambda *a: os.path.join(ROOT, *a)
os.makedirs(P('build'), exist_ok=True)
b64 = lambda f: base64.b64encode(open(f, 'rb').read()).decode()

GRAIN = "url(\"data:image/svg+xml," + urllib.parse.quote("<svg xmlns='http://www.w3.org/2000/svg' width='420' height='420'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.55 .7' numOctaves='4' stitchTiles='stitch'/><feColorMatrix values='0 0 0 0 .5  0 0 0 0 .49  0 0 0 0 .42  .26 0 0 0 -.075'/></filter><rect width='420' height='420' fill='#fff'/><rect width='420' height='420' filter='url(#n)'/></svg>") + "\")"
# 手写字体：fonts/hand.ttf 优先（自己换的字体），否则用随仓库附带的霞鹜文楷（SIL OFL 1.1）
# 自己的字体：fonts/ 里除霞鹜文楷以外的 .ttf/.otf，放进去就用，不用改名；只能放一个
MINE = sorted(f for f in os.listdir(P('fonts')) if f.lower().endswith(('.ttf', '.otf')) and f != 'LXGWWenKai-Regular.ttf' and not f.startswith('.'))
if len(MINE) > 1:
    sys.exit('fonts/ 里有不止一个字体，请只留一个 / More than one font in fonts/, keep only one: ' + ', '.join(MINE))
HAND = P('fonts', MINE[0]) if MINE else P('fonts', 'LXGWWenKai-Regular.ttf')
EN = '--en' in sys.argv
NAME = 'Magnolia Planner' if EN else '玉兰手帐'


def english(s):
    import importlib.util
    spec = importlib.util.spec_from_file_location('en', P('i18n', 'en.py')); en = importlib.util.module_from_spec(spec); spec.loader.exec_module(en)
    for zh, tr, n in en.PAGE:
        c = s.count(zh)
        if n >= 0 and c != n:
            sys.exit(f'i18n/en.py：这句在页面里出现 {c} 次，应为 {n} 次 / appears {c} times, expected {n}: {zh[:60]}')
        s = s.replace(zh, tr)
    return s


def assemble(html, flip):
    s = html.replace('FLIPJS', open(flip).read()).replace('GRAINSRC', GRAIN[4:-1])
    s = s.replace("z-index:3;mix-blend-mode:multiply}", "z-index:3;mix-blend-mode:multiply;background-blend-mode:multiply}").replace('GRAIN', GRAIN)
    for q in '01':
        s = s.replace('COVER' + q, 'data:image/jpeg;base64,' + b64(P('art', 'covers', f'cov{q}.jpg')))
    # 手写字体可选；没有就退回系统楷体
    if os.path.exists(HAND):
        s = s.replace('__HAND__', ('data:font/otf;base64,' if HAND.lower().endswith('.otf') else 'data:font/ttf;base64,') + b64(HAND))
    else:
        i = s.index('@font-face{font-family:"Yulan Hand"'); j = s.index('}', i) + 1
        s = s[:i] + s[j:]
    # 只在使用字体的地方补上备用字体；@font-face 里的名字必须保持单独一个，否则整条声明会被浏览器丢掉
    s = s.replace('font-family:"Yulan Hand";', 'font-family:"__HANDNAME__";').replace('"Yulan Hand"', '"Yulan Hand","Kaiti SC","STKaiti","KaiTi",serif').replace('"__HANDNAME__"', '"Yulan Hand"')
    mood = ','.join('"m%d":"data:image/png;base64,%s"' % (i, b64(P('art', 'mood', f'mood{i}.png'))) for i in (1, 2, 3))
    pages = ','.join(f'"{os.path.basename(f)[:-5]}":"data:image/webp;base64,{b64(f)}"' for f in sorted(glob.glob(P('art', 'pages', '*.webp'))))
    s = s.replace('const ART={};', 'const ART={' + mood + ',' + pages + '};')
    return english(s) if EN else s


if '--mac' not in sys.argv:
    out = P('build', NAME + '.html')
    open(out, 'w').write(assemble(open(P('web', 'book.html')).read(), P('web', 'flip.js')))
    print('网页版：', out)
else:
    subprocess.run([sys.executable, P('mac', 'adapt.py')], check=True)
    open(P('build', 'index.html'), 'w').write(assemble(open(P('build', 'app.html')).read(), P('mac', 'flip.js')))
    extra = [a for a in sys.argv[sys.argv.index('--mac') + 1:] if a != '--en'] + (['-D', 'EN'] if EN else [])
    env = dict(os.environ, APP_NAME=NAME, BUNDLE_ID=os.environ.get('BUNDLE_ID', 'local.yulan.planner' + ('.en' if EN else '')))
    subprocess.run(['bash', P('mac', 'pack.sh'), P('build', NAME + '.app')] + extra, check=True, cwd=ROOT, env=env)
    print('桌面版 / Mac app:', P('build', NAME + '.app'))
