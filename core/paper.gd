extends RefCounted
## A paper star, a toy badge and the shared model. The old quest counters
## still advance only on the final line of the relevant conversation.
static func talk(who:String,q)->Array:
	match who:
		"lin":
			match q.boat:
				0:return [["lin","你拿一下。捏两边，别捏帆。"],["hero","这船漏水吗？"],["lin","不漏。就是刚才从窗户那儿开回来，撞了三回墙。\n你帮我问问苏遥姐姐，能不能在帆上画张星图？"]]
				1:return [["lin","戴星星帽子的那个。别跟她说我撞墙了。"]]
				2:return [["lin","咦？这里怎么有个歪歪的七？"],["hero","你把帆竖起来看看。"],["lin","啊，是回家的楼梯！"],["lin","这颗纸星星归你。压扁了就捏捏角，还能鼓起来。"]]
			if q.lamp=="bridge":return [["lin","我把桥也画上了。收起来的时候，就把纸对折。"]]
			if q.lamp=="roof":return [["lin","我在高台那儿戳了个眼。你举起来，对着灯看。"]]
			if q.rocket==3:return [["lin","兔子船长没来之前，它还肯靠岸的。"]]
			return [["lin","看阿棠旁边那个架子。小船绕到背面，数三下就出来了。"]]
		"su":
			if q.boat==1:
				return [["su","把帆铺平。这儿是弥雨星，旁边这条线是回七号的航路。"],["hero","她认得星图吗？"],["su","她认得楼梯。笔借我，再添两级。"]]
			if q.boat>=2:
				if q.shift.stamped(2):return [["su","灯果又发芽了。等长高点，能给小铃那条船当桅杆。"]]
				return [["su","她问我为什么没画墙。我说开船的人总得自己看一眼。"]]
			return [["su","能帮我挡一下灯吗？……好。刚才窗上那颗亮的，是你衣扣。"]]
		"tang":
			match q.rocket:
				0:return [["tang","三、二……你看见我船长了吗？"],["hero","什么模样？"],["tang","两只长耳朵，前天刚补过一条腿。\n楼下飞船边，戴红帽子的棉棉抱着呢。你去帮我借一下？"]]
				1:return [["tang","棉棉要是不肯，就说我让船长坐头等舱。"]]
				2:return [["tang","这么薄？"],["hero","棉棉说正好能塞进驾驶舱。"],["tang","还真行。等会儿，先别发射。"],["tang","你蹲低一点，我够不着。给你别个徽章，火箭头朝上。"]]
			if q.boat==3:return [["tang","我想让兔子追上小船。可我一拨，小船也跑了。"]]
			return [["tang","船长刚刚报告，月亮上没有胡萝卜。下一站，食堂。"]]
		"mian":
			if q.rocket==1:return [["mian","借它？不行。线才缝好，一坐火箭又开了。"],["hero","那楼上还等着倒数呢。"],["mian","等我一小会儿。……喏，我给它画了张像。\n让这只去。它留在这儿，陪我看。"]]
			if q.rocket>=2:
				if q.shift.sighting=="gardens":return [["mian","花房那艘船也画了只兔子？我没给他们寄过呀。"]]
				return [["mian","阿棠说要给船长洗澡。我说不行，它是水彩画的。"]]
			return [["mian","嘘。你踩到它的被子了。"],["hero","这顶帽子？"],["mian","白天是帽子。"]]
	return []

static func model(q,turn:int)->Array:
	if q.log.done("starfall") and q.boat!=3 and q.rocket!=3 and turn%2==0:
		return [["tang","你也看见雨眼前面那串亮点了？"],["hero","嗯。引水驳漏了点水，冻成冰了。"],["tang","那我白粘了半天。快，帮我把这几颗糖抠下来。"]]
	if q.boat!=3 and q.rocket!=3:
		return [["tang","那颗蓝的是泵站。你看，这么小，居然天天下雨。"],["hero","你把空间站搁在最边上了？"],["tang","不搁远点，怎么知道你飞了这么久才回来呀。"]]
	if q.boat==3 and q.rocket==3:
		if turn%2==0:
			return [["tang","你听，转到背面就响一下。"],["hero","兔子耳朵蹭着纸帆了？"],["tang","是我塞了片糖纸。要不你背对着它，哪知道它回来了。"]]
		return [["tang","发条往右。对，再拧一格。"],["hero","它俩怎么都往一个方向跑？"],["tang","小铃说，万一撞了，咱们站里又没修纸船的。"]]
	if q.boat==3:
		if q.lamp=="roof":return [["tang","小铃在帆上戳了个洞。转到灯跟前，从这里能看见光。"]]
		return [["tang","别碰帆，转底下这个。"],["hero","那个歪歪的七……"],["tang","小铃说，看见这个，就能找着家。"]]
	return [["tang","慢点拧，船长还没坐好。"],["hero","它倒着呢。"],["tang","等半圈就好。"]]
