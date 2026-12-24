talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "m_6_8_7")
   {
      msg.name[2] = "商人";
      if(_root.checkEvent("manevent",5))
      {
         _root.control = "selecting";
         _root.attachMovie("wdfshop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
      else
      {
         msg.msg.push("2如果那个贪婪之神不是直接提升能力，\n而是用这些提升能力的宝石来代替。");
         msg.msg.push("2大概我已经发达了！");
      }
   }
   else if(mapkey == "m_2_7_6")
   {
      msg.name[2] = "商人";
      msg.msg.push("2你知道吗？按 L 就能查看你目前能使用的指令按键列表。");
      msg.msg.push("2作为一个商人，一个指令列表真的很重要呢！对吧！");
      msg.msg.push("0好像没什么关系...");
   }
   else if(mapkey == "m_16_3_4")
   {
      msg.name[2] = "商人";
      if(_root.checkEvent("manevent",6))
      {
         _root.control = "selecting";
         _root.attachMovie("whpshop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
      else
      {
         msg.msg.push("2最近有很多人进来这里寻宝，应该还会有很多像我这样的商人。");
      }
   }
   else if(mapkey == "m_19_11_3")
   {
      msg.name[2] = "商人";
      msg.msg.push("2来这里的人全部都只关心宝物，想找一个会关心公主安危的人都没有。");
      msg.msg.push("2大概他们认为公主这次凶多吉少吧。哈哈哈");
   }
   else if(mapkey == "r_19_1_4")
   {
      msg.name[2] = "商人";
      msg.msg.push("2哇！连卖能力的神都被干掉了...\n财物真的要小心保管了...");
      msg.msg.push("2以我所知，不久的层数下有另一个经验之神...如果它还在的话。\n你可以去找找看。");
   }
   else if(mapkey == "r_12_10_2")
   {
      msg.name[2] = "商人";
      msg.msg.push("2这里附近的怪物很多都会令你陷入异常状态。");
      msg.msg.push("0对...解毒都使我走得累了...");
      msg.msg.push("2我听说在这之前有妖精的楼层那里有秘道通往「脱毒」的房间啊！\n建议你先调查一下再继续会较好！哈哈");
   }
   else if(mapkey == "r_10_4_6")
   {
      msg.name[2] = "行装商人";
      msg.msg.push("2作为一个商人，我应该要劝你查看清楚身上的道具是否足够才继续前进...");
      msg.msg.push("2万一在不能使用黄金色羽根的楼层才发现道具不足时就一切太迟了！");
      msg.msg.push("2为免招致不必要损失或卡关，你还是留点钱准备足够的道具吧！");
      msg.msg.push("0谢谢你，我会注意的！");
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
