openme = function()
{
   if(_root.key.ykey > 0)
   {
      _root.key.ykey--;
      _root.control = "busy";
      gotoAndStop("open");
      play();
   }
};
stop();
