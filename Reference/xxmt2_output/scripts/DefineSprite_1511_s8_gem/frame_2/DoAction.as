if(dir == "up")
{
   this._y -= speed;
   speed -= 3;
   if(targetgem == -1)
   {
      if(this._y < 10)
      {
         _parent._parent._parent.hitMe();
         gotoAndStop("dis");
         play();
      }
   }
   else if(this._y - speed < targetgem._y)
   {
      this._y = targetgem._y + 10;
      targetgem.breakMe = true;
      _parent._parent._parent.hitMon();
      gotoAndStop("dis");
      play();
   }
}
else
{
   this._y += speed;
   if(this._y > 200 || breakMe)
   {
      if(!breakMe)
      {
         _parent._parent._parent.hitMe();
      }
      gotoAndStop("dis");
      play();
   }
}
