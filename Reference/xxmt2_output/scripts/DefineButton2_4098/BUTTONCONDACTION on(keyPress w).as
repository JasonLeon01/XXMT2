on(keyPress "w"){
   if(_root.control == "normal")
   {
      _root.control = "looking";
      _root.attachMovie("wsword","infolist",_root.getNextHighestDepth());
      _root.infolist._x = 210;
      _root.infolist._y = 128;
   }
   else if(_root.control == "looking")
   {
      _root.control = "normal";
      _root.infolist.removeMovieClip();
      _root.sfx.gotoAndPlay("cancel");
   }
}
