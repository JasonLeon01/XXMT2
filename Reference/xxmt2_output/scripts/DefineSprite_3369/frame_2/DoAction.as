if(cooldown == 0)
{
   if(random(100) < 30)
   {
      var type = "";
      switch(random(9))
      {
         case 0:
         case 2:
            type = "fireball";
            break;
         case 1:
         case 3:
            type = "iceball";
            break;
         default:
            type = "magicball";
      }
      cooldown = 10;
      _parent.monball(type);
   }
}
else
{
   cooldown--;
}
my = _parent.myballs.length;
mon = _parent.monballs.length;
