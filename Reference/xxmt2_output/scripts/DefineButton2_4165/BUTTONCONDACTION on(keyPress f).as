on(keyPress "f"){
   _root.saved = false;
   if(_root.checkEvent("itemlist",1) && canfly == 1)
   {
      if(_root.control == "normal")
      {
         _root.control = "flying";
         _root.attachMovie("wfly","flist",_root.getNextHighestDepth());
         flist._x = 256;
         flist._y = 256;
      }
      else if(_root.control == "flying")
      {
         _root.control = "normal";
         _root.sfx.gotoAndPlay("cancel");
         flist.removeMovieClip();
      }
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
