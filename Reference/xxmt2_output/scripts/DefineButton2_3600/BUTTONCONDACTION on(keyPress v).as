on(keyPress "v"){
   _parent.ki--;
   _parent.tmptir -= _root.regen_amount;
   if(_parent.tmptir < 0)
   {
      _parent.tmptir = 0;
   }
   _root.sfx.gotoAndPlay("cancel");
}
