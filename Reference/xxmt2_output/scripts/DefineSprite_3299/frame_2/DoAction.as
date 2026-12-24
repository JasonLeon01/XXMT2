if(count > 0)
{
   count--;
}
else
{
   count = 10 + random(30);
   if(random(100) < 60 + random(20))
   {
      _parent.createSomething();
   }
}
timer++;
