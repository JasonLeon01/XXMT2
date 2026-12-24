alive_time = 25;
active = true;
bombMe = function()
{
   gotoAndStop("dis");
   play();
};
checkActive = function()
{
   if(!active)
   {
      gotoAndStop("dis");
      play();
   }
};
