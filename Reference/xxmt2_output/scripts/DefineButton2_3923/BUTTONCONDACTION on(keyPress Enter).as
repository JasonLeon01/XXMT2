on(keyPress "<Enter>"){
   if(_root.machar.myhp > 50 && _root.machar.mylv >= _root.shield[currshield])
   {
      if(_root.sheq != currshield)
      {
         if(!(_root.prinstate.effect == 2 || _root.prinstate.effect == 3))
         {
            _root.machar.myhp -= 50;
         }
         _root.sheq = currshield;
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
