talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "s_10_5_8")
   {
      msg.name[2] = "妖精";
      msg.msg.push("2说个秘密给你，我知道跟白银史莱姆的战斗方法！");
      if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
      {
         msg.msg.push("2战斗时你能按数字1 或 3来控制剑柄的移动，\n另外你会看到很多东西会掉下来，当中有组成剑的部份，");
         msg.msg.push("2只要你顺序接着组件组成一把剑，再按数字2 发射就能给予它伤害了！很简单吧？");
         msg.msg.push("2相反，如果你不顺序接着或碰上冰锥，那么你就会受到伤害了！要注意啊～");
      }
      else
      {
         msg.msg.push("2不过你好像还没有集齐三相之力呢...");
         msg.msg.push("0三相之力？是什么来的？");
         msg.msg.push("2三相之力是三种神器集合的力量，它们分别是「妖精之歌颂」、「圣神之加护」和「魔力之源」。");
         msg.msg.push("2当你集齐三个之后就能跟白银系怪物战斗了！");
      }
   }
   else if(mapkey == "x_7_7_7")
   {
      msg.name[2] = "妖精";
      msg.msg.push("2在你面前的是被称为「众神之水晶球」的秘宝，只要你拥有了它就能获得神的加护，对冒险有很大帮助。");
      msg.msg.push("2但是你只能选其中一颗，而它在你身上的功能，很抱歉，我也不清楚。");
      msg.msg.push("2不过你还是小心选择吧。");
   }
   else if(mapkey == "x_14_5_6")
   {
      msg.name[2] = "妖精";
      msg.msg.push("2欢迎来到「妖精之泉」。");
   }
   else if(mapkey == "s_3_7_4")
   {
      msg.name[2] = "妖精";
      msg.msg.push("2只告诉你啊～传说的剑技与防御术隐藏在某处啊～你找到了没有？嘻嘻");
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
