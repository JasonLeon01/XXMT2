this._y += _parent._parent.getSpeed();
if(_parent.checkCollide(trackno,this._y,this._height,false))
{
   _parent._parent.hitMon();
   var effect = _parent._parent._parent.attachMovie("g46","effect" + _parent._parent._parent.getNextHighestDepth(),_parent._parent._parent.getNextHighestDepth());
   effect._x = this._x + 20;
   effect._y = this._y + 40;
   this.removeMovieClip();
}
else if(this._y > 300)
{
   this.removeMovieClip();
}
