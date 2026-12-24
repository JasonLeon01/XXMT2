ready = false;
count = _parent.getBombCount();
displayCount = count;
bombType = 3;
alive_time = _parent.getAliveTimer();
finish = false;
destroyMe = function(amount)
{
   if(count > 0)
   {
      count -= amount;
   }
   else
   {
      _parent.removeBomb(id);
   }
};
bombMe = function()
{
   _parent.hitMe("");
   gotoAndStop("bomb");
   play();
};
updateDisplay = function(type)
{
   if(type != bombType)
   {
      _parent.hitMe("");
      gotoAndStop("bomb");
      play();
      return undefined;
   }
   if(displayCount > 0)
   {
      displayCount--;
      if(displayCount <= 0)
      {
         gotoAndStop("finish");
         play();
      }
   }
};
