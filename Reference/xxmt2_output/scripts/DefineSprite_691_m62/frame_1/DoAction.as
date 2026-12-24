fight = function()
{
   _root.monsterSuperMagic();
};
die = function()
{
   _root.canfly = 1;
   msg = _root.tmsg;
   msg.id[2] = "m62";
   msg.name[2] = "魔神‧些多";
   msg.msg = new Array();
   msg.msg.push("2呀！...人类怎么可能有这个力量！");
   msg.msg.push("0没错你是很强大！可是现在的我还不能死！！咳...！");
   msg.msg.push("2哈哈哈...没关系了，反正魔界之王已经率领大军到你们的世界进行占领了！");
   msg.msg.push("2如何行动顺利的话，你们那里早已被我们占领了！！！引诱你来只是调虎离山之计！哈哈哈");
   msg.msg.push("0可恶！怎么会这样！");
   msg.msg.push("2......反正你现在也做不了什么...我告诉你，真正的出口真的就是在你进来的地方。");
   msg.msg.push("2哈哈，快点回去看看自己的家园被破坏成怎样吧！.....鸣呀......");
   msg.msg.push("0断气了，我们快回去！可能还赶得及的！");
   msg.msg.push("1好的！我也很担心了...");
   msg.msg.push("0不用担心，我一定会把所有魔物消灭的！");
   msg.msg.push("1好...谢谢你。");
   msg.msg.push("8getAchievement-nachieve-30");
   msg.msg.push("8chgrid-f2-6-9");
   _root.showDialog();
};
myname = "魔神‧些多";
changeme = "i23";
myhp = 1630;
myatk = 310;
mydef = 1104;
maxcharge = 160;
myatktype = "g34";
mytimes = 1;
mygold = 700;
myexp = 300;
special = "秘术‧死寂光环";
effect = "全体魔法攻击，\n战斗中主角不会增加气息。";
if(maptype != undefined)
{
   _root.canfly = 0;
}
