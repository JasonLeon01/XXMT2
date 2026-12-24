talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "p_15_7_2")
   {
      msg.name[2] = "国王";
      msg.msg.push("1父皇!!!");
      msg.msg.push("2...");
      msg.msg.push("0看来是被咀咒了...这怪物!");
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
