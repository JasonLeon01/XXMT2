if(dir == "down")
{
   _parent._parent.addGem(this);
   speed = _parent._parent.getSpeed();
   gem_light.gotoAndStop(gemtype + 1);
   breakMe = false;
}
gem_body.gotoAndStop(gemtype);
