on(release){
   if(!submitting)
   {
      submitting = true;
      _root.record.onData = function(resp)
      {
         rsobj = _root.decodeResult(resp);
         resptxt.text = resp;
         if(rsobj.rs == "true")
         {
            _root.quickaction = "delete";
            sp.attachMovie("sp","sp",sp.getNextHighestDepth());
            showSuccess(rsobj.info);
         }
         else
         {
            showFail(rsobj.err);
         }
      };
      _root.record.player_name = playerName.text;
      _root.record.flash_submit = true;
      _root.record.sendAndLoad("submit_rank.php",_root.record,"POST");
   }
}
