if(mystate == 0)
{
   if(intrack != _parent.getMainPartTrack() || _parent.getMainPartState() == -1)
   {
      _self._y += _parent.spd;
      if(_self._y > 0)
      {
         _parent.littleHitMe();
         gotoAndStop("break");
         play();
      }
   }
   else
   {
      if(_self._y < _parent.getMainPartLength() * -1)
      {
         if(_self._y + _parent.spd > _parent.getMainPartLength() * -1)
         {
            _self._y = _parent.getMainPartLength() * -1;
         }
         else
         {
            _self._y += _parent.spd;
         }
      }
      else
      {
         _self._y += _parent.spd;
      }
      var dy = _self._y + _parent.getMainPartLength();
      if(dy >= 0)
      {
         if(dy <= 5)
         {
            _parent.joinSword(2,3,_self._height,this._name);
         }
         else
         {
            _parent.breakSword();
         }
      }
   }
}
else if(mystate == 1)
{
   if(_parent.getMainPartState() == -1)
   {
      gotoAndStop("break");
      play();
   }
   else
   {
      _self._x = _parent.getMainPartX();
   }
}
