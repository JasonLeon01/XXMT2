on(keyPress "d"){
   if(_root.control == "normal")
   {
      _root.control = "detail";
      getDetail();
      _root.attachMovie("wdetail","dlist",_root.getNextHighestDepth());
      dlist._x = 192;
      dlist._y = 32;
   }
   else if(_root.control == "detail" && _root.checkEvent("itemlist",0))
   {
      _root.control = "detail2";
      sfx.gotoAndPlay("select");
      dlist.gotoAndPlay("d2");
   }
   else if(_root.control == "detail2")
   {
      _root.control = "detail";
      sfx.gotoAndPlay("select");
      dlist.gotoAndPlay("d1");
   }
}
