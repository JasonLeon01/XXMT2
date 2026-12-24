var rank = function(c, index)
{
   rankTxt.text = index + ".";
   playerTxt.text = c.player_name;
   if(c.game_clear == "1")
   {
      reasonTxt.text = "已完成游戏";
   }
   else
   {
      reasonTxt.text = c.die_reason;
   }
   dateTxt.text = c.create_ts.substr(0,10);
   scoreTxt.text = c.score;
};
