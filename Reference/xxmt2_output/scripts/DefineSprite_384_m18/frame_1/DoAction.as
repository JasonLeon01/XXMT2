fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 12)
      {
         _root.poisonMe();
      }
   }
};
die = function()
{
};
myname = "毒丧尸";
myhp = 660;
myatk = 500;
mydef = 387;
maxcharge = 70;
myatktype = "g6";
mytimes = 1;
mygold = 48;
myexp = 5;
effpoison = 1;
special = "毒攻击";
effect = "被击中后有一定机会中毒。";
