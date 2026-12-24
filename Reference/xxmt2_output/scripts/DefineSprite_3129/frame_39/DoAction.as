if(outerbox._width > 10)
{
   outerbox._width -= 3;
   outerbox._height -= 3;
}
else
{
   _parent.hitMe();
   gotoAndStop("back");
   play();
}
