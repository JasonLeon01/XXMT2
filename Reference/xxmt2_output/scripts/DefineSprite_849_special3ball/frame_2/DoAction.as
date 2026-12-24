if(_self._x > 40 * this.myid)
{
   var sx = _self._x - 40 * this.myid;
   var dx = Math.round(sx / 7);
   _self._x -= dx;
   ballbody._rotation -= dx;
}
