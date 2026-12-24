on(keyPress "<Enter>"){
   if(_root.keynum > 0)
   {
      _root.keynum--;
      _root.sfx.gotoAndPlay("ok");
      _root.map["p" + cx + "_" + cy].chme();
      _root.control = "normal";
      this.removeMovieClip();
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
