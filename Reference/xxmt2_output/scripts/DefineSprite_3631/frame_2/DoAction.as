function nextSkill()
{
   if(_parent.useshield != 0)
   {
      return undefined;
   }
   i = _root.sheq + 1;
   while(i < 5)
   {
      if(_root.shield[i] > 0 && _root.machar.mylv >= _root.shield[i])
      {
         _root.sheq = i;
         updateUI();
         return undefined;
      }
      i++;
   }
}
function prevSkill()
{
   if(_parent.useshield != 0)
   {
      return undefined;
   }
   i = _root.sheq - 1;
   while(i >= 0)
   {
      if(_root.shield[i] > 0 && _root.machar.mylv >= _root.shield[i])
      {
         _root.sheq = i;
         updateUI();
         return undefined;
      }
      i--;
   }
}
function updateUI()
{
   currentskill._x = _root.sheq * 32 + 16;
   skillname.text = _root.shname[_root.sheq];
}
if(_root.sheq == -1)
{
   _root.sheq = 1;
}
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
updateUI();
