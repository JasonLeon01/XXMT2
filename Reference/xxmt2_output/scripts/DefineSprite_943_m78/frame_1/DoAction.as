fight = function()
{
   var _loc2_ = _root.monsterSpecialHit();
   if(_loc2_ > 0)
   {
      _root.battle.mtmphp += Math.round(_loc2_ / 2);
      _root.showHeal(Math.round(_loc2_ / 2),_root.battle.monpic._x,_root.battle.monpic._y - 10);
   }
};
die = function()
{
};
myname = "血剑士";
myhp = 1800;
myatk = 133;
mydef = 1411;
maxcharge = 160;
myatktype = "g28";
mytimes = 1;
mygold = 130;
myexp = 15;
special = "狙击‧魔法剑";
effect = "攻击目标是公主。会心一击很痛。攻击伤害的一半会回复在身上。";
