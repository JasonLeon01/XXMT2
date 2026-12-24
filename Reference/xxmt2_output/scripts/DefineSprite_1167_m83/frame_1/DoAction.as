fight = function()
{
   _root.monsterNormalHit();
};
die = function()
{
   _root.chgrid("i18",10,2);
   _root.chgrid("i18",10,3);
   _root.chgrid("i18",10,4);
   _root.chgrid("f3",10,6);
};
myname = "灵盾之柏奇";
myhp = 3300;
myatk = 1880;
mydef = 1619;
maxcharge = 0;
myatktype = "g35";
mytimes = 1;
mygold = 0;
myexp = 0;
skillTurn = 0;
special = "盾大师";
effect = "顺序使出防御术: 镜膜盾>结晶盾>反射盾\n镜膜盾: 所受伤害减半\n结晶盾: 主角下一回合不能行动\n反射盾: 伤害的四分一会反射在主角身上";
