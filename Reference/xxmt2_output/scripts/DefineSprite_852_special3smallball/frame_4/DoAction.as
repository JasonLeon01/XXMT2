if(_self._x < 250)
{
   var sx = _self._x - 250;
   var dx = Math.floor(sx / 7);
   _self._x -= dx;
   ballbody._rotation -= dx;
}
else
{
   gotoAndStop("dis");
   play();
}
