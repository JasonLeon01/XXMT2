talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "x_21_5_3")
   {
      msg.name[2] = "白银史莱姆";
      msg.msg.push("2你懂如何对付白银系怪物吗？\n不告诉你！嘻嘻");
   }
   else if(mapkey == "p_8_11_2")
   {
      msg.name[2] = "白银史莱姆";
      if(_root.checkEvent("itemlist",14))
      {
         msg.msg.push("2恭喜你已完成白银之穴了！魔王之战要加油啊，嘻嘻");
      }
      else if(_root.triggerEvent("manevent",16))
      {
         msg.msg.push("2这位勇士啊，我能看得出你心中那份对战斗无限的欲望，怎样有兴趣挑战这个最高难度的洞穴吗？");
         msg.msg.push("0洞穴？这下面是什么？");
         msg.msg.push("2在我身后的是白银之穴，一个只会出现白银系怪物的洞穴，也是我们的乐园！");
         msg.msg.push("2如果你有兴趣我再说多一点你听，嘻嘻");
      }
      else
      {
         _root.control = "selecting";
         _root.attachMovie("wsilvertalk","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
   }
   else if(mapkey == "x_22_7_3")
   {
      _root.control = "selecting";
      _root.attachMovie("wsilvertalk2","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   else if(mapkey == "x_23_5_5")
   {
      msg.name[2] = "白银史莱姆";
      msg.msg.push("2勇士！你已经顺利完成了白银之穴的挑战了！恭喜！！");
      msg.msg.push("2你真是百年难得一遇的天才！身后的是我们最高的至宝，现在送给你留个纪念吧！");
      msg.msg.push("2在这门后的转送点能把你带回原本的地方，祝你也能顺利战胜魔王。");
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
