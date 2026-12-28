extends SceneTree
## Keepsakes and toys on the observation deck. One cell = 24 x 24 pixels.
const INK={
	"x":"0f132c","o":"202742","b":"3e4271","s":"5673a1","l":"99c5e4","w":"fffbe6",
	"r":"86343f","c":"c34032","p":"e57358","g":"fb9947","y":"ffe477","a":"237284","t":"47c6c2",
	"i":"93fff6","v":"64406b","q":"d58399","h":"ffc7a6","j":"665171","e":"d1e3e7"
}
const PATTERNS=[
[
"             xx",
"            xyx",
"           xywx",
"          xyggy",
"           xxrx",
"          xxewxx",
"         xwewxoxx",
"        xwiwwxspx",
"       xiwwwexswpx",
"      xwewiywxlwepx",
"     xwllwyywxssslx",
"    xwiwwwggeexbx",
"   xeelllleeeexox",
"   xxxxxxxxxxxxbxxx",
" xxxettttilewwwwwilxxxx",
"xwwwwwielslleewwwwleeex",
" xweellllbssewweeelslx",
"  xslleeebbeewwelylsx",
"   xssslbxswwellsslx",
"    xsbbsxllsssbbbx",
"     xxxxxxxxxxxxx"
],[
"            xx",
"          xxgcxx",
"         xygppgcx",
"         xyppggcx",
"        xwlllllsx",
"        xwxwwewsx",
"     xx xwxwieelsx xx",
"    xwyxwwxwieelsxxeyx",
"    xwhxweexwlelsxwlqx",
"   xywhxeewxxwwxxewlhx",
"   xywhhxeewwwwweelsbx",
"    xlwwxwwewwwweelsbx",
"     xxwwewwwwewweelx",
"      xwwoeewweeoellsx",
"      xwwowwlwwwoeelsx",
"      xwqhewrorweqhlsx",
"      xwweewwrwweelsbx",
"      xxlleeeeeellbsxx",
"     xgpccgllllggccgxx",
"     xwcgyrccccccygccx",
"     xyyybxttttixbgggx",
"      xxx  xyygx  xxx",
"            xyx"
],[
"           xx",
"          xywx",
"          xwyx",
"         xywycx",
"         xwyycx",
"        xywyygcx",
"        xwyyggcx",
"   xxxxxywyyggcxxxxx",
" xywwwwwyyygggggyyyyx",
"  xywwyyyygggggggggx",
"   xyyyggggggggggcx",
"    xyyggcggggcccx",
"     xygccccggccx",
"      xgcccgggcx",
"      xgcgyyggcx",
"     xgggyyyyygcx",
"     xgyyyyccggcx",
"    xgyygccxxcggcx",
"    xygcxx    xccx",
"    xxx         xx"
],[
"              xxxx",
"            xxgyyyx",
"          xxywwyygx",
"         xywwyyggcx",
"        xywwgppggcx",
"       xwwwggeggcx",
"     xxwweeeegggcx",
"    xwweebttbegcx",
"   xgywexiitbexx",
"   xggwexatbbex",
"    xyeelsbbex",
"   xxygweeeeex",
"  xyxxcgweeeex",
" xyggxcggwlex",
"xggggcxxggcx",
"xyccx  xccx",
"xxx xx xcx",
"   xygxxgx",
"  xywggcx",
" xywggcx",
"xyggcxx",
"xycxx",
"xxx"
]]
func _initialize()->void:
	var atlas:=Image.create_empty(96,24,false,Image.FORMAT_RGBA8)
	for n in PATTERNS.size():
		for y in PATTERNS[n].size():
			var row:String=PATTERNS[n][y]
			assert(row.length()<=24)
			for x in row.length():
				if row[x]==" ":continue
				atlas.set_pixel(n*24+x,y,Color(INK[row[x]]))
	quit(atlas.save_png("res://assets/keepsakes.png"))
