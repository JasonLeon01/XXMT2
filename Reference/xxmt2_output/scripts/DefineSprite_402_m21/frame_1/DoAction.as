fight = function()
{
   var _loc2_ = _root.monsterNormalHit();
   heal = Math.round(_loc2_ / 3);
   if(heal > 0)
   {
      _root.battle.mtmphp += heal;
      _root.showHeal(heal,_root.battle.monpic._x,_root.battle.monpic._y - 10);
   }
};
die = function()
{
};
myname = "不死骷髅兵";
myhp = 1400;
myatk = 1400;
mydef = 601;
maxcharge = 80;
myatktype = "g38";
mytimes = 1;
mygold = 33;
myexp = 4;
special = "吸血攻击";
effect = "给予主角的伤害会部份回复至自身的体力。";
