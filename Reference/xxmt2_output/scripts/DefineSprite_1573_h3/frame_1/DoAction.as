talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf + "_" + idx + "_" + idy;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   if(mapkey == "m_11_10_1")
   {
      msg.name[2] = "小贼";
      msg.msg.push("2战斗时疲劳太高可是会很不妙的！");
      msg.msg.push("2因为疲劳会影响到你攻击的命中率，越是疲劳，命中越低。");
      msg.msg.push("2疲劳的极限是 100 ，当达至或超过此数值时，你的攻击就会完全打不中对手。");
      msg.msg.push("2而使用特殊技能是导致疲劳的主因，每当战斗完结的时候，疲劳就会回复。");
      msg.msg.push("2当然，你也可以使用气息作一个深呼吸，用来回复疲劳。");
      msg.msg.push("2按 v 就是深呼吸，要花费一格气息。");
   }
   else if(mapkey == "m_13_4_1")
   {
      if(_root.triggerEvent("manevent",3))
      {
         msg.name[2] = "盗贼";
         msg.msg.push("2啊啊啊啊啊啊啊！");
         msg.msg.push("2你不就是上次救我出来的勇者吗！？\n想不到还有见面的机会哩！");
         msg.msg.push("0你还在这里干什么？");
         msg.msg.push("2嘻嘻...当然还是来找值钱的东西了！");
         msg.msg.push("2这次我准备的钥匙比上次还多啊！\n不足的话随时来找我吧！");
      }
      else
      {
         _root.control = "selecting";
         _root.attachMovie("wkeyshop","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 64;
         showdialog = false;
      }
   }
   else if(mapkey == "r_17_9_5")
   {
      msg.name[2] = "受伤的盗贼";
      if(_root.checkEvent("itemlist",10))
      {
         msg.msg.push("2烫烫烫烫！很痛...");
         msg.msg.push("2咦咦咦咦？？小兄弟你身上的冰块很特别，是那里得到的？！");
         msg.msg.push("0这块啊？这块冰不会熔的，的确很特别...我打算离开这里后拿回家收藏呢！");
         msg.msg.push("2其实我之所以会烧伤是因为我在熔岩上待得太久...但一切也是为了一件秘宝啊！！");
         msg.msg.push("2但现在我走不动了...你去找找看吧...\n我不会恨你的...(痛恨");
         msg.msg.push("0哈哈...");
      }
      else
      {
         msg.msg.push("2烫烫烫烫！很痛...");
         msg.msg.push("2我之所以会被抓是因为我的腿被烫伤了...要不然谁能把我抓着啊！！？");
         msg.msg.push("2你也要当心地上的熔岩呢小兄弟！");
      }
   }
   else if(mapkey == "r_11_1_10")
   {
      msg.name[2] = "盗贼";
      msg.msg.push("2这只大八爪鱼似乎是在守护什么的...是经验之神吗？");
   }
   else if(mapkey == "r_8_8_2")
   {
      msg.name[2] = "大盗";
      msg.msg.push("2往后的层数会遇上这魔塔的四位守护神，他们拥有很强力的能力，在与他们战斗前务必检查清楚！");
      msg.msg.push("0我明白了，我一定能将他们击败的！");
      msg.msg.push("2还有一个小提示，由于他们的能力关系，预测伤害会不大准确！要预备多一点体力啊！");
      msg.msg.push("0好的谢谢你！");
   }
   else if(mapkey == "o_3_4_2")
   {
      _root.control = "selecting";
      _root.attachMovie("wkeyshop","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   else if(mapkey == "p_5_9_8")
   {
      _root.control = "selecting";
      _root.attachMovie("wsellkeyshop","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 64;
      showdialog = false;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
