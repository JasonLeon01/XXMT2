on(keyPress "t"){
   _root.saved = false;
   if(_root.control == "normal")
   {
      if(me.facing == "f")
      {
         cx = currx;
         cy = curry + 1;
      }
      else if(me.facing == "b")
      {
         cx = currx;
         cy = curry - 1;
      }
      else if(me.facing == "r")
      {
         cx = currx + 1;
         cy = curry;
      }
      else if(me.facing == "l")
      {
         cx = currx - 1;
         cy = curry;
      }
      typ = _root.map["p" + cx + "_" + cy].maptype.charAt(0);
      if(typ == "s")
      {
         _root.control = "selecting";
         _root.attachMovie("wop_door","selectw",_root.getNextHighestDepth());
         selectw.cx = cx;
         selectw.cy = cy;
         selectw._x = 292;
         selectw._y = 265;
      }
      else
      {
         _root.sfx.gotoAndPlay("error");
      }
   }
}
