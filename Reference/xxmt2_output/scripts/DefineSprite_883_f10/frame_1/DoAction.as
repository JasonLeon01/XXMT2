onme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   if(mapkey == "x_21_6_1")
   {
      _root.tele_point.x_21_6_1 = "z_" + _root.deepestbonus + "_1_1";
   }
   else if(mapkey == "x_22_6_1")
   {
      _root.tele_point.x_22_6_1 = "z_" + _root.deepestbonus + "_1_1";
   }
   _root.dir = "t";
   _root.sfx.gotoAndPlay("step");
   _root.control = "busy";
   _root.gotoAndPlay("go");
};
