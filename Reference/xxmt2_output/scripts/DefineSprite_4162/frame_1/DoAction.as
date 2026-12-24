function updateUI()
{
   if(_root.checkEvent("itemlist",8))
   {
      number1._visible = true;
   }
   else
   {
      number1._visible = false;
   }
   if(_root.checkEvent("itemlist",6))
   {
      number2._visible = true;
   }
   else
   {
      number2._visible = false;
   }
   if(_root.checkEvent("itemlist",7))
   {
      number3._visible = true;
   }
   else
   {
      number3._visible = false;
   }
}
updateUI();
