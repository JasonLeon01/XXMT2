on(keyPress "<Enter>"){
   if(_root.machar.myexp >= stupcost)
   {
      _root.machar.myexp -= stupcost;
      _root.machar.mydef += stupdf;
      _root.sfx.gotoAndPlay("buy");
   }
   else
   {
      _root.sfx.gotoAndPlay("error");
   }
}
