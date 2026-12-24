fight = function()
{
   if(_root.monsterSuperMagic() > 0)
   {
      if(_root.srand(100) < 7)
      {
         _root.poisonMe();
      }
   }
};
die = function()
{
};
myname = "魔法师首领";
myhp = 610;
myatk = 120;
mydef = 210;
maxcharge = 130;
myatktype = "g26";
mytimes = 1;
mygold = 44;
myexp = 5;
effpoison = 1;
special = "冰秘术";
effect = "全体魔法攻击，有机会使主角中毒。";
