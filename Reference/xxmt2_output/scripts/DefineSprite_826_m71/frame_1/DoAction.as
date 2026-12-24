fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   idx = parseInt(idx);
   idy = parseInt(idy);
   _root.chgrid("i11",idx + 1,idy);
   _root.chgrid("i11",idx - 1,idy);
   _root.chgrid("i16",idx,idy - 1);
   _root.chgrid("i11",idx + 1,idy - 1);
   _root.chgrid("i11",idx - 1,idy - 1);
   _root.chgrid("i11",idx,idy - 2);
   _root.chgrid("i11",idx + 1,idy - 2);
   _root.chgrid("i11",idx - 1,idy - 2);
   _root.getAchievement("nachieve",31);
};
myname = "黄金龙";
changeme = "i11";
myhp = 3000;
myatk = 1530;
mydef = 1240;
maxcharge = 110;
myatktype = "g19";
mytimes = 1;
mygold = 200;
myexp = 180;
special = "黄金身体";
effect = "它整个身体都是黄金，总之击败它后就是有很多钱啦！！！";
