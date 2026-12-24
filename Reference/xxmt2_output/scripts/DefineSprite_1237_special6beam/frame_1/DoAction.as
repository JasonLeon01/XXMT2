this._y += _parent._parent.getSpeed();
if(active && _parent.checkCollide(trackno,this._y,this._height,true) && _parent._parent.active_shield == -1)
{
   _parent._parent.hitMe(this._x,this._y);
   active = false;
}
else if(this._y > 300)
{
   this.removeMovieClip();
}
