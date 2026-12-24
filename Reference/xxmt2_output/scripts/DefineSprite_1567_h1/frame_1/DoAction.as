talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "m_5_6_1")
   {
      msg.name[2] = "商人";
      msg.msg.push("2怪物与人一样拥有气息，当攻击或是被攻击时，气息就会提升。\n怪物会在气息储满后，下个攻击回合就会使出会心一击。");
      msg.msg.push("2可是人跟它们不同的地方是气息可储存下来，\n而且使不使用气来发动技能也是随你喜欢。");
      msg.msg.push("2当有足够的气时，\n按 C 就会发动会心一击，\n按 X 就会发动防御术，\n按 Z 就会发动剑技。");
      msg.msg.push("2在战斗画面也有相应图案提醒，请切记！");
   }
   else if(mapkey == "m_16_11_11")
   {
      msg.name[2] = "武装商人";
      msg.msg.push("2你知道吗？人类的身体有自我保护机制。");
      msg.msg.push("2它不会让你在疲劳状态下再使用高消耗的行动，比方说是使用剑技或防御术。");
      msg.msg.push("2而一般人的限制是疲劳大于20 后就不能再使用它们了。\n这时你就需要使用深呼吸了。");
      msg.msg.push("2我看，你的疲劳限制大概是( " + _root.maxtired + " )吧。\n在战斗时要注意啊！");
   }
   else if(mapkey == "m_20_1_1")
   {
      msg.name[2] = "商人";
      msg.msg.push("2刚刚看见一个好像是公主的女孩被两名侍卫捉了到更上的层数。");
   }
   else if(mapkey == "r_25_4_10")
   {
      msg.name[2] = "行商人";
      msg.msg.push("2我在找一种东西...它是一些不会溶掉的冰块。");
      msg.msg.push("2据闻只有使用结晶盾才能制造这种冰块出来...虽然知道这个我也没办法做...我根本不懂什么结晶盾...");
      msg.msg.push("2要是给我找到其它制作方法的话，我卖这些冰块就能发达了！\n哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈");
      msg.msg.push("0(疯了...)");
   }
   else if(mapkey == "r_25_11_4")
   {
      msg.name[2] = "行商人";
      msg.msg.push("2我在这里也听得到出面那家伙的笑声...大概他还在研究制作那种不溶冰的方法吧。");
      msg.msg.push("0好像是这样了...");
      msg.msg.push("2哈哈，如果小兄弟你懂结晶盾的话也可以找点水来试试看！");
      msg.msg.push("2不过不要像那家伙那样疯了啊！哈哈");
   }
   else if(mapkey == "r_17_11_5")
   {
      msg.name[2] = "商人";
      if(_root.checkEvent("manevent",10))
      {
         _root.control = "selecting";
         _root.attachMovie("wmanexpshop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
      else
      {
         msg.msg.push("2在这边的经验之神能更大的提升你的能力啊！");
      }
   }
   else if(mapkey == "r_13_10_6")
   {
      msg.name[2] = "商人";
      if(_root.checkEvent("manevent",11))
      {
         _root.control = "selecting";
         _root.attachMovie("wsmallwatershop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
      else
      {
         msg.msg.push("2在体力不足时紧记看看道具袋啊！\n可能你会发现有很多回复药还未喝的，哈哈！");
      }
   }
   else if(mapkey == "r_16_5_11")
   {
      msg.name[2] = "商人";
      msg.msg.push("2这么大的一座塔想必有很多宝物吧！我要全部找出来！！哈哈哈哈");
   }
   else if(mapkey == "o_3_3_2")
   {
      _root.control = "selecting";
      _root.attachMovie("wlastshop","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
