on(keyPress "<Enter>"){
   if(_root.machar.myexp >= lvupcost)
   {
      _root.machar.myexp -= lvupcost;
      _root.machar.mylv += lvup;
      _root.machar.myhp += lvupaddhp;
      _root.machar.myatk += lvupaddat;
      _root.machar.mydef += lvupadddf;
      _root.sfx.gotoAndPlay("buy");
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
