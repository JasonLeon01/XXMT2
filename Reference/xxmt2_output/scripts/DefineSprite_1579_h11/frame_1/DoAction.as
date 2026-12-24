talkme = function()
{
   mapkey = _root.wtower + "_" + _root.wf;
   showdialog = true;
   msg = _root.tmsg;
   msg.id[2] = maptype;
   msg.msg = new Array();
   var _loc2_;
   if(mapkey == "m_3")
   {
      msg.name[2] = "脸书";
      if(_root.triggerEvent("manevent",12))
      {
         msg.msg.push("0哇！怎么会本奇怪的书本在这儿...");
         msg.msg.push("2奇什么怪啊！你这个人真没礼貌！");
         msg.msg.push("0怎么...！还会说话的！真够奇怪！");
         msg.msg.push("2什么第一次见面就奇怪来奇怪去的！首先，我是有名字的，不是什么奇怪的书！");
         msg.msg.push("2只要看到我一张帅脸在书上，就知到我叫「脸书」了吧！哈哈");
         msg.msg.push("0哈哈...(真的超奇怪啊...)");
         msg.msg.push("2不说这么多开场话了...我能够将你目前游戏状况分享至Facebook，只要你和我对话就可以了！");
         msg.msg.push("2很厉害吧！往后冒险中还有很多我的同伴，我们每一个分享的讯息都不一样啊！要积极找我们对话！明白没？");
         msg.msg.push("0明白了...");
      }
      else
      {
         _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 48;
         _root.selectw.welcome = "想分享你目前的游戏进度至Facebook吗？";
         _root.prepareShareInfo("「我已经闯进魔塔准备拯救公主了！」","http://www.maaak.net#mt2","魔塔2","你也快来加入拯救行列吧！","/images/fbshare/firsticon.png");
         showdialog = false;
      }
   }
   else if(mapkey == "m_10")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "看来你已经懂得怎样去在这塔生存了呢！想将目前进度分享至Facebook吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「我已经到达第十层了！」","http://www.maaak.net#mt2","魔塔2 - 初出茅庐",_loc2_,"/images/fbshare/familiar.png");
      showdialog = false;
   }
   else if(mapkey == "m_20")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "小兄弟，又见面了！想将目前游戏进度分享吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「我已经到达第二十层了！」","http://www.maaak.net#mt2","魔塔2 - 习有所成",_loc2_,"/images/fbshare/20f.png");
      showdialog = false;
   }
   else if(mapkey == "m_24")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "上面便是首领的所在地了，想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「备战首领战！」","http://www.maaak.net#mt2","魔塔2 - 挑战首领",_loc2_,"/images/fbshare/boss.png");
      showdialog = false;
   }
   else if(mapkey == "r_25" || mapkey == "o_3")
   {
      if(_root.triggerEvent("manevent",15))
      {
         msg.name[2] = "脸书";
         msg.msg.push("2你好！这里是救助中心，在这里你可以向你的朋友们发送救助邀请。成功的话你能回复2000体力！");
         msg.msg.push("2你现在需要帮助吗？");
      }
      else
      {
         _root.attachMovie("wfbsaveme","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 48;
         showdialog = false;
      }
   }
   else if(mapkey == "r_21")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "被熔岩烧得很痛吧？哈哈哈！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「几经辛苦终于找到魔塔的贪婪之神了...(痛)」","http://www.maaak.net#mt2","魔塔2 - 飞跃提升",_loc2_,"/images/fbshare/onfire.png");
      showdialog = false;
   }
   else if(mapkey == "r_13")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "开始踏入深层魔塔了，这后面的怪物会很强力！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「已经深入魔塔了！」","http://www.maaak.net#mt2","魔塔2 - 深入虎穴",_loc2_,"/images/fbshare/godeep.png");
      showdialog = false;
   }
   else if(mapkey == "r_9")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "你会在这里迷路吗？哈哈！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「挑战魔塔迷宫！」","http://www.maaak.net#mt2","魔塔2 - 无尽迷宫",_loc2_,"/images/fbshare/maze.png");
      showdialog = false;
   }
   else if(mapkey == "r_6")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "与众神之战即将开始，想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「挑战魔界之神！」","http://www.maaak.net#mt2","魔塔2 - 魔界神域",_loc2_,"/images/fbshare/godchallenge.png");
      showdialog = false;
   }
   else if(mapkey == "r_4")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「首名魔神击破！」","http://www.maaak.net#mt2","魔塔2 - 斗神击破",_loc2_,"/images/fbshare/godkiller.png");
      showdialog = false;
   }
   else if(mapkey == "r_3")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「击破第二位魔神！」","http://www.maaak.net#mt2","魔塔2 - 箭神击破",_loc2_,"/images/fbshare/godkiller2.png");
      showdialog = false;
   }
   else if(mapkey == "r_2")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「击破第三位魔神！准备挑战最后一神！」","http://www.maaak.net#mt2","魔塔2 - 剑神击破",_loc2_,"/images/fbshare/godkiller3.png");
      showdialog = false;
   }
   else if(mapkey == "s_8")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "欢迎来到侧塔！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「准备攻略侧塔！」","http://www.maaak.net#mt2","魔塔2 - 攻略侧塔",_loc2_,"/images/fbshare/s8f.png");
      showdialog = false;
   }
   else if(mapkey == "s_1")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "这里已是侧塔的最底部了！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「已经完成侧塔的挑战！」","http://www.maaak.net#mt2","魔塔2 - 侧塔制霸",_loc2_,"/images/fbshare/s1f.png");
      showdialog = false;
   }
   else if(mapkey == "x_5")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "毒恶龙的实力很强，你要小心对付啊！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「勇者斗毒龙！」","http://www.maaak.net#mt2","魔塔2 - 毒龙之间",_loc2_,"/images/fbshare/poisondragon.png");
      showdialog = false;
   }
   else if(mapkey == "x_7")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "每一颗水晶球都很珍贵，你可要慎重选择啊！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「发现秘宝水晶球！」","http://www.maaak.net#mt2","魔塔2 - 秘宝之间",_loc2_,"/images/fbshare/powerball.png");
      showdialog = false;
   }
   else if(mapkey == "x_11")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "这瓶圣水得来不易吧！哈哈，想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「取得圣水一瓶！」","http://www.maaak.net#mt2","魔塔2 - 圣水加护",_loc2_,"/images/fbshare/saintwater.png");
      showdialog = false;
   }
   else if(mapkey == "x_14")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "这里是妖精之泉，想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「发现妖精之泉！」","http://www.maaak.net#mt2","魔塔2 - 妖精之泉",_loc2_,"/images/fbshare/elf.png");
      showdialog = false;
   }
   else if(mapkey == "x_15")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "你不会残杀怪物吧？会吗？想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「到达史莱姆仓库！」","http://www.maaak.net#mt2","魔塔2 - 不杀之恩",_loc2_,"/images/fbshare/helper.png");
      showdialog = false;
   }
   else if(mapkey == "x_16")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "这里是秘宝之间，你懂如何取得吗？想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「发现宝石魔法阵！」","http://www.maaak.net#mt2","魔塔2 - 宝石锄头",_loc2_,"/images/fbshare/gemitem.png");
      showdialog = false;
   }
   else if(mapkey == "x_18")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "你想脱毒吗？这里能帮助你！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「我正在脱毒！」","http://www.maaak.net#mt2","魔塔2 - 脱毒之间",_loc2_,"/images/fbshare/nopoison.png");
      showdialog = false;
   }
   else if(mapkey == "x_19")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "你发现第二瓶圣水了！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「取得圣水！」","http://www.maaak.net#mt2","魔塔2 - 圣水之间",_loc2_,"/images/fbshare/saintwater.png");
      showdialog = false;
   }
   else if(mapkey == "x_20")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "好好在这里补给一下吧！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「发现巨大货仓！」","http://www.maaak.net#mt2","魔塔2 - 补给之间",_loc2_,"/images/fbshare/money.png");
      showdialog = false;
   }
   else if(mapkey == "x_22")
   {
      if(!_root.help_book)
      {
         _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 48;
         _root.selectw.welcome = "想分享目前进度吗？";
         _loc2_ = "等级: " + _root.machar.mylv + "; ";
         _loc2_ += "体力: " + _root.machar.myhp + "; ";
         _loc2_ += "防御力: " + _root.machar.myatk + "; ";
         _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
         _root.prepareShareInfo("「正在挑战白银之间！」","http://www.maaak.net#mt2","魔塔2 - 白银之间",_loc2_,"/images/fbshare/silver.png");
         showdialog = false;
      }
      else
      {
         _root.attachMovie("wfbsaveme","selectw",_root.getNextHighestDepth());
         _root.selectw._x = 256;
         _root.selectw._y = 48;
         showdialog = false;
      }
   }
   else if(mapkey == "o_1")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「正赶回城堡救国王！」","http://www.maaak.net#mt2","魔塔2 - 紧急救驾",_loc2_,"/images/fbshare/o1f.png");
      showdialog = false;
   }
   else if(mapkey == "p_14")
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "这后面最后一战了，祝你一切顺利！想分享目前进度吗？";
      _loc2_ = "等级: " + _root.machar.mylv + "; ";
      _loc2_ += "体力: " + _root.machar.myhp + "; ";
      _loc2_ += "防御力: " + _root.machar.myatk + "; ";
      _loc2_ += "攻击力: " + _root.machar.mydef + "; ";
      _root.prepareShareInfo("「备战大魔王！」","http://www.maaak.net#mt2","魔塔2 - 最后一战",_loc2_,"/images/fbshare/last.png");
      showdialog = false;
   }
   else
   {
      _root.attachMovie("wfbshare","selectw",_root.getNextHighestDepth());
      _root.selectw._x = 256;
      _root.selectw._y = 48;
      _root.selectw.welcome = "想分享你目前的游戏进度至Facebook吗？";
      _root.prepareShareInfo("「我在挑战魔塔！」","http://www.maaak.net#mt2","魔塔2","你也快来加入拯救行列吧！","/images/fbshare/default.png");
      showdialog = false;
   }
   if(showdialog)
   {
      _root.showDialog();
   }
};
