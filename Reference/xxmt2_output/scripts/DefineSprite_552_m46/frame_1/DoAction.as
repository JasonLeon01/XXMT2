fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 5)
      {
         _root.poisonMe();
      }
   }
};
die = function()
{
};
myname = "毒蝙蝠";
myhp = 402;
myatk = 426;
mydef = 245;
maxcharge = 80;
myatktype = "g1";
mytimes = 2;
mygold = 46;
myexp = 5;
effpoison = 1;
special = "毒攻击‧二回攻击";
effect = "被击中后有一定机会中毒。\n一回合进行两次攻击。";
