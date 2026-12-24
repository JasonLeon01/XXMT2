this._x += dx;
this._y -= u;
u -= aspd;
if(frame == 0)
{
   _parent.hitMon();
   gotoAndStop("bomb");
   play();
}
else
{
   frame--;
}
