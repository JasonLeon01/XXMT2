fight = function()
{
   var _loc2_ = _root.monsterMagicHit();
   heal = Math.round(_loc2_ / 2);
   if(heal > 0)
   {
      _root.battle.mtmphp += heal;
      _root.showHeal(heal,_root.battle.monpic._x,_root.battle.monpic._y - 10);
   }
};
die = function()
{
};
myname = "混沌术士";
myhp = 708;
myatk = 250;
mydef = 1110;
maxcharge = 180;
myatktype = "g28";
mytimes = 1;
mygold = 92;
myexp = 10;
special = "血魔法";
effect = "给予主角的伤害会部份回复至自身的体力。";
