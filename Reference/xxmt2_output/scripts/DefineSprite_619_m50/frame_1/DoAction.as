fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.srand(100) < 11)
      {
         _root.poisonMe();
      }
   }
};
die = function()
{
};
myname = "毒八爪鱼";
myhp = 938;
myatk = 530;
mydef = 400;
maxcharge = 80;
myatktype = "g8";
mytimes = 1;
mygold = 49;
myexp = 5;
effpoison = 1;
special = "毒攻击";
effect = "被击中后有一定机会中毒。";
