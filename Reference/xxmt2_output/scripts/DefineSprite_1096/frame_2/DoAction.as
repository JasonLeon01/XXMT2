if(alive_time > 0)
{
   alive_time--;
   bar_mask._yscale = alive_time / _parent.alive_time * 100;
   if(special === 1)
   {
      _parent.checkActive();
   }
}
else
{
   _parent.bombMe();
   stop();
}
