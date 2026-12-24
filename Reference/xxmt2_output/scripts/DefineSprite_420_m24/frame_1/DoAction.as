fight = function()
{
   _root.monsterMagicHit();
};
die = function()
{
   _root.chgrid("f1",6,4);
   _root.canfly = 1;
};
myname = "暗黑魔法师";
myhp = 700;
myatk = 120;
mydef = 120;
maxcharge = 70;
myatktype = "g12";
mytimes = 1;
mygold = 300;
myexp = 50;
special = "暗魔法";
effect = "攻击无视主角防御力，\n且主角的防御力比它的攻击低时，暗魔法的攻击力会三倍化。\n即使被攻击也不会增加气息。";
if(maptype != undefined)
{
   _root.canfly = 0;
}
