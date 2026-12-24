var req = new LoadVars();
req.onData = function(resp)
{
   var _loc1_ = com.JSON.parse(resp);
   if(_loc1_.rs == "true" || _loc1_.rs)
   {
      show_rank.rank_content(_loc1_.info);
   }
};
req.flash_submit = true;
req.ranking = "week";
req.rank_type = "normal";
req.limit = 5;
req.sendAndLoad("ajax/mt_get_ranking.php",req,"POST");
stop();
