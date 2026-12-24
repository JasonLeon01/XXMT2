boxmatch = function()
{
   if(!succeed && Math.abs(innerbox._width - outerbox._width) <= 10)
   {
      _parent.hitMon();
      succeed = true;
      gotoAndStop("success");
      play();
   }
   else
   {
      _parent.hitMe();
      gotoAndStop("back");
      play();
   }
};
