on(keyPress "b"){
   _root.saved = false;
   if(_root.checkEvent("itemlist",3))
   {
      if(_root.control == "normal")
      {
         _root.control = "usingbag";
         _root.attachMovie("wbag","wbag",_root.getNextHighestDepth());
         wbag._x = 240;
         wbag._y = 160;
      }
      else if(_root.control == "usingbag")
      {
         key.wwater = wbag.wwater;
         key.swater = wbag.swater;
         sfx.gotoAndPlay("cancel");
         _root.control = "normal";
         wbag.removeMovieClip();
      }
      else
      {
         _root.sfx.gotoAndPlay("error");
      }
   }
}
