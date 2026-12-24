fight = function()
{
   if(_root.monsterNormalHit() != -1)
   {
      if((_root.machar.mysta == "正常" || _root.machar.mysta == "衰弱") && _root.srand(100) < 20)
      {
         _root.machar.weakMe(effweak);
      }
   }
};
die = function()
{
};
myname = "不死战士";
changeme = "m21";
myhp = 1100;
myatk = 1240;
mydef = 800;
maxcharge = 100;
myatktype = "g39";
mytimes = 1;
mygold = 22;
myexp = 3;
effweak = 9;
special = "不死‧衰弱攻击";
effect = "死后藉四周的邪恶能量而重生，并获新特殊能力。\n被击中后有一定机会变成衰弱状态。";
