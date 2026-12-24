on(keyPress "x"){
   if(_root.sheq == 3)
   {
      _root.upStat("mypic","tmpdef",(_root.machar.myhp + _root.machar.mydef) % _root.machar.mylv);
      _parent.ki -= _root.shki[3];
      _parent.tmptir += _root.shtir[_root.sheq];
      _parent.useshield = 3;
   }
   else
   {
      _parent.useshield = 1;
   }
   _root.sfx.gotoAndPlay("cancel");
   gotoAndStop("ok");
   play();
}
