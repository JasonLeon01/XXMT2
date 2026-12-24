fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   _root.chgrid("f3",idx + 1,idy);
   _root.chgrid("f3",idx - 1,idy);
   _root.chgrid("f3",idx,idy - 1);
   _root.chgrid("f3",idx + 1,idy - 1);
   _root.chgrid("f3",idx - 1,idy - 1);
   _root.chgrid("f3",idx,idy - 2);
   _root.chgrid("f3",idx + 1,idy - 2);
   _root.chgrid("f3",idx - 1,idy - 2);
   _root.chgrid("f3",idx,idy + 1);
};
myname = "恶龙";
myhp = 1200;
myatk = 608;
mydef = 452;
maxcharge = 60;
myatktype = "g19";
mytimes = 1;
mygold = 120;
myexp = 50;
