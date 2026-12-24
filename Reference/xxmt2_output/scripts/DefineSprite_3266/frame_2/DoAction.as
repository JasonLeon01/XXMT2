if(timer == 0)
{
   timer = 10;
   if(random(100) < 70 - 20 * Math.round(t.mtmphp / maxhp) && maxbomb > active_bomb.length)
   {
      var whichbomb = "";
      switch(random(3))
      {
         case 0:
            whichbomb = "red_bomb";
            break;
         case 1:
            whichbomb = "green_bomb";
            break;
         case 2:
            whichbomb = "blue_bomb";
      }
      var bomb = this.attachMovie(whichbomb,"bomb" + this.getNextHighestDepth(),this.getNextHighestDepth());
      var tx;
      var ty;
      do
      {
         var overlap = false;
         tx = random(200);
         ty = random(100);
         var i = 0;
         while(i < active_bomb.length)
         {
            if(!(active.bomb[i]._x + active_bomb[i]._width < tx || tx < active_bomb[i]._x || ty < active_bomb[i]._y || ty > active_bomb[i]._y + active_bomb[i]._height))
            {
               overlap = true;
               break;
            }
            i++;
         }
      }
      while(overlap);
      bomb._x = tx;
      bomb._y = ty;
   }
}
else
{
   timer--;
}
