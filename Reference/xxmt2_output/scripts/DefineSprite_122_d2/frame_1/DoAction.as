openme = function()
{
   if(_root.key.bkey > 0)
   {
      _root.key.bkey--;
      _root.control = "busy";
      gotoAndStop("open");
      play();
   }
};
stop();
