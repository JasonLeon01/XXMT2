target = _parent.greenTarget;
frame = 5;
dx = (target._x + 16 - this._x) / frame;
dy = (target._y + 16 - this._y) / frame;
if(target.count <= 0 || target.bombType != 2)
{
   _parent.greenTarget = -1;
}
