talkme = function()
{
   msg = _root.tmsg;
   msg.msg = new Array();
   msg.msg.push("0祭典还未开始呢！幸好来得及！");
   msg.msg.push("1咦...？\n是上次的战士，果然还是你来救我呢。");
   msg.msg.push("0闲话少说了，\n这里很危险，我先和你一起离开吧。");
   msg.msg.push("1好的，拜托你了。");
   msg.msg.push("8getAchievement-nachieve-14");
   msg.msg.push("9公主加入队伍！");
   _root.showDialog();
   _root.enableEvent("itemlist",2);
   _root.prinstate._visible = true;
   _root.prinstate.init();
   _root.enableEvent("mapevent",1);
   if(_root.getGridCode("m1",4,2) != "m32")
   {
      _root.triggerEvent("mapevent",3);
   }
   _root.m1 = "w3$w34$w34$w3$w3$f3$w3$w34$w34$w3$w34$w3$w34$w34$w34$w34$f3$w34$w3$w34$w34$w34$w34$w34$w34$w34$i7$f3$w3$w34$w34$w34$w3$w3$w34$w3$w34$i7$f3$i5$w34$w3$w34$w3$w34$w34$w3$w3$w34$f3$f6$w3$w3$w34$w34$w3$w34$w3$w34$w34$f3$w3$w34$w34$w34$w3$w34$w34$w34$w34$w3$f3$w34$w34$w3$w34$w3$w34$w3$w34$w34$f6$f3$w3$w34$w34$w34$w34$w34$w34$w3$w34$i4$f3$w34$w34$w34$w34$w34$w34$w34$w34$w3$w34$f5$w34$w34$w34$w34$w34$w3$w34$w3$w34$w3$m42$w3$w34$w34$w34$w34$";
   _root.chgrid("f3",idx,idy);
};
