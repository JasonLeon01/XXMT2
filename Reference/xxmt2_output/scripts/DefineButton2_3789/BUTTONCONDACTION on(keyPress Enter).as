on(keyPress "<Enter>"){
   if(_root.machar.myexp >= stupcost)
   {
      _root.machar.myexp -= stupcost;
      _root.machar.myatk += stupat;
      _root.sfx.gotoAndPlay("buy");
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
