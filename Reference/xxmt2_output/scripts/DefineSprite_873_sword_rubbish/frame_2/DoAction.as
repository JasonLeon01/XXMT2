_self._y += _parent.spd;
if(intrack != _parent.getMainPartTrack() || _parent.getMainPartState() == -1)
{
   if(_self._y > 0)
   {
      gotoAndStop("break");
      play();
   }
}
else
{
   var dy = _self._y + _parent.getMainPartLength();
   if(dy >= 0)
   {
      _parent.breakSword();
      gotoAndStop("break");
      play();
   }
}
