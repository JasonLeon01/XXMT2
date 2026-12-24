if(counter == 0)
{
   if(random(100) < 90 - Math.round(50 * _root.battle.mtmphp / _parent._parent.maxhp))
   {
      _parent.createGem();
   }
   counter = _parent._parent.getCounter();
}
else
{
   counter--;
}
