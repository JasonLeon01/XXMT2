fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if(_root.machar.mysta == "正常" && _root.srand(100) < 20)
      {
         _root.poisonMe();
      }
      else if(_root.machar.mysta == "中毒" && _root.srand(100) < 60)
      {
         _root.upStat("","mtmpdef",10);
         _root.upStat("monpic","mtmpatk",10);
      }
   }
};
die = function()
{
};
myname = "龙蝠";
myhp = 1247;
myatk = 1501;
mydef = 1307;
maxcharge = 80;
myatktype = "g1";
mytimes = 2;
mygold = 95;
myexp = 10;
effpoison = 1;
special = "猛毒";
effect = "攻击有一定机会使主角中毒。\n如果主角已在毒状态时，它每次攻击有机会使攻击力与防御力提升。";
