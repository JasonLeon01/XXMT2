openme = function()
{
   if(_root.key.rkey > 0)
   {
      _root.key.rkey--;
      _root.control = "busy";
      gotoAndStop("open");
      play();
   }
};
stop();
