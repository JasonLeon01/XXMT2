on(keyPress "g"){
   _root.saved = false;
   if(_root.checkEvent("itemlist",2) && _root.checkEvent("itemlist",9))
   {
      if(_root.control == "normal")
      {
         _root.control = "transferring";
         _root.attachMovie("wregenerate","wreg",_root.getNextHighestDepth());
         wreg._x = 240;
         wreg._y = 176;
      }
      else if(_root.control == "transferring")
      {
         sfx.gotoAndPlay("cancel");
         _root.control = "normal";
         wreg.removeMovieClip();
      }
      else
      {
         _root.sfx.gotoAndPlay("error");
      }
   }
}
