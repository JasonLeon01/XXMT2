fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if((_root.machar.mysta == "正常" || _root.machar.mysta == "衰弱") && _root.srand(100) < 10)
      {
         _root.machar.weakMe(effweak);
      }
   }
};
die = function()
{
};
myname = "闪光八爪鱼";
myhp = 1044;
myatk = 999;
mydef = 826;
maxcharge = 120;
myatktype = "g8";
mytimes = 1;
mygold = 74;
myexp = 8;
effweak = 10;
special = "衰弱攻击";
effect = "被击中后有一定机会变成衰弱状态。";
