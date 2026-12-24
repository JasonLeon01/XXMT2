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
myname = "骷髅头目";
myhp = 999;
myatk = 692;
mydef = 90;
maxcharge = 93;
myatktype = "g10";
mytimes = 1;
mygold = 50;
myexp = 6;
effweak = 5;
special = "衰弱攻击";
effect = "被击中后有一定机会变成衰弱状态。";
