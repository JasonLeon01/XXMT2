if(currtime == maxtime)
{
   _parent.gotoAndPlay("timeup");
   gotoAndStop(1);
}
else
{
   bar._xscale = (maxtime - currtime) / maxtime * 100;
   currtime++;
}
