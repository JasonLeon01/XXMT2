can_hit = false;
reset = function()
{
   _parent.monster.cooldown = 0;
   if(defend == "fire")
   {
      gotoAndStop("fire_dis");
      play();
   }
   else if(defend == "ice")
   {
      gotoAndStop("ice_dis");
      play();
   }
};
