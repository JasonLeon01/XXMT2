timer.gotoAndStop(1);
var gvdmg = 1 * (!_root.checkEvent("itemlist",5) ? 1 : _root.ratio);
var tmpg = t.attachMovie("g15","gfx" + t.getNextHighestDepth(),t.getNextHighestDepth());
tmpg._x = t.monpic._x;
tmpg._y = t.monpic._y;
_root.showDmg(gvdmg,t.monpic._x - 16,t.monpic._y + 20);
t.mtmphp -= gvdmg;
if(t.mtmphp < 0)
{
   t.mtmphp = 0;
}
if(t.mtmphp == 0)
{
   gotoAndStop("finish");
   play();
}
else
{
   gotoAndStop("continue");
}
