fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   _root.chgrid("h14",7,2);
   msg = _root.tmsg;
   msg.id[2] = "m85";
   msg.id[3] = "h14";
   msg.name[2] = "魔界之王‧古顿";
   msg.name[3] = "国王";
   msg.msg = new Array();
   msg.msg.push("2不可能！这不可能发生！我堂堂魔界之王竟然会...咳...");
   msg.msg.push("0到..此为止了！你不能再在人间作恶了...");
   msg.msg.push("3我能动了！谢谢你，这位勇士，又是你再一次救了这个国家！");
   msg.msg.push("1太好了！父王，你终于回复正常了！我很担心你呢...幸好...");
   msg.msg.push("2呀呀呀呀呀呀呀！还没完呢！！！！我得不到的东西也不能够留下来！！！");
   msg.msg.push("2(全身发出紫光)");
   msg.msg.push("3不好了！他想与这里同归于尽！");
   msg.msg.push("0我不会让你这么做的...咳咳...");
   msg.msg.push("2看你现在的样子，你还能阻止我吗？你还能阻止我吗？！！");
   msg.msg.push("0不试..试怎知道！...即使是拼上我的性命！我也得阻止你！！！");
   msg.msg.push("2好！就看你能怎样！");
   msg.msg.push("0呀呀呀呀呀！");
   msg.msg.push("1勇士！不要啊！！！！！！！！");
   msg.msg.push("8ending-0");
   _root.showDialog();
};
myname = "魔界之王-古顿";
changeme = "m85";
myhp = 5000;
myatk = 1966;
mydef = 1542;
maxcharge = 160;
myatktype = "g48";
mytimes = 1;
mygold = 0;
myexp = 0;
special = "超负荷魔力";
effect = "发出的魔力冲击会在主角和公主之间跳弹并做成伤害。每次跳弹的伤害减少20%，总共跳弹四次。";
