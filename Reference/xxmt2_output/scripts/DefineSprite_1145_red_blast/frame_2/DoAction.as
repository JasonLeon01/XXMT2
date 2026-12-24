if(frame == 0)
{
   gotoAndStop("hit");
   play();
}
else
{
   frame--;
   this._x += dx;
   this._y += dy;
}
