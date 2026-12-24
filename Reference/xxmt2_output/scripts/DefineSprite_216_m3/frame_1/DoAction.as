fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 20)
      {
         _root.poisonMe();
      }
   }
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
   _root.getAchievement("nachieve",31);
};
myname = "毒龙";
myhp = 2500;
myatk = 1346;
mydef = 999;
maxcharge = 120;
myatktype = "g20";
mytimes = 1;
mygold = 700;
myexp = 150;
effpoison = 1;
special = "毒攻击";
effect = "被击中后有一定机会中毒。";
