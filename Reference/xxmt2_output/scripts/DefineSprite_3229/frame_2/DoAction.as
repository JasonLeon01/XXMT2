if(mystate != 4)
{
   _parent.shoot_path._visible = false;
}
else if(_parent.shoot_path._visible == false)
{
   _parent.shoot_path._visible = true;
   available_path = random(_parent.tracknum);
   _parent.shoot_path._x = panel._x + 20 * available_path + 5;
}
_self._x = panel._x + 20 * currentpos + 5;
