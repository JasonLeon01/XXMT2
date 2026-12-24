onme = function()
{
   if(_root.checkEvent("itemlist",11))
   {
      msg = _root.tmsg;
      msg.msg = new Array();
      msg.msg.push("1看看你身上的锄头在发光啊！");
      msg.msg.push("0对呢！怎么会这样！");
      msg.msg.push("1必定是这支锄头对这个魔法阵有反应！试试将它放在魔法阵上看看！");
      msg.msg.push("0好！！");
      msg.msg.push("8chgrid-i14-2-6");
      _root.triggerEvent("itemlist",11);
      _root.showDialog();
   }
};
