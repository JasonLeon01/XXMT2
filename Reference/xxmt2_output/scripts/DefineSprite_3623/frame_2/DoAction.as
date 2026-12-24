function nextSkill()
{
   if(_parent.useskill != 0)
   {
      return undefined;
   }
   i = _root.sweq + 1;
   while(i < 5)
   {
      if(_root.sword[i] > 0 && _root.machar.mylv >= _root.sword[i])
      {
         _root.sweq = i;
         updateUI();
         return undefined;
      }
      i++;
   }
}
function prevSkill()
{
   if(_parent.useskill != 0)
   {
      return undefined;
   }
   i = _root.sweq - 1;
   while(i >= 0)
   {
      if(_root.sword[i] > 0 && _root.machar.mylv >= _root.sword[i])
      {
         _root.sweq = i;
         updateUI();
         return undefined;
      }
      i--;
   }
}
function updateUI()
{
   currentskill._x = _root.sweq * 32 + 16;
   skillname.text = _root.swname[_root.sweq];
}
if(_root.sweq == -1)
{
   _root.sweq = 1;
}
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
updateUI();
