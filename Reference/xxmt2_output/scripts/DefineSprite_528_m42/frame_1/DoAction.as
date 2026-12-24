fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   _root.canfly = 1;
   msg = _root.tmsg;
   msg.id[2] = "m42";
   msg.name[2] = "魔王‧格勒第";
   msg.msg = new Array();
   msg.msg.push("2鸣呀...！");
   msg.msg.push("0要结束了！");
   msg.msg.push("2哈哈...我还是胜不了你呢...");
   msg.msg.push("2好吧...我说...到真正魔塔的通道在顶楼....");
   msg.msg.push("2不过往后还有很多厉害的怪物...别以为能轻易离开！呀！............");
   msg.msg.push("2........................\n....................");
   msg.msg.push("0看来已经死了.....\n好吧！我们要往真正的出口进发！");
   msg.msg.push("1嗯。");
   msg.msg.push("8chgrid-f2-6-1");
   _root.m25 = "w35$w35$w35$w35$w35$f7$w35$w35$w35$w35$w35$w35$w35$w35$w35$f3$d5$f3$w35$w35$w35$w35$w35$w35$w35$w35$h2$w35$f3$w35$w35$w35$w35$w35$w35$w35$f3$f3$f1$f3$f3$w35$w35$w35$w35$w35$w35$f3$f3$f3$f3$f3$w35$w35$w35$w35$w35$w35$f3$f3$f3$f3$f3$w35$w35$w35$w35$w35$w35$w2$w2$f3$w2$w2$w35$w35$w35$w35$w35$w35$w2$w2$f6$w2$w2$w35$w35$w35$w35$w35$w35$w35$f6$f4$f6$w35$w35$w35$w35$f3$f3$f3$f6$f4$f3$f4$f6$f3$f3$f3$w35$w35$w35$w35$f6$f4$f6$w35$w35$w35$w35$";
   _root.showDialog();
};
myname = "魔王‧格勒第";
myhp = 600;
myatk = 279;
mydef = 190;
maxcharge = 75;
myatktype = "g13";
mytimes = 2;
mygold = 400;
myexp = 70;
if(maptype != undefined)
{
   _root.canfly = 0;
}
