showInfo = function(i)
{
   _root.sfx.gotoAndPlay("option");
   selection._x = this["sh" + (i + 1)]._x;
   sname = _root.shname[i];
   needlv = "最低使用等级 = " + _root.shield[i];
   needki = "气息消费 = " + _root.shki[i];
   tired = "疲劳 + " + _root.shtir[i];
   sdes = "效果 : " + _root.shdescri[i];
   sdes = sdes.split("[VALUE1]").join(Math.round(_root.machar.mydef / 50) + _root.machar.myhp % _root.machar.mylv);
   sdes = sdes.split("[VALUE2]").join(Math.round(_root.machar.myatk / 10));
   currshield = i;
};
nextInfo = function()
{
   if(currshield < 5)
   {
      i = currshield + 1;
      while(i < 5)
      {
         if(_root.shield[i] > 0)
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
   if(currshield > 0)
   {
      i = currshield - 1;
      while(i >= 0)
      {
         if(_root.shield[i] > 0)
         {
            showInfo(i);
            break;
         }
         i--;
      }
   }
};
currshield = -1;
shsum = 0;
i = 0;
while(i < 5)
{
   if(_root.shield[i] <= 0)
   {
      this["sh" + (i + 1)]._visible = false;
   }
   else
   {
      this["sh" + (i + 1)]._visible = true;
   }
   shsum += _root.shield[i];
   i++;
}
if(shsum <= 0)
{
   selection._visible = false;
   E._visible = false;
}
else
{
   if(_root.sheq < 0)
   {
      E._visible = false;
   }
   else
   {
      E._x = 40 * _root.sheq + 18;
      currshield = _root.sheq - 1;
   }
   nextInfo();
}
