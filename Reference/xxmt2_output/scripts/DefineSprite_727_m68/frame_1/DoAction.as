fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if((_root.machar.mysta == "正常" || _root.machar.mysta == "衰弱") && _root.srand(100) < 14)
      {
         _root.machar.weakMe(effweak);
      }
   }
};
die = function()
{
};
myname = "骷髅战士";
changeme = "m67";
myhp = 830;
myatk = 570;
mydef = 390;
maxcharge = 76;
myatktype = "g39";
mytimes = 1;
mygold = 20;
myexp = 3;
effweak = 3;
special = "不死‧衰弱攻击";
effect = "死后藉四周的邪恶能量而重生，并获新特殊能力。\n被击中后有一定机会变成衰弱状态。";
