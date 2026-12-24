on(keyPress "<Enter>"){
   if(_root.machar.myhp > 50 && _root.machar.mylv >= _root.sword[currsword])
   {
      if(_root.sweq != currsword)
      {
         if(!(_root.prinstate.effect == 1 || _root.prinstate.effect == 3))
         {
            _root.machar.myhp -= 50;
         }
         _root.sweq = currsword;
      }
      _root.sfx.gotoAndPlay("cancel");
      _root.control = "normal";
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
