showInfo = function(i)
{
   _root.sfx.gotoAndPlay("option");
   selection._x = this["sw" + (i + 1)]._x;
   sname = _root.swname[i];
   needlv = "最低使用等级 = " + _root.sword[i];
   needki = "气息消费 = " + _root.swki[i];
   tired = "疲劳 + " + _root.swtir[i];
   sdes = "效果 : " + _root.swdescri[i];
   sdes = sdes.split("[VALUE1]").join(_root.machar.mylv);
   sdes = sdes.split("[VALUE2]").join(Math.round(_root.machar.mylv * 1.5));
   currsword = i;
};
nextInfo = function()
{
   if(currsword < 5)
   {
      i = currsword + 1;
      while(i < 5)
      {
         if(_root.sword[i] > 0)
         {
            showInfo(i);
            break;
         }
         i++;
      }
   }
};
prevInfo = function()
{
   if(currsword > 0)
   {
      i = currsword - 1;
      while(i >= 0)
      {
         if(_root.sword[i] > 0)
         {
            showInfo(i);
            break;
         }
         i--;
      }
   }
};
currsword = -1;
swsum = 0;
i = 0;
while(i < 5)
{
   if(_root.sword[i] <= 0)
   {
      this["sw" + (i + 1)]._visible = false;
   }
   else
   {
      this["sw" + (i + 1)]._visible = true;
   }
   swsum += _root.sword[i];
   i++;
}
if(swsum <= 0)
{
   selection._visible = false;
   E._visible = false;
}
else
{
   if(_root.sweq < 0)
   {
      E._visible = false;
   }
   else
   {
      E._x = 40 * _root.sweq + 18;
      currsword = _root.sweq - 1;
   }
   nextInfo();
}
