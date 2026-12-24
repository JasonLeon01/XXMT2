on(keyPress "r"){
   if(_root.control == "normal")
   {
      _root.control = "selecting";
      var tmp = _root.attachMovie("wrestart","selectw",_root.getNextHighestDepth());
      tmp._x = 272;
      tmp._y = 128;
   }
}
