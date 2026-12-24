if(crash._yscale < 100)
{
   if(this["button" + crashtype]._visible == true)
   {
      if(crash._yscale >= 30)
      {
         var effect = this["effect" + crashtype];
         if(effect._currentframe == 1)
         {
            effect.gotoAndPlay("show");
         }
      }
   }
   var spd = Math.ceil((maxhp - t.mtmphp) / maxhp * 8);
   crash._xscale += spd + 2;
   crash._yscale += spd + 2;
}
else
{
   gotoAndStop("fail");
   play();
}
