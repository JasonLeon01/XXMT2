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
};
myname = "魔界八爪鱼";
myhp = 2008;
myatk = 880;
mydef = 700;
maxcharge = 90;
myatktype = "g21";
mytimes = 1;
mygold = 400;
myexp = 100;
