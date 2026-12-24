showPage = function()
{
   if(firstdata == 0)
   {
      prevp._alpha = 50;
   }
   else
   {
      prevp._alpha = 100;
   }
   if(firstdata + 3 >= _root.monsdetail.length)
   {
      nextp._alpha = 50;
   }
   else
   {
      nextp._alpha = 100;
   }
   if(firstdata < _root.monsdetail.length)
   {
      data1._visible = true;
      data1.showData(firstdata);
   }
   else
   {
      data1._visible = false;
   }
   if(firstdata + 1 < _root.monsdetail.length)
   {
      data2._visible = true;
      data2.showData(firstdata + 1);
   }
   else
   {
      data2._visible = false;
   }
   if(firstdata + 2 < _root.monsdetail.length)
   {
      data3._visible = true;
      data3.showData(firstdata + 2);
   }
   else
   {
      data3._visible = false;
   }
};
nextPage = function()
{
   if(firstdata + 3 < _root.monsdetail.length)
   {
      _root.sfx.gotoAndPlay("option");
      firstdata += 3;
      showPage();
   }
};
prevPage = function()
{
   if(firstdata > 0)
   {
      _root.sfx.gotoAndPlay("option");
      firstdata -= 3;
      showPage();
   }
};
firstdata = 0;
if(_root.dd != 1)
{
   dd._visible = false;
}
