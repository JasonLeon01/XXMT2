on(keyPress "a"){
   if(_root.control == "normal")
   {
      _root.control = "viewachievement";
      _root.attachMovie("wachievement","wachievement",_root.getNextHighestDepth());
      wachievement._x = 240;
      wachievement._y = 160;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
