# English version: every user-visible Chinese string in the page, and how dates are written.
# Each entry is (Chinese source, English replacement, how many times it must appear).
# build.py stops if a count does not match, so a change to web/book.html cannot slip through untranslated.

MONTHS = "['January','February','March','April','May','June','July','August','September','October','November','December']"
SHORT = "['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']"

PAGE = [
    ('lang="zh-CN"', 'lang="en"', 1),
    # handwriting: Iowan Old Style (on every Mac) for Latin letters; LXGW WenKai still covers any Chinese typed
    ('--hand:"Yulan Hand"', '--hand:"Iowan Old Style","Yulan Hand"', 1),
    ('<title>玉兰手帐', '<title>Magnolia Planner', 1),
    (' · 网页版</title>', ' · Web</title>', -1),
    # dates
    ("const WZ='一二三四五六日'", "const WZ=['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'],WS=['Mo','Tu','We','Th','Fr','Sa','Su'],WA=['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],MF=" + MONTHS + ",MS=" + SHORT, 1),
    ("return d.getMonth()+1+'月'+d.getDate()+'日'}", "return MS[d.getMonth()]+' '+d.getDate()}", 1),
    ('<b>${d.getMonth()+1}月${d.getDate()}日</b><span>星期${WZ[wi(s)]}</span>', '<b>${MF[d.getMonth()]} ${d.getDate()}</b><span>${WZ[wi(s)]}</span>', 1),
    ('<b>${D(t).getDate()}</b><span>星期${WZ[i]}</span><p>', '<b>${D(t).getDate()}</b><span>${WA[i]}</span><p>', 1),
    ('<span>星期${WZ[i]}</span>', '<span>${WZ[i]}</span>', 2),
    ('<b>${zh(m)}至${zh(z)}</b>', '<b>${zh(m)} – ${zh(z)}</b>', 1),
    ('<b>${y}年${mo}月</b>', '<b>${MF[mo-1]} ${y}</b>', 1),
    ('${[...WZ].map(c=>`<i>${c}</i>`)', '${WS.map(c=>`<i>${c}</i>`)', 1),
    ('aria-label="第${k+1}周，${zh(m)}至${zh(add(m,6))}"', 'aria-label="Week ${k+1}, ${zh(m)} – ${zh(add(m,6))}"', 1),
    ('<span>${zh(ok(m)?m:FIRST)}至${zh(', '<span>${zh(ok(m)?m:FIRST)} – ${zh(', 1),
    ("<span>${+m.slice(5)}月${m.slice(5)=='12'", "<span>${MS[+m.slice(5)-1]}${m.slice(5)=='12'", 1),
    ("filter(Boolean).join('　')", "filter(Boolean).join(' · ')", 1),
    # labels and hints
    ('aria-label="把没做完的顺延到今天"', 'aria-label="Carry unfinished items over to today"', 1),
    ('aria-label="完成第${i+1}条"', 'aria-label="Done: item ${i+1}"', 1),
    ('aria-label="第${i+1}条"', 'aria-label="Item ${i+1}"', 1),
    ("aria-label=\"第${n}页，${f1?'合上本子':a=='next'?'翻到下一页':'翻到上一页'}\"", "aria-label=\"Page ${n}, ${f1?'close the notebook':a=='next'?'next page':'previous page'}\"", 1),
    ("const MN=['还没记','花苞','半开','盛开']", "const MN=['Not yet','Bud','Half open','Full bloom']", 1),
    ("aria-label=\"心情：${MN[m]}\" title=\"${m?MN[m]:'今天的心情'}\"", "aria-label=\"Mood: ${MN[m]}\" title=\"${m?MN[m]:'Mood today'}\"", 1),
    ("b.setAttribute('aria-label','心情：'+MN[m]);b.title=m?MN[m]:'今天的心情'", "b.setAttribute('aria-label','Mood: '+MN[m]);b.title=m?MN[m]:'Mood today'", 1),
    ('aria-label="今天"', 'aria-label="Today"', 1),
    ('aria-label="新想法"', 'aria-label="New ideas"', 1),
    ('aria-label="新反馈"', 'aria-label="Feedback"', 1),
    ('aria-label="翻到${zh(t)}"', 'aria-label="Go to ${zh(t)}"', 1),
    ('aria-label="${zh(t)}的安排，一行一件"', 'aria-label="Plans for ${zh(t)}, one per line"', 1),
    ('aria-label="本周重点"', 'aria-label="Focus this week"', 1),
    ('aria-label="本周小确幸"', 'aria-label="Little joys this week"', 1),
    ('aria-label="查找全年写过的内容"', 'aria-label="Search everything you have written"', 1),
    ("['一周安排',rest(x).join('，')]", "['Week plan',rest(x).join(', ')]", 1),
    ("(t.d?'，已完成':'')", "(t.d?', done':'')", 1),
    ('没有找到，换一个词试试。', 'Nothing found. Try another word.', 1),
    ('aria-label="查找" title="查找"', 'aria-label="Search" title="Search"', 1),
    ('aria-label="回到今天" title="回到今天"', 'aria-label="Back to today" title="Back to today"', 1),
    ('aria-label="回到上次写的那页" title="回到上次写的那页"', 'aria-label="Back to the last page you wrote on" title="Back to the last page you wrote on"', 1),
    ('aria-label="翻开手帐"', 'aria-label="Open the planner"', 1),
    ("'点封面翻开'", "'Click the cover to open'", -1),
    ('左右拖动纸面，或点两边的页码翻页。网页版不会保存，2026年12月有示例内容', 'Drag the paper left or right, or click a page number, to turn the page. The web version does not save; December 2026 has sample entries.', -1),
    ('左右拖动纸面，或点两边的页码翻页', 'Drag the paper left or right, or click a page number, to turn the page', -1),
    ("[['红墙','#a8281b',0],['黄墙','#c99a38',1]]", "[['Red wall','#a8281b',0],['Yellow wall','#c99a38',1]]", 1),
    ('aria-label="封面：${n}"', 'aria-label="Cover: ${n}"', 1),
    # desktop app only (added by mac/adapt.py)
    ("'保存好了'", "'Saved'", -1),
    ('刚才写的没能保存，请先别关手帐，正在重试', 'Your latest writing was not saved yet. Please keep the planner open; trying again', -1),
    # sample entries (web version only)
    ("e.today='去图书馆，顺路买了新的笔。';e.fb='朋友说封面颜色可以再浅一点。';e.todo[0]={t:'整理封面参考图',d:true};e.todo[1]={t:'回复邮件',d:true};",
     "e.today='Went to the library and bought a new pen on the way.';e.fb='A friend said the cover could be a little lighter.';e.todo[0]={t:'Sort cover references',d:true};e.todo[1]={t:'Reply to emails',d:true};", -1),
    ("e.idea='封面用绢本的底色，配白玉兰。';e.todo[0]={t:'画三张草图',d:true};e.todo[4]={t:'洗衣服',d:false};",
     "e.idea='Silk-scroll background for the cover, with white magnolias.';e.todo[0]={t:'Draw three sketches',d:true};e.todo[4]={t:'Do the laundry',d:false};", -1),
    ("e.today='天气很好，走了很远的路。';e.idea='下周试试每天早上先写四件最重要的事。';",
     "e.today='Lovely weather. Walked a long way.';e.idea='Next week, try writing down the four most important things first thing each morning.';", -1),
    ("e.todo[0].t='交作业初稿';e.todo[4].t='买画材';e.todo[5]={t:'给妈妈打电话',d:true};day('2026-12-15').plan='下午三点见导师，记得带草图\\n买橘子';day('2026-12-16').plan='交房租\\n和朋友看展';day('2026-12-18').plan='小组讨论';",
     "e.todo[0].t='Hand in first draft';e.todo[4].t='Buy art supplies';e.todo[5]={t:'Call Mum',d:true};day('2026-12-15').plan='Meet my tutor at 3 pm, bring the sketches\\nBuy oranges';day('2026-12-16').plan='Pay the rent\\nExhibition with friends';day('2026-12-18').plan='Group discussion';", -1),
    ("week('2026-12-07').joy='和朋友吃了热红酒，走回家的路上看到玉兰的花苞。';week('2026-12-07').focus='把封面定下来';",
     "week('2026-12-07').joy='Mulled wine with friends, and magnolia buds on the walk home.';week('2026-12-07').focus='Settle on the cover';", -1),
]
