on(keyPress "}"){
   if(_root.control == "normal" && _root.cansave == 1)
   {
      _root.quickaction = "load";
      _root.control = "saving";
      var tmp = _root.attachMovie("sp","sp",_root.getNextHighestDepth());
      tmp._x = 240;
      tmp._y = 128;
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
