target = _parent.blueTarget;
frame = 5;
dx = (target._x + 16 - this._x) / frame;
dy = (target._y + 16 - this._y) / frame;
if(target.count <= 0 || target.bombType != 3)
{
   _parent.blueTarget = -1;
}
