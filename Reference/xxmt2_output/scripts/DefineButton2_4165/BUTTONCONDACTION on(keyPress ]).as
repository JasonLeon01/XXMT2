on(keyPress "]"){
   if(_root.control == "normal" && _root.cansave == 1)
   {
      _root.control = "loading";
      var tmp = _root.attachMovie("sp","sp",_root.getNextHighestDepth());
      tmp._x = 240;
      tmp._y = 128;
   }
   else if(_root.control == "saving")
   {
      _root.sfx.gotoAndPlay("cancel");
      _root.control = "normal";
      sp.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
