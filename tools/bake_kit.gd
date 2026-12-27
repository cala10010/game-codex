extends SceneTree
## Four hand-pixelled passive upgrades. Run headless from the project root.
## Every row is a native pixel row. No resampling, filtering or vector art.
const INK={
	"x":"101022","o":"19263b","b":"314362","s":"607f99","l":"a7c8d7","w":"fff8df",
	"r":"783835","c":"b8572d","g":"ef983f","y":"ffdc79","a":"197179","t":"40bebe",
	"i":"91ffeb","v":"674778","p":"bf7491","h":"ffb99b","j":"38416b"
}
const PATTERNS=[
[
"        xxxxxxxx",
"       xsblllssbx",
"      xswblsbsbsbx",
"      xwbbxxooobllx",
"     xswoxxxxxxxlbxx",
"    xgllxbobbooxsbgx",
"   xgygcxloooobxbcygx",
"  xittsbgxlboxgclttiax",
"  xwtalllgxxglllsaatax",
" xitaxsoxbsysboxssxatx",
" xwtaxbbbbwgobbbbbxatix",
" xiaaxllslygssllsbxaatx",
"xtatoxwwsyyysslwslxoaax",
"xgtgoxbbbgswbbggbbxgygx",
"xyggxolslgslboblslxxccx",
"xtttxxwsbyllboxlsbxxaax",
"xsslxxoobgswboobsbxxlsx",
" xsoxsslsyslslsllobxsx",
" xxxbllssgbsbsssbobxx",
"    xssslgwllssbbbx",
"    xgtiggggggggggx",
"    xrrcxxoxxxrcrrx",
"     xxx      xxxx"
],[
"                 xxxx",
"               xxbsslx",
"              xwgoblsxx",
"            xxwcygobxwx",
"          xxbcggbggblx",
"         xlcggcygyobrxx",
"       xxswgcgycggoobx",
"      xblbggggcgcobbo",
"     xsiswgcycycooxx",
"    xbtwlygbcgcoox",
"    xilsbglgggobox",
"  xxwttggoogcobx",
" xlsygriggocobx",
"xswlicyyaigbox",
"xsllgcytitgxx",
"xwwbggggbxwx",
" xllwgrboxx",
"  xbslobx",
" xwsxblx",
" xlbxxx",
" xox   x",
"      xix",
"       x"
],[
"        xxxxxxx",
"      xxwhhsyglxx",
"    xxwpvjppgxglpxx",
"   xwhpvbvhyjjcghhpx",
"  xwwpvvvhyvvjrcphpvx",
" xwphhjvgghpjjvrcghhvx",
" xhhphggbgppvvjrgcpppx",
" xplggbbbbgpvvrcgvvvjx",
" xggslbvtixggggbvvjjbx",
"  xblwxiwtaxcgpbjjjbbx",
"  xobllxtaxsgyvbbbbbox",
" xosboswxwgggrjobooxx",
"  xxobbslsgccjbbxxx",
"   xobboosggbbboox",
"   xwlsbsoggyggoox",
"    xwblsbbcccclbx",
"    xbsobsllslwox",
"     xsbooobbbbxx",
"     xxllbboobox",
"      xslsssssx",
"       xobbbbx",
"        xoxxx"
],[
"          xxxx",
"         xgwwyx",
"        xygoxygx",
"        xgx  xgx",
"        xcxxxxcx",
"       xxllllssxx",
"      xgwyyggggccx",
"     xygccrcgcggrcx",
"    xxlgslwlssbgbxx",
"     xbxajjjjbtoox",
"     xlxitataatxsx",
"     xwxitwwtitxsx",
"     xwxtiwwiitxlx",
"     xwxiiwwiitxlx",
"     xlxtiwyyitxsx",
"     xsxtiywwatxbx",
"     xoxaattttaxox",
"     xgsxxxxxxxlgx",
"    xygllwyygggggcx",
"    xlggccggggccccx",
"    xsooblobbbbbbox",
"     xlbslsssssbxx",
"      xxxxxxxxxx"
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
	quit(atlas.save_png("res://assets/passive.png"))
