on(keyPress "l"){
   if(_root.control == "normal")
   {
      _root.control = "busy";
      _root.attachMovie("wcommandlist","clist",_root.getNextHighestDepth());
      clist._x = 192;
      clist._y = 32;
   }
}
