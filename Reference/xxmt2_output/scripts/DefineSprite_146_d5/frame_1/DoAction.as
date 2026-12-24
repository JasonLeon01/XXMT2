openme = function()
{
   if(_root.map["p" + (idx - 1) + "_" + (idy + 1)].maptype == "f3" && _root.map["p" + (idx + 1) + "_" + (idy + 1)].maptype == "f3")
   {
      _root.control = "busy";
      gotoAndStop("open");
      play();
   }
};
stop();
